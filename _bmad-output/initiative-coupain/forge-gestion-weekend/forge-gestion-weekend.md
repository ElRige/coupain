---
idea: "Appli / site web d'organisation des séjours de mon groupe (weekends, vacances) : dates, foyers, logement, chambres, repas, qui apporte quoi, relances, parts"
goal: "Tester si l'idée tient"
status: hardened
---

## Locked
- Promesse : « l'appli fait le travail de l'organisateur et répartit la charge » (compter chambres/convives/régimes, préparer les relances, attribuer les repas) ; le tout-en-un est une conséquence, pas l'argument
- Ambition : pour mon groupe récurrent (amis / famille, 2 séjours/an : semaine d'été + weekend début décembre), open source, pas de vente ; un produit grand public serait un nouveau chantier
- Critère de réussite : le groupe abandonne le gros Excel ; l'orga ne compte et ne rédige plus les relances
- Pas de chat : uniquement des sondages / réponses rapides (le chat enterre l'info)
- Foyers : les enfants ne répondent jamais ; un couple est lié (par l'orga ou eux-mêmes), chacun répond pour l'autre et les enfants ; l'orga peut toujours répondre à la place de quelqu'un
- Non-réponse à l'échéance : paramètre OUI auto / NON auto / l'orga décide
- Profil persistant d'un séjour à l'autre (régime alimentaire, parts…)
- Chambres : chacun indique avec qui il dort, l'appli compte
- Accès sans compte : lien personnel à usage unique qui expire → session longue sur l'appareil → l'orga ou le conjoint lié régénère un lien en cas de perte ; ni mot de passe ni e-mail obligatoire
- Le site web doit suffire : aucune appli obligatoire à installer pour répondre
- Relances : message prêt (noms des retardataires + lien) partagé en un geste dans WhatsApp / Signal ; compromis assumé sur « automatique »
- Logement : sondage sur x logements (même mécanique que les dates), puis champ lien une fois réservé
- Repas : par repas, nombre de convives + régimes (calculés depuis les présences) ; attribution du cuisinier à l'avance
- Parts (finances) : par personne, un coefficient nuits et un coefficient repas ∈ {0, 0,5, 1}, fixés par l'orga (ou le conjoint lié pour son foyer), stockés dans le profil, visibles de tous ; l'appli sort la répartition par foyer à saisir dans Tricount & co
- v1 « décider », utilisable courant janvier 2027 (choix date + logement de l'été fin février au plus tard) : foyers, liens, sondage dates → chambres → sondage logement, relances
- v1 « séjour », avant l'été 2027 : qui est là quand, convives + régimes par repas, qui cuisine, liste partagée « qui apporte quoi »
- Ensuite : répartition des parts · v2 ingrédients saisis par cuisinier → liste de courses fusionnée · plus tard : restes (étape 15), web push

## Rejected
- Pitch « remplacer 5 applis » : WhatsApp reste ; obligerait à égaler chaque spécialiste avant toute valeur
- Concevoir pour un produit grand public : rien de validé au-delà de mon groupe
- Passkeys obligatoires : frein pour ceux qui répondent déjà le moins
- Recettes chiffrées automatiques : trop lourd ; la vraie douleur est convives + régimes
- Refaire Tricount : seule la clé de répartition est propre à l'appli

## Weak points
- Calendrier : ~4 semaines (fêtes comprises) pour la partie « décider » ; si le sondage des dates part dans WhatsApp, l'habitude se prend ailleurs
- 6 mois entre deux séjours : téléphones changés, cookies perdus → la régénération de lien est le parcours courant, à concevoir comme tel
- Allergies / régimes ne se devinent pas : le profil doit être rempli au moins une fois
- Relances non automatiques : l'orga appuie encore sur le bouton
- Beaucoup d'applis de voyage de groupe (Trippl, Trip Pilot…), aucune dominante : l'adoption par les invités reste le vrai risque, même dans mon groupe

## À trancher en aval (PM / Architecte)
- Forme de l'appli : site web seul, PWA installable, ou appli native en complément (jamais obligatoire) ? Lié aux notifications : le web push existe sans store, mais sur iPhone il exige l'ajout à l'écran d'accueil et passe par Apple / Google
- Hébergement et architecture serveur. Souhaits de l'utilisateur (si possible) : pas de serveur complexe à administrer, pas de géants du web, un hébergeur français simple et peu cher convient. Pistes évoquées, non décidées : serveur simple (binaire unique + base fichier), auto-hébergeable par d'autres groupes. Argument soulevé contre le sans-serveur pur (pair-à-pair) : les relances doivent partir quand les téléphones dorment, et le lien à usage unique demande une autorité centrale
