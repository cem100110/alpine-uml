ARCH="x86_64"
BASE_URL="https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/${ARCH}"

TARBALL=$(wget -qO- "${BASE_URL}/latest-releases.yaml" | awk '/file: alpine-minirootfs-.*\.tar\.gz$/ {print $2; exit}')
wget -q --show-progress "${BASE_URL}/${TARBALL}"
