#
# Embedded build support for devel containers.
#
# Install Yocto quickstart required packages.
#
# https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html#build-host-packages
#
# Install common embedded tools like can-utils.
#

DOCKER_OS_DEVEL_PKGS=" \
	$DOCKER_OS_DEVEL_PKGS \
	chrpath \
	cpio \
	debianutils \
	diffstat \
	gawk \
	libacl1 \
	liblz4-1 \
	python3 \
	python3-git \
	python3-jinja2 \
	python3-pexpect \
	python3-pip \
	python3-subunit \
	python3-venv \
	texinfo \
	unzip \
	wget \
	xz-utils \
	zstd \
"

DOCKER_OS_TOOLS_PKGS=" \
	$DOCKER_OS_TOOLS_PKGS \
	can-utils \
	mosquitto-clients \
	socat \
	usbutils \
"
