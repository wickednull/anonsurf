#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

arch="$(dpkg --print-architecture 2>/dev/null || uname -m)"
case "$arch" in
  amd64 | x86_64) ;;
  arm64 | aarch64)
    cat >&2 <<'EOF'
error: the prebuilt packages in dist/ are amd64 only.

Build them natively on this machine instead:

  sudo apt update
  sudo apt install -y debhelper cmake g++ golang-go bash-completion \
    qt6-base-dev qt6-declarative-dev qml6-module-qtquick-shapes
  dpkg-source -x dist/anonsurf_6.0.1+parrot2-0kali9.dsc
  cd anonsurf-6.0.1+parrot2
  dpkg-buildpackage -us -uc -b

Then install the produced arm64 packages from the parent directory.
See README.md → "Build from source → arm64".
EOF
    exit 1
    ;;
  *)
    echo "error: unsupported architecture '$arch'; build from source instead." >&2
    echo "See README.md → Build from source." >&2
    exit 1
    ;;
esac

if [[ ! -f SHA256SUMS ]]; then
  echo "error: SHA256SUMS is missing" >&2
  exit 1
fi

echo "==> Verifying release files"
sha256sum -c SHA256SUMS

if [[ $(id -u) -eq 0 ]]; then
  sudo_cmd=()
else
  sudo_cmd=(sudo)
fi

echo "==> Installing dependencies and AnonSurf packages"
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y ./dist/*.deb

echo
echo "AnonSurf installed. Try:"
echo "  anonsurf status --json"
echo "  sudo anonsurf start"
