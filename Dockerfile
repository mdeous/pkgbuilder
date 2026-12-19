FROM archlinux:base-devel AS base

# create pkgbuilder user
RUN useradd -m -g wheel -s /bin/sh pkgbuilder && \
    echo "pkgbuilder ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# install yay
RUN pacman -Syu --noconfirm
USER pkgbuilder
ADD --chown=pkgbuilder:wheel https://aur.archlinux.org/yay.git#master /tmp/yay/
RUN cd /tmp/yay && \
    makepkg -si --noconfirm

FROM archlinux:base-devel
ENV PKGDEST=/pkg
ENV SRCDEST=/tmp

# set build folder
WORKDIR /pkg

# copy files from base stage
COPY --from=base --chown=pkgbuilder:wheel /home/pkgbuilder /home/pkgbuilder
COPY --from=base /etc/group /etc/passwd /etc/sudoers /etc/shadow /etc/
COPY --from=base /usr/sbin/yay /usr/sbin/

# initialize pacman keyring
RUN pacman-key --init

# install dependencies
RUN pacman -Syu --needed --noconfirm \
        git \
        mercurial \
        namcap \
        subversion \
        && \
    find /var/cache/pacman/ -type f -delete

# copy entrypoint script
COPY --link entrypoint.sh /

USER pkgbuilder
ENTRYPOINT ["/entrypoint.sh"]
CMD []
