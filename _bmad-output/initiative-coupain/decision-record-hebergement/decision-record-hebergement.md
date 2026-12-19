---
title: "ADR-3 — Hébergement, forme du serveur et licence"
template: decision-record
version: 1.4.0
status: final
created: "2026-12-19"
updated: "2026-12-19"
sources:
  - ../prd-coupain/prd-coupain.md
  - ../forge-gestion-weekend/forge-gestion-weekend.md
---

# ADR-3 — Hébergement, forme du serveur et licence

## Status
Accepted. Décidé par le porteur du projet avec Winston (architecte), le 2026-12-19. Résout OQ-3 du [PRD](../prd-coupain/prd-coupain.md#décisions-reportées-et-risques).

## Context
- Souhaits du porteur (OQ-3) : simple, peu cher, pas de géant du web, hébergeur français bienvenu, auto-hébergeable par d'autres groupes.
- Charge : une trentaine de personnes, deux séjours par an, des pics quand une com' part dans WhatsApp.
- Le lien de séjour et les règles (INV-1, INV-2, nom réclamé une seule fois) demandent une autorité centrale.
- [ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md) exige un cookie `HttpOnly` posé par le serveur, depuis le même hôte et la même IP que le site.
- coupain est open source, sans vente (forge).

## Decision drivers
1. Un seul service à gérer, sans administration système.
2. Une première visite rapide, au clic depuis WhatsApp.
3. Les règles et les jetons restent côté serveur.
4. Auto-hébergement simple par d'autres groupes.
5. Coût faible, hébergeur français.

## Options considered
| Option | Pour | Contre |
|---|---|---|
| **alwaysdata** (Paris, hébergement géré) | Disque persistant, donc SQLite ; SSH ; TLS automatique ; sauvegardes incluses ; programme open source | Quotas modestes en offre gratuite ; moins de contrôle |
| Petit serveur virtuel (OVHcloud, Scaleway) | Contrôle total ; Docker et Caddy | Administration à la charge du porteur : mises à jour, pare-feu, sauvegardes |
| Clever Cloud (Nantes, hébergement géré) | Plateforme française ; nano à ~6 € HT par 30 jours (grille 2023) | Disque éphémère : PostgreSQL géré en plus, plus de SQLite |
| Serverless (conteneurs et SQL serverless Scaleway) | Presque gratuit à cette charge | Deux démarrages à froid empilés au premier clic ; pas de SQLite ; deux services |
| Front statique et fichier JSON dans un stockage S3 | Pas de serveur | Clés d'écriture publiques ; jetons des liens personnels lisibles ; pas de cookie `HttpOnly` ; votes perdus en écriture simultanée ; règles contournables |
| Sauvegarde continue vers S3 (Litestream) | Perte de données de quelques secondes au plus | Coût et second hébergeur, pour un besoin déjà couvert par alwaysdata |

## Decision
Nous hébergerons coupain chez alwaysdata, sous forme d'un seul programme avec une base SQLite dans un fichier.

- **Sauvegardes** : celles d'alwaysdata seulement. Pas de stockage S3, pas de second hébergeur.
- **Pas de CDN** ni de proxy devant le site (ADR-1).
- **Pas de tâche planifiée en v1** : coupain calcule les échéances, le quorum (INV-2) et la règle par défaut à la consultation, depuis les dates et l'horodatage des bulletins. Le serveur refuse toute modification d'un bulletin après la clôture.
- **Auto-hébergement** : le projet livre une image Docker et un dossier de données. Un petit serveur virtuel est le chemin documenté pour les autres groupes.
- **Licence** : AGPL-3.0. coupain affiche un lien « code source » en pied de page.
- **Programme open source d'alwaysdata** : le porteur présente le projet au support quand le dépôt est public et actif. L'offre gratuite pour usage personnel suffit en attendant.
- **Pourquoi** : alwaysdata seul passe les drivers 1, 2 et 3 avec SQLite et sans administration. L'image Docker garde le driver 4.

## Consequences
- **Plus facile** : un service, un fichier de base ; développement local identique à la production.
- **Plus difficile** : un seul processus ; pas de montée en charge horizontale (inutile à cette charge).
- **Accepté** : la durée de rétention des sauvegardes dépend de l'offre alwaysdata (plus courte en gratuit).
- **AGPL-3.0** : un groupe qui modifie et héberge coupain doit publier ses modifications. Les dépendances doivent être compatibles AGPL.
- **Plan B** : les conteneurs serverless de Scaleway font tourner la même image, au prix d'une migration de SQLite vers PostgreSQL.
- **Travail à faire** : fichier `LICENSE` (fait le 2026-12-19) ; dépôt public ; README ; nom de domaine (~10 €/an, de mémoire) ; demande au programme open source.
- **Étape suivante** : choix du langage et du framework avant E01. PocketBase (binaire unique avec SQLite) est un candidat, à vérifier contre ADR-1.

## Confirmation
- Avant E01 : vérifier sur les pages officielles d'alwaysdata le quota de l'offre gratuite et les conditions du programme open source (les pages FR et EN se contredisent : 10 Go ou 50 Go).
- Recette d'E01 : le cookie de session dure 400 jours sur iPhone Safari, servi depuis alwaysdata.
- Après le séjour d'été 2027 : coût annuel réel et incidents d'hébergement.

## Links
- [PRD — Décisions reportées](../prd-coupain/prd-coupain.md#décisions-reportées-et-risques)
- [ADR-1 — Mémoire de l'identité](../decision-record-memoire-identite/decision-record-memoire-identite.md), [ADR-2 — Site web seul](../decision-record-site-web-seul/decision-record-site-web-seul.md)
- [alwaysdata — Programme Open Source (FR)](https://help.alwaysdata.com/fr/comptes/programmes/open-source), [(EN)](https://help.alwaysdata.com/en/accounts/programs/open-source)
- [Scaleway — tarifs serverless](https://www.scaleway.com/en/pricing/serverless/), [Serverless SQL Database](https://www.scaleway.com/en/serverless-sql-database/)
- [Clever Cloud — grille tarifaire 2023](https://assets.clever-cloud.com/documents/cc-pricing-update062023.pdf)
