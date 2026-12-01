#!/bin/sh
. ../../files/dllib.sh
ver='3.15.2'
dlsrc \
    "https://www.python.org/ftp/python/$ver/Python-$ver.tar.xz" \
    "python-$ver.tar.xz" \
    8b5536d280142ecf6cdfe15d12a21ba1c65e300bbf7b28a8d0cdb849575797de \
    "Python-$ver"
