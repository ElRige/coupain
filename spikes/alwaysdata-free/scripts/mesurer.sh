#!/bin/sh
# Mesure le site sur alwaysdata. Après 12 h sans visite, cette requête dit si le processus a dû redémarrer.
# La mémoire vient de /sante (rssMo) : le site ne tourne pas sur la machine SSH, donc ps ne le voit pas.
# Usage : sh scripts/mesurer.sh <compte>
set -eu
COMPTE="${1:?Usage : sh scripts/mesurer.sh <compte>}"
URL="https://$COMPTE.alwaysdata.net/sante"

echo "== $(date -Iseconds) GET $URL"
curl -sS -w '\ntemps total : %{time_total} s (réussite : moins de 1 s ; bascule : plus de 5 s)\n' "$URL"
echo "enMarcheDepuisS doit dépasser le temps écoulé depuis la dernière visite : sinon, le processus a redémarré."
echo "rssMo : réussite sous 200 Mo. base.allerRetourMs : aller-retour site → PostgreSQL."
