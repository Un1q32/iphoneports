#!/bin/sh
. ../../files/dllib.sh
ver='2.19.0'
dlsrc \
    "https://github.com/scop/bash-completion/releases/download/2.19.0/bash-completion-2.19.0.tar.xz" \
    "bash-completion-$ver.tar.xz" \
    2cd4103fedb5ab801d5dcee45fecc894a5452a76c9d4986039692b2f8899829f \
    "bash-completion-$ver"
