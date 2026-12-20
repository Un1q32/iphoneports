#!/bin/sh
. ../../files/dllib.sh
ver='5.9.3'
dlsrc \
    "https://downloads.sourceforge.net/project/zsh/zsh/$ver/zsh-$ver.tar.xz" \
    "zsh-$ver.tar.xz" \
    460a07591097aab196da8befad6941e9495bd8412d1470e2fc3fac6b74d40c26 \
    "zsh-$ver"
cp "$_BSROOT/files/gnu-config/"* "$_SRCDIR"
