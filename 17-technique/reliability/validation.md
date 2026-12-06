# Plan et état de validation

État arrêté le 5 décembre 2026. Les tests CI ne remplacent pas une preuve de stabilité en production.

| Contrôle | Résultat observé | Limite |
|---|---|---|
| API `npm test` | 25/25 réussis | Contrats, journalisation, classification 503 et sonde simulée, sans base réelle |
| API `npm run build`, `npm run lint` | Réussis | Ne vérifient pas le déploiement |
| Web `npm test`, `npm run build`, `npm run lint` | 52/52, build et lint réussis | Mocks HTTP ; aucun navigateur connecté à l'API réelle |
| Admin `npm test`, `npm run build`, `npm run lint` | 13/13, build et lint réussis | Mocks HTTP |
| Sonde `reliability-monitor.mjs` | Première sonde réelle 3/3 ; sonde 24 h sur image finale lancée le 5 décembre à 19:20 UTC | Résultat final en attente dans `output/reliability-24h-20261205-final.jsonl` |
| PostgreSQL, authentification réelle, pannes contrôlées | 18 migrations appliquées ; 15/15 contrôles des trois comptes pendant panne Docs ; après déploiement final, 21 réponses HTTP 200 et 4 rôles conformes pour les quatre comptes ; `/ready` 503 puis 200 pendant coupure API DB | Essais locaux ; pas de preuve de disponibilité longue |
| Audit npm de production | 0 vulnérabilité après résolutions ciblées ; image Docker `npm prune --omit=dev` : 0 | Neuf avis modérés demeurent dans l'arbre complet de développement |
| Concurrence ponctuelle API | 1, 5, 10 et 20 requêtes parallèles sur trois routes : 0 échec ; p95 à 20 de 141 ms, 133 ms et 70 ms | Mesure locale courte avec une session par rôle, sans utilisateurs distincts ni tenue en charge |
| Navigateurs, charge prolongée, endurance complète | Non terminés | Accès navigateur de cette session indisponible ; autres mesures à réaliser |

Les workflows CI ajoutés dans API et Web exécutent lint, tests et build (le build API est inclus dans `npm test`). Le workflow Admin existant exécute désormais aussi `npm test`. Leur exécution sur GitHub reste à constater après publication des branches ; aucun succès CI distant n'est revendiqué ici.

La commande `node scripts/reliability-live-smoke.mjs` vérifie les quatre comptes locaux : connexion, rôle, lecture du profil, renouvellement, nouvelle lecture et déconnexion, avec une lecture supplémentaire du profil personnel élève. Trois comptes ont réussi 15/15 réponses HTTP pendant l'arrêt de PostgreSQL Docs après correction ; après le déploiement final, les quatre comptes ont obtenu 21/21 réponses HTTP 200 et 4/4 rôles conformes. La commande `node scripts/reliability-concurrency.mjs` mesure les trois routes de lecture avec 1, 5, 10 et 20 requêtes simultanées. Ces deux commandes utilisent les fichiers locaux privés et n'affichent ni mot de passe ni jeton.

## Sonde autonome

La sonde `heritia-api/scripts/reliability-monitor.mjs` interroge `/health`, `/ready` et, si des identifiants de test sont fournis, la connexion, `/me` et le renouvellement de session des joueurs et administrateurs. Elle écrit un JSONL avec statut, durée, code d'erreur et mémoire du processus de sonde. Elle n'écrit ni identifiant, ni mot de passe, ni jeton. Elle ne répare pas le système.

Depuis `heritia-api`, sur un environnement **isolé des données de production**, définir si nécessaire `RELIABILITY_PLAYER_EMAIL`, `RELIABILITY_PLAYER_PASSWORD`, `RELIABILITY_ADMIN_IDENTIFIER`, `RELIABILITY_ADMIN_PASSWORD` dans le processus qui lance la sonde. Ne pas les passer dans les arguments CLI ou les journaux. Lancer successivement, en examinant les résultats entre étapes :

Pour l'environnement Docker local équipé des fichiers privés `.env.validation-finale.local` et `.env.bootstrap`, `node scripts/reliability-start-monitor.mjs reliability-24h-20261205-final.jsonl` lance en arrière-plan la sonde de 24 heures avec les comptes élève et super administrateur. Le processus en cours a l'identifiant 13608 au démarrage ; vérifier son existence et les échantillons JSONL, puis contrôler les fichiers `.stdout.log` et `.stderr.log`. Si le processus est interrompu ou si l'API est redéployée, recommencer avec un nouveau nom, par exemple `node scripts/reliability-start-monitor.mjs reliability-24h-reprise.jsonl`, et une nouvelle fenêtre complète de 24 heures. Le script refuse d'ajouter des mesures à un fichier existant.

```text
node scripts/reliability-monitor.mjs --api-url=http://localhost:3001/api/v1 --duration-minutes=30 --interval-seconds=30 --output=output/endurance-30m.jsonl
node scripts/reliability-monitor.mjs --api-url=http://localhost:3001/api/v1 --duration-minutes=120 --interval-seconds=30 --output=output/endurance-2h.jsonl
node scripts/reliability-monitor.mjs --api-url=http://localhost:3001/api/v1 --duration-minutes=360 --interval-seconds=30 --output=output/endurance-6h.jsonl
node scripts/reliability-monitor.mjs --api-url=http://localhost:3001/api/v1 --duration-minutes=1440 --interval-seconds=30 --output=output/endurance-24h.jsonl
```

Prévoir ensuite 48 à 72 heures d'observation sans intervention manuelle. La sonde termine avec un code non nul si une disponibilité ou une requête d'authentification mesurée échoue. Conserver les JSONL, journaux API/PostgreSQL, relevés CPU/mémoire et version de chaque dépôt. Calculer la disponibilité sur les échantillons, tout en conservant la durée réelle et les erreurs individuelles.

## Scénarios intégrés encore nécessaires

1. Démarrer normalement les deux PostgreSQL, l'API, Web et Admin ; vérifier les ports, `/health` et `/ready`.
2. Depuis de vrais navigateurs, connecter les quatre comptes de test existants : Super Admin, Admin HERITIA, École, Élève. Répéter les parcours dans des ordres différents sans redémarrage. Vérifier la séparation des deux sessions.
3. Attendre au moins une expiration réelle du jeton d'accès ; déclencher plusieurs lectures Web en parallèle et vérifier un seul renouvellement. Tester aussi la révocation, la déconnexion et une coupure réseau temporaire.
4. Tester les publications, affiliations, messages et passeports avec des données de test isolées. Vérifier l'absence de doublons et l'intégrité des transactions.
5. Arrêter temporairement PostgreSQL Docs : la connexion et le profil joueur doivent rester disponibles, les routes Docs doivent échouer proprement, puis récupérer après reprise. Arrêter PostgreSQL API séparément : `/ready` doit devenir 503 et revenir à 200 après reprise, sans perte de données. **Exécuté localement le 5 décembre 2026**, avec les résultats consignés dans le [rapport final](rapport-final-de-stabilite.md).
6. Mesurer progressivement 1, 5, 10 puis 20 utilisateurs virtuels dans un environnement isolé ; enregistrer p50/p95, taux d'erreur, CPU, mémoire, connexions `pg_stat_activity`, et revenir à une charge plus faible si saturation.
7. Exécuter les durées de 30 minutes, 2 heures, 6 heures et 24 heures en temps réel, puis l'observation supplémentaire. Tout redémarrage ou correction manuelle compte comme incident.

## Conditions de lancement

La validation finale reste **en attente** tant que les parcours navigateur réels, les pannes contrôlées, la charge, les 24 heures d'endurance et l'observation autonome ne sont pas terminés avec preuves. L'objectif de disponibilité 99,9 % devra être mesuré sur une période de production adaptée ; il ne peut pas être extrapolé d'une sonde courte.
