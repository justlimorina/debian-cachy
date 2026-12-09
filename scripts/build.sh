#!/usr/bin/env bash
set -euo pipefail

CACHY_TAG="${1:-}"
SCHEDULER="${2:-bore}"
LOCALVER="${3:--cachyos}"

if [ -z "$CACHY_TAG" ]; then
    CACHY_TAG=$(curl -fsSL "https://api.github.com/repos/CachyOS/linux/releases?per_page=30" \
        | jq -r '.[].tag_name | select(test("^cachyos-[0-9]+\\.[0-9]+\\.[0-9]+-[0-9]+$"))' \
        | sort -V \
        | tail -n 1)
fi

if [[ ! "$CACHY_TAG" =~ ^cachyos-([0-9]+\.[0-9]+) ]]; then
    echo "Invalid CachyOS release tag: $CACHY_TAG (expected e.g. cachyos-7.3.8-1)" >&2
    exit 1
fi
MAJOR_VER="${BASH_REMATCH[1]}"

case "$SCHEDULER" in
    bore|eevdf) ;;
    *)
        echo "Unsupported scheduler: $SCHEDULER (expected: bore or eevdf)" >&2
        exit 1
        ;;
esac

echo "=========================================="
echo " Building CachyOS Kernel for Debian"
echo " Release Tag: $CACHY_TAG (Linux $MAJOR_VER)"
echo " Scheduler:   $SCHEDULER"
echo " Suffix:      $LOCALVER"
echo "=========================================="

echo "[1/4] Downloading CachyOS kernel source ($CACHY_TAG)..."
rm -rf kernel-src
mkdir -p kernel-src
curl -fsSL "https://github.com/CachyOS/linux/releases/download/${CACHY_TAG}/${CACHY_TAG}.tar.gz" \
    | tar -xz --strip-components=1 -C kernel-src

cd kernel-src

if [ "$SCHEDULER" = "bore" ]; then
    echo "Applying BORE scheduler patch for Linux $MAJOR_VER..."
    curl -fsSL "https://raw.githubusercontent.com/CachyOS/kernel-patches/master/${MAJOR_VER}/sched/0001-bore-cachy.patch" \
        | patch -Np1
fi

echo "[2/4] Setting up CachyOS kernel configuration..."
curl -fsSL "https://raw.githubusercontent.com/CachyOS/linux-cachyos/master/linux-cachyos/config" -o .config

./scripts/config \
    -e CACHY \
    -d HZ_300 \
    -e HZ_1000 \
    --set-val HZ 1000 \
    -m TCP_CONG_CUBIC \
    -d DEFAULT_CUBIC \
    -e TCP_CONG_BBR \
    -e DEFAULT_BBR \
    --set-str DEFAULT_TCP_CONG bbr \
    -m NET_SCH_FQ_CODEL \
    -e NET_SCH_FQ \
    -d DEFAULT_FQ_CODEL \
    -e DEFAULT_FQ \
    -d RUST \
    -d DEBUG_INFO \
    -d DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT \
    -d DEBUG_INFO_DWARF4 \
    -d DEBUG_INFO_DWARF5 \
    -d DEBUG_INFO_BTF \
    -d DEBUG_INFO_BTF_MODULES \
    -e DEBUG_INFO_NONE \
    --set-str SYSTEM_TRUSTED_KEYS "" \
    --set-str SYSTEM_REVOCATION_KEYS ""

if [ "$SCHEDULER" = "bore" ]; then
    ./scripts/config -e SCHED_BORE
fi

make olddefconfig

for pattern in \
    '^CONFIG_BLK_DEV_NVME=[ym]$' \
    '^CONFIG_TCP_CONG_BBR=y$' \
    '^CONFIG_DEFAULT_TCP_CONG="bbr"$' \
    '^CONFIG_HZ_1000=y$' \
    '^CONFIG_DEBUG_INFO_NONE=y$'
do
    if ! grep -Eq "$pattern" .config; then
        echo "Config check failed: missing $pattern" >&2
        exit 1
    fi
done

if [ "$SCHEDULER" = "bore" ]; then
    if ! grep -q '^CONFIG_SCHED_BORE=y$' .config; then
        echo "Config check failed: missing CONFIG_SCHED_BORE=y" >&2
        exit 1
    fi
elif grep -q '^CONFIG_SCHED_BORE=y$' .config; then
    echo "Config check failed: unexpected CONFIG_SCHED_BORE=y for $SCHEDULER" >&2
    exit 1
fi

echo "[3/4] Compiling kernel and packaging .deb files..."
make -j"$(nproc)" bindeb-pkg LOCALVERSION="$LOCALVER" DPKG_FLAGS="-d"

echo "[4/4] Verifying generated .deb files..."
cd ..
ls -lh ./*.deb

echo "=========================================="
echo " Build Completed Successfully!"
echo "=========================================="
