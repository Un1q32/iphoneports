#!/bin/sh
. ../../files/dllib.sh
ver='9.4'
dlsrc \
    "https://ftpmirror.gnu.org/gnu/nano/nano-$ver.tar.gz" \
    "nano-$ver.tar.gz" \
    9051f8481a2b153f16ea5266e54def460271403b9973571bcc117cf3c4d98bc1 \
    "nano-$ver"
