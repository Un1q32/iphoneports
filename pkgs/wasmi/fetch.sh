#!/bin/sh
. ../../files/dllib.sh
ver='2.0.5'
dlsrc \
    "https://github.com/wasmi-labs/wasmi/archive/refs/tags/v$ver.tar.gz" \
    "wasmi-$ver.tar.gz" \
    c24a54f25846d125087381b51903fb15aa20c5b9108baf7a0385fb05e427f96f \
    "wasmi-$ver"
