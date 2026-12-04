#!/bin/sh
. ../../files/dllib.sh
ver='1.62'
dlsrc \
    "https://github.com/gpg/libgpg-error/archive/refs/tags/libgpg-error-$ver.tar.gz" \
    "libgpg-error-$ver.tar.gz" \
    63a1b051a649439599a5e4bb97ef18db569442f3c32f78186931dc751af9afc4 \
    "libgpg-error-libgpg-error-$ver"
