---
title: "Comparatif des hébergeurs pour coupain"
template: tech-evaluation
version: 1.0.0
status: final
created: "2026-12-19"
updated: "2026-12-20"
sources:
  - ../prd-coupain/prd-coupain.md
  - ../decision-record-memoire-identite/decision-record-memoire-identite.md
  - ../decision-record-hebergement/decision-record-hebergement.md
  - ../decision-record-langage-framework/decision-record-langage-framework.md
---

# Comparatif des hébergeurs pour coupain

## Table of Contents
- [Executive summary](#executive-summary) : choix, second, écart, coût, test
- [Decision scope and disqualifiers](#decision-scope-and-disqualifiers) : éliminatoires D1 à D5, critères pondérés C1 à C7
- [Candidates](#candidates) : 13 offres, éliminations, sources
- [Evaluation matrix](#evaluation-matrix) : notes et totaux pondérés
- [TCO and lock-in](#tco-and-lock-in) : coût sur trois ans, sortie, pièges
- [Spike and verification](#spike-and-verification) : test alwaysdata, critères de bascule
- [Recommendation](#recommendation) : choix, conditions de révision, corrections d'ADR-3

## Executive summary
- **Choix du porteur (2026-12-19) : alwaysdata, en commençant par l'offre Free.** L'offre Small (72 € TTC par an) prend le relais si le porteur veut son propre domaine ou plus de 3 jours de sauvegardes.
- **Second : Fly.io, à Paris.** Environ 32 $ HT par an, de meilleures sauvegardes, et le déploiement de l'image Docker elle-même. Fly.io devient le plan B d'ADR-3, à la place des conteneurs serverless de Scaleway : il garde SQLite, donc aucune migration vers PostgreSQL.
- **Notes finales** : alwaysdata Small 4,20 sur 5, Fly.io 4,05, alwaysdata Free 4,00, o2switch 3,85. Le porteur a baissé le poids du premier clic rapide de 20 % à 10 % : un écran de chargement fait patienter.
- **SQLite gardé** : le porteur a écarté le serverless Scaleway (conteneur et Serverless SQL), qui impose PostgreSQL.
- **Coût sur trois ans** : 0 € (Free) ou environ 246 € TTC (Small et domaine) contre environ 95 $ HT plus le domaine (Fly.io).
- **Étape suivante** : un test d'une heure sur alwaysdata Free avant E01. Il vérifie le type de disque (SQLite), le démarrage après une longue absence de visites et la mémoire. Un échec bascule le choix vers Fly.io.

## Decision scope and disqualifiers
**Problème.** Héberger un seul processus Node 24 (SvelteKit, `adapter-node`) et un fichier SQLite ([ADR-4](../decision-record-langage-framework/decision-record-langage-framework.md)). Une trentaine de personnes, des pics quand une com' part dans WhatsApp. Le porteur opère seul le service.

**Éliminatoires (réussite ou échec).**

| ID | Éliminatoire | Origine |
|---|---|---|
| D1 | **Disque local persistant** : un système de fichiers local accepte le fichier SQLite. Un stockage réseau ou objet échoue | [ADR-3](../decision-record-hebergement/decision-record-hebergement.md) |
| D2 | **Node 24 ou image Docker** : l'offre exécute Node 24 LTS ou une image Docker | ADR-4 |
| D3 | **Pas de géant du web** : ni AWS, ni Google, ni Azure, ni Cloudflare, ni Vercel | ADR-3 (OQ-3) |
| D4 | **Stockage prêt pour la production** : l'hébergeur ne réserve pas le disque persistant aux tests | Ce comparatif |
| D5 | **Même IP pour la page et le cookie** : aucun proxy sur une autre IP que celle du site | [ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md) |

**Critères pondérés.** Les premiers poids suivaient l'ordre des drivers d'ADR-3, fixé avant ce comparatif. Les sauvegardes et le domaine viennent des recherches du 2026-12-19.

**Révision des poids, après la première notation.** Le 2026-12-19, le porteur a baissé C2 de 20 % à 10 %. Raison : un démarrage lent reste acceptable, car un écran de chargement fait patienter. Les 10 points libérés vont à C3 et C5. [ASSUMPTION: répartition des 10 points proposée par Winston, à confirmer] La colonne « Poids initial » garde la trace de la première version.

| ID | Critère | Poids | Poids initial | 1 signifie | 5 signifie |
|---|---|---|---|---|---|
| C1 | **Sans administration système** | 25 % | 25 % | Le porteur gère l'OS, le pare-feu et le TLS | Tout est géré par l'hébergeur |
| C2 | **Premier clic rapide** | 10 % | 20 % | Démarrage à froid à chaque visite après quelques minutes | Processus toujours actif, documenté |
| C3 | **Sauvegardes** | 20 % | 15 % | 3 jours ou moins | 30 jours ou plus, restauration simple |
| C4 | **Coût annuel** | 15 % | 15 % | Plus de 150 € TTC | Moins de 40 € |
| C5 | **Hébergeur français** | 15 % | 10 % | Société et centre de données hors UE | Société et centre de données en France |
| C6 | **Même artefact que l'auto-hébergement** | 10 % | 10 % | Code propre à l'hébergeur | L'image Docker livrée aux autres groupes |
| C7 | **Domaine propre** | 5 % | 5 % | Impossible | Inclus |

## Candidates
Toutes les données viennent des pages officielles ou de l'API publique du catalogue OVHcloud, lues le 2026-12-19, sauf mention contraire. Les prix sont hors taxes (HT), sauf mention TTC.

| Candidat | Offre la plus petite qui convient | Prix | Faits clés | Statut |
|---|---|---|---|---|
| **alwaysdata Free** (choix actuel d'ADR-3) | Cloud Public Free : 1 Go disque, 256 Mo RAM, 1/4 CPU | 0 € | Site Node.js autorisé ; SSH ; sites limités à l'adresse `alwaysdata.net` ; pas de « services » ; pas d'usage lucratif ; sauvegardes 3 jours ; processus arrêté après 30 min sans requête, réglable, 0 désactive l'arrêt ; carte bancaire demandée à l'inscription, même sur Free (constaté par le porteur le 2026-12-20) | Retenu |
| **alwaysdata Small** | 50 Go, 1 Go RAM, 1 CPU | 5 €/mois à l'année, 6 € au mois | Domaine propre ; sauvegardes 7 jours ; services 24 h/24 disponibles ; Node 24.24.0 publié le 11 décembre 2026 | Retenu |
| **o2switch Grow** | Offre unique : disque illimité, quotas 8 vCPU et 16 Go par compte | 7 €/mois (84 €/an) | Node 24 par cPanel et Phusion Passenger ; domaine inclus ; sauvegardes 30 jours ; compilateurs bloqués par défaut ; Passenger arrête l'appli après quelques minutes sans requête (support, sur un forum ancien) | Retenu |
| **OVHcloud VPS-1 2027** | 2 vCores, 4 Go RAM, 40 Go NVMe | 4,49 €/mois sans engagement, 3,81 € avec 12 mois ; sauvegarde auto 7 jours +1,10 €/mois | Serveur à administrer soi-même ; France | Retenu |
| **Hetzner CPX02** | 1 vCPU, 1 Go RAM, 20 Go NVMe | 5,49 €/mois (Helsinki) ; sauvegardes +1,10 € (7 emplacements) | Serveur à administrer soi-même ; Allemagne, Finlande ; prix affiché « incl. IPv4 » (IPv4 seule : 0,50 €/mois) ; disponibilité affichée « currently unavailable » | Retenu |
| **Fly.io** | `shared-cpu-1x` 256 Mo à Paris (`cdg`) | 2,49 $/mois + volume 0,15 $/Go/mois | Image Docker ; arrêt automatique désactivable (`auto_stop_machines = "off"`) ; snapshots quotidiens 5 jours par défaut, 1 à 60 jours, 10 Go gratuits ; IPv4 partagée gratuite ; 10 certificats gratuits ; carte bancaire obligatoire | Retenu |
| Scaleway Instances (Stardust) | 1 vCPU, 1 Go RAM | Non lu : page officielle refusée (403) | Sites tiers : environ 0,44 €/mois plus 3,65 € d'IPv4 | Non noté : aucune donnée officielle ; même famille qu'OVHcloud |
| Clever Cloud | Node.js | Estimateur JavaScript, non lu | Aucun disque local persistant ; le FS Bucket est un système de fichiers réseau. La doc dit : « Don't store a SQLite database » | **Éliminé (D1)** |
| Koyeb | `micro` 512 Mo | 5,36 $/mois | Volumes « only suitable for testing » ; Francfort ou Washington seulement | **Éliminé (D4)** |
| Scaleway Serverless Containers | 256 Mo et 140 mvCPU, toujours actif (`min-scale` 1) [ASSUMPTION: palier disponible] | Mémoire 0,000002 €/Go-s au-delà de 400 000 Go-s gratuits ; vCPU 0,00001 €/vCPU-s au-delà de 200 000 gratuits ; soit ~2,12 €/mois toujours actif | « Serverless Containers do not currently support attaching Block Storage » ; stockage local éphémère ; mise en veille après 15 min si `min-scale` 0. Il faut PostgreSQL : Managed PostgreSQL DB-DEV-S 0,0156 €/h (~11,39 €/mois), ou Serverless SQL (démarrage à froid « less than five seconds », 100,39 €/mois pour l'éviter avec 1 vCPU minimum). Total toujours actif : ~14 €/mois, ~202 € TTC/an. Variante étudiée à la demande du porteur, conteneur toujours actif et Serverless SQL en veille : la base facture au moins « 1 vCPU and 4 GB RAM while your database is active », soit ~64 € TTC/an pour une année type (38 à 110 € selon l'activité, plafond 100,39 €/mois si la base reste réveillée), plus ~30 € TTC/an de conteneur | **Éliminé (D1)** : le porteur garde SQLite (2026-12-19) |
| Infomaniak | Hébergement web, « projet avec technologies avancées » | Illisible : pages de prix vides pour l'outil (JavaScript) ; Cloud dès 29 €/mois d'après un site tiers | Node.js sur l'hébergement web (FAQ) ; Node 24 seulement cité dans un guide ; connexion SSH par clé « indisponible » pour les sites Node.js ; marche continue non documentée | Non noté : prix illisible |
| PlanetHoster | Projet Web Standard | 7,99 €/mois ou pack à 5,49 € (renouvellement 19,99 €), HT ou TTC non indiqué | Node.js cité ; version et mode d'exécution non documentés | Non noté : Node 24 non confirmé |
| Gandi Simple Hosting | Starter | 2,40 € TTC/mois ; renouvellement non indiqué | Doc Node.js : « versions 10, 12, 14 et 18 » ; websockets non pris en charge ; console SSH « d'urgence » ; marche continue non documentée | Non noté : Node 24 non confirmé |

**Non étudiés** : Render et Railway (PaaS américains, même profil que Fly.io) ; un serveur à la maison (échoue à C1).

**Sources vérifiées le 2026-12-19.**
- alwaysdata : [tarifs Cloud Public](https://help.alwaysdata.com/fr/docs/admin-facturation/facturation/prix-cloud-public/), [choix de l'offre](https://help.alwaysdata.com/en/docs/admin-billing/billing/choose-its-paas/), [temps d'inactivité](https://help.alwaysdata.com/en/docs/web-hosting/sites/misc/), [limites](https://help.alwaysdata.com/en/docs/technical-specifications/limits/), [sauvegardes](https://help.alwaysdata.com/en/docs/web-hosting/backups/), [SSH](https://help.alwaysdata.com/en/docs/web-hosting/remote-access/ssh/), [Node.js](https://help.alwaysdata.com/en/docs/web-hosting/languages/nodejs/configuration/), [nouveautés 2026](https://changelog.alwaysdata.com/?year=2026), [programmes](https://help.alwaysdata.com/en/docs/admin-billing/programs/)
- o2switch : [offre](https://www.o2switch.fr/hebergement-illimite/), [Node.js](https://faq.o2switch.fr/cpanel/logiciels/hebergement-nodejs-multi-version), [Passenger et inactivité (CloudLinux)](https://blog.cloudlinux.com/faster-wake-ups-idle-nodejs-applications)
- OVHcloud : [API publique du catalogue VPS](https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR)
- Hetzner : [Cloud](https://www.hetzner.com/cloud/), [Regular Performance](https://www.hetzner.com/cloud/regular-performance/), [prix de l'IPv4](https://docs.hetzner.com/general/others/ipv4-pricing/)
- Infomaniak : [FAQ, recherche Node.js](https://www.infomaniak.com/fr/support/faq/search?q=node.js) ; Gandi : [doc Node.js](https://docs.gandi.net/fr/simple_hosting/langages/nodejs.html)
- Fly.io : [tarifs](https://docs.fly.io/about/pricing), [tarifs par région](https://fly.io/pricing/?view=full), [volumes](https://docs.fly.io/volumes/overview), [arrêt automatique](https://docs.fly.io/launch/autostop-autostart)
- Clever Cloud : [FS Bucket](https://www.clever.cloud/developers/doc/deploy/storage/fs-bucket/) ; Koyeb : [volumes](https://www.koyeb.com/docs/reference/volumes), [instances](https://www.koyeb.com/docs/reference/instances)
- Scaleway : pages « Tarifs Serverless » et « Tarifs Data & Analytics » (Paris), copiées par le porteur le 2026-12-19, car le site refuse l'outil (403) ; doc officielle sur GitHub : [conteneurs, FAQ](https://github.com/scaleway/docs-content/blob/main/pages/serverless-containers/faq.mdx), [limites](https://github.com/scaleway/docs-content/blob/main/pages/serverless-containers/concepts/containers-limitations.mdx), [mise à l'échelle](https://github.com/scaleway/docs-content/blob/main/pages/serverless-containers/scaling-and-triggers/containers-autoscaling.mdx), [Serverless SQL, concepts](https://github.com/scaleway/docs-content/blob/main/pages/serverless-sql-databases/concepts.mdx), [Serverless SQL, FAQ](https://github.com/scaleway/docs-content/blob/main/pages/serverless-sql-databases/faq.mdx)
- Sites tiers, non officiels : [Scaleway sur stackrates](https://stackrates.ai/hosting/scaleway/), [Infomaniak sur presse-citron](https://www.presse-citron.net/hebergeur/nodejs/)
- PlanetHoster : [accueil](https://www.planethoster.fr/) ; Gandi : [Simple Hosting](https://www.gandi.net/fr/simple-hosting)

## Evaluation matrix
Notes de 1 à 5. Le total pondéré est sur 5, avec les poids révisés.

| Critère (poids) | alwaysdata Free | alwaysdata Small | o2switch Grow | OVHcloud VPS-1 | Hetzner CPX02 | Fly.io Paris |
|---|---|---|---|---|---|---|
| C1 Sans administration (25 %) | 5 : géré, TLS et sauvegardes automatiques | 5 : idem | 4 : géré ; Passenger et compilateurs bloqués à contourner | 2 : OS, pare-feu, Docker, TLS à gérer | 2 : idem | 4 : géré ; un fichier `fly.toml` et un volume à configurer |
| C2 Premier clic rapide (10 %) | 4 : arrêt désactivable (0), mais « no guarantee » de marche permanente [ASSUMPTION: réglage disponible sur Free] | 4 : idem ; services 24 h/24 en secours | 2 : Passenger arrête l'appli après quelques minutes [ASSUMPTION: délai non réglable] | 5 : toujours actif | 5 : toujours actif | 5 : arrêt automatique désactivé, documenté |
| C3 Sauvegardes (20 %) | 2 : 3 jours | 3 : 7 jours | 5 : 30 jours, quotidiennes | 3 : 7 jours en option | 3 : 7 emplacements en option | 4 : 5 jours par défaut, jusqu'à 60 jours |
| C4 Coût annuel (15 %) | 5 : 0 € | 4 : 72 € TTC + domaine | 3 : 100,80 € TTC, domaine inclus | 4 : 70,70 € TTC + domaine | 3 : environ 95 € TTC + domaine | 5 : environ 32 $ HT + domaine [ASSUMPTION: TVA en sus] |
| C5 Hébergeur français (15 %) | 5 : Paris, société française | 5 : idem | 5 : Clermont-Ferrand, SAS française | 5 : France | 3 : Allemagne, Finlande | 2 : Paris, société américaine [ASSUMPTION: pays non lu sur les pages] |
| C6 Même artefact (10 %) | 4 : `node build` avec `IP` et `PORT`, sans Docker | 4 : idem | 2 : Passenger impose son démarrage ; compatibilité avec `adapter-node` non vérifiée | 5 : l'image Docker | 5 : l'image Docker | 5 : l'image Docker |
| C7 Domaine propre (5 %) | 1 : `alwaysdata.net` seulement | 4 : possible, domaine à acheter | 5 : inclus | 4 : possible | 4 : possible | 4 : possible, certificat gratuit |
| **Total pondéré** | **4,00** | **4,20** | **3,85** | **3,65** | **3,20** | **4,05** |
| Total avec les poids initiaux | 4,05 | 4,20 | 3,55 | 3,75 | 3,40 | 4,25 |

**Ce qui sépare les deux premiers.**
- Fly.io gagne sur les sauvegardes (C3), le coût (C4) et l'artefact Docker (C6).
- alwaysdata gagne sur l'administration (C1) et l'hébergeur français (C5).
- Avec les poids initiaux, Fly.io menait de 0,05 point. Avec les poids révisés, alwaysdata Small mène de 0,15 point. o2switch remonte, car son défaut principal était le démarrage lent.

## TCO and lock-in
**Coût direct sur trois ans**, TTC sauf Fly.io. Le domaine coûte environ 10 € par an. [ASSUMPTION: prix du domaine de mémoire, non vérifié]

| Candidat | Hébergement, 3 ans | Domaine, 3 ans | Total | Temps d'administration |
|---|---|---|---|---|
| alwaysdata Free | 0 € | Impossible | **0 €** | Quasi nul |
| alwaysdata Small | 216 € | ~30 € | **~246 €** | Quasi nul |
| o2switch Grow | 302 € | Inclus | **~302 €** | Faible ; Passenger à apprivoiser |
| OVHcloud VPS-1 (12 mois) + sauvegardes | 212 € | ~30 € | **~242 €** | Mises à jour, pare-feu, TLS : plusieurs heures par an [ASSUMPTION] |
| Hetzner CPX02 + sauvegardes | ~285 € | ~30 € | **~315 €** | Idem OVHcloud |
| Fly.io Paris (256 Mo, volume 1 Go) | ~95 $ HT | ~30 € | **~95 $ + ~30 €** | Faible |

**Coût de sortie.** Faible partout : un fichier SQLite et un programme Node standard. Aucun candidat retenu n'impose d'API propriétaire. o2switch demande le plus de travail à la sortie, à cause du démarrage par Passenger.

**Pièges de coût.**
- alwaysdata Free : les conditions peuvent changer sans préavis. Le passage à Small coûte 72 € TTC par an.
- o2switch : les tarifs Cloud et Pro sont remisés la première année seulement (Cloud : 1,86 € puis tarif normal).
- OVHcloud : le prix de 3,81 € exige un engagement de 12 mois payé d'avance.
- Hetzner : le CPX02 s'affiche « currently unavailable » ; l'offre suivante coûte plus cher.
- Fly.io : multiplicateur de prix par région (1,135 à Paris) ; le volume est facturé même machine arrêtée ; la doc dit que les snapshots « shouldn't be your primary backup ».

## Spike and verification
**Test 1 : alwaysdata Free, une heure, avant E01.** Déployer un « bonjour » SvelteKit (`adapter-node`, Node 24, better-sqlite3) sur un site Node.js.

| Hypothèse | Mesure | Réussite |
|---|---|---|
| Le disque accepte SQLite | Type du système de fichiers du dossier personnel (`stat -f -c %T ~`) ; activation du mode WAL | Système de fichiers local (ext4, xfs…) ; WAL actif |
| Le site reste actif | Temps d'inactivité réglé à 0 ; temps de réponse après 1 h puis 12 h sans visite | Moins de 1 s |
| La mémoire suffit | RSS du processus, affichée par le site de test (`ps` en SSH ne voit pas le site : la machine SSH n’est pas celle du site). La doc d'alwaysdata sur la page Processus ne parle pas de mémoire (lue le 2026-12-20) | Moins de 200 Mo sur 256 |
| Le cookie dure | Cookie `HttpOnly` de 400 jours posé par le serveur, lu dans Safari sur iPhone | Durée affichée de 400 jours (recette d'ADR-3) |

**Ce qui bascule le choix.**
- Disque réseau, ou WAL refusé : Fly.io (D1).
- Réponse de plus de 5 s après inactivité malgré le réglage à 0 : test du même site sur Small (essai de 30 jours, d'après un site tiers), puis Fly.io. Le rendu serveur ne peut afficher aucun écran de chargement avant que le processus réponde.
- Mémoire de plus de 256 Mo : Small (1 Go).

**Test 2 : Fly.io, seulement si le test 1 échoue.** Même liste, avec l'image Docker et un volume de 1 Go.

**Résultat du test 1, le 2026-12-20 (en cours).**
- **Disque : échec pour SQLite.** `stat -f -c %T ~` donne `nfs`, et `df -T` donne `nfs4`, monté depuis `http23.paris1` et partagé par les comptes (1,6 To). Les seuls disques locaux sont `/tmp` (en mémoire, vidé au redémarrage) et le disque système. La doc de SQLite dit : « WAL does not work over a network filesystem ».
- **Décision du porteur** : il garde alwaysdata, avec la base PostgreSQL d'alwaysdata, plutôt que de basculer vers Fly.io. Raison : rester chez un hébergeur français ou européen, avec le choix entre une offre payante d'alwaysdata, Clever Cloud ou un autre. ADR-5 (à écrire) consignera ce choix.
- **Conséquence sur ce comparatif** : D1 ne vaut plus avec PostgreSQL. Clever Cloud, éliminé seulement par D1, redevient candidat.
- **Jour J, 2026-12-20, avec le site de test** (`spikes/alwaysdata-free/`, Node 26.15.1, `pg` 8.23) :
  - Base : PostgreSQL 17.12 joignable depuis le site. Aller-retour site → base de 2 à 6 ms, 30 ms au premier appel.
  - Mémoire : RSS de 71 à 73 Mo, sous la limite de 200 Mo. Réussite.
  - Réponse : `/sante` en 0,11 s depuis le poste du porteur, en HTTP/2 derrière le proxy d'alwaysdata (`via: 2.0 alproxy`).
  - Formulaire : avec `ORIGIN`, la protection CSRF de SvelteKit passe derrière le proxy, et une autre origine reçoit un 403. Dix écritures simultanées : dix réponses 200, en 0,1 s environ.
  - Cookie : `Set-Cookie` de 400 jours, avec `HttpOnly`, `Secure` et `SameSite=Lax`.
  - Écueils notés pour E01 : un `#` dans une valeur du `.env` coupe la valeur, sauf entre apostrophes (`node --env-file`). La machine SSH n'est pas celle du site, donc `ps` ne voit pas le site, et ses journaux sont dans `~/admin/logs/sites/`.
- **iPhone, jour J** : constaté par le porteur, WhatsApp ouvre le lien dans le navigateur par défaut, et non dans un navigateur intégré. Le cookie est donc le même dans les deux cas.
- **Reste à mesurer** : la réponse après 12 h sans visite (le 2026-12-21 au matin), et le cookie à J+8 (le 2026-12-28).

## Recommendation
**Choix : alwaysdata**, comme ADR-3, avec des faits corrigés. Confirmé par le porteur le 2026-12-19.
- Le porteur commence sur **Free**, à l'adresse `alwaysdata.net`, avec le temps d'inactivité réglé à 0.
- Passage sur **Small** quand le porteur veut son domaine ou plus de 3 jours de sauvegardes.
- **SQLite gardé** : le serverless Scaleway est écarté, car il impose PostgreSQL.
- **Pourquoi devant Fly.io** : meilleure note avec les poids révisés (4,20 contre 4,05) ; hébergeur français, souhait explicite du porteur ; aucune administration.
- **Accepté** : 3 jours de sauvegardes sur Free ; 40 € par an de plus que Fly.io sur Small.

**Plan B : Fly.io à Paris.** Il remplace le plan B d'ADR-3 (Scaleway serverless) : même image Docker, SQLite gardé, aucune migration vers PostgreSQL.

**Conditions de révision.**
- Un échec au test 1 (voir les critères de bascule ci-dessus).
- Une perte de données que 7 jours de sauvegardes ne couvrent pas.
- Une hausse de prix d'alwaysdata au-dessus de 120 € TTC par an.

**Corrections à reporter dans ADR-3.**
- Le programme open source n'apparaît plus dans la liste officielle des programmes ; ses pages renvoient une erreur 404.
- L'offre Free limite les sites à l'adresse `alwaysdata.net` : pas de domaine propre.
- Le site s'arrête après 30 minutes sans requête par défaut : régler le temps d'inactivité à 0.
- Plan B : Fly.io au lieu des conteneurs serverless de Scaleway.
