# Chaîne centralisée Admin, Docs et Web

## Architecture effective

`heritia-api` reste l’unique serveur REST. `heritia-docs` ne démarre aucun
backend parallèle : il porte le schéma Prisma de la base documentaire centrale,
ses migrations et les contrats d’échange.

```text
heritia-admin
      │ JWT + REST /api/v1/admin
      ▼
heritia-api
      ├── base API : identités, rôles, sessions et opérations non éditoriales
      └── base Docs : EditorialItem, ContentRevision, EditorialReview,
                      PublicationTarget et AdminAuditEvent
                               │
                               ▼
                    REST public /api/v1/content
                               │
                               ▼
                          heritia-web
```

Les contributions, expéditions et ressources publiables ne sont plus créées
dans `admin_records`. Les anciens enregistrements de contribution sont migrés
une fois par la commande `npm run content:backfill`, qui est idempotente.

## Autorité et sécurité

- Le jeton signé fournit l’identité et les rôles.
- Le corps `actor` historique est ignoré pour l’identité, le nom et le workspace.
- Les permissions `content:write`, `content:review`, `content:publish` et
  `content:archive` sont contrôlées côté serveur.
- Les transitions invalides reçoivent `400 INVALID_STATUS_TRANSITION`.
- Une version périmée reçoit `409 VERSION_CONFLICT`.
- Chaque mutation de contenu est transactionnelle dans la base Docs et crée une
  nouvelle révision immuable, avec checksum et événement d’audit.
- Une cible `PublicationTarget(WEB)` n’existe que pour une révision publiée.

## Ressources couvertes

| Ressource | Type éditorial Docs | API publique |
|---|---|---|
| Contributions | `KNOWLEDGE_NODE` + payload typé | `/api/v1/content/contributions` |
| Expéditions | `EXPERIENCE` + payload typé | `/api/v1/content/expeditions` |
| Articles | `KNOWLEDGE_NODE` | `/api/v1/content/resources/articles` |
| Musée | `KNOWLEDGE_NODE` | `/api/v1/content/resources/museum` |
| Parcs | `KNOWLEDGE_NODE` | `/api/v1/content/resources/parks` |
| Explorer | `KNOWLEDGE_NODE` | `/api/v1/content/resources/explorer` |
| Chronologie | `KNOWLEDGE_NODE` | `/api/v1/content/resources/chronology` |

Les modules de vérification et de modération restent des données opérationnelles
privées dans la base API ; ils ne sont pas des publications Web.

## Réseau Docker

Le compose de la base Docs crée le réseau privé nommé `heritia-content` et
publie l’alias DNS `knowledge-postgres`. Le compose de l’API rejoint ce réseau.
Il faut donc démarrer la base Docs avant l’API :

```powershell
cd E:\heritia-docs\17-technique\database
docker compose up -d

cd E:\heritia-api
docker compose up -d --build
```

Les secrets restent dans les fichiers `.env` ignorés par Git. Les exemples ne
contiennent que des valeurs de remplacement.
