---
title: "ADR-1 — Mémoire de l'identité sur l'appareil"
template: decision-record
version: 1.4.0
status: final
created: "2026-12-19"
updated: "2026-12-20"
sources:
  - ../prd-coupain/prd-coupain.md
  - ../forge-gestion-weekend/forge-gestion-weekend.md
---

# ADR-1 — Mémoire de l'identité sur l'appareil

## Status
Accepted. Décidé par le porteur du projet avec Winston (architecte), le 2026-12-19. Résout OQ-1 du [PRD](../prd-coupain/prd-coupain.md#décisions-reportées-et-risques).

## Context
- Un adulte réclame un nom par le lien de séjour (CAP-2). Ensuite, l'appareil doit se souvenir de qui il est.
- **Sans compte (INV-4)** : ni compte, ni mot de passe, ni e-mail obligatoire.
- Six mois séparent deux séjours. Téléphones changés et cookies perdus sont le cas courant (E01).
- Safari (ITP) efface le stockage écrit par la page (stockage local, cookies `document.cookie`) après 7 jours sans visite. Un cookie posé par le serveur, `HttpOnly`, échappe à cette limite s'il vient du même hôte et de la même IP que le site.
- Le lien de séjour arrive par WhatsApp ou Signal. Le navigateur intégré de WhatsApp (en test sur iPhone) peut garder ses propres cookies, séparés de Safari.
- Usurpation acceptée : l'orga voit qui a réclamé quel nom et corrige (E01).

## Decision drivers
1. Survivre à six mois sans visite, sur iPhone comme sur Android.
2. Aucune friction au premier clic depuis WhatsApp (adoption des invités).
3. Respecter INV-4 : rien d'obligatoire.
4. Une preuve d'identité réelle quand un nom déjà pris est réclamé à nouveau.
5. Peu de code pour un seul constructeur.

## Options considered
| Option | Pour | Contre |
|---|---|---|
| **Cookie de session posé par le serveur** | Survit à ITP ; `HttpOnly` protège le jeton ; standard du web | Un cookie par navigateur (Safari, WhatsApp intégré) |
| Stockage local (`localStorage`) | Pas de serveur pour la session | Effacé par Safari après 7 jours : échoue au driver 1 |
| Appli native (trousseau, stockage Android) | Pas de purge | Installation au premier clic ; ne règle ni la première identification, ni le changement de téléphone (voir [ADR-2](../decision-record-site-web-seul/decision-record-site-web-seul.md)) |
| Compte avec e-mail ou mot de passe obligatoire | Récupération en autonomie | Contraire à INV-4 ; mot de passe oublié en six mois |
| Clé d'accès ou e-mail facultatifs | Survivent au changement de téléphone | Travail en plus, gain incertain avant le premier séjour |
| Validation d'une demande en attente par un orga | Pas de lien à garder | L'orga valide à l'aveugle : il ne peut pas savoir qui demande |

## Decision
coupain mémorisera l'identité par un cookie de session posé par le serveur, lié à la Personne, avec un lien personnel de secours.

- **Session d'appareil** : WHEN un adulte réclame un nom, le serveur crée un jeton aléatoire d'au moins 128 bits. Le serveur stocke l'empreinte du jeton, jamais le jeton.
- **Cookie** : `HttpOnly; Secure; SameSite=Lax`, durée de 400 jours. Le serveur prolonge la durée à chaque visite.
- **Lien à la Personne** : la session identifie la Personne, pas le Participant. Elle reste valable d'un séjour à l'autre. Le lien de séjour ouvre seulement l'accès à un séjour.
- **Plusieurs appareils** : une Personne peut avoir plusieurs sessions. Un orga voit les sessions et peut en couper une.
- **Lien personnel** (`/p/<jeton>`) : réutilisable. coupain le propose juste après la réclamation du nom (« garde ce lien »). Un orga peut le régénérer ; le nouveau lien annule l'ancien.
- **Nom déjà pris** : coupain affiche « Demande ton lien à un orga ou à ton conjoint ». L'orga ou le conjoint lié envoie le lien personnel par le partage du téléphone, dans la conversation privée WhatsApp ou Signal. La preuve d'identité est ce compte de messagerie. coupain ne crée aucune demande en attente.
- **Pourquoi** : seule option qui passe les drivers 1, 2 et 3 sans installation ni compte.

## Consequences
- **Plus facile** : retour direct sur le même navigateur pendant 400 jours ; reprise sur un nouvel appareil sans compte.
- **Plus difficile** : une session par navigateur. Un invité qui ouvre le lien dans WhatsApp puis dans Safari doit s'identifier deux fois, ou ouvrir son lien personnel.
- **Accepté** : un lien personnel transféré donne l'identité. À la première réclamation, personne ne vérifie rien (usurpation acceptée).
- **Contrainte d'hébergement** : aucun CDN ni proxy sur une autre IP devant le site, sinon Safari réduit le cookie à 7 jours (voir [ADR-3](../decision-record-hebergement/decision-record-hebergement.md)).
- **Travail pour E01** : table des sessions, cookie, lien personnel, écran « nom déjà pris », bouton « envoyer son lien », liste des sessions côté orga.
- **Reporté** : e-mail facultatif ou clé d'accès facultative, à rouvrir si l'envoi du lien par un orga se révèle pénible après le premier séjour.

## Confirmation
- Recette d'E01 sur de vrais téléphones : iPhone Safari, iPhone depuis WhatsApp, Android Chrome, Android depuis Signal. Chaque cas : réclamer, fermer, revenir, ouvrir le lien personnel.
- Constaté le 2026-12-20 par le porteur, pendant le test d'hébergement : sur son iPhone, WhatsApp ouvre le lien dans le navigateur par défaut, et non dans un navigateur intégré. Le cookie est donc partagé. Le navigateur intégré reste en test chez WhatsApp, donc la recette d'E01 garde le cas « iPhone depuis WhatsApp ».
- Après le séjour d'été 2027 : demander aux orgas combien de liens personnels ils ont dû renvoyer.

## Links
- [PRD — Invariants](../prd-coupain/prd-coupain.md#invariants), [E01](../prd-coupain/prd-coupain.md#e01--foyers-et-accès-sans-compte)
- [ADR-2 — Site web seul](../decision-record-site-web-seul/decision-record-site-web-seul.md), [ADR-3 — Hébergement](../decision-record-hebergement/decision-record-hebergement.md)
- [WebKit — Full Third-Party Cookie Blocking and More](https://webkit.org/?p=10218)
- [Piano — impacts de l'ITP](https://docs.piano.io/en/analytics/what-are-the-impacts-of-itp-on-tracking)
- [Cult of Mac — navigateur intégré de WhatsApp](https://www.cultofmac.com/news/whatsapp-in-app-browser)
