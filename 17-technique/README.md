# Intégration technique HERITIA

Ce dossier est isolé du contenu éditorial. Il définit comment projeter les connaissances validées vers une base PostgreSQL et les rendre accessibles à HERITIA Web et au Gardien de la Mémoire.

## Principe d'autorité

```text
Markdown versionné -----\
                        -> révision immuable -> revue -> publication par canal
HERITIA Admin ----------/                         |
                                                  v
                            Knowledge / Web / Gardien / Gameplay
```

Le site et le Gardien ne modifient jamais directement un contenu publié. Une correction produit une nouvelle révision, depuis Git ou Admin, puis repasse par revue. La base conserve l'origine, l'auteur, le checksum et la version exacte publiée sur chaque canal afin d'éviter deux vérités concurrentes.

## Contenu

- [`reliability/README.md`](reliability/README.md) — architecture effective, incidents, exploitation et plan de validation de la stabilité ;
- [`architecture.md`](architecture.md) — frontières, flux, sécurité et responsabilités ;
- [`ingestion/content-contract.md`](ingestion/content-contract.md) — contrat entre Markdown et base ;
- [`ingestion/entree-depuis-le-depot.md`](ingestion/entree-depuis-le-depot.md) — guide détaillé des deux entrées éditoriales : dépôt Git et HERITIA Admin ;
- [`ingestion/bundle.schema.json`](ingestion/bundle.schema.json) — schéma JSON inter-dépôts ;
- [`api/openapi.yaml`](api/openapi.yaml) — API de lecture versionnée ;
- [`api/admin-openapi.yaml`](api/admin-openapi.yaml) — brouillons, révisions, revues et publications Admin ;
- [`api/admin-data-integration.md`](api/admin-data-integration.md) — architecture opérationnelle Admin → API → PostgreSQL et catalogue des routes ;
- [`api/central-content-integration.md`](api/central-content-integration.md) — chaîne effective Admin → base Docs → API publique → Web ;
- [`api/admin-data-openapi.yaml`](api/admin-data-openapi.yaml) — contrat OpenAPI réellement consommé par `heritia-admin` ;
- [`api/gameplay-openapi.yaml`](api/gameplay-openapi.yaml) — quiz, tentatives et progression des joueurs ;
- [`api/utilisateurs-joueurs-affiliations.md`](api/utilisateurs-joueurs-affiliations.md) — contrat métier des comptes Web, affiliations, vérifications, communications et écarts d'intégration constatés ;
- [`api/examples.md`](api/examples.md) — appels pour le Web et le Gardien ;
- [`quiz/quiz.schema.json`](quiz/quiz.schema.json) — contrat des quiz sourcés ;
- [`database/prisma/schema.prisma`](database/prisma/schema.prisma) — modèle relationnel et graphe ;
- [`database/docker-compose.yml`](database/docker-compose.yml) — PostgreSQL avec pgvector ;
- [`database/DEMARRAGE-LOCAL.md`](database/DEMARRAGE-LOCAL.md) — installation et démarrage local de la base de A à Z ;
- [`database/prisma.config.ts`](database/prisma.config.ts) — configuration Prisma 7 ;
- [`database/.env.example`](database/.env.example) — variables locales sans secret réel.

## Démarrage local de la base

Depuis `17-technique/database` :

```text
copier .env.example vers .env et remplacer les secrets
docker compose up -d
npm install
npm run db:generate
npm run db:deploy
docker compose exec postgres psql -U heritia_app -d heritia -f /opt/heritia/sql/post-migration-constraints.sql
```

La procédure complète, les vérifications et le dépannage sont détaillés dans [`database/DEMARRAGE-LOCAL.md`](database/DEMARRAGE-LOCAL.md).

Le schéma est conçu pour Prisma ORM 7 et PostgreSQL 18. L'extension vectorielle sert à la recherche sémantique du Gardien ; elle ne remplace ni les relations, ni les citations, ni les filtres de statut.

PostgreSQL 18 utilise un dossier de données versionné. Le volume Docker `heritia-postgres18-data` est donc monté sur `/var/lib/postgresql`, et non sur l'ancien chemin `/var/lib/postgresql/data`.

Le dernier script ajoute les contraintes numériques que Prisma ne représente pas directement. Il doit être intégré à la migration de production afin de n'être exécuté qu'une fois.

## Ce qui est livré et ce qui ne l'est pas

Le présent lot livre les contrats, le schéma et l'environnement de base. Il ne prétend pas livrer un serveur API déployé, un pipeline d'embeddings, ni le fournisseur d'identité : ces implémentations appartiendront aux dépôts applicatifs concernés.

