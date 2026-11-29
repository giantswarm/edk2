#!/bin/sh
# Fork (giantswarm/edk2): ours to keep (FORK.md, "Publishing").
# Installs the toolchain build-ovmf.sh builds with into ubuntu:26.04 (the image
# .circleci/config.yml names by digest), from the Ubuntu archive as it was at
# SNAPSHOT: a rebuild at any later time gets the same compiler, binutils, nasm,
# iasl and Python, and so the same firmware. Runs as root.
set -eu
SNAPSHOT=20261129T094000Z
export DEBIAN_FRONTEND=noninteractive
# snapshot.ubuntu.com is HTTPS only, and the base image has no CA bundle: the
# bundle comes from the current archive, the toolchain from the snapshot.
if [ ! -e /etc/ssl/certs/ca-certificates.crt ]; then
	apt-get update -qq
	apt-get install -y -qq --no-install-recommends ca-certificates >/dev/null
fi
echo "APT::Snapshot \"${SNAPSHOT}\";" >/etc/apt/apt.conf.d/50edk2-line-snapshot
apt-get update -qq
apt-get install -y -q --no-install-recommends \
	build-essential uuid-dev iasl nasm python3 python-is-python3 git
echo "toolchain from the archive snapshot ${SNAPSHOT}:"
dpkg-query -W gcc-15 binutils nasm acpica-tools python3 uuid-dev
