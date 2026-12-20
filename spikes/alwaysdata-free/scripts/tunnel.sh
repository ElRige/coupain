#!/bin/sh
# Tunnel SSH vers la base PostgreSQL d'alwaysdata, pour le test local : localhost:15432.
# Usage : [CLE_SSH=…] sh scripts/tunnel.sh <compte>     (Ctrl-C pour fermer)
set -eu
SSH_OPTS="-o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o ExitOnForwardFailure=yes"
[ -n "${CLE_SSH:-}" ] && SSH_OPTS="-i $CLE_SSH $SSH_OPTS"
COMPTE="${1:?Usage : sh scripts/tunnel.sh <compte>}"
echo "Tunnel ouvert : localhost:15432 → postgresql-$COMPTE.alwaysdata.net:5432"
exec ssh $SSH_OPTS -N -L "15432:postgresql-$COMPTE.alwaysdata.net:5432" "$COMPTE@ssh-$COMPTE.alwaysdata.net"
