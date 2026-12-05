#!/bin/sh
. ../../files/dllib.sh
ver='0.19-20260627'
dlsrc \
    "https://github.com/json-c/json-c/releases/download/json-c-$ver/json-c-${ver%-*}-nodoc.tar.gz" \
    "json-c-${ver%-*}.tar.gz" \
    704927172443309a8efeb162060bb215548e1286e5568514007dd2cc35a0a164 \
    "json-c-${ver%-*}"
