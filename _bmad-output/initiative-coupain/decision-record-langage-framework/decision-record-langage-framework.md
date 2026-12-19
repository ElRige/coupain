---
title: "ADR-4 — Langage et framework"
template: decision-record
version: 1.4.0
status: final
created: "2026-12-19"
updated: "2026-12-19"
sources:
  - ../prd-coupain/prd-coupain.md
  - ../decision-record-memoire-identite/decision-record-memoire-identite.md
  - ../decision-record-site-web-seul/decision-record-site-web-seul.md
  - ../decision-record-hebergement/decision-record-hebergement.md
---

# ADR-4 — Langage et framework

## Status
Accepted. Décidé par le porteur du projet avec Winston (architecte), le 2026-12-19. Suit l'étape suivante d'[ADR-3](../decision-record-hebergement/decision-record-hebergement.md).

## Context
- Un seul constructeur, qui travaille en full IA. Il relit chaque modification, et il ne lit que TypeScript.
- Calendrier : E01 et E02 pour mi-janvier 2027, soit environ quatre semaines ([PRD](../prd-coupain/prd-coupain.md#carte-des-epics)).
- [ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md) : sessions côté serveur, empreinte du jeton stockée, cookie `HttpOnly`, session qu'un orga peut couper.
- [ADR-2](../decision-record-site-web-seul/decision-record-site-web-seul.md) et **Sans installation (INV-6)** : chaque fonction marche dans le navigateur du téléphone, au premier clic depuis WhatsApp.
- [ADR-3](../decision-record-hebergement/decision-record-hebergement.md) : un seul programme, SQLite dans un fichier, alwaysdata, image Docker, AGPL-3.0, aucune tâche planifiée.
- Les écrans de la v1 sont des formulaires, des sondages et des listes : peu d'interactivité.

## Decision drivers
1. Le porteur peut relire le code : TypeScript.
2. Des sessions côté serveur conformes à ADR-1, sans combattre le framework.
3. Une première page rapide, rendue par le serveur (INV-6).
4. Peu de code à écrire pour tenir quatre semaines.
5. Un seul processus Node et un fichier SQLite (ADR-3).
6. Un framework que l'IA connaît bien et qui ne change pas pendant le développement.

## Options considered
| Option | Pour | Contre |
|---|---|---|
| **SvelteKit + Drizzle + better-sqlite3** | Rendu serveur ; formulaires utilisables sans JavaScript ; CSRF actif par défaut ; sessions du guide Lucia identiques à ADR-1 ; le porteur connaît Drizzle | Syntaxe `.svelte` à apprendre ; l'IA mélange parfois Svelte 4 et Svelte 5 ; SvelteKit 3 est récent |
| AdonisJS + Lucid | Tout inclus, comme Django : sessions en base SQLite, formulaires, migrations | Petite communauté, l'IA le connaît moins ; v7 en alpha, donc changements probables |
| Hono + JSX + htmx | Très petit, très simple | Sessions, formulaires et migrations à écrire soi-même : échoue au driver 4 |
| Next.js, React Router | Très connus de l'IA | Next.js pensé pour Vercel ; React Router change beaucoup d'une version à l'autre |
| Django, Rails 8, Go | Complets (Django, Rails) ou binaire unique (Go) | Le porteur ne lit ni Python, ni Ruby, ni Go : échouent au driver 1 |
| PocketBase | Binaire unique avec SQLite et interface d'admin | Jetons sans état gardés par le client : un orga ne peut pas couper une session (ADR-1). Il faudrait réécrire l'identité |
| SPA séparée et API | Écrans riches | Deux couches, outil de build côté client, premier affichage plus lent ; aucun besoin v1 |

## Decision
Nous construirons coupain en TypeScript avec SvelteKit 3, Drizzle et better-sqlite3, sur Node 24 LTS.

- **Versions** (registre npm, 2026-12-19) : SvelteKit 3.5.3, `@sveltejs/adapter-node` 6.0.7 (fait pour SvelteKit 3), Svelte 5.62, Drizzle ORM 0.45, better-sqlite3 13.2, Node 24 LTS (support jusqu'en avril 2028).
- **Rendu** : le serveur rend chaque page. Les écritures passent par des form actions, améliorées par `use:enhance`. Pas de SPA, pas de htmx.
- **Base** : Drizzle décrit le schéma en TypeScript. `drizzle-kit` génère les migrations SQL depuis ce schéma. better-sqlite3 ouvre le fichier SQLite.
- **Sessions (ADR-1)** : code maison dans `hooks.server.ts`, d'après le guide Lucia. Le serveur hache le jeton en SHA-256 et stocke l'empreinte. Aucune bibliothèque d'authentification.
- **Échéances (ADR-3)** : les fonctions `load` calculent le quorum (INV-2) et la règle par défaut à la lecture.
- **Pourquoi** : seule option qui passe les drivers 1 à 4 ensemble. Le guide Lucia décrit déjà la session d'ADR-1, et le porteur connaît déjà Drizzle.

```mermaid
flowchart LR
  T[Téléphone] -- requête + cookie --> H[hooks.server.ts : session → Personne]
  H --> L[load : lecture, échéances, quorum]
  H --> A[form actions : écritures]
  L --> D[Drizzle]
  A --> D
  D --> S[(SQLite : un fichier)]
```

## Consequences
- **Plus facile** : un seul langage du serveur au navigateur ; types partagés entre le schéma Drizzle et les pages ; développement local identique à la production.
- **Sans contrainte d'image** : better-sqlite3 13 contient des binaires précompilés pour Linux glibc et musl (Alpine), x64 et arm64. Aucune compilation à l'installation : toute image Node 24 convient.
- **Licences** : toutes les dépendances principales sont sous MIT, sauf Drizzle ORM (Apache-2.0). La FSF déclare Apache-2.0 compatible avec la GPLv3, donc avec l'AGPL-3.0.
- **Plus difficile** : un seul processus Node écrit dans SQLite. Le mode WAL et un `busy_timeout` évitent les erreurs quand une com' fait arriver tout le monde.
- **Accepté** : on écrit soi-même les sessions, environ une table et un fichier, plutôt qu'une bibliothèque.
- **Accepté** : SvelteKit 3 est récent ; l'IA le connaît moins que SvelteKit 2. Les consignes du dépôt pointent vers la documentation `llms.txt` de Svelte et imposent la syntaxe Svelte 5 (runes).
- **Plan B** : `node:sqlite` remplacera better-sqlite3 quand il sera stable. Drizzle garde le code des requêtes inchangé.
- **Travail pour E01** : squelette SvelteKit, schéma Drizzle initial, table des sessions, `hooks.server.ts`, Dockerfile, consignes du dépôt (AGENTS.md).

## Confirmation
- Vérifié le 2026-12-19 : `@sveltejs/adapter-node` 6.0.7 accepte SvelteKit 3 ; licences des dépendances principales ; binaires précompilés de better-sqlite3.
- Vérifié le 2026-12-19 : Node 24.24.0 disponible chez alwaysdata (nouveautés du 11 décembre 2026). SvelteKit 3.5.3 exige Node 22.17 ou plus.
- À chaque ajout de dépendance : licence compatible AGPL-3.0.
- Recette d'E01 : dix bulletins envoyés en même temps, sans erreur `SQLITE_BUSY`.
- Recette d'E01 : chaque formulaire d'UJ-1 et d'UJ-2 marche avec JavaScript désactivé.

## Links
- [PRD — Carte des epics](../prd-coupain/prd-coupain.md#carte-des-epics), [Invariants](../prd-coupain/prd-coupain.md#invariants)
- [ADR-1 — Mémoire de l'identité](../decision-record-memoire-identite/decision-record-memoire-identite.md), [ADR-2 — Site web seul](../decision-record-site-web-seul/decision-record-site-web-seul.md), [ADR-3 — Hébergement](../decision-record-hebergement/decision-record-hebergement.md)
- [Lucia — Basic session implementation](https://lucia-auth.com/sessions/basic), [Lucia — Drizzle ORM](https://lucia-auth.com/sessions/basic-api/drizzle-orm)
- [SvelteKit — Auth](https://next.svelte.dev/docs/kit/auth), [Form actions](https://svelte.dev/docs/kit/form-actions), [adapter-node](https://svelte.dev/docs/kit/adapter-node)
- [AdonisJS — Session](https://docs.adonisjs.com/guides/session), [AdonisJS v7 alpha](https://adonisjs.com/blog/kysely-with-adonisjs)
- [Node.js v24.15.0 — `node:sqlite` en release candidate](https://www.nodejs.org/blog/release/v24.15.0)
- [alwaysdata — Node.js](https://help.alwaysdata.com/en/languages/nodejs)
- [PocketBase — Authentication](https://pocketbase.io/docs/authentication/)
- [better-sqlite3 sur npm](https://www.npmjs.com/package/better-sqlite3), [FSF — licence Apache 2.0](https://www.gnu.org/licenses/license-list.html#apache2)
