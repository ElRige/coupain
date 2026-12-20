# Test d'hébergement alwaysdata Free (jetable)

Test d'une heure avant E01 : il vérifie l'offre Free d'alwaysdata avant d'y héberger coupain.
Les critères viennent du
[comparatif des hébergeurs](../../_bmad-output/initiative-coupain/tech-evaluation-hebergement/tech-evaluation-hebergement.md#spike-and-verification).

Premier résultat, le 2026-12-20 : le dossier personnel est en `nfs4`. SQLite est donc écarté.
Le site utilise la base PostgreSQL d'alwaysdata. Il reste quatre questions :

1. Le site joint-il la base, et en combien de temps ?
2. Répond-il en moins de 1 s après 12 h sans visite ?
3. Le processus reste-t-il sous 200 Mo de mémoire ?
4. Le cookie `HttpOnly` de 400 jours survit-il plus de 7 jours dans Safari sur iPhone ?

Stack réduite au minimum : SvelteKit 3, adapter-node, `pg`, Node 26. Ni Drizzle, ni sessions, ni Docker.

## Ce que montre le site
- `/` : PID et démarrage du processus, mémoire RSS, version de PostgreSQL, aller-retour vers la base,
  nombre de visites, âge du cookie, et un bouton qui écrit une ligne (form action).
- `/sante` : les mêmes mesures en JSON, sans écriture ni cookie.

## Mot de passe de la base
Il n'est ni dans le code ni dans l'adresse : il passe par `PGPASSWORD`, que `pg` lit dans l'environnement.
Il se trouve dans `~/test/.env` sur le serveur et dans `.env.local` ici, deux fichiers en droits 600 que tu écris toi-même.

## Sur alwaysdata (interface d'administration)
1. **Environment > Node.js** : version 26.
2. **Remote access > SSH/SFTP** : un utilisateur SSH, avec ta clé publique.
3. **Databases > PostgreSQL** : une base et un utilisateur `<compte>_test`, en version 18.
4. Envoi : `CLE_SSH=~/.ssh/<clé> sh scripts/envoyer.sh <compte>`. Il installe le paquet et crée `~/test/.env`.
   Ajoute ensuite la ligne `PGPASSWORD='…'` à ce fichier, entre apostrophes (un `#` couperait la valeur).
5. **Web > Sites** : un site *Node.js*, avec la commande
   `node --env-file=/home/<compte>/test/.env /home/<compte>/test/build`.
   alwaysdata fournit `HOST` (ou `IP`) et `PORT` : ne les mets pas dans le `.env`.
6. **Web > Sites > ⚙ > Advanced** : *Idle time* à `0` (30 min par défaut).

## Test en local
```sh
npm install
CLE_SSH=~/.ssh/<clé> sh scripts/tunnel.sh <compte>   # dans un autre terminal : localhost:15432
sh scripts/paquet.sh                                 # build, puis .paquet/ = ce qui part sur le serveur
cd .paquet && node --env-file=../.env.local build    # .env.local : voir .env.example
```

## Mesures
```sh
sh scripts/mesurer.sh <compte>                              # jour J
sh scripts/mesurer.sh <compte>                              # le lendemain, après 12 h sans visite
```

## iPhone
- Jour J : ouvre `https://<compte>.alwaysdata.net` dans Safari, puis depuis un lien envoyé dans WhatsApp.
- À J+8, sans rien faire entre-temps : la page doit afficher « il y a 8 jours ».
  Le cookie n'est jamais renouvelé : un plafond de 7 jours l'aurait effacé.
