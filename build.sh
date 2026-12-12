#!/usr/bin/env bash
# Builds the installable ISO. Run on Debian 13 (trixie) 64-bit:  sudo bash build.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/settings.conf"
WORK="/var/tmp/${OS_ID}-build"
LOG="$HERE/build.log"
die() { echo "ERROR: $*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Run it like this: sudo bash build.sh"
. /etc/os-release
[ "${VERSION_CODENAME:-}" = "trixie" ] || die "This must run on Debian 13 (trixie)."
[ "$(dpkg --print-architecture)" = "amd64" ] || die "This needs a 64-bit Intel/AMD (amd64) Debian."
FREE=$(df -BG --output=avail /var/tmp | tail -1 | tr -dc '0-9')
[ "$FREE" -ge 20 ] || die "Need 20 GB free in /var/tmp, found ${FREE} GB."

apt-get update
apt-get install -y live-build

mkdir -p "$WORK"; cd "$WORK"
if [ -d config ]; then lb clean --purge; fi
rm -rf config auto local

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --bootloaders "syslinux,grub-efi" \
  --debian-installer none \
  --archive-areas "main contrib non-free-firmware" \
  --iso-volume "${OS_ID^^}" \
  --iso-application "$OS_NAME" \
  --bootappend-live "boot=live components hostname=${OS_ID}"

cp -a "$HERE/overlay/." config/
chmod +x config/hooks/normal/*.hook.chroot config/includes.chroot_after_packages/usr/lib/live/config/*
[ "$GUEST_ADDITIONS" = "yes" ] || rm config/hooks/normal/0100-guest-additions.hook.chroot

lb build 2>&1 | tee "$LOG"

ISO="$(find "$WORK" -maxdepth 1 -name '*.iso' | head -n 1)"
[ -n "$ISO" ] || die "No ISO was produced. See $LOG"
OUT="${OS_ID}-${OS_VERSION}-amd64.iso"
cp "$ISO" "$HERE/$OUT"
(cd "$HERE" && sha256sum "$OUT" > "$OUT.sha256")
if [ -n "${SUDO_USER:-}" ]; then chown "$SUDO_USER": "$HERE/$OUT" "$HERE/$OUT.sha256" "$LOG"; fi
echo "DONE: $HERE/$OUT"
