#!/bin/sh
# Envoie le paquet sur alwaysdata, installe les dépendances et crée le .env s'il manque.
# Usage : [CLE_SSH=…] [BASE=…] [UTILISATEUR=…] sh scripts/envoyer.sh <compte>
# BASE et UTILISATEUR valent <compte>_test par défaut.
set -eu
# Clé SSH : CLE_SSH=~/.ssh/ma_cle sh scripts/... ; sinon, la configuration SSH habituelle.
SSH_OPTS="-o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
[ -n "${CLE_SSH:-}" ] && SSH_OPTS="-i $CLE_SSH $SSH_OPTS"
COMPTE="${1:?Usage : sh scripts/envoyer.sh <compte>}"
HOTE="$COMPTE@ssh-$COMPTE.alwaysdata.net"
BASE="${BASE:-${COMPTE}_test}"
UTILISATEUR="${UTILISATEUR:-${COMPTE}_test}"
cd "$(dirname "$0")/.."

sh scripts/paquet.sh

ssh $SSH_OPTS "$HOTE" 'command -v rsync >/dev/null' || {
	echo "rsync absent du serveur : envoie .paquet/ à la main par SFTP." >&2
	exit 1
}

# node_modules, .svelte-kit et .env restent sur le serveur : exclus, donc ni envoyés ni effacés.
rsync -az -e "ssh $SSH_OPTS" --delete --exclude node_modules --exclude .svelte-kit --exclude .env \
	.paquet/ "$HOTE:test/"

ssh $SSH_OPTS "$HOTE" sh -s "$COMPTE" "$BASE" "$UTILISATEUR" <<'DISTANT'
set -eu
COMPTE="$1" BASE="$2" UTILISATEUR="$3"
cd ~/test
echo "Node du serveur : $(node --version)"
npm ci --omit dev --ignore-scripts
if [ ! -f .env ]; then
	umask 077
	printf 'ORIGIN=https://%s.alwaysdata.net\nDATABASE_URL=postgres://%s@postgresql-%s.alwaysdata.net:5432/%s\n' \
		"$COMPTE" "$UTILISATEUR" "$COMPTE" "$BASE" > .env
	echo ".env créé (droits 600). Ajoute toi-même la ligne PGPASSWORD=… :"
	cat .env
fi
DISTANT

echo "Envoyé. Redémarre le site (Web > Sites, bouton Restart), puis lance : sh scripts/mesurer.sh $COMPTE"
