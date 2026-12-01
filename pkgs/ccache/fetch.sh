#!/bin/sh
. ../../files/dllib.sh
ver='4.14.4'
dlsrc \
    "https://github.com/ccache/ccache/archive/refs/tags/v$ver.tar.gz" \
    "ccache-$ver.tar.gz" \
    48fae9e7d0bffbf58ed7995527875578d30d7f4c54784c9357ac669577bdb6d3 \
    "ccache-$ver"
