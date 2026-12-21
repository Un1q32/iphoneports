#!/bin/sh
. ../../files/dllib.sh
ver='1.72.0'
dlsrc \
    "https://github.com/nghttp2/nghttp2/releases/download/v$ver/nghttp2-$ver.tar.xz" \
    "nghttp2-$ver.tar.xz" \
    19c0d906518f5bdd83d15a682380c5feada51af719ba80060d0d8b770ee7ef6e \
    "nghttp2-$ver"
