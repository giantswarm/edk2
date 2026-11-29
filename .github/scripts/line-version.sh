#!/bin/sh
# Fork (giantswarm/edk2): ours to keep (FORK.md, "Releases").
# Prints the version of a build of the line:
#   line-version.sh pin          the pin, the upstream release tag in .github/line-pin (edk2-stableYYYYMM)
#   line-version.sh pin-commit   the upstream commit the pin names
#   line-version.sh <git tag>    the tag itself, once it is a release of the pin (<pin>-gs.<N>)
#   line-version.sh dev <sha>    a branch build, <pin>-dev.<first 12 characters of the commit>
set -eu
file=$(dirname "$0")/../line-pin
set -- "${1:-pin}" "${2:-}"
line=$(grep -v '^#' "${file}" | grep -v '^[[:space:]]*$' || true)
pin=$(printf '%s\n' "${line}" | sed -n 's/^\(edk2-stable[0-9]\{6\}\) [0-9a-f]\{40\}$/\1/p')
commit=$(printf '%s\n' "${line}" | sed -n 's/^edk2-stable[0-9]\{6\} \([0-9a-f]\{40\}\)$/\1/p')
if [ -z "${pin}" ] || [ -z "${commit}" ] || [ "$(printf '%s\n' "${line}" | wc -l)" -ne 1 ]; then
	echo "ERROR: .github/line-pin holds no single line '<edk2-stableYYYYMM> <40-hex commit>'" >&2
	exit 1
fi
case "$1" in
pin)
	echo "${pin}"
	;;
pin-commit)
	echo "${commit}"
	;;
dev)
	sha=${2:?commit}
	echo "${pin}-dev.$(printf '%s' "${sha}" | cut -c1-12)"
	;;
*)
	if ! printf '%s\n' "$1" | grep -Eq "^${pin}-gs\.[1-9][0-9]*\$"; then
		echo "ERROR: tag $1 is not a release of the pin ${pin} (${pin}-gs.<N>)" >&2
		exit 1
	fi
	echo "$1"
	;;
esac
