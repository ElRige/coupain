---
title: "ADR-2 — Site web seul, sans installation"
template: decision-record
version: 1.4.0
status: final
created: "2026-12-19"
updated: "2026-12-19"
sources:
  - ../prd-coupain/prd-coupain.md
  - ../forge-gestion-weekend/forge-gestion-weekend.md
---

# ADR-2 — Site web seul, sans installation

## Status
Accepted. Décidé par le porteur du projet avec Winston (architecte), le 2026-12-19. Résout OQ-2 du [PRD](../prd-coupain/prd-coupain.md#décisions-reportées-et-risques) et crée INV-6.

## Context
- Le premier geste d'un invité est un clic sur le lien de séjour, dans WhatsApp ou Signal (UJ-2).
- L'adoption par les invités est le premier risque du PRD, même dans le groupe.
- Le groupe utilise coupain deux fois par an.
- Les notifications web push sont « plus tard » ; en v1, l'orga partage les relances à la main.
- Sur iPhone, le web push exige l'ajout du site à l'écran d'accueil (iOS 16.4 et plus). Sur Android, il marche dans le navigateur.
- Calendrier : E01 et E02 pour mi-janvier 2027, avec un seul constructeur.
- Le porteur du projet a demandé si une appli native supprimerait la complexité de l'identité et du « sans compte ».

## Decision drivers
1. Aucune friction au premier clic depuis WhatsApp.
2. Tenir le calendrier de mi-janvier 2027.
3. Rester auto-hébergeable par d'autres groupes.
4. Réduire la complexité de l'identité, si une option la réduit vraiment.

## Options considered
| Option | Pour | Contre |
|---|---|---|
| **Site web seul** | Un clic depuis WhatsApp ; rien à garder entre deux séjours ; un seul code ; auto-hébergement simple | Notifications iPhone seulement après ajout à l'écran d'accueil |
| Appli native (iOS et Android) | Notifications fiables ; stockage non purgé | Store et installation au premier clic ; il faut quand même un serveur ; mêmes problèmes de première identification et de changement de téléphone ; frais et validation des stores ; incompatible avec le calendrier ; une appli de store pointe mal vers l'instance d'un autre groupe |
| Site web, appli native en complément facultatif | Garde le clic direct ; notifications natives pour qui veut | Deux codes à maintenir pour un besoin reporté |
| PWA avec service worker et mode hors ligne dès la v1 | Ajout à l'écran d'accueil plus propre | Pièges de cache ; aucun besoin v1 ne le demande |

## Decision
Nous construirons coupain comme un site web seul, utilisable dans le navigateur du téléphone sans aucune installation.

- **Nouvel invariant**, à ajouter au PRD :
  > **INV-6 — Sans installation :** coupain doit rendre chaque fonction utilisable dans le navigateur du téléphone. L'ajout à l'écran d'accueil peut améliorer l'expérience, mais aucune fonction ne doit en dépendre.
- **Sans compte (INV-4)** reste inchangé. Le « compte » de coupain est la Personne, ses sessions et son lien personnel ([ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md)).
- **Partage des com'** : le bouton de partage natif du téléphone (Web Share API), avec un lien `wa.me` et le copier-coller en secours.
- **v1** : pas de service worker, pas de mode hors ligne.
- **Pourquoi** : une appli native ne supprime pas la complexité de l'identité, elle la déplace. Elle ajoute une installation au point exact du premier risque, l'adoption.

## Consequences
- **Plus facile** : un seul code, un seul déploiement ; l'invité entre en un clic.
- **Plus difficile** : les notifications futures sur iPhone demandent l'ajout à l'écran d'accueil, un geste en plusieurs étapes depuis iOS 26.
- **Accepté** : pas de notification en v1 ; l'orga appuie sur le bouton de relance.
- **Ouvert pour plus tard** : un emballage léger (par exemple Capacitor) ou une PWA installable, toujours en complément, jamais obligatoire (INV-6).

## Confirmation
- Recette d'E01 et E02 : chaque parcours UJ-1 et UJ-2 passe dans le navigateur, sans ajout à l'écran d'accueil.
- Revue avant d'ajouter les notifications web push : vérifier que INV-6 tient toujours.

## Links
- [PRD — Invariants](../prd-coupain/prd-coupain.md#invariants), [Parcours](../prd-coupain/prd-coupain.md#parcours)
- [ADR-1 — Mémoire de l'identité](../decision-record-memoire-identite/decision-record-memoire-identite.md), [ADR-3 — Hébergement](../decision-record-hebergement/decision-record-hebergement.md)
- [WebKit — Web Push for Web Apps on iOS and iPadOS](https://webkit.org/?p=13878)
- [webscraft — PWA push sur iOS en 2026](https://webscraft.org/en/blog/pwa-pushspovischennya-na-ios-u-2026-scho-realno-pratsyuye)
