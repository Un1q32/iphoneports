#!/bin/sh
. ../../files/dllib.sh
ver='1.23.12'
dlsrc \
    "https://salsa.debian.org/dpkg-team/dpkg/-/archive/$ver/dpkg-$ver.tar.bz2" \
    "dpkg-$ver.tar.bz2" \
    51f6195cc447ef8d8824e39ee694dfdc4c68ddad4374aa5bc3a34cd33529c0b0 \
    "dpkg-$ver"
printf '%s\n' "$ver" > "$_SRCDIR/.dist-version"
