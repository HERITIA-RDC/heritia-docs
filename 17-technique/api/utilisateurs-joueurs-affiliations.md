# Comptes Web, joueurs et affiliations institutionnelles

> Contrat métier transversal, établi le 3 décembre 2026 à partir des dépôts
> `heritia-web`, `heritia-admin`, `heritia-api` et `heritia-docs`.
> Les règles ci-dessous décrivent le comportement attendu. La section
> « État constaté » distingue explicitement ce qui existe déjà dans le code.

## Périmètre et autorités

`heritia-web` présente l'inscription, le tableau de bord et les échanges du
joueur. `heritia-admin` présente les comptes et les actions autorisés aux
administrateurs. Seule `heritia-api` authentifie les acteurs, décide des droits,
crée les affiliations, traite les vérifications et écrit les données
opérationnelles dans PostgreSQL. `heritia-docs` conserve ce contrat et le
contenu éditorial ; son `PlayerProfile` de gameplay, identifié par
`externalUserId`, ne remplace ni le compte `User` de l'API ni une affiliation.

Les comptes d'institution, de professionnel et d'administrateur continuent
d'être inscrits dans HERITIA Admin. Leur `AdminAffiliation` concerne les
professionnels administratifs : elle ne doit pas être réutilisée pour les
élèves ou les étudiants.

## Identité, mode et affiliation

| Situation | Profil Web | Mode | Institution enregistrée | Accès général |
| --- | --- | --- | --- | --- |
| Utilisateur indépendant | `independent` | `EXPLORER` | Aucune | Compte actif après OTP ; contenu public et profil |
| Joueur indépendant | `independent` | `PLAYER` | Aucune | Jeu et progression, sans ressources privées institutionnelles |
| Élève | `pupil` | `PLAYER` | Facultative à l'inscription | Jeu ; accès institutionnel selon affiliation et droits |
| Étudiant | `student` | `PLAYER` | Facultative à l'inscription | Même règle que l'élève |

L'activation du mode joueur conserve l'identifiant du compte, les sessions,
les contenus enregistrés et toute progression antérieure. Elle est idempotente.
Le rattachement ultérieur d'un indépendant n'ouvre pas un deuxième compte.
Une institution saisie librement est une déclaration, jamais une institution
approuvée créée automatiquement.

Les dimensions suivantes sont indépendantes : `profileType`, état du compte,
vérification de l'e-mail, `playerMode`, affiliation, examen des justificatifs,
permissions et progression. Le rôle `LEARNER` ne suffit pas à déduire le type
de profil ou l'état de la vérification documentaire.

## États et responsabilités

Les noms suivants sont ceux du contrat Web actuel. L'API doit les aligner sur
ses conventions persistantes avant exposition ; son `UserStatus` actuel vaut
`ACTIVE`, `SUSPENDED` ou `DELETED`, tandis que le contrat Web emploie
`DISABLED` pour le dernier état. Une correspondance explicite est donc
nécessaire.

| Dimension | États du contrat | Responsable | Conséquence principale |
| --- | --- | --- | --- |
| Compte | `ACTIVE`, `SUSPENDED`, `DISABLED` | API ; administrateur habilité pour suspension | Une suspension bloque les actions protégées |
| E-mail | `UNVERIFIED`, `VERIFIED` | API après OTP valide | L'OTP ne vérifie pas les justificatifs |
| Mode | `EXPLORER`, `PLAYER` | Inscription ou choix explicite de l'indépendant | Débloque les fonctions de jeu |
| Affiliation | `NONE`, `DECLARED`, `VERIFIED`, `REVOKED` | API à la création ; institution pour validation ; HERITIA en exception | `DECLARED` suffit à la visibilité administrative, pas aux ressources privées |
| Documents | `NOT_REQUIRED`, `PENDING_REVIEW`, `VERIFIED`, `REVISION_REQUIRED`, `REJECTED` | Institution ; HERITIA en exception contrôlée | Décision et motif visibles avec historique |

Transitions attendues : `NONE → DECLARED → VERIFIED` pour une institution
enregistrée ; `DECLARED → REVOKED` si le rattachement est faux ; après
correction contrôlée, une nouvelle déclaration peut être soumise. Un
établissement libre conserve son nom et sa ville déclarés, avec un marqueur
`registeredInstitution = false`, jusqu'au rapprochement avec un identifiant
institutionnel vérifié. Les justificatifs passent de `PENDING_REVIEW` à
`VERIFIED`, `REVISION_REQUIRED` ou `REJECTED` par une décision journalisée ;
un document remplacé revient en revue. Aucun statut d'attente ne doit exister
sans motif, responsable et action de sortie.

L'API active le compte indépendant lorsque les conditions d'inscription et
l'OTP sont satisfaits. L'institution voit l'élève ou l'étudiant affilié dès
la création définitive du compte, y compris avant l'examen des pièces. Un
administrateur HERITIA habilité peut traiter un litige ou un cas sans
institution responsable, avec justification et audit.

## Inscription et rattachement

1. Le Web collecte le profil, l'identité, les informations scolaires et les
   justificatifs requis. Le choix d'une institution existante transmet son
   véritable identifiant, jamais son seul libellé.
2. L'API valide l'institution et le profil, enregistre une demande temporaire,
   transmet un OTP et ne crée le compte définitif qu'après OTP valide.
3. Une transaction crée ou complète `User`, `Profile`, les identifiants, le
   profil joueur, la progression initiale et, le cas échéant, l'affiliation
   `DECLARED` et les métadonnées des pièces. Elle ne certifie aucune pièce.
4. L'API produit un événement d'affiliation, rend le joueur visible dans la
   liste de l'institution et crée une notification persistante pour les
   administrateurs concernés. Les statistiques sont recalculées depuis les
   mêmes relations que la liste.
5. Un établissement absent de l'annuaire est conservé comme déclaration
   libre. Le joueur accède au tableau de bord et au jeu ; HERITIA peut
   rapprocher la déclaration d'une institution arrivée plus tard, après
   vérification, sans recréer le compte.

Le rapprochement doit comparer l'identité de l'établissement et demander une
validation humaine avant de poser la clé étrangère. Le joueur doit également
pouvoir sélectionner ultérieurement l'établissement officiel. Quitter ou
changer d'institution modifie la relation et les droits, jamais l'identité ni
l'historique de jeu.

## Relations et contraintes de persistance

Dans la base opérationnelle de `heritia-api`, une affiliation joueur doit
référencer `User.id` et, lorsque l'établissement est enregistré,
`AdminInstitution.id`. Elle porte au minimum la date de déclaration, la date
de validation éventuelle, son état, le profil scolaire, la classe ou le
niveau, le matricule si requis, et une référence vers la décision et son
responsable. Le nom libre d'un établissement reste nullable et distinct de
la clé étrangère. Les pièces privées sont liées au joueur et à leur examen,
avec un historique de décisions. Une contrainte ou une transaction doit
empêcher deux affiliations actives contradictoires pour un même joueur dans
le même périmètre. Les index de lecture doivent couvrir institution + état et
joueur + état. La suppression d'un établissement ne doit pas effacer les
comptes ou l'historique.

Le schéma `17-technique/database/prisma/schema.prisma` contient déjà les
modèles de quiz `PlayerProfile`, `QuizAttempt`, `ProgressionEvent` et
`PlayerAchievement`. Leur `externalUserId` permet de relier la progression à
une identité externe sans y copier l'e-mail. Les statistiques institutionnelles
doivent joindre la progression autorisée au compte et à son affiliation via
des services de l'API, sans déplacer les données d'identité vers le corpus
éditorial.

## Contrat des interfaces et routes

Toutes les routes sont préfixées par `/api/v1`. Les routes « attendues »
ci-dessous sont déjà appelées par le Web ou nécessaires au parcours, mais ne
sont pas garanties par l'API actuelle.

| Route | Usage | État constaté dans `heritia-api` |
| --- | --- | --- |
| `GET /admin-access/institutions?query=` | Annuaire des institutions vérifiées | Présente |
| `POST /auth/register` | Inscription simple e-mail/mot de passe | Présente, sans profil joueur ni affiliation |
| `POST /auth/verify-email` | Vérification par jeton | Présente, mais distincte du défi OTP Web |
| `POST /auth/registrations`, `POST /auth/registrations/{id}/verify` | Demande d'inscription et OTP Web | Absentes du routeur monté |
| `GET /players/me` | États et statistiques du joueur | Absente du routeur monté |
| `POST /players/me/player-mode` | Activation idempotente | Absente du routeur monté |
| `POST /players/me/affiliations` | Rattachement ultérieur avec pièces | Absente du routeur monté |
| `GET /players/me/institution` | Espace et ressources autorisées | Absente du routeur monté |
| `GET /players/me/notifications`, `PATCH /players/me/notifications/{id}`, `POST /players/me/notifications/mark-all` | Boîte, lecture et compteur du joueur | Absentes du routeur monté |
| `GET/POST /players/me/messages`, `POST /players/me/messages/{id}/read` | Conversations et lecture du joueur | Absentes du routeur monté |
| `GET /admin/players` | Joueurs du périmètre institutionnel | Présente, fondée sur des enregistrements `players` génériques |
| `GET /admin/users` | Vue des utilisateurs | Présente, sans distinction des profils Web |
| `GET/POST /admin/messages`, `GET /admin/notifications` | Échanges administratifs | Présentes, sans contrat joueur de bout en bout établi |

Le Web appelle aussi le renvoi d'OTP, OAuth Google/Apple, la récupération de
mot de passe par OTP, la lecture et l'envoi de messages, la lecture des
notifications et l'espace institutionnel. Leurs signatures détaillées
figurent dans `heritia-web/src/shared/auth/player-api.ts`. Une route absente
ne doit pas être simulée par le frontend. La liste Admin doit interroger les
affiliations normalisées, y compris `DECLARED`, avec un filtre dérivé de la
session administrative. Sa fiche joueur doit exposer seulement les champs
nécessaires, les pièces autorisées, l'état de revue et la progression permise.

## Communications et événements métier

Réutiliser le service de messages et de notifications de l'API. Un message
possède un `threadId` stable, des participants contrôlés côté serveur, un
état de lecture par destinataire et un historique conservé après reconnexion.
Une réponse garde le même fil. Pour les mineurs, les échanges sont
institutionnels, traçables et limités aux administrateurs habilités. L'API
vérifie l'affiliation et l'autorisation à chaque lecture et à chaque envoi ;
un `institutionId` ou `recipientId` transmis par le client n'accorde aucun
droit.

Événements à produire une seule fois par mutation, avec identifiant
d'idempotence : `PlayerRegistered`, `PlayerModeActivated`,
`AffiliationDeclared`, `AffiliationVerified`, `AffiliationRevoked`,
`DocumentReviewRequested`, `DocumentReviewed`, `InstitutionMessageSent`,
`ActivityCompleted`. Ils alimentent notification et audit ; les compteurs
restent dérivés des données persistées pour éviter une divergence en cas de
rejeu. Le canal temps réel, s'il est disponible, invalide les vues mais ne
constitue pas la seule source de vérité.

## Permissions et visibilité

L'administrateur institutionnel lit les joueurs de son établissement dès
`DECLARED`, examine leurs pièces et peut demander une correction, confirmer
ou révoquer l'affiliation selon ses permissions. Les ressources privées ne
sont diffusées au joueur qu'après les vérifications exigées par la ressource.
Les contenus publics et le jeu général suivent leurs règles ordinaires. Un
administrateur central voit la vue globale et peut intervenir sur un dossier
exceptionnel selon une permission dédiée et avec audit. Le joueur ne peut
ni s'attribuer un rôle, ni vérifier ses propres pièces, ni écrire ses scores
ou ses permissions. Les décisions doivent être validées par l'API, jamais
par le seul affichage du Web ou d'Admin.

## Règles de calcul des statistiques

| Indicateur | Calcul attendu |
| --- | --- |
| Utilisateurs totaux | Nombre de comptes Web distincts actifs ou suspendus selon le filtre demandé ; aucun double comptage après activation du mode joueur |
| Joueurs indépendants | Comptes `independent` en mode `PLAYER` sans affiliation active |
| Joueurs institutionnels | Comptes `PLAYER` avec affiliation active vers une institution enregistrée |
| Joueurs à vérifier d'une institution | Affiliations `DECLARED` vers cette institution, y compris avec pièces en attente |
| Joueurs vérifiés d'une institution | Affiliations `VERIFIED` vers cette institution |
| Joueurs sans établissement enregistré | Profils institutionnels avec déclaration libre et sans clé institutionnelle |
| Progression | Tentatives, événements d'XP et badges réellement persistés, filtrés par joueur et périmètre autorisé |

Les statistiques personnelles sans activité valent zéro. Une erreur de
chargement reste un état d'erreur, pas un zéro. Toutes les cartes et listes
d'une institution utilisent le même prédicat d'affiliation active. Les
résultats pédagogiques ne sont attribués à une institution que selon une
règle temporelle explicite : affiliation active au moment de l'activité, ou
autre convention décidée et appliquée uniformément par l'API.

## Reprise des comptes existants

Avant toute migration, sauvegarder la base concernée et inventorier par
identifiant : comptes Web, rôles, état de l'e-mail, établissements déclarés,
affiliations, pièces, sessions, messages et progression. Sur une copie
appropriée, détecter les comptes `LEARNER` sans profil joueur, les élèves et
étudiants sans relation institutionnelle malgré un identifiant choisi, les
établissements libres, les pièces sans responsable et les comptes affichés
« en attente » uniquement à cause d'une autre dimension. Corriger par lots
idempotents, avec journal avant/après et contrôle des ambiguïtés. Ne jamais
deviner l'institution à partir d'un nom seul, ni approuver une pièce non lue.
Vérifier ensuite les listes et compteurs Admin, les droits d'accès et la
persistance après reconnexion. Aucune procédure de ce document n'autorise
une réinitialisation de la base réelle.

## État constaté et validation requise

Constat statique au 3 décembre 2026, sans accès aux données PostgreSQL ni
preuve d'un parcours visuel complet :

- `heritia-web` définit déjà les états, l'écran de mode joueur et les appels
  aux routes joueur. Avec `VITE_HERITIA_PLAYER_AUTH_PATH=/auth`, il emploie
  l'inscription « instant » via `/auth/register` ; la branche OTP dépend
  d'un autre chemin de route.
- `heritia-api/prisma/schema.prisma` contient `User`, `Profile`,
  `AdminInstitution` et l'affiliation des professionnels administratifs, mais
  aucun modèle d'affiliation joueur. `POST /auth/register` ne reçoit que
  e-mail, nom d'utilisateur, mot de passe et nom affiché ; il crée le compte
  et un jeton de vérification, sans envoi d'e-mail implémenté dans ce service.
- `heritia-api/src/app.ts` ne monte pas de routeur `/players`. La route
  `/admin/players` lit le domaine générique `players` et `/admin/users`
  réduit la vérification à `emailVerified`, ce qui explique structurellement
  les écarts d'affichage et le statut générique observables dans le code.
- `heritia-admin` consomme `/admin/players` et calcule certaines cartes depuis
  la liste reçue. La communication Admin existante utilise des enregistrements
  administratifs ; la liaison avec les conversations Web reste à construire
  et à vérifier.

Ces constats ne prouvent ni l'état des comptes réels ni le fonctionnement des
interfaces déployées. Après intégration des dépôts, exécuter les scénarios
visuels du prompt : élève de l'École Gardien de la Mémoire Congolaise,
vérification institutionnelle, échanges dans les deux sens, indépendant,
activation du mode joueur, établissement absent de l'annuaire, vue centrale,
publication et progression. Pour chaque scénario, relever requêtes réseau,
écritures PostgreSQL, compteurs, refus interinstitutions, actualisation et
reconnexion. N'indiquer « validé » qu'après observation réelle.
