#!/bin/sh
# shellcheck disable=2030,2031,2034

defaulttarget='armv6-apple-ios2'
defaultprefix='/var/usr'

[ -f defaulttarget.txt ] && IFS= read -r defaulttarget < defaulttarget.txt

[ "${0%/*}" = "$0" ] && bsroot="." || bsroot="${0%/*}"
cd "$bsroot" || exit 1
bsroot="$PWD"

if ! command -v "$EDITOR" >/dev/null 2>&1; then
    for editor in nvim vim vi micro nano; do
        if command -v $editor >/dev/null 2>&1; then
            EDITOR=$editor
            break
        fi
    done
    command -v "$EDITOR" >/dev/null 2>&1 || EDITOR=none
fi

case "$*" in
    (*--target=*) _TRIPLE="$*" ; _TRIPLE="${_TRIPLE#*--target=}" ; export _TRIPLE="${_TRIPLE%% *}" ;;
    (*) export _TRIPLE="$defaulttarget" ;;
esac
case "$*" in
    (*--prefix=*) _PREFIX="$*" ; _PREFIX="${_PREFIX#*--prefix=}" ; export _PREFIX="${_PREFIX%% *}" ;;
    (*) export _PREFIX="$defaultprefix" ;;
esac

if [ -f "files/pkglock-$_TRIPLE" ]; then
    read -r lockpid < "files/pkglock-$_TRIPLE"
    if kill -0 "$lockpid" 2> /dev/null; then
        printf '%s\n' "Waiting for PID $lockpid to finish..."
        while kill -0 "$lockpid" 2> /dev/null; do
            sleep 1
        done
    fi
fi

printf '%s' "$$" > "files/pkglock-$_TRIPLE"

pkgdir="$bsroot/pkgs"
export TERM="xterm-256color"

case "$*" in
    (*--no-tmpfs*) export _TMP="$bsroot/files/iphoneports-tmp-$_TRIPLE" ;;
    (*) export _TMP="/tmp/iphoneports-tmp-$_TRIPLE" ;;
esac
case "$*" in
    (*--keepsrc*) keepsrc=1 ;;
esac
case "$*" in
    (*--debug*) export _DEBUG=1 ;;
esac
rm -rf "$_TMP"
mkdir -p "$_TMP"
libcompat="$_TMP/libcompat.a"

case "$*" in
    (*-j*)
        _JOBS="$*" ; _JOBS="${_JOBS#*-j}" ; _JOBS="${_JOBS%% *}"
        case $_JOBS in
            (''|*[!0-9]*) unset _JOBS ;;
            (*) export _JOBS ;;
        esac
    ;;
esac

if [ -z "$_JOBS" ]; then
    if command -v nproc > /dev/null; then
        cpus=$(nproc)
    else
        cpus=$(sysctl -n hw.ncpu 2> /dev/null)
        [ -z "$cpus" ] && cpus=1
    fi

    _JOBS=$((cpus * 2 / 3))
    [ "$_JOBS" = 0 ] && _JOBS=1
    export _JOBS
fi

export _DLCACHE="$bsroot/dlcache"
if [ ! -d "$_DLCACHE" ]; then
    rm -rf "$_DLCACHE"
    mkdir -p "$_DLCACHE"
fi

cleanup() {
    rm -rf "$bsroot/files/pkglock-$_TRIPLE" "$_TMP"
    [ -n "$_TARGET" ] && rm -rf "$bsroot/toolchain/target-bin/$_TRIPLE"
}

error() {
    printf '\033[1;31mError:\033[0m %s\n' "$1"
    [ -z "$nocleanup" ] && cleanup
    exit 1
}

export ZERO_AR_DATE=1

if [ "$(cat toolchain/toolchainver 2>/dev/null)" != "$(cat toolchain/currenttoolchainver 2>/dev/null)" ] &&
    [ -z "$_DONT_REBUILD_TOOLCHAIN" ]; then
    mv "$bsroot/files/pkglock-$_TRIPLE" "$bsroot/files/pkglock-$_TRIPLE.disabled"
    ./toolchain/build.sh || error "Failed to build toolchain!"
    mv "$bsroot/files/pkglock-$_TRIPLE.disabled" "$bsroot/files/pkglock-$_TRIPLE"
fi

depcheck() {
    for dep in \
        sha256sum \
        awk \
        dpkg-deb \
        fakeroot \
        automake \
        autoconf \
        autoreconf \
        m4 \
        yacc \
        ctags \
        tar \
        gzip \
        bzip2 \
        xz \
        zstd \
        ninja \
        sed \
        pgrep \
        meson \
        cmake \
        curl \
        git \
        pkg-config \
        perl \
        nasm; do
        if ! command -v "$dep" > /dev/null; then
            error "Missing dependency: $dep"
        fi
    done

    export _CPU="${_TRIPLE%%-*}"

    if command -v gmake > /dev/null; then
        _MAKE="gmake"
    elif command -v make > /dev/null; then
        _make_version="$(make --version 2>/dev/null)"
        case "$_make_version" in
            (*GNU*) _MAKE="make" ;;
            (*) error "Missing dependency: GNU make" ;;
        esac
    else
        error "Missing dependency: GNU make"
    fi

    if command -v gpatch > /dev/null; then
        gpatch="gpatch"
    elif command -v patch > /dev/null; then
        _patch_version="$(patch --version 2>/dev/null)"
        case "$_patch_version" in
            (*GNU*) gpatch="patch" ;;
            (*) error "Missing dependency: GNU patch" ;;
        esac
    else
        error "Missing dependency: GNU patch"
    fi

    if command -v gtar > /dev/null; then
        gtar="gtar"
    elif command -v make > /dev/null; then
        _tar_version="$(tar --version 2>/dev/null)"
        case "$_tar_version" in
            (*GNU*) gtar="tar" ;;
            (*) error "Missing dependency: GNU tar" ;;
        esac
    else
        error "Missing dependency: GNU tar"
    fi

    if command -v grealpath > /dev/null; then
        _REALPATH="grealpath"
    elif command -v realpath > /dev/null; then
        _realpath_version="$(realpath --version 2>/dev/null)"
        case "$_realpath_version" in
            (*GNU*) _REALPATH="realpath" ;;
            (*) error "Missing dependency: GNU realpath" ;;
        esac
    else
        error "Missing dependency: GNU realpath"
    fi

    sdk="$bsroot/sdks/$_TRIPLE"
    if ! [ -d "$sdk" ]; then
        error "No SDK found at $sdk"
    fi
    export _SDK="$sdk"

    export PATH="$bsroot/toolchain/target-bin/$_TRIPLE:$bsroot/toolchain/bin:$PATH"

    export _TARGET="$(target-symlinks.sh)"

    export _OSVER=1050
    eval "$(printf '%s' '\
if [ TARGET_OS_IOS = 1 ]; then
    _SUBSYSTEM=ios
elif [ TARGET_OS_OSX = 1 ]; then
    _SUBSYSTEM=macos
elif [ TARGET_OS_WATCH = 1 ]; then
    _SUBSYSTEM=watchos
elif [ TARGET_OS_TV = 1 ]; then
    _SUBSYSTEM=tvos
else
    echo "UNSUPPORTED PLATFORM"
    exit 1
fi
_OSVER=__ENVIRONMENT_OS_VERSION_MIN_REQUIRED__
' | "$_TARGET-cc" -E -xc -)"

    if [ "$_OSVER" -lt 10000 ]; then
        major=10
        minor=$(((_OSVER - 1000) / 10))
        patch=$(((_OSVER - 1000) % 10))
    else
        major=$((_OSVER / 10000))
        minor=$(((_OSVER % 10000) / 100))
        patch=$((_OSVER % 100))
    fi
    if [ $patch != 0 ]; then
        _SUBSYSTEMVER="$major.$minor.$patch"
    else
        _SUBSYSTEMVER="$major.$minor"
    fi

    if [ "$_OSVER" -ge 260000 ] || [ "$_SUBSYSTEM" = "macos" ]; then
        _MACVER=$_SUBSYSTEMVER
    else
        case $_SUBSYSTEM in
            (ios|tvos)
                case $_OSVER in
                    ([12]????)        _MACVER='10.5'  ;;
                    (3????|40[012]??) _MACVER='10.6'  ;;
                    ([45]????)        _MACVER='10.7'  ;;
                    (6????)           _MACVER='10.8'  ;;
                    (7????)           _MACVER='10.9'  ;;
                    (8????)           _MACVER='10.10' ;;
                    (9????)           _MACVER='10.11' ;;
                    (10????)          _MACVER='10.12' ;;
                    (11????)          _MACVER='10.13' ;;
                    (12????)          _MACVER='10.14' ;;
                    (13????)          _MACVER='10.15' ;;
                    (14????)          _MACVER='11.0'  ;;
                    (15????)          _MACVER='12.0'  ;;
                    (16????)          _MACVER='13.0'  ;;
                    (17????)          _MACVER='14.0'  ;;
                    (18????)          _MACVER='15.0'  ;;
                    (*) error "Unsupported OS version"  ;;
                esac
            ;;

            (watchos)
                case $_OSVER in
                    (2????)  _MACVER='10.11' ;;
                    (3????)  _MACVER='10.12' ;;
                    (4????)  _MACVER='10.13' ;;
                    (5????)  _MACVER='10.14' ;;
                    (6????)  _MACVER='10.15' ;;
                    (7????)  _MACVER='11.0'  ;;
                    (8????)  _MACVER='12.0'  ;;
                    (9????)  _MACVER='13.0'  ;;
                    (10????) _MACVER='14.0'  ;;
                    (11????) _MACVER='15.0'  ;;
                    (*) error "Unsupported OS version" ;;
                esac
            ;;

            (*)
                error "Unsupported platform"
            ;;
        esac
    fi

    { [ "$_SUBSYSTEM" = "ios" ] && [ "$_OSVER" -lt 20000 ]; } ||
        { [ "$_SUBSYSTEM" = "macos" ] && [ "$_OSVER" -lt 1050 ]; } && recursivedeps=1

    case $_CPU in
        (arm64*|aarch64*)
            if [ "$_SUBSYSTEM" = "ios" ]; then
                _DPKGARCH=all # new jailbreaks require iphoneos-arm64, old ones only know iphoneos-arm
            elif [ "$_SUBSYSTEM" = "tvos" ]; then
                _DPKGARCH=appletvos-arm64
            else
                _DPKGARCH=darwin-arm64
            fi
        ;;

        (arm*)
            if [ "$_OSVER" -lt 20000 ]; then
                _DPKGARCH=darwin-arm
            else
                _DPKGARCH=iphoneos-arm
            fi
        ;;

        (x86_64*) _DPKGARCH=darwin-amd64 ;;
        (i386) _DPKGARCH=darwin-i386 ;;
        (ppc64|powerpc64) _DPKGARCH=darwin-ppc64 ;;
        (ppc|powerpc) _DPKGARCH=darwin-powerpc ;;
    esac

    # TODO: find out if any tvOS jailbreaks require certain entitlements
    if [ "$_SUBSYSTEM" = 'ios' ]; then
        _ENTITLEMENTS="$bsroot/files/ios-entitlements.xml"
    fi

    rustcpu="$_CPU"
    rustsys="$_SUBSYSTEM"
    if [ "$_SUBSYSTEM" = "macos" ]; then
        rustsys='darwin'
        if [ "$_CPU" = 'i386' ]; then
            rustcpu='i686'
        fi
    fi
    [ "$rustcpu" = 'arm64' ] && rustcpu='aarch64'

    export _RUSTTARGET="$rustcpu-apple-$rustsys"

    rusttargetupper="$(printf '%s' "$_RUSTTARGET" | tr '[:lower:]-' '[:upper:]_')"

    eval 'export "CARGO_TARGET_${rusttargetupper}_LINKER"="$_TARGET-cc"'

    export CARGO_HOME="$bsroot/files/cargo"

    export _MAKE _REALPATH _SUBSYSTEM _SUBSYSTEMVER _CPU _DPKGARCH _MACVER _ENTITLEMENTS _OSVER
}

build() {
    if hasbeenbuilt "$1"; then
        return 0
    fi

    (
    export _PKGROOT="$pkgdir/$1"
    export _PKGNAME="$1"
    cd "$_PKGROOT" || error "Failed to cd to package directory: $1"
    [ -f build.sh ] || error "$1 has no build.sh"
    includedeps
    if [ -n "$dryrun" ]; then
        printf '%s\n' "Building $1"
    else
        export _DESTDIR="$_PKGROOT/pkg-$_TRIPLE"
        export _SRCDIR="$_PKGROOT/src-$_TRIPLE"
        export _BSROOT="$bsroot"
        if [ -f fetch.sh ]; then
            ./fetch.sh || {
                rm -rf "$_SRCDIR" "$_SDK"
                return 2
            }
        fi
        applypatches
        printf '%s\n' "Building $1"
        ./build.sh || {
            rm -rf "$_DESTDIR" "$_SDK"
            return 2
        }
        [ -z "$keepsrc" ] && rm -rf "$_SRCDIR"
        # the 'sdk' package is very big and not a build dependency for anything
        [ "$_PKGNAME" = 'sdk' ] && rm -rf "$_DESTDIR"
    fi
    rm -rf "$_SDK" "$libcompat"
    )

    case $? in
        (1) exit 1 ;;
        (2) return 1 ;;
    esac

    [ -n "$dryrun" ] && printf '%s\n' "$1" >> "$_TMP/.builtpkgs"
    return 0
}

hasbeenbuilt() {
    if [ -n "$dryrun" ]; then
        while IFS= read -r pkg; do
            if [ "$pkg" = "$1" ]; then
                return 0
            fi
        done < "$_TMP/.builtpkgs"
    elif [ -d "$pkgdir/$1/pkg-$_TRIPLE" ]; then
        return 0
    fi
    return 1
}

applypatches() {
    if [ -d patches ]; then
        for patch in patches/*; do
            [ -f "$patch" ] || continue
            printf '%s\n' "Applying patch ${patch##*/}"
            "$gpatch" -d "$_SRCDIR" -fNp1 < "$patch" || error "Failed to apply patch ${patch##*/}"
        done
    fi
}

_includedeps() {
    if [ -f "$1" ]; then
        while IFS= read -r dep; do
            if [ -n "$recursivedeps" ]; then
                case $includeddeps in
                    (*\ $dep\ *) continue ;;
                esac
            fi
            if [ -d "$pkgdir/$dep" ]; then
                if ! hasbeenbuilt "$dep"; then
                    printf '%s\n' "Building dependency $dep"
                    [ -z "$dryrun" ] && mv "$_SDK" "$_SDK.$dep"
                    build "$dep" || fail=1
                    if [ -n "$fail" ]; then
                        [ -z "$dryrun" ] && rm -rf "$_SDK.$dep"
                        error "Failed to build package: $dep"
                    elif [ -z "$dryrun" ]; then
                        mv "$_SDK.$dep" "$_SDK"
                    fi
                fi
                printf '%s\n' "Including dependency $dep"
                [ -z "$dryrun" ] && cp -a "$pkgdir/$dep/pkg-$_TRIPLE/"* "$_SDK"
                if [ -n "$recursivedeps" ]; then
                    includeddeps="$includeddeps $dep "
                    _includedeps "../$dep/dependencies.txt"
                fi
            else
                error "Dependency not found: $dep"
            fi
        done < "$1"
    fi
}

_buildfunc() {
    func="$1"
    if [ -d "$bsroot/compat/$func" ]; then
        mkdir "$_TMP/libcompat/$func.building" 2>/dev/null || return 0 # prevent funcs from being built twice
        if [ -f "$bsroot/compat/$func/dependencies.txt" ]; then
            while IFS= read -r dep; do
                (
                _buildfunc "$dep"
                ) || exit $?
            done < "$bsroot/compat/$func/dependencies.txt"
        fi
        for header in $(cd "$bsroot/compat/$func/headers" 2>/dev/null && find . -type f); do
            [ -e "$bsroot/compat/$func/headers/$header" ] || continue
            pfx="$_PREFIX"
            [ "$pfx" = '/usr' ] && pfx='/usr/local'
            if ! [ -f "${_SDK}${pfx}/include/$header" ]; then
                mkdir -p "${_SDK}${pfx}/include/${header%/*}"
                printf '%s\n' \
                    '#pragma once' \
                    "#if __has_include_next(<${header#./}>)" \
                    "#include_next <${header#./}>" \
                    '#endif' \
                    '#include <sys/cdefs.h>' \
                    > "${_SDK}${pfx}/include/$header"
            fi
            cat "$bsroot/compat/$func/headers/$header" >> "${_SDK}${pfx}/include/$header"
        done
        for src in "$bsroot/compat/$func"/*.c; do
            [ -f "$src" ] || continue
            (
            if [ -n "$_DEBUG" ]; then
                set -- -O0 -g
            else
                set -- -O3 -flto
            fi
            "$_TARGET-cc" -Wall -Wextra -pedantic -Wno-empty-translation-unit \
                -std=gnu99 -fvisibility=hidden "$@" \
                -c "$src" -o "$_TMP/libcompat/${src##*/}.o" -include "$bsroot/compat/platforminfo.h" || {
                touch "$_TMP/libcompat/fail"
                nocleanup=1 error "failed to build compatability function $func, source file ${src##*/}"
            }
            ) &
        done
        if [ -f "$bsroot/compat/$func/LICENSE" ]; then
            cp "$bsroot/compat/$func/LICENSE" "$_TMP/LICENSE.$func"
        fi
    else
        error "compatability function not found: $func"
    fi
}

_includefuncs() {
    file="$1"
    if [ -f "$file" ]; then
        IFS= read -r firstline < "$file"
        if [ "$firstline" = 'all' ]; then
            for func in "$bsroot/compat"/*; do
                [ -d "$func" ] && printf '%s\n' "${func##*/}" >> "$_TMP/.funcs"
            done
            file="$_TMP/.funcs"
        fi
        mkdir "$_TMP/libcompat"
        while IFS= read -r func; do
            _buildfunc "$func"
        done < "$file"
        wait
        [ -e "$_TMP/libcompat/fail" ] && error "failed to build compatability functions"
        "$_TARGET-ar" rcs "$libcompat" "$_TMP/libcompat"/*.o 2>/dev/null
        export _IPHONEPORTS_LIBCOMPAT="$libcompat"
        export CARGO_ENCODED_RUSTFLAGS="-Clink-arg=$libcompat"
        rm -rf "$_TMP/libcompat"
    fi
}

includedeps() {
    unset includeddeps
    if [ -z "$dryrun" ]; then
        if [ -d "$sdk" ]; then
            export _SDK="$_TMP/sdk"
            mkdir -p "$_SDK"
            cp -a "$sdk"/* "$_SDK"
        else
            error "SDK not found"
        fi
    fi

    _includedeps dependencies.txt

    if [ -z "$dryrun" ]; then
        if [ -d sdk ]; then
            cp -a sdk/* "$_SDK"
        fi
        mkdir -p "${_SDK}${_PREFIX}/include"
        cp "$bsroot/compat/platforminfo.h" "${_SDK}${_PREFIX}/include"
        _includefuncs compatfuncs.txt
    fi
}

sysroot() {
    [ -d "$pkgdir/$1/pkg-$_TRIPLE" ] || build "$1" || error "Failed to build package: $1"
    if [ -f "$pkgdir/$1/dependencies.txt" ]; then
        while IFS= read -r dep; do
            sysroot "$dep"
        done < "$pkgdir/$1/dependencies.txt"
    fi
    cp -a "$pkgdir/$1/pkg-$_TRIPLE"/* "sysroot-$_TRIPLE"
}

main() {
    case "$1" in
        (all|all-noclean)
            depcheck
            kind=$1
            shift
            for pkg in "$pkgdir"/*; do
                unset dontbuild
                for exclude in "$@" toolchain-shell; do
                    [ "${pkg##*/}" = "$exclude" ] && dontbuild=1
                done
                [ -n "$dontbuild" ] && continue
                grep -q '^Architecture: all$' "$pkg/DEBIAN/control" 2>/dev/null && continue

                if [ -z "$pkglist" ]; then
                    pkglist="${pkg##*/}"
                else
                    pkglist="$pkglist ${pkg##*/}"
                fi

                if [ "$kind" != "all-noclean" ]; then
                    rm -rf "$pkg/pkg-$_TRIPLE" "$pkg/src-$_TRIPLE" "$pkg/$pkg-$_TRIPLE.deb" &
                fi
            done
            wait

            for pkg in $pkglist; do
                build "$pkg" || error "Failed to build package: $pkg"
                cp -f "$pkgdir/$pkg"/*-"$_TRIPLE.deb" debs 2> /dev/null
            done
        ;;

        (clean)
            [ -z "$2" ] && error "No package specified"
            shift
            for pkg in "$@"; do
                [ -d "$pkgdir/$pkg" ] || error "Package not found: $pkg"
                rm -rf "$pkgdir/$pkg"/pkg-* "$pkgdir/$pkg"/src-* "$pkgdir/$pkg"/*.deb
            done
        ;;

        (cleanall)
            rm -rf "$pkgdir"/*/pkg-* "$pkgdir"/*/src-* "$pkgdir"/*/*.deb "$bsroot"/debs/*.deb "$_TMP"
        ;;

        (dryrun)
            dryrun=1
            depcheck
            if [ -z "$2" ]; then
                for pkg in "$pkgdir"/*; do
                    build "${pkg##*/}" || error "Failed to build package: ${pkg##*/}"
                done
            else
                shift
                for pkg in "$@"; do
                    [ -d "$pkgdir/$pkg" ] || error "Package not found: $pkg"
                done
                for pkg in "$@"; do
                    build "$pkg" || error "Failed to build package: $pkg"
                done
            fi
        ;;

        (abibreak)
            [ -z "$2" ] && error "You must specify a package"
            [ "$EDITOR" = "none" ] && error "No suitable text editor found"
            depcheck
            [ -d "$pkgdir/$2" ] || error "Package not found: $2"
            for pkg in "$pkgdir"/*; do
                if [ -f "$pkg/dependencies.txt" ]; then
                    while IFS= read -r dep; do
                        if [ "$dep" = "$2" ]; then
                            if [ -z "$deppkgs" ]; then
                                deppkgs="${pkg##*/}"
                            else
                                deppkgs="$deppkgs ${pkg##*/}"
                            fi
                        fi
                    done < "$pkg/dependencies.txt"
                fi
            done
            for pkg in $deppkgs; do
                [ -f "$pkgdir/$pkg/DEBIAN/control" ] && "$EDITOR" "$pkgdir/$pkg/DEBIAN/control"
            done
            rm -rf "$pkgdir/$2/pkg-$_TRIPLE" "$pkgdir/$2/src-$_TRIPLE"
            build "$2" || error "Failed to build package: $2"
            cp -f "$pkgdir/$2/"*"-$_TRIPLE.deb" "$bsroot/debs" 2> /dev/null
            for pkg in $deppkgs; do
                rm -rf "$pkgdir/$pkg/pkg-$_TRIPLE" "$pkgdir/$pkg/src-$_TRIPLE" "$pkgdir/$pkg/"*"-$_TRIPLE.deb" &
            done
            wait
            for pkg in $deppkgs; do
                build "$pkg" || error "Failed to build package: $pkg"
                cp -f "$pkgdir/$pkg/"*"-$_TRIPLE.deb" debs 2> /dev/null
            done
        ;;

        (sysroot)
            [ -z "$2" ] && error "You must specify a package"
            depcheck
            shift
            for pkg in "$@"; do
                [ -d "$pkgdir/$pkg" ] || error "Package not found: $pkg"
            done
            for pkg in "$@"; do
                build "$pkg" || error "Failed to build package: $pkg"
            done
            rm -rf "sysroot-$_TRIPLE"
            mkdir "sysroot-$_TRIPLE"
            printf 'Building sysroot...\n'
            for pkg in "$@"; do
                sysroot "$pkg"
            done
            rm -rf "sysroot-$_TRIPLE/DEBIAN"
            printf 'Making tarball...\n'
            (
            cd "sysroot-$_TRIPLE" || exit 1
            "$gtar" --owner 0 --group 0 -czf sysroot.tar.gz ./*
            ) || error "Failed to build sysroot tarball"
            printf 'Done!\n'
        ;;

        (bootstrap)
            depcheck
            pkgs='base bzip2 ca-certificates coreutils dash bash diffutils dpkg gmp grep gtar gzip less libmd openssl ncurses pcre2 readline sed xz zlib zstd lz4 xxhash apt json-c berkeleydb libc++'
            for pkg in $pkgs; do
                build "$pkg" || error "Failed to build package: $pkg"
            done
            rm -rf "sysroot-$_TRIPLE"
            mkdir "sysroot-$_TRIPLE"
            printf 'Building sysroot...\n'
            for pkg in $pkgs; do
                sysroot "$pkg"
                cp -f "$pkgdir/$pkg"/*"-$_TRIPLE.deb" debs 2> /dev/null
            done
            rm -rf "sysroot-$_TRIPLE/DEBIAN"
            printf 'Making tarballs...\n'
            (
            cd "sysroot-$_TRIPLE" || exit 1
            "$gtar" --owner 0 --group 0 -czf bootstrap.tar.gz ./*
            ) || error "Failed to build bootstrap tarball"
            (
            cd debs || exit 1
            "$gtar" --owner 0 --group 0 -czf "../sysroot-$_TRIPLE/debs.tar.gz" ./*
            ) || error "Failed to build debs tarball"
            printf 'Done!\n'
        ;;

        (-*)
            shift
            main "$@"
        ;;

        ('')
            printf '%s' "\
Usage: build.sh [options] <command>
    <pkg> [pkgs...]         - Build specified packages
    build <pkg> [pkgs...]   - Build specified packages
    all [pkgs...]           - Build all packages (except those specified)
    all-noclean [pkgs...]   - Same as all but doesn't cleanall first
    clean <pkg> [pkgs...]   - Clean a single package
    cleanall                - Clean all packages
    dryrun [pkgs...]        - Pretend to build all packages, for debugging
    abibreak <pkg>          - ABI break helper, opens all the control files for packages
                              that depend on <pkg> and then rebuilds them
    sysroot <pkg> [pkgs...] - Copy specified package's files and dependencies to sysroot directory
                              Useful for installing packages in environments without dpkg
    bootstrap               - Make a sysroot with base, dpkg, and all their dependencies
    --target                - Specify a target (default: $defaulttarget)
    --no-tmp                - Do not use /tmp for anything, use the current directory instead
    --keepsrc               - Do not delete sources after successful build (useful for debugging)
    -jN                     - Set the number of jobs passed to programs like make and ninja
"
            exit 1
        ;;

        (*)
            if [ "$1" = "build" ]; then
                shift
            fi
            [ -z "$1" ] && error "You must specify a package"
            depcheck
            for pkg in "$@"; do
                [ -d "$pkgdir/$pkg" ] || error "Package not found: $pkg"
            done
            for pkg in "$@"; do
                rm -rf "$pkgdir/$pkg/pkg-$_TRIPLE" "$pkgdir/$pkg/src-$_TRIPLE" "$pkgdir/$pkg/$pkg-$_TRIPLE.deb" &
            done
            wait
            for pkg in "$@"; do
                build "$pkg" || error "Failed to build package: $pkg"
                [ -z "$_DONT_COPY_DEB" ] && cp -f "$pkgdir/$pkg"/*-"$_TRIPLE.deb" "$bsroot/debs" 2> /dev/null
            done
        ;;
    esac
}

main "$@"
cleanup
