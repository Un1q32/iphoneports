#!/bin/sh
. ../../files/dllib.sh
ver='2.0.6'
dlsrc \
    "https://github.com/wasmi-labs/wasmi/archive/refs/tags/v$ver.tar.gz" \
    "wasmi-$ver.tar.gz" \
    109f473e5411b9dba7448009a0ffb3368ac12a313d56bf243c2e4d224d405945 \
    "wasmi-$ver"
