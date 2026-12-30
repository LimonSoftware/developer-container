#
# Environment variables and functions.
#
# Docker base image packages to customize.
#
#  DOCKER_OS_DEVEL_PKGS: Devel components to install on image.
#  DOCKER_OS_TOOLS_PKGS: Tools to install on image, like docker.
#  DOCKER_OS_TOOLS_CMD: Extra commands to run for get tools packages.
#

set -eou pipefail

source env-common.sh

# Build

export DEBIAN_FRONTEND=noninteractive

## Docker OS image customizations
DOCKER_OS_DEVEL_PKGS=" \
	bash-completion \
	build-essential \
	ca-certificates \
	curl \
	file \
	gettext \
	git \
	git-crypt \
	git-lfs \
	htop \
	iputils-arping \
	iputils-ping \
	iproute2 \
	less \
	locales \
	net-tools \
	procps \
	strace \
	sudo \
	tmux \
	vim
"
DOCKER_OS_TOOLS_PKGS=" \
	awscli
	docker.io \
	jq \
	mosquitto-clients \
	ssh \
	tinyproxy \
"

DOCKER_OS_TOOLS_CMD=" \
	curl -fsSL https://tailscale.com/install.sh | sh && \
	sed -i 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/g' /etc/locale.gen && \
	echo 'LANG=en_US.UTF-8' > /etc/default/locale && \
	locale-gen en_US.UTF-8 && \
	curl -fsSL https://opencode.ai/v2/install | bash && mv /root/.opencode/bin/opencode* /usr/bin \
"
# Flavour support
env_host_load_flavour build
