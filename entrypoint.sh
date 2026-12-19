#!/bin/bash

SRCINFO="${SRCINFO:-0}"
CLEANUP="${CLEANUP:-1}"

function build {
    # refresh pacman databases and update pacman keyring
    sudo pacman -Syq --noconfirm --needed archlinux-keyring
    # install missing PGP keys
    for key in $(\
        makepkg --printsrcinfo | \
        grep validpgpkeys | \
        awk '{print $3}' \
    ); do
        sudo pacman-key --recv-keys "${key}"
    done
    # upgrade system and install dependencies
    mapfile -t deps < <(
        makepkg --printsrcinfo | \
        grep -E '\b(make)?depends' | \
        awk '{print $3}'
    )
    yay -Suq --noconfirm --needed "${deps[@]}"
    # generate SRCINFO
    if [ "${SRCINFO}" = "1" ]; then
        makepkg --printsrcinfo > .SRCINFO
    fi
    # build package
    makepkg_args=(--cleanbuild --force --noconfirm)
    if [ "${CLEANUP}" = "1" ]; then
        makepkg_args+=(--clean)
    fi
    makepkg "${makepkg_args[@]}" "$@"
    # check package
    namcap ./*.pkg.tar.zst
}

cmd="${1}"
case "${cmd}" in
    makepkg)
        # run makepkg directly
        shift
        makepkg "$@"
        ;;
    build)
        # install deps and build
        shift
        build "$@"
        ;;
    *)
        # install deps and build
        build "$@"
        ;;
esac
