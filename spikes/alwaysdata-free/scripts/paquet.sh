#!/bin/sh
# Prépare dans .paquet/ exactement ce qui part sur le serveur :
# build/, package.json, package-lock.json, puis les dépendances de production.
set -eu
cd "$(dirname "$0")/.."
npm run build
rm -rf .paquet
mkdir .paquet
cp -r build package.json package-lock.json .paquet/
cd .paquet
npm ci --omit dev --ignore-scripts
echo "Paquet prêt dans $(pwd)"
