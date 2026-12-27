#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only OR MIT
# SPDX-FileCopyrightText: the a7s-linux-lts contributors
#
# Tests of a7s-kernel-update --clean: no board, no root, nothing on this system
# is changed. The script works on a tree of its own (A7S_ROOT_DIR) and finds
# stand-ins for id, uname, dpkg-query and apt-get first in PATH.
#
# Usage: scripts/test-kernel-update.sh
set -euo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/packaging/a7s-kernel-hook/usr/sbin/a7s-kernel-update"
T="$(mktemp -d)"
trap 'rm -rf "${T}"' EXIT
FAILED=0

stub() { printf '#!/bin/sh\n%s\n' "$2" > "${T}/bin/$1"; chmod +x "${T}/bin/$1"; }

boot_file() {  # <file> <label> <release>
  printf 'default %s\nlabel %s\n    kernel /boot/vmlinuz-%s\n    fdt /usr/lib/linux-image-%s/allwinner/a7s.dtb\n    append root=x\n' \
    "$2" "$2" "$3" "$3" > "${T}/root/boot/extlinux/$1"
}

# A board that runs and starts 6.18.70-r2, has 6.18.70-r1 for safe mode, and
# older kernels, a Debian kernel and a removed package besides.
setup() {
  rm -rf "${T:?}/root" "${T:?}/bin"
  mkdir -p "${T}/bin" "${T}/root/boot/extlinux" "${T}/root/proc" "${T}/root/var/cache/a7s-kernel-update"
  echo 'root=x rootwait' > "${T}/root/proc/cmdline"
  boot_file extlinux.conf a7s 6.18.70-r2
  boot_file extlinux-fallback.conf a7s-fallback 6.18.70-r1
  : > "${T}/log"; : > "${T}/extra"
  local v p
  for v in 6.18.7-r1 6.18.67-r1 6.18.70-r1 6.18.70-r10 6.18.70-r2 6.18.70-t0; do
    for p in image headers; do echo "installed linux-${p}-${v}"; done
  done > "${T}/packages"
  printf '%s\n' 'installed linux-image-6.12.0-arm64' 'installed linux-headers-arm64' \
    'config-files linux-image-6.18.60-r1' >> "${T}/packages"
  stub id 'echo 0'
  stub uname 'echo 6.18.70-r2'
  stub dpkg-query "cat '${T}/packages'"
  stub apt-get "sim=0; pk=''
for a in \"\$@\"; do case \"\$a\" in -s) sim=1 ;; linux-*) pk=\"\$pk \$a\" ;; esac; done
if [ \$sim = 1 ]; then for p in \$pk \$(cat '${T}/extra'); do echo \"Purg \$p [1]\"; done; else echo \"\$pk\" >> '${T}/log'; fi"
}

run() {  # <input> <argument>...: output in OUT, exit status in RC, purged in LOG
  local input="$1"; shift
  RC=0
  OUT="$(printf '%s' "${input}" | PATH="${T}/bin:${PATH}" A7S_ROOT_DIR="${T}/root" sh "${SCRIPT}" "$@" 2>&1)" || RC=$?
  LOG="$(cat "${T}/log")"
}

check() {  # <what> <command>...
  local what="$1"; shift
  if "$@"; then echo "ok    ${what}"; else echo "FAIL  ${what}"; echo "${OUT}" | sed 's/^/      /'; FAILED=1; fi
}
has() { [[ "${OUT}" == *"$1"* ]]; }
refused() { [ "${RC}" != 0 ] && [ -z "${LOG}" ]; }

OLD=" linux-headers-6.18.67-r1 linux-headers-6.18.7-r1 linux-headers-6.18.70-r10 linux-headers-6.18.70-t0"
OLD+=" linux-image-6.18.67-r1 linux-image-6.18.7-r1 linux-image-6.18.70-r10 linux-image-6.18.70-t0"

setup; run $'y\n' --clean
check "y removes exactly the old kernels" [ "${RC}:${LOG}" = "0:${OLD}" ]
check "it names the kernels that stay" has "stay: 6.18.70-r1 6.18.70-r2 "

for answer in '' $'\n' $'n\n' $'maybe\n'; do
  setup; mkdir "${T}/root/var/cache/a7s-kernel-update/.download.old"
  touch -d '3 days ago' "${T}/root/var/cache/a7s-kernel-update/.download.old"
  run "${answer}" --clean
  check "answer $(printf '%q' "${answer}") removes nothing" \
    [ "${RC}:${LOG}:$(ls -A "${T}/root/var/cache/a7s-kernel-update")" = "0::.download.old" ]
done

setup; stub uname 'echo 6.18.67-r1'; run $'y\n' --clean
check "a running kernel that no file names stays" [ "${RC}:${LOG/6.18.67-r1/}" = "0:${LOG}" ]
check "  and the others go" [ -n "${LOG}" ]

setup; echo 'root=x a7s.fallback' > "${T}/root/proc/cmdline"; run $'y\n' --clean
check "safe mode: refused" refused

setup; rm "${T}/root/boot/extlinux/extlinux-fallback.conf"; run $'y\n' --clean
check "no safe-mode file: refused" refused

setup; echo 'default a7s' > "${T}/root/boot/extlinux/extlinux.conf"; run $'y\n' --clean
check "default entry without a kernel: refused" refused

setup; echo linux-foo > "${T}/extra"; run $'y\n' --clean
check "apt-get would remove more: refused" refused

setup; stub id 'echo 1000'; run $'y\n' --clean
check "not root: refused" refused

setup; run '' --clean v6.18.70-R1
check "two arguments: refused" refused

setup; grep -E '70-r[12]$|arm64' "${T}/packages" > "${T}/p"; mv "${T}/p" "${T}/packages"
run $'y\n' --clean
check "nothing old: says so" has "nothing to remove"
C="${T}/root/var/cache/a7s-kernel-update"
mkdir "${C}/.download.old" "${C}/.download.new" "${C}/other"
touch -d '3 days ago' "${C}/.download.old" "${C}/other"; run $'y\n' --clean
check "only the old download goes" [ "${RC}:${LOG}:$(ls -A "${C}" | tr '\n' ' ')" = "0::.download.new other " ]

exit "${FAILED}"
