#!/bin/bash
#
# Developer containers execution helper.
#

DC_BASE_DIR="$(dirname "$(readlink -f "$0")")" && cd "$DC_BASE_DIR"

source acs.sh

DC_DIR="$DC_BASE_DIR/dc" && cd "$DC_DIR"

container_get_ip() {
	container="$1"
	iface="${2:-eth0}"

	ipv4="$(docker exec -i $container \
		ip addr show dev $iface | \
		grep 'inet ' | \
		awk '{ print $2 }' | \
		cut -d / -f1)"

	echo "$ipv4"
}

container="${1:-}"
if [ -z "$container" ]; then
	echo "Usage: $(basename $0) <container_name> [...]"
	exit 1
fi

source env-host.sh

# Fix: separate the probe from the session, and make TTY conditional
if [ -t 0 ] && [ -t 1 ]; then
    TTY_FLAG="-t"
    SU_PTY_FLAG=""
else
    TTY_FLAG="-T"
    SU_PTY_FLAG="--pty"
fi


# Docker exec base command
DOCKER_EXEC="docker exec \
	-e CONTAINER_NAME=$container \
	-e DISPLAY \
	-e SSH_AUTH_SOCK \
	-e TERM \
	-i $TTY_FLAG \
	$container \
"
# Get Docker user and validate if container is running
user_name="$($DOCKER_EXEC id -un $USER_UID 2>/dev/null | tr -d "\r")"
if [ -z "$user_name" ]; then
	echo "ERROR: Container $container is not running"
	echo "Usage: $(basename $0) <container_name> [...]"
	exit 1
fi
DOCKER_EXEC_USER_NAME="$user_name"

# When no cmd is specified execute shell via login (su -l) and
# add SSH_AUTH_SOCK if set.
DOCKER_EXEC_USER=" \
	$DOCKER_EXEC \
	su -l $DOCKER_EXEC_USER_NAME \
	-w CONTAINER_NAME,DISPLAY,SSH_AUTH_SOCK,TERM \
	$SU_PTY_FLAG \
"

# SSH execution via the container
_dc_exec_ssh() {
	# XXX: By default disable strict host key verification.
	#      Developer containers are intended to non-production workflow.
	ssh_cmd="$1" && shift
	ssh_args="$@"
	$DOCKER_EXEC_USER -c "$ssh_cmd -o StrictHostKeyChecking=no $ssh_args"
}

dc_exec_scp() {
	_dc_exec_ssh "scp -C" "$@"
}

dc_exec_ssh() {
	_dc_exec_ssh "ssh" "$@"
}

# When a cmd is specified execute it.
#
# Special cmd handling:
#
# - {brave-browser, chromium}: Execute in host routing the data-dir and
# 			       proxy to container.
# - ssh: Execute inside user and append original ssh.
#
if [ $# -gt 1 ]; then
	wkspace_dir="$HOST_WORKSPACE_BASE_DIR/$container"
	shift

	wkspace_dc_dir="$wkspace_dir/.dc"
	mkdir -p "$wkspace_dc_dir"

	acs_init "$wkspace_dc_dir"

	cmd="$1"
	case "$cmd" in
	acs-ip)
		acs_ip $@
		echo -ne "$ACS_IP"
	;;
	acs-log)
		acs_id $@
		acs_log $ACS_ID
	;;
	acs-ping)
		acs_ip $@
		ping_cmd="ping -c 4 -W 5 $ACS_IP"
		$DOCKER_EXEC_USER -c "$ping_cmd"
	;;
	acs-scp|acs-ssh|acs-ssh-proxy)
		acs_ip $@ && shift && shift

		user="$(acs_ssh_user $ACS_ID)"
		if [ "$cmd" = "acs-scp" ]; then
			dc_exec_scp $user@$ACS_IP:$1 $2
		else
			opts=""
			if [ "$cmd" == "acs-ssh-proxy" ]; then
				opts="-L *:9999:127.0.0.1:8888"
			fi
			dc_exec_ssh "$opts $user@$ACS_IP $@"
		fi
	;;
	acs-state)
		acs_id $@ && shift && shift
		state="${1:-}"

		acs_state $ACS_ID $state
	;;
	brave-browser|brave-browser-proxy|chromium|chromium-proxy)
		container_ip="$(container_get_ip $container)"
		proxy_server="$container_ip:8888"
		user_data="$wkspace_dir/.config/$cmd"

		# If command has -proxy suffix
		if [[ "$cmd" =~ -proxy ]]; then
			proxy_server="$container_ip:9999"
			user_data="$user_data.proxy"
			cmd="$(echo $cmd | sed s/-proxy//g)"
		fi

		# Use proxy server from user cmdline.
		# Add special proxy userdata folder to avoid
		# interfer with default proxy session.
		if [ -n "${2:-}" ]; then
			proxy_server="$2"
			user_data="$user_data.customproxy"
		fi

		$cmd --user-data-dir="$user_data" \
		     --proxy-server="$proxy_server" 2>&1 > /dev/null

	;;
	ssh)
		shift
		dc_exec_ssh "$@"
	;;
	*)
		$DOCKER_EXEC $@
	;;
	esac
else
	$DOCKER_EXEC_USER
fi
