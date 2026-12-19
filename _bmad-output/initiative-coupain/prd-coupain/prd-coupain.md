---
title: "coupain : organiser les séjours du groupe"
template: prd
label: "Initiative PRD"
version: 1.6.0
status: final
created: "2026-12-19"
updated: "2026-12-19"
sources:
  - ../forge-gestion-weekend/forge-gestion-weekend.md
---

# coupain : organiser les séjours du groupe

## Table of Contents
- [Problème et utilisateurs](#problème-et-utilisateurs) : le problème, pour qui
- [Parcours](#parcours) : UJ-1 l'organisatrice, UJ-2 l'invité
- [Périmètre et non-objectifs](#périmètre-et-non-objectifs) : v1 « décider », v1 « séjour », plus tard, jamais
- [OKRs](#okrs) : OKR-1 à OKR-4, contre-mesures
- [Invariants](#invariants) : INV-1 à INV-6
- [Noms partagés et coutures](#noms-partagés-et-coutures) : séjour, foyer, sondage, bulletin, com'…
- [Matrice des capacités](#matrice-des-capacités) : CAP-1 à CAP-10
- [Carte des epics](#carte-des-epics) : E01 à E07, calendrier, ordre
- [Décisions reportées et risques](#décisions-reportées-et-risques) : OQ-1 à OQ-6, risques, calendrier

## Problème et utilisateurs
Ce document s'adresse à l'organisateur, aux architectes et aux agents de développement. Il part du compte rendu de forge [forge-gestion-weekend](../forge-gestion-weekend/forge-gestion-weekend.md).

**Le problème.** Le groupe récurrent (amis et famille) part deux fois par an : une semaine en été et un weekend début décembre. Tout passe par un gros Excel et par WhatsApp. L'organisateur compte seul les chambres, les convives et les régimes. Il rédige lui-même les relances et répartit les repas.

**Ce qu'est coupain.** Un site web open source qui fait le travail de l'organisateur et répartit la charge. Il compte, il prépare les relances et il attribue les repas. Le tout-en-un est une conséquence, pas l'argument.

**Pour qui.** Les organisateurs : chaque séjour peut en avoir plusieurs, tous avec tous les droits. Les adultes du groupe, qui répondent pour eux et pour leur foyer. Les enfants ne répondent jamais.

**Non-utilisateurs.** Le grand public : rien n'est validé au-delà de ce groupe.

## Parcours
Racontés par l'utilisateur le 2026-12-19, structurés par John. Une « com' » est un message tout prêt, qu'un orga partage depuis coupain vers WhatsApp ou Signal.

### UJ-1 — L'organisatrice décide l'été
L'organisatrice part de rien et arrive à une date et un logement arrêtés.

| # | Étape | Epic |
|---|---|---|
| 1 | Elle crée le séjour et saisit les participants : prénom ou surnom, adulte, enfant ou bébé, liens entre familles. Elle pourra en ajouter plus tard. | E01 |
| 2 | Elle envoie le lien unique dans le ou les groupes de chat. Elle peut le renvoyer plus tard. | E01 |
| 3 | Elle voit qui a pris quel nom. | E01 |
| 4 | Elle lance le sondage des dates, même si tout le monde ne s'est pas encore connecté. | E02 |
| 5 | Elle suit les réponses, sait qui n'a pas répondu et relance le groupe. | E02 |
| 6 | À la date butoir du sondage, elle valide la date. coupain lui donne le nombre de participants et de foyers, et une fourchette de chambres (min–max). | E02 |
| 7 | Elle envoie la com' « date choisie, on cherche un logement de n à m chambres ». | E02 |
| 8 | Elle ajoute les logements possibles. Les gens votent dès le premier logement. | E03 |
| 9 | Elle fixe une date de fin de vote, qui part en com'. | E03 |
| 10 | À la date butoir, le logement qui a le plus de votes ressort. Elle le valide, et la com' part. Le contrat reste hors de coupain. | E03 |

```mermaid
flowchart LR
  A[Créer le séjour et les participants] --> B[Envoyer le lien unique]
  B --> C[Sondage des dates]
  C --> D{Date butoir atteinte ?}
  D -- non --> R[Relancer les retardataires] --> C
  D -- oui --> E[Valider la date : participants, foyers, chambres min–max]
  E --> F[Com' : chercher un logement]
  F --> G[Ajouter des logements, votes ouverts]
  G --> H[Date de fin de vote]
  H --> I[Valider le logement le plus voté]
```

### UJ-2 — Un invité répond depuis WhatsApp
Un adulte invité reçoit le lien et finit par connaître la date et le logement retenus.

| # | Étape | Epic |
|---|---|---|
| 1 | Il reçoit le lien dans le groupe de chat, clique et choisit son prénom ou surnom. | E01 |
| 2 | Il se lie à son conjoint si ce n'est pas déjà fait, puis valide ou modifie ses enfants et bébés. | E01 |
| 3 | Il répond au sondage des dates, tout de suite s'il est ouvert, sinon à la com' qui l'annonce. Il peut modifier ses choix plus tard. | E02 |
| 4 | Il voit les infos des autres personnes et leurs votes. | E02 |
| 5 | Il reçoit la com' de la date choisie. Il cherche des logements, les transmet à l'orga ou les ajoute lui-même. | E03 |
| 6 | Il vote pour les logements au fur et à mesure, puis reçoit la com' du logement validé. | E03 |

Le parcours du séjour lui-même (présences, repas, cuisiniers) n'est pas encore raconté. On le racontera à l'inception de E04.

## Périmètre et non-objectifs
**Dans la v1 « décider » (date en janvier 2027, logement fin février).** Foyers, liens d'accès, sondage des dates, chambres, sondage du logement, relances.

**Dans la v1 « séjour » (avant l'été 2027).** Qui est là quand, convives et régimes par repas, qui cuisine, liste partagée « qui apporte quoi ».

**Plus tard.** Répartition des parts. v2 : ingrédients saisis par cuisinier, puis liste de courses fusionnée. Encore après : restes, notifications web push.

**Jamais.**
- Un chat : seulement des sondages et des réponses rapides.
- Remplacer WhatsApp ou « cinq applis ».
- Refaire Tricount : coupain sort seulement la clé de répartition.
- Des recettes chiffrées automatiques.
- Des passkeys obligatoires.
- Un produit grand public.

## OKRs
Le but n'est pas de prouver quelque chose : coupain doit simplifier la vie de l'organisatrice et pousser les gens à répondre plus vite. Le tableau dit comment on saura que c'est le cas.

**O1 — Simplifier la vie de l'organisatrice.**
**O2 — Les gens répondent plus vite.**

Mesures et niveaux validés le 2026-12-19. Le point de départ n'a jamais été mesuré : le premier séjour organisé avec coupain sert de repère. Les orgas du séjour jugent OKR-1 et OKR-2.

| ID | Mesure | Aujourd'hui | Passable | Bon | Excellent | Comment et quand on la lit | Epics |
|---|---|---|---|---|---|---|---|
| OKR-1 | **Excel abandonné** : ce que l'orga fait encore dans l'Excel | Tout (non mesuré) | Seulement les parts et les courses (pas encore dans coupain) | Rien pour décider ni pour le séjour d'été | Aucun Excel, parts comprises | On demande à l'orga, après le séjour d'été 2027 | E01, E02, E04 |
| OKR-2 | **Plus rien à compter ni à rédiger** : comptages et relances que l'orga fait encore à la main | Tous (non mesuré) | Chambres et convives comptés par coupain | Tous les comptages, et relances préparées par coupain | Idem, et aucune correction à la main | On demande à l'orga, après chaque séjour | E02, E04 |
| OKR-3 | **Réponses à l'échéance** : part des foyers qui ont répondu au sondage des dates avant l'échéance | Inconnu | 80 % | 100 %, avec au plus 2 relances | 90 % en 48 h | coupain le calcule à l'échéance | E01, E02 |
| OKR-4 | **Été décidé** : date à laquelle la date et le logement de l'été 2027 sont arrêtés | Inconnu | Fin février 2027 | Mi-février 2027 | Fin janvier 2027 | La date de la décision dans coupain | E02, E03 |

**Contre-mesures.**
- Part des réponses remplies automatiquement à l'échéance (OUI ou NON auto). Elle garde **Réponses à l'échéance (OKR-3)** honnête : la vitesse ne doit pas venir des réponses par défaut.
- Part des réponses saisies par un orga à la place de quelqu'un. Elle garde **Réponses à l'échéance (OKR-3)** et **Plus rien à compter ni à rédiger (OKR-2)** honnêtes : si l'orga répond pour tout le monde, sa vie n'est pas simplifiée.

## Invariants
- **INV-1 — Un bulletin par adulte :** coupain doit enregistrer au plus un bulletin par adulte et par sondage.
  - Le conjoint lié ou un orga peut remplir le bulletin d'un adulte à sa place. Un couple a donc deux bulletins.
- **INV-2 — Quorum de 75 % :** SI moins de 75 % des adultes ont répondu à la date butoir, ALORS coupain doit prolonger le sondage de 48 h.
  - Pendant la prolongation, coupain prépare une com' de relance insistante.
  - À la fin des 48 h, coupain applique la règle par défaut aux bulletins vides.
  - À 75 % ou plus, coupain applique la règle par défaut dès la date butoir.
- **INV-3 — Pas de chat :** coupain ne doit proposer aucune messagerie entre participants.
- **INV-4 — Sans compte :** coupain ne doit exiger ni compte, ni mot de passe, ni adresse e-mail.
- **INV-5 — Tout est visible :** coupain doit montrer à chaque participant d'un séjour les infos, les votes et les coefficients des autres participants de ce séjour.
- **INV-6 — Sans installation :** coupain doit rendre chaque fonction utilisable dans le navigateur du téléphone.
  - L'ajout à l'écran d'accueil peut améliorer l'expérience, mais aucune fonction ne doit en dépendre.
  - Ajouté le 2026-12-19, d'après [ADR-2](../decision-record-site-web-seul/decision-record-site-web-seul.md).

## Noms partagés et coutures
Tous ces enregistrements sont gardés par coupain.

| Nom | Ce que c'est | États principaux | Epics |
|---|---|---|---|
| **Personne** | Quelqu'un qui a participé à au moins un séjour. L'orga peut repartir de la liste des participants d'un séjour précédent | — | E01, E06 |
| **Séjour** | Un weekend ou des vacances du groupe | En préparation → date arrêtée → logement arrêté → en cours → terminé | Tous |
| **Participant** | Une personne d'un séjour : adulte, enfant ou bébé | Nom libre → nom réclamé (adultes seulement) | Tous |
| **Profil** | Ce qui suit une personne d'un séjour à l'autre : régime, catégorie, coefficients | — | E01, E04, E06 |
| **Foyer** | Des adultes liés (couple) et leurs enfants et bébés | — | E01, E02, E06 |
| **Orga** | Le rôle d'un adulte sur un séjour. Plusieurs par séjour, tous avec tous les droits | — | Tous |
| **Lien de séjour** | Le lien unique que l'orga partage pour un séjour | Actif → expiré | E01 |
| **Sondage** | Une question au groupe, avec une date butoir et une règle par défaut | Ouvert → clos → validé par l'orga | E02, E03 |
| **Bulletin** | La réponse d'un adulte à un sondage (INV-1) | Vide → rempli (par lui, son conjoint ou un orga) → complété par la règle par défaut | E02, E03 |
| **Option** | Un choix d'un sondage : une date candidate ou un logement | Proposée → retenue ou écartée | E02, E03 |
| **Com'** | Un message tout prêt, partagé par un orga vers WhatsApp ou Signal | Préparée → partagée | E02, E03 |
| **Présence** | Qui est là, quels jours | — | E04, E06, E07 |
| **Repas** | Un repas du séjour : convives, régimes, cuisinier | — | E04, E06, E07 |

```mermaid
erDiagram
  PERSONNE ||--|| PROFIL : porte
  PERSONNE ||--o{ PARTICIPANT : "participe comme"
  SEJOUR ||--o{ PARTICIPANT : compte
  FOYER ||--|{ PARTICIPANT : regroupe
  SEJOUR ||--|| LIEN_DE_SEJOUR : partage
  SEJOUR ||--o{ SONDAGE : pose
  SONDAGE ||--|{ OPTION : propose
  SONDAGE ||--o{ BULLETIN : recueille
  PARTICIPANT ||--o{ BULLETIN : "vote (adulte)"
  SEJOUR ||--o{ REPAS : planifie
  PARTICIPANT ||--o{ PRESENCE : indique
```

**Coutures.** coupain ne s'intègre à aucun de ces systèmes : tout passe par un geste de l'orga ou un lien.

| Système externe | Ce qui passe | Propriétaire de l'autre côté |
|---|---|---|
| WhatsApp, Signal | Les com' et le lien de séjour, envoyés par le partage du téléphone | Le groupe de chat du groupe |
| Sites de location | Le lien d'un logement, collé dans une option | Les sites, hors de coupain |
| Tricount ou équivalent | La répartition par foyer, saisie à la main | L'orga |
| Contrat de location | Rien : l'orga le gère hors de coupain | L'orga |

```mermaid
flowchart LR
  C[coupain] -- com' et lien de séjour --> W[WhatsApp / Signal]
  L[Sites de location] -- lien collé --> C
  C -- répartition par foyer, saisie à la main --> T[Tricount]
```

## Matrice des capacités
| ID | Capacité | Epics porteurs | OKRs servis |
|---|---|---|---|
| CAP-1 | **Participants et foyers** : saisie, catégories, couples liés, reprise d'un séjour précédent | E01 | OKR-1 |
| CAP-2 | **Accès par lien de séjour** : nom réclamé, appareil qui se souvient, lien de secours | E01 | OKR-3 |
| CAP-3 | **Sondages** : date butoir, bulletins, quorum, règle par défaut | E02, E03, E04 (un nouveau sondage pour les présences) | OKR-3, OKR-4 |
| CAP-4 | **Com' et relances** : messages prêts à partager vers WhatsApp ou Signal | E02, E03, E04 | OKR-2, OKR-3 |
| CAP-5 | **Comptages** : participants, foyers, chambres, convives, régimes | E02, E04 | OKR-2 |
| CAP-6 | **Logements candidats** : description, prix, lien, vote | E03 | OKR-4 |
| CAP-7 | **Présences et repas** : qui est là quand, cuisiniers | E04 | OKR-1, OKR-2 |
| CAP-8 | **Qui apporte quoi** | E05 | OKR-1 |
| CAP-9 | **Répartition des parts** | E06 | OKR-1 |
| CAP-10 | **Courses fusionnées** | E07 | OKR-1 |

## Carte des epics
Validée le 2026-12-19. Premier epic : E01.

**Calendrier.** E01 et E02 pour mi-janvier 2027, E03 pour début février : date et logement arrêtés fin février. Si le calendrier n'est pas tenu, la cible devient le séjour de décembre 2027.

**Ordre de construction.** E01 d'abord : sans participants ni lien, rien d'autre ne tourne. Puis E02, E03 et E04. E05 si le temps le permet.

### E01 : Foyers et accès sans compte
L'epic le plus incertain, selon l'utilisateur : lien unique, foyers et liaison des conjoints, reconnexion, com' de partage du lien. À creuser en premier à son inception.

Foyers, couples liés, profils persistants, liens personnels et régénération d'un lien perdu.

Saved for this epic:
- Décidé le 2026-12-19, remplace le lien personnel de la forge : un seul lien par séjour. L'orga n'a qu'un lien à envoyer, ensuite les personnes disent qui elles sont. Le lien expire à une date.
- Un nom ne peut être réclamé qu'une fois. Pour réclamer un nom déjà pris, il faut un orga ou le conjoint lié (à la place du compteur d'utilisations) : il envoie le lien personnel dans la conversation privée WhatsApp ou Signal, sans demande en attente dans coupain (ADR-1).
- Une fois qu'on a dit qui on est, l'appareil s'en souvient. On peut aussi recevoir un lien personnel pour revenir sur un autre appareil ou après la perte du cookie. Mécanisme tranché le 2026-12-19 : cookie de session posé par le serveur, lié à la Personne, et lien personnel réutilisable que l'orga peut régénérer ([ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md)).
- Ni mot de passe ni e-mail obligatoire.
- Usurpation acceptée : c'est un groupe d'amis, l'orga voit qui a réclamé quel nom et corrige. Aucun code de vérification.
- Un couple est lié par l'orga ou par eux-mêmes. Chacun répond pour l'autre et pour les enfants. L'orga peut toujours répondre à la place de quelqu'un.
- Le profil persiste d'un séjour à l'autre : régime alimentaire, parts.
- Six mois entre deux séjours : la régénération de lien est le parcours courant, à concevoir comme tel.
- L'orga saisit les participants : prénom ou surnom, adulte, enfant ou bébé, liens entre familles. Il peut en ajouter plus tard.
- L'orga peut repartir de la liste des participants d'un séjour précédent.
- Les coefficients de parts dépendent de la catégorie adulte, enfant ou bébé. (OQ-5)
- Seuls les adultes utilisent le lien.
- La personne qui prend un nom peut modifier la sélection de ses enfants et bébés. L'orga voit quand quelqu'un prend un nom.
- L'orga peut renvoyer le lien unique plus tard.

### E02 : Choisir la date
Sondage des dates, quorum et relances, validation de la date, estimation des participants et de la fourchette de chambres.

Saved for this epic:
- Sondage des dates à choix multiples, ouvert même si tout le monde ne s'est pas encore connecté. Réponses possibles : Dispo, Pas dispo, Pas encore sûr, Bof mais vraiment s'il faut. Chacun peut modifier ses choix plus tard.
- Résultats triés par nombre de réponses. Bonus : tri chronologique.
- L'orga voit qui n'a pas répondu (nombre et personnes) et peut relancer tout le groupe. Relance : message prêt (noms des retardataires et lien), partagé en un geste dans WhatsApp ou Signal. Construite ici, réutilisée ensuite.
- Quorum de 75 % des adultes (INV-2). Sous le seuil : com' insistante, 48 h de plus, puis règle par défaut.
- Règle par défaut configurable pour les non-réponses : présent, absent ou l'orga décide.
- L'orga valide la date à la date butoir.
- Après validation, coupain donne le nombre de participants, de foyers et une fourchette de chambres min–max (les célibataires peuvent partager une chambre). (OQ-4)
- Com' « date choisie, on cherche un logement de n à m chambres ».
- Tout le monde voit les infos des autres participants et leurs votes.

### E03 : Choisir le logement
Sondage des logements, descriptions et prix, votes, date butoir de vote et validation du logement retenu.

Saved for this epic:
- Logement : sondage sur plusieurs logements (même mécanique que les dates), puis champ lien une fois réservé.
- Un logement porte une mini description, un prix approximatif (total et par nuit) et son lien. Les gens votent dès le premier logement ajouté. Bonus : les invités ajoutent aussi des logements.
- L'orga fixe une date de fin de vote, annoncée par com'. À la date butoir, le logement le plus voté est retenu et l'orga le valide. Le contrat reste hors de coupain.
- Com' de fin de vote et com' du logement validé. Une com' à chaque ajout de logement reste à décider (OQ-6).

### E04 : Vivre le séjour
Présences par jour, convives et régimes par repas, attribution des cuisiniers.

Saved for this epic:
- Par repas : nombre de convives et régimes, calculés depuis les présences. Le cuisinier est attribué à l'avance.

### E05 : Qui apporte quoi
Liste partagée de ce que chacun apporte. Optionnelle : elle sort juste après E04 s'il reste du temps avant l'été.

### E06 : Parts
Répartition par foyer à saisir dans Tricount ou un outil similaire.

Saved for this epic:
- Par personne, un coefficient nuits et un coefficient repas dans {0 ; 0,5 ; 1}. L'orga les fixe, ou le conjoint lié pour son foyer. Ils sont stockés dans le profil et visibles de tous.

### E07 : Courses (v2)
Ingrédients saisis par chaque cuisinier, puis une liste de courses fusionnée.

## Décisions reportées et risques
| ID | Décision ou question | Qui tranche | Pour quand |
|---|---|---|---|
| OQ-1 | **Mémoire de l'identité** : comment l'appareil se souvient de qui on est (cookie, session, stockage local) et comment le lien personnel de secours est émis | Architecte, dans E01 | **Tranché le 2026-12-19** : [ADR-1](../decision-record-memoire-identite/decision-record-memoire-identite.md) |
| OQ-2 | **Site web seul** : peut-on garantir qu'aucune appli à installer n'est nécessaire (lié aux notifications, plus tard) ? Si oui, cela devient un invariant | Architecte | **Tranché le 2026-12-19** : oui, INV-6 ([ADR-2](../decision-record-site-web-seul/decision-record-site-web-seul.md)) |
| OQ-3 | **Hébergement** : simple, peu cher, pas de géant du web, hébergeur français bienvenu ; auto-hébergeable par d'autres groupes | Architecte | **Tranché le 2026-12-19** : alwaysdata, SQLite, Docker, AGPL-3.0 ([ADR-3](../decision-record-hebergement/decision-record-hebergement.md)) |
| OQ-4 | **Chambres** : la fourchette min–max remplace-t-elle le « avec qui je dors » de la forge, ou vient-elle avant ? | Utilisateur, à l'inception de E02 | Avant E02 |
| OQ-5 | **Coefficients par catégorie** : valeur par défaut selon adulte, enfant ou bébé, que l'orga peut changer ? | Utilisateur, à l'inception de E06 | Avant E06 |
| OQ-6 | **Com' à chaque ajout de logement** : utile, ou trop de messages dans le groupe ? | Utilisateur, à l'inception de E03 | Avant E03 |

**Risques sur l'ensemble.** Repris des points faibles de la forge, validés le 2026-12-19.

| Risque | Ce qu'on fait |
|---|---|
| **Calendrier serré** : environ quatre semaines, fêtes comprises, pour E01 et E02 | Livraison découpée (date mi-janvier, logement début février). Repli : séjour de décembre 2027 |
| **Adoption par les invités**, même dans le groupe : le sondage peut repartir dans WhatsApp | Lien unique, sans compte, com' partagées dans le groupe de chat existant |
| **Régimes et allergies non renseignés** : ils ne se devinent pas | Le profil doit être rempli au moins une fois. À traiter dans E01 et E04 |
| **Relances non automatiques** : l'orga appuie encore sur le bouton | Accepté en v1 : pas de notification |
| **Un seul constructeur**, qui travaille en full IA | Epics fins, ordre de construction fixé, premier epic petit |

```mermaid
gantt
  dateFormat YYYY-MM-DD
  title Calendrier visé
  section v1 « décider »
  E01 et E02, participants et date :a1, 2026-12-20, 2027-01-15
  E03, logement :a2, after a1, 2027-02-05
  Date et logement arrêtés :milestone, 2027-02-28, 0d
  section v1 « séjour »
  E04 et E05 avant l'été :2027-03-01, 2027-06-15
```
