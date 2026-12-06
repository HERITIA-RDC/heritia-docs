# Rapport d'audit et de stabilisation HERITIA

Date : 5 décembre 2026. Statut : **API reconstruite et parcours d'authentification API vérifiés ; validation opérationnelle finale en attente**.

## Pourquoi HERITIA pouvait redevenir instable après des tests réussis

Plusieurs défauts indépendants se cumulaient. Le client Web appelait par défaut la route de connexion Admin et les deux frontends locaux visaient un port différent de celui configuré pour l'API. Même si un test mocké validait la connexion, il ne reproduisait pas ce contrat réel. Après 15 minutes, Web ne renouvelait pas les jetons expirés pendant les requêtes ordinaires. L'API dépendait au démarrage de la base documentaire, ce qui étendait une panne de contenu aux connexions. Une erreur d'une connexion PostgreSQL inactive pouvait terminer le processus Node faute d'écouteur `pool.error`. Enfin, le contrôle Docker `/health` ne distinguait pas le processus vivant d'une API réellement prête avec sa base principale.

Ces conclusions sont fondées sur les routes, variables d'environnement et chemins de code observés. Nous ne disposons pas de journaux de production permettant d'attribuer chaque indisponibilité historique à l'un de ces défauts. Les tests précédents utilisaient des mocks qui acceptaient `/auth/login` pour un joueur, et ne mesuraient ni la rotation prolongée des sessions, ni une panne de dépendance sur l'environnement réel.

## Architecture avant et après

| Aspect | Avant | Après cette intervention |
|---|---|---|
| Connexion joueur Web | `/auth/login` par défaut | `/player-auth/login` par défaut, aligné sur l'API |
| URL locale des frontends | port 3002 | port 3001, aligné sur `PORT=3001` |
| Expiration du jeton Web | renouvellement au seul rechargement | renouvellement partagé sur 401, rotation et une nouvelle tentative |
| Timeout Web | aucun délai général | 15 s standard, 60 s multipart |
| Démarrage API | bases API et Docs obligatoires | base API obligatoire ; Docs isolée pour ses routes |
| Pool API | `error` non écouté | erreur de connexion inactive journalisée |
| Disponibilité | `/health` comme santé Docker | `/health` pour processus, `/ready` avec requête DB pour Docker |
| Erreurs DB API | panne connue rendue comme 500 | 503 contrôlé avec code technique corrélé |
| Journaux HTTP | format Morgan avec URL brute | JSON avec route modèle, statut, durée et `X-Request-ID` |

Aucune migration ni suppression de données n'a été effectuée. Les modèles, contenus, comptes et interfaces ont été conservés. Les fichiers de configuration locale ignorés par Git ont été alignés pour la session de développement ; les exemples versionnés et le code portent les conventions nécessaires pour les autres environnements.

## Vérifications effectuées

| Dépôt | Tests | Lint | Build |
|---|---:|---|---|
| `heritia-api` | 25/25 | Réussi | Réussi, inclus dans `npm test` |
| `heritia-web` | 52/52 | Réussi | Réussi |
| `heritia-admin` | 13/13 | Réussi | Réussi |

Le test Web vérifie explicitement deux requêtes simultanées expirées et un seul renouvellement. Un autre vérifie que le timeout ne supprime pas le jeton de session. Le test API vérifie la réponse 503 pour `P1001`, l'identifiant de corrélation et l'absence de query string sensible dans le journal. La sonde autonome a été testée contre un serveur local simulé : elle a traversé une expiration et n'a écrit aucun secret dans son rapport.

L'accès à Docker Desktop a ensuite été rétabli. L'image API en cours datait du 24 novembre : `/ready` et `/api/v1/player-auth/me` répondaient 404, malgré leur présence dans le code actuel. Les 18 migrations de la base API étaient déjà appliquées. Seul le conteneur API a été reconstruit et remplacé, sans recréer les bases ni supprimer de volume. Le nouveau conteneur est `running healthy`, sans redémarrage ; `/health` et `/ready` répondent 200, et les routes protégées `/player-auth/me` et `/auth/me` répondent 401 sans jeton, comme prévu.

Le compte élève de test a réussi la connexion, la lecture de `/player-auth/me`, le renouvellement du jeton, la nouvelle lecture et la déconnexion : cinq réponses 200. Le profil personnel `/players/me/profile` a aussi répondu 200. Une première sonde réelle a produit trois échantillons sans échec. La sonde complète de 24 heures, couvrant le compte élève et le super administrateur, a été relancée sur l'image finale le 5 décembre 2026 à 19:20 UTC ; son résultat reste à mesurer dans `heritia-api/output/reliability-24h-20261205-final.jsonl`. Son premier échantillon donne 200 sur `/health`, `/ready` et les deux connexions. La reconstruction Docker a brièvement saturé la mémoire virtuelle de l'hôte Windows, empêchant même le lancement de PowerShell. Un build ultérieur a perdu la connexion RPC pendant l'export de l'image ; le moteur a récupéré, l'image construite était présente et a été activée avec succès. Ces incidents d'infrastructure restent dans l'analyse.

Un premier essai Admin renvoyait `401 INVALID_CREDENTIALS` parce que le script de vérification lisait littéralement les guillemets de `.env.bootstrap`. La lecture a été corrigée avec le parseur dotenv. Une comparaison bcrypt en lecture seule a confirmé les deux comptes actifs et leurs mots de passe locaux, puis chaque compte a réussi connexion, lecture de `/auth/me`, renouvellement, nouvelle lecture et déconnexion. Le compte École de test a aussi réussi ce parcours. Après le déploiement final, les quatre comptes ont donné 21 réponses HTTP 200 et les quatre rôles attendus ont été confirmés. Aucun compte ni mot de passe en base n'a été modifié.

Une coupure contrôlée de PostgreSQL Docs a d'abord révélé que la construction de l'identité joueur appelait `playerOverview` et, indirectement, les statistiques stockées dans Docs : la connexion joueur rendait 503, tandis que l'Admin continuait de fonctionner. L'identité joueur utilise désormais directement les données d'affiliation de la base API. Après reconstruction de l'image, la même coupure donne 503 pour `/content/contributions`, mais 200 pour `/ready` et les quinze vérifications de connexion et de session des trois comptes. La base Docs a été redémarrée et retrouvée saine.

Une coupure contrôlée séparée de PostgreSQL API a donné `/health` 200 et `/ready` 503, avec le processus API toujours actif et zéro redémarrage. Après retour de la base, `/ready` et les quinze vérifications d'authentification sont revenus à 200. Les trois conteneurs API et PostgreSQL sont ensuite `running healthy`, sans redémarrage.

Une mesure ponctuelle avec 1, 5, 10 et 20 lectures simultanées a donné zéro erreur sur `/player-auth/me`, `/players/me` et `/auth/me`. À 20 requêtes, les p95 locaux étaient de 141 ms, 133 ms et 70 ms. Cette mesure utilise une session par rôle et ne représente pas une charge prolongée avec utilisateurs distincts.

L'audit npm signalait quatre vulnérabilités dans l'arbre des dépendances de production, dont une critique, via `effect` 3.20.0 et `cross-spawn` 7.0.6. Des résolutions ciblées vers `effect` 3.22.1 et `cross-spawn` 7.1.1, versions corrigées selon les avis [Effect](https://github.com/advisories/GHSA-7589-6fvf-x4pw) et [cross-spawn](https://github.com/advisories/GHSA-w3gc-668g-rf8f), ont été appliquées au package et au lockfile. `npm audit --omit=dev` puis `npm prune --omit=dev` dans le build Docker indiquent zéro vulnérabilité de production ; build, lint et 25 tests API passent. Neuf avis modérés demeurent dans les dépendances complètes de développement.

## Limites et conditions avant lancement

- Les parcours dans les véritables interfaces Web et Admin n'ont pas été exécutés ici : l'hôte de contrôle du navigateur est indisponible dans cette session. Les parcours API des quatre comptes élève, école, administrateur et super administrateur sont validés.
- Les 18 migrations API sont appliquées ; les index, les transactions bloquées et les limites PostgreSQL n'ont pas encore été mesurés.
- La reprise après panne des deux bases est vérifiée localement ; le comportement multi navigateur, les opérations de publication/affiliation/message et l'isolation du Gardien restent à tester.
- Aucun test de charge prolongée, de 30 minutes, 2 heures, 6 heures ou d'observation 48 à 72 heures n'a encore été terminé. Une sonde de 24 heures est en cours ; ses commandes et critères sont dans [validation.md](validation.md).
- Les workflows GitHub ont été préparés mais leur exécution distante n'a pas été observée. Le réseau Docker externe `heritia-content` reste un préalable au Compose API.
- L'objectif de disponibilité 99,9 % doit être mesuré sur une période de production pertinente ; il n'est pas acquis par ces tests locaux.

La décision de lancement reste **en attente** des preuves opérationnelles listées dans [validation.md](validation.md). Le registre [incidents.md](incidents.md) conserve les défauts corrigés et les risques ouverts ; [exploitation.md](exploitation.md) décrit le diagnostic et la reprise sans assistance de l'IA.
