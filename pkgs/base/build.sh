#!/bin/sh
. ../../files/lib.sh

(
mkdir -p "$_DESTDIR"
cd "$_DESTDIR"
mkdir -p ".$_PREFIX/bin" ".$_PREFIX/libexec" ".$_PREFIX/etc/profile.d"

"$_TARGET-cc" -Wall -Wextra -pedantic -std=c99 -Os -o ".$_PREFIX/libexec/iphoneports-shell" "$_PKGROOT/files/iphoneports-shell.c"
"$_TARGET-cc" -Wall -Wextra -pedantic -std=c99 -Os -o ".$_PREFIX/libexec/iphoneports-fixup" "$_PKGROOT/files/iphoneports-fixup.c"
"$_TARGET-cc" -Wall -Wextra -pedantic -std=c99 -Os -o ".$_PREFIX/bin/iphoneports-chsh" "$_PKGROOT/files/iphoneports-chsh.c"

strip_and_sign ".$_PREFIX/libexec/iphoneports-shell" ".$_PREFIX/libexec/iphoneports-fixup" ".$_PREFIX/bin/iphoneports-chsh"
chmod 4755 ".$_PREFIX/bin/iphoneports-chsh" ".$_PREFIX/libexec/iphoneports-fixup"

installsuid ".$_PREFIX/bin/iphoneports-chsh" ".$_PREFIX/libexec/iphoneports-fixup"

cp "$_PKGROOT/files/profile" ".$_PREFIX/etc"
cp "$_PKGROOT/files/aliases.sh" ".$_PREFIX/etc/profile.d"
cp "$_PKGROOT/files/path-wrapper" ".$_PREFIX/bin"

for link in apt-cache apt-cdrom apt-config apt-extracttemplates apt-ftparchive apt-get apt-key apt-mark apt-sortpkgs dselect; do
    ln -s path-wrapper ".$_PREFIX/bin/$link"
done
)

mkdir -p "$_SRCDIR"
cp -a DEBIAN "$_SRCDIR"
sed -i "s|@PREFIX@|$_PREFIX|g" "$_SRCDIR/DEBIAN/postinst"
sed -i "s|@PREFIX@|$_PREFIX|g" "$_SRCDIR/DEBIAN/postrm"

debian="$_SRCDIR/DEBIAN" builddeb
