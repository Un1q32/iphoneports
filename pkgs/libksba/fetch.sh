#!/bin/sh
. ../../files/dllib.sh
ver='1.9.3'
dlsrc \
    "https://gnupg.org/ftp/gcrypt/libksba/libksba-$ver.tar.bz2" \
    "libksba-$ver.tar.bz2" \
    56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217 \
    "libksba-$ver"
