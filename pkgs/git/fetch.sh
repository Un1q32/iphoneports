#!/bin/sh
. ../../files/dllib.sh
ver='2.98.0'
dlsrc \
    "https://mirrors.edge.kernel.org/pub/software/scm/git/git-$ver.tar.xz" \
    "git-$ver.tar.xz" \
    e47d8a27b093a7f1c3bb7dd0b11af9a9f187b14b62349033f45e7e3c7ad15725 \
    "git-$ver"
