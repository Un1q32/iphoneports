#!/bin/sh
. ../../files/dllib.sh
ver='3.8.3'
dlsrc \
    "https://github.com/libffi/libffi/releases/download/v$ver/libffi-$ver.tar.gz" \
    "libffi-$ver.tar.gz" \
    ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2 \
    "libffi-$ver"
