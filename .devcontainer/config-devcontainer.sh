#!/usr/bin/env bash

# https://containers.dev/implementors/json_reference/
# This is run as root.

# Add the user to the host's docker group
sudoIf() { if [ "$(id -u)" -ne 0 ]; then sudo "$@"; else "$@"; fi }
NONROOT_USER=dev
SOCKET_GID=$(stat -c '%g' /var/run/docker.sock)
if [ "${SOCKET_GID}" != '0' ]; then
  if [ "$(grep :${SOCKET_GID}: /etc/group)" = '' ]; then
    sudoIf groupadd --gid ${SOCKET_GID} docker-host;
  fi

  if [ "$( id ${NONROOT_USER} | grep -E "groups=.*(=|,)${SOCKET_GID}\(" )" = '' ]; then
    sudoIf usermod --append --group ${SOCKET_GID} ${NONROOT_USER};
  fi
fi

