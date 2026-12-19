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

Faits corrigés le 2026-12-19, après le [comparatif des hébergeurs](../tech-evaluation-hebergement/tech-evaluation-hebergement.md) : offre de départ, programme open source, temps d'inactivité, plan B. La décision ne change pas.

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
| **alwaysdata** (Paris, hébergement géré) | Disque persistant, donc SQLite ; SSH ; TLS automatique ; sauvegardes incluses | Offre Free : 1 Go, 256 Mo, sites sur l'adresse `alwaysdata.net` seulement, sauvegardes 3 jours ; moins de contrôle |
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
- **Offre** (corrigé le 2026-12-19) : le porteur commence sur l'offre Free du Cloud Public (1 Go, 256 Mo), à l'adresse `<compte>.alwaysdata.net`. Il passe sur Small (5 € HT/mois payés à l'année) pour avoir son domaine ou 7 jours de sauvegardes.
- **Temps d'inactivité** : alwaysdata arrête un site après 30 minutes sans requête, par défaut. Le porteur règle ce temps à 0 (Web > Sites > Avancé).
- **Programme open source d'alwaysdata** : introuvable le 2026-12-19 (pages en 404, absent de la liste officielle des programmes). Le porteur pose la question au support, sans en dépendre.
- **Pourquoi** : alwaysdata seul passe les drivers 1, 2 et 3 avec SQLite et sans administration. L'image Docker garde le driver 4. Le [comparatif des hébergeurs](../tech-evaluation-hebergement/tech-evaluation-hebergement.md) confirme ce choix avec des données vérifiées.

## Consequences
- **Plus facile** : un service, un fichier de base ; développement local identique à la production.
- **Plus difficile** : un seul processus ; pas de montée en charge horizontale (inutile à cette charge).
- **Accepté** : sauvegardes gardées 3 jours sur Free, 7 jours sur Small.
- **AGPL-3.0** : un groupe qui modifie et héberge coupain doit publier ses modifications. Les dépendances doivent être compatibles AGPL.
- **Plan B** (corrigé le 2026-12-19) : Fly.io, à Paris. Il fait tourner la même image Docker avec un volume, donc SQLite reste. Les conteneurs serverless de Scaleway sont écartés : ils imposent PostgreSQL.
- **Travail à faire** : fichier `LICENSE` (fait le 2026-12-19) ; dépôt public ; README ; nom de domaine au passage sur Small (~10 €/an, de mémoire) ; question au support sur le programme open source.
- **Étape suivante** : tranchée le 2026-12-19 par [ADR-4](../decision-record-langage-framework/decision-record-langage-framework.md) : TypeScript, SvelteKit, Drizzle et SQLite. PocketBase est écarté, car incompatible avec ADR-1.

## Confirmation
- Fait le 2026-12-19 : quotas et tarifs vérifiés sur les pages officielles ([comparatif](../tech-evaluation-hebergement/tech-evaluation-hebergement.md)).
- Avant E01 : test d'une heure sur l'offre Free : disque local accepté par SQLite, temps d'inactivité à 0, mémoire sous 200 Mo. Un échec bascule vers Fly.io ([critères](../tech-evaluation-hebergement/tech-evaluation-hebergement.md#spike-and-verification)).
- Recette d'E01 : le cookie de session dure 400 jours sur iPhone Safari, servi depuis alwaysdata.
- Après le séjour d'été 2027 : coût annuel réel et incidents d'hébergement.

## Links
- [PRD — Décisions reportées](../prd-coupain/prd-coupain.md#décisions-reportées-et-risques)
- [ADR-1 — Mémoire de l'identité](../decision-record-memoire-identite/decision-record-memoire-identite.md), [ADR-2 — Site web seul](../decision-record-site-web-seul/decision-record-site-web-seul.md)
- [Comparatif des hébergeurs](../tech-evaluation-hebergement/tech-evaluation-hebergement.md)
- [alwaysdata — Tarifs Cloud Public](https://help.alwaysdata.com/fr/docs/admin-facturation/facturation/prix-cloud-public/), [Programmes](https://help.alwaysdata.com/en/docs/admin-billing/programs/), [Temps d'inactivité](https://help.alwaysdata.com/en/docs/web-hosting/sites/misc/)
- [Fly.io — Tarifs](https://docs.fly.io/about/pricing), [Volumes](https://docs.fly.io/volumes/overview)
- [Scaleway — tarifs serverless](https://www.scaleway.com/en/pricing/serverless/), [Serverless SQL Database](https://www.scaleway.com/en/serverless-sql-database/)
- [Clever Cloud — grille tarifaire 2023](https://assets.clever-cloud.com/documents/cc-pricing-update062023.pdf)
