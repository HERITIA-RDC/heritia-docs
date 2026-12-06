# Fiabilité opérationnelle de HERITIA

État de l'audit : 5 décembre 2026. Ce dossier décrit le code et la configuration observés dans `heritia-api`, `heritia-web`, `heritia-admin` et `heritia-docs`. Il ne constitue pas une homologation de production.

## Carte effective

```text
Navigateur Web (Vite 5173) ─────┐
                                ├── HTTP /api/v1 ── API Express (PORT=3001)
Navigateur Admin (Vite 5174) ───┘                        │
                                                       ├── Prisma / pg.Pool (10 connexions)
                                                       │      └── PostgreSQL API (localhost:5433 en dev)
                                                       └── pg.Pool (10 connexions)
                                                              └── PostgreSQL Docs (localhost:5432 en dev)
```

L'API expose `/api/v1/auth` pour Admin, `/api/v1/player-auth` pour Web, `/api/v1/players` pour l'espace joueur, ainsi que les routes Admin et Content. Les deux bases sont distinctes. Le contenu éditorial utilise la base Docs ; les comptes et sessions utilisent la base API. Le Gardien lit les contenus via les services Web/API. Les deux frontends utilisent des jetons Bearer dans `sessionStorage`, avec des clés séparées.

En Docker, le Compose API contient PostgreSQL 16, le job de migration puis le processus API (`restart: unless-stopped`). La base Docs est dans un autre Compose, PostgreSQL 18 avec pgvector, sur le réseau `heritia-content`. Ce réseau externe demeure une dépendance de création du conteneur API ; sa présence est à vérifier au démarrage. Les fichiers de l'API sont conservés dans des volumes Docker.

## Causes confirmées par le code et la configuration

1. Web utilisait `/auth` par défaut pour se connecter, alors que cette route appartient à Admin. `/player-auth/login` est la route joueur réelle. Le test Web simulait lui aussi `/auth/login`, et pouvait donc réussir malgré ce désaccord.
2. Les deux `.env.local` frontend pointaient vers `localhost:3002/api/v1`, tandis que le `.env` de l'API définit `PORT=3001`, son ancien défaut interne était 3000 et le README indique 3001. Une connexion échoue si aucun autre serveur n'écoute sur 3002. Les trois valeurs sont maintenant alignées sur 3001. Aucun serveur n'écoutait sur 3001, 3002, 5173, 5174, 5432 ou 5433 pendant l'audit.
3. Web renouvelait un jeton seulement au chargement de page. Les requêtes protégées après expiration du jeton d'accès (15 minutes par défaut) recevaient 401 sans renouvellement. Le code utilise maintenant un renouvellement partagé entre requêtes concurrentes, avec une seule nouvelle tentative.
4. Le démarrage API attendait simultanément PostgreSQL API et PostgreSQL Docs. Une panne de Docs empêchait donc même les connexions indépendantes des contenus. Le démarrage ne vérifie maintenant que la base API ; les routes Docs continuent de retourner leur erreur contrôlée lorsqu'elle est indisponible.
5. Le pool PostgreSQL API n'avait aucun écouteur de l'événement `error` sur une connexion inactive. Dans `pg`, cet événement non géré peut terminer le processus Node. Un écouteur journalise maintenant le code d'erreur sans arrêter le processus.
6. `/health` contrôlait uniquement le processus, mais était utilisé comme contrôle Docker de disponibilité. `/ready` interroge maintenant la base API et renvoie 503 si elle manque ; Docker utilise `/ready`.
7. Les erreurs de connexion PostgreSQL API traversaient le gestionnaire d'erreurs comme des erreurs internes 500. Les codes connus de panne de connexion ou de pool répondent maintenant 503 avec un identifiant de corrélation.
8. Le client HTTP Web n'imposait aucun délai d'attente. Une requête réseau bloquée pouvait laisser une action en chargement indéfiniment. Les requêtes ordinaires expirent maintenant après 15 secondes et les envois multipart après 60 secondes, sans supprimer le jeton de session lors d'un timeout.

Ces huit points sont des défauts confirmés de contrat, de configuration ou de cycle de vie. Ils expliquent des modes de panne plausibles et reproductibles par lecture du code et tests ciblés. Leur fréquence réelle en production reste inconnue : aucun historique de journaux ni environnement de production n'était accessible pendant cet audit.

## Autres risques à vérifier

- Le Compose API dépend toujours de l'existence du réseau Docker externe `heritia-content`. Une indisponibilité de Docs après création du réseau n'empêche plus le démarrage du processus API, mais l'absence du réseau empêche la création du conteneur.
- Les pools API et Docs peuvent chacun ouvrir dix connexions par instance API. Dimensionner PostgreSQL selon le nombre réel de réplicas et mesurer `pg_stat_activity`.
- Les tests unitaires et les mocks HTTP ne prouvent ni la disponibilité prolongée, ni les parcours réels sur navigateur, ni la reprise après arrêt PostgreSQL.
- Les erreurs React de la suite lint Web ont été corrigées ; les parcours navigateur réels restent à vérifier.
- L'environnement de cette session ne dispose pas de Docker ni de PostgreSQL en écoute. Les tests intégrés, de charge et d'endurance restent à exécuter dans un environnement isolé autorisé.

Voir [le registre des incidents](incidents.md), [la procédure d'exploitation](exploitation.md), [le plan de validation](validation.md) et [le rapport final](rapport-final-de-stabilite.md).
