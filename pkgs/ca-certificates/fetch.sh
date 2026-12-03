#!/bin/sh
. ../../files/dllib.sh
rm -rf "$_DESTDIR" "$_SRCDIR"
mkdir -p "$_SRCDIR"
ver='2026-12-03'
dlfile \
    "https://curl.se/ca/cacert-$ver.pem" \
    "cacert-$ver.pem" \
    e356a5219f234da64b8589947e3a6f1ed9fc0906358c8d354d804bf3c0ff2f12
cp "$_DLCACHE/cacert-$ver.pem" "$_SRCDIR/cert.pem"
