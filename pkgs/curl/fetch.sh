#!/bin/sh
. ../../files/dllib.sh
ver='8.24.0'
dlsrc \
    "https://curl.se/download/curl-$ver.tar.xz" \
    "curl-$ver.tar.xz" \
    fc2186817a3966cc99567da5d7284bcd5ed0538d654a634f666ebeeeebe4b174 \
    "curl-$ver"
