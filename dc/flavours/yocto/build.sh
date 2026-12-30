#
# Yocto build support for devel containers.
#
# Install Yocto quickstart required packages.
#
# https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html#build-host-packages
#
DOCKER_OS_DEVEL_PKGS=" \
	$DOCKER_OS_DEVEL_PKGS \
	build-essential \
	can-utils \
	chrpath \
	cpio \
	debianutils \
	diffstat \
	gawk \
	gcc \
	git \
	jq \
	iputils-ping \
	libacl1 \
	liblz4-1 \
	python3 \
	python3-git \
	python3-jinja2 \
	python3-pexpect \
	python3-pip \
	python3-subunit socat \
	texinfo \
	usbutils \
	unzip \
	wget \
	xz-utils \
	zstd \
"

