#!/usr/bin/env bash
# Fork (giantswarm/edk2): ours to keep (FORK.md, "Publishing").
# build-ovmf.sh <edk2-dir> <out-dir>: builds the OVMF the line publishes, the
# firmware giantswarm/vm-manager boots its VMs with: OvmfPkgX64 with SMM,
# Secure Boot and TPM 2.0 on a 4 MiB flash, RELEASE, GCC. Runs in the build
# environment install-build-deps.sh sets up, with the submodules checked out
# (not recursively: the build tool requires every include directory the
# packages declare, and compiles openssl and brotli). Two builds of one commit
# at the same workspace path are byte-identical: no time or host ends up in
# the images, but the path does (in the compressed DXE volume), so the line
# builds at /w/edk2 and the script refuses any other. Writes OVMF_CODE.fd,
# OVMF_VARS.fd, build-flags (what was built) and build.log to <out-dir>.
set -euo pipefail
src=$1 out=$2
defines=(SMM_REQUIRE=TRUE SECURE_BOOT_ENABLE=TRUE TPM2_ENABLE=TRUE FD_SIZE_4MB=TRUE
  NETWORK_HTTP_BOOT_ENABLE=FALSE NETWORK_TLS_ENABLE=FALSE)
flags=()
for d in "${defines[@]}"; do flags+=(-D "$d"); done
mkdir -p "$out"
out=$(cd "$out" && pwd)
cd "$src"
if [ "$PWD" != /w/edk2 ]; then
  echo "ERROR: the workspace is $PWD; the line builds at /w/edk2, whose path is part of the images" >&2
  exit 1
fi
export WORKSPACE="$PWD" PACKAGES_PATH="$PWD"
make -C BaseTools -j"${JOBS:-8}" >/dev/null
set +eu --
# shellcheck disable=SC1091
. ./edksetup.sh >/dev/null
set -eu
build -a X64 -t GCC -b RELEASE -n "${JOBS:-8}" -p OvmfPkg/OvmfPkgX64.dsc "${flags[@]}" \
  >"$out/build.log" 2>&1 || { tail -40 "$out/build.log"; exit 1; }
cp Build/OvmfX64/RELEASE_GCC/FV/OVMF_CODE.fd Build/OvmfX64/RELEASE_GCC/FV/OVMF_VARS.fd "$out/"
echo "OvmfPkg/OvmfPkgX64.dsc X64 RELEASE GCC ${defines[*]}" >"$out/build-flags"
cd "$out"
sha256sum OVMF_CODE.fd OVMF_VARS.fd
