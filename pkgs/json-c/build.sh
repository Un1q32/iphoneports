#!/bin/sh
. ../../files/lib.sh

(
mkdir -p "$_SRCDIR/build"
cd "$_SRCDIR/build"
cmake -GNinja .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER="$_TARGET-cc" \
    -DCMAKE_SYSTEM_NAME=Darwin \
    -DCMAKE_INSTALL_PREFIX="$_PREFIX" \
    -DCMAKE_INSTALL_NAME_DIR="$_PREFIX/lib" \
    -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
    -DCMAKE_FIND_ROOT_PATH="$_SDK$_PREFIX" \
    -DBUILD_STATIC_LIBS=OFF \
    -DCMAKE_SKIP_RPATH=ON
DESTDIR="$_DESTDIR" ninja install
)

strip_and_sign "$_DESTDIR$_PREFIX/lib/libjson-c.5.5.0.dylib"

installlicense "$_SRCDIR/COPYING"

builddeb
