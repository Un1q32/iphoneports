#!/bin/sh
. ../../files/dllib.sh
ver='e1995bc9a77f25873afb48c9ae72c4540f7d1efd'
dlsrc \
    "https://github.com/vim/vim/archive/$ver.tar.gz" \
    "vim-$ver.tar.gz" \
    c50dcbd50bec2268e9176852e94619a8a9d50cf26f5a75d3cd9e467b28e517ef \
    "vim-$ver"
