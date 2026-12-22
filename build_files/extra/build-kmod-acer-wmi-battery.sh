#!/bin/sh

set -oeux pipefail


KERNEL="$(rpm -q "kernel-${KERNEL_FLAVOR}" --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')"
RELEASE="$(rpm -E '%fedora')"

curl -LsSf --retry 5 --retry-all-errors -o /etc/yum.repos.d/_copr_asan-acer-modules.repo "https://copr.fedorainfracloud.org/coprs/asan/acer-modules/repo/fedora-${RELEASE}/asan-acer-modules-fedora-${RELEASE}.repo"

### BUILD acer-wmi-battery (succeed or fail-fast with debug output)
dnf install -y --disablerepo='rpmfusion-*' akmod-acer-wmi-battery
env CC=clang HOSTCC=clang CXX=clang++ LD=ld.lld LLVM=1 LLVM_IAS=1 akmods --force --kernels "${KERNEL}" --kmod acer-wmi-battery
modinfo /usr/lib/modules/${KERNEL}/extra/acer-wmi-battery/acer-wmi-battery.ko.xz > /dev/null \
|| (find /var/cache/akmods/acer-wmi-battery/ -name \*.log -print -exec cat {} \; && exit 1)

rm -f /etc/yum.repos.d/_copr_asan-acer-modules.repo
