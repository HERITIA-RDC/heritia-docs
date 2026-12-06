# Architecture d'échange

## Composants

| Composant | Responsabilité | Écrit dans |
|---|---|---|
| `heritia-docs` | recherche, provenance et lots documentaires versionnés | Git |
| HERITIA Admin | interface les brouillons, workflows, expéditions et opérations de gouvernance | via `heritia-api`, jamais directement |
| `heritia-api` | valide les requêtes, applique permissions et transactions, journalise les mutations | PostgreSQL via Prisma |
| service d'ingestion | valide les lots Git et les transforme en révisions | PostgreSQL |
| HERITIA Knowledge API | expose des lectures stables et citées | aucune donnée éditoriale |
| HERITIA Web | affiche fiches, parcours, cartes et sources | cache applicatif éventuel |
| Gardien de la Mémoire | récupère un contexte autorisé, répond avec citations et incertitudes | journaux séparés, pas le corpus |
| service Gameplay | corrige les quiz et calcule XP, maîtrise et badges | tables joueur et progression |

## Flux de publication

1. Un lot Git ou une saisie Admin crée une révision `DRAFT`.
2. Le validateur vérifie identifiants, statuts, relations, citations et contrat de quiz.
3. La révision passe par soumission, revue et approbation.
4. Le publieur assigne la révision approuvée à un ou plusieurs canaux.
5. Une transaction matérialise les nœuds, affirmations, sources, quiz et relations par `externalId`.
6. Les caches sont invalidés par version de contenu.

Une ingestion échouée ne publie pas un lot partiel.

### Deux plans de données

- le plan éditorial contient les révisions Admin, sources, affirmations, quiz et snapshots publiés ;
- le plan joueur contient profils pseudonymes, tentatives, réponses, événements d'XP, maîtrise et badges.

Une nouvelle ingestion éditoriale ne supprime ni ne réinitialise la progression. Une tentative conserve `quizVersion` afin qu'une modification ultérieure du quiz ne réécrive pas le passé du joueur.

## Accès des consommateurs

### HERITIA Web

Utilise `/v1/subjects`, `/v1/subjects/{slug}`, `/v1/search` et le voisinage du graphe. L'affichage public ne demande par défaut que les contenus `VERIFIED` ou `CONTESTED`. Une controverse reste visible comme telle.

### Gardien de la Mémoire

Envoie la question et le contexte de navigation à `/v1/guardian/context`. La réponse du service contient :

- affirmations atomiques autorisées ;
- citations et localisations ;
- niveau de confiance ;
- contradictions pertinentes ;
- instructions de prudence propres au sujet.
- règles de présentation publiées : ordre des blocs, visibilité des sources, confiance, contradictions et message de repli.

Le modèle de langage ne reçoit pas par défaut les brouillons, les contenus rejetés, les notes IA servant de piste ni les actifs sans droits établis.

### HERITIA Admin

Admin travaille sur `EditorialItem` et `ContentRevision`. Une révision est immuable après soumission ; une correction produit une version suivante. `PublicationTarget` indique quelle révision alimente `WEB`, `GUARDIAN`, `GAMEPLAY` ou `ADMIN_PREVIEW`. `AdminAuditEvent` conserve les actions sensibles.

L’intégration opérationnelle écrit désormais directement les contributions,
expéditions et autres ressources publiables dans `EditorialItem`,
`ContentRevision`, `EditorialReview`, `PublicationTarget` et
`AdminAuditEvent`. `heritia-api` reste l’unique serveur REST et la lecture
publique ne suit que les cibles du canal `WEB`. Le fonctionnement effectif est
décrit dans [`api/central-content-integration.md`](./api/central-content-integration.md).

### Quiz et joueurs

Le client reçoit les questions sans `isCorrect`. Le serveur ouvre une `QuizAttempt`, enregistre les réponses, corrige contre la version figée et émet des `ProgressionEvent` idempotents. Le profil ne conserve qu'un identifiant utilisateur externe pseudonyme ; les données d'identité restent chez le fournisseur d'authentification.

## Sécurité

- API publique : lecture, limitation de débit, cache et CORS restreint ;
- API du Gardien : jeton de service à audience dédiée ;
- API Admin : rôles `author`, `reviewer`, `publisher` et journal d'audit ;
- API Gameplay : identité joueur, correction côté serveur et clé d'idempotence ;
- ingestion : identité de déploiement distincte, accès réseau privé et rôle SQL en écriture ;
- secrets : variables d'environnement ou gestionnaire de secrets, jamais Git ;
- réponses : aucune fuite de chemin local, de hash interne non nécessaire ou de texte source protégé en masse.

## Versionnement

- version de protocole HTTP dans l'URL (`/v1`) ;
- version du contenu via `sourceRevision` (commit Git) et `publishedAt` ;
- curseurs opaques pour pagination ;
- compatibilité additive dans une version majeure ;
- dépréciation annoncée avant retrait.

## Recherche

La recherche combine :

1. filtres structurés PostgreSQL (type, période, lieu, statut) ;
2. recherche textuelle ;
3. recherche vectorielle optionnelle sur les seuls contenus autorisés.

Un score vectoriel ne modifie jamais le statut de vérification. Le classement final favorise les contenus vérifiés et diversifie les sources.

