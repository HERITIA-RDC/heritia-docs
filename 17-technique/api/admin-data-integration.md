# Intégration opérationnelle HERITIA Admin

> Ce document décrit le premier raccordement opérationnel. Depuis l’intégration
> centralisée, les contenus publiables utilisent directement les tables
> éditoriales de la base Docs et l’API publique. La référence actuelle est
> [`central-content-integration.md`](./central-content-integration.md).

## Statut et périmètre

Ce document décrit l'intégration réellement implémentée entre l'interface
`heritia-admin`, l'API `heritia-api` et PostgreSQL. `heritia-docs` reste la
mémoire documentaire et la référence de contrat : il n'exécute pas de serveur
HTTP.

```text
heritia-admin (React)
        │ HTTPS / JSON + SSE
        ▼
heritia-api (Express, Zod, Prisma)
        │ transactions SQL
        ▼
PostgreSQL
```

Ce texte décrit le premier raccordement Admin. Il ne constitue plus un état
actuel des modules Authentification et Joueurs. L'API emploie désormais un
jeton pour les routes administratives protégées et construit le contexte de
l'acteur côté serveur. La route `/admin/players` lit encore des enregistrements
génériques, sans relation d'affiliation joueur normalisée. Le contrat métier
et les écarts à résoudre sont détaillés dans
[`utilisateurs-joueurs-affiliations.md`](./utilisateurs-joueurs-affiliations.md).

| Dépôt | Responsabilité actuelle |
|---|---|
| `heritia-admin` | interface, états chargement/erreur, cache après hydratation, REST, écoute SSE |
| `heritia-api` | validation Zod, permissions, transactions, persistance Prisma, audit, SSE |
| `heritia-docs` | connaissance versionnée, architecture et contrats OpenAPI |

L'URL du frontend est configurée par `VITE_HERITIA_API_URL`; la valeur locale
documentée est `http://localhost:3000/api/v1`. Aucune URL de production n'est
codée en dur.

## Convention HTTP

Toutes les routes sont préfixées par `/api/v1/admin`.

```json
{
  "success": true,
  "data": {},
  "message": "optionnel"
}
```

```json
{
  "success": false,
  "error": {
    "code": "VERSION_CONFLICT",
    "message": "Le contenu a changé depuis votre dernière lecture.",
    "details": []
  },
  "requestId": "uuid"
}
```

Codes communs : `400` requête/transition invalide, `403` permission ou
périmètre insuffisant, `404` ressource absente, `409` version ou contrainte en
conflit, `500` erreur interne. Les listes paginées renvoient `items` et
`pagination` (`page`, `pageSize`, `total`, `totalPages`).

## Contexte d'acteur de démonstration

Les écritures reçoivent actuellement :

```json
{
  "actor": {
    "userId": "demo-heritia-admin",
    "name": "Amina Démo",
    "role": "Administrateur HERITIA",
    "workspaceId": "heritia-platform",
    "workspaceName": "Administration HERITIA",
    "workspaceType": "HERITIA",
    "permissions": ["articles.review", "articles.approve", "articles.publish"]
  }
}
```

## Catalogue des routes

### Contributions et expéditions

| Méthode | Route | Corps ou paramètres | Réponse |
|---|---|---|---|
| `GET` | `/contributions` | `page`, `pageSize`, `status`, `type`, `workspaceId`, `search`, `sort`, `order` | liste paginée |
| `POST` | `/contributions` | `{ data: ContributionData, actor }` | `201`, contribution créée |
| `GET` | `/contributions/{id}` | identifiant dans le chemin | contribution détaillée |
| `PATCH` | `/contributions/{id}` | `{ data: ContributionData, actor, version }` | contribution mise à jour |
| `POST` | `/contributions/{id}/submit` | `{ actor, comment?, version? }` | statut `SUBMITTED` |
| `POST` | `/contributions/{id}/start-review` | même corps | statut `UNDER_REVIEW` |
| `POST` | `/contributions/{id}/request-revision` | même corps | statut `REVISION_REQUIRED` |
| `POST` | `/contributions/{id}/approve` | même corps | statut `APPROVED` |
| `POST` | `/contributions/{id}/reject` | même corps | statut `REJECTED` |
| `POST` | `/contributions/{id}/publish` | même corps | statut `PUBLISHED` et publication |
| `POST` | `/contributions/{id}/archive` | même corps | statut `ARCHIVED`, état précédent conservé |
| `POST` | `/contributions/{id}/restore` | `{ actor, comment?, version? }` | restaure l'état précédant l'archive |
| `GET` | `/expeditions` | `page`, `pageSize`, `status`, `workspaceId`, `search` | liste paginée |
| `POST` | `/expeditions` | `{ data: ExpeditionData, actor }` | `201`, expédition créée |
| `GET` | `/expeditions/{id}` | identifiant dans le chemin | expédition complète et workflow |
| `PATCH` | `/expeditions/{id}` | `{ data: ExpeditionData, actor, version }` | expédition mise à jour |
| `POST` | `/expeditions/{id}/{transition}` | transition parmi `submit`, `start-review`, `request-revision`, `approve`, `reject`, `publish`, `archive`; corps `{ actor, comment?, version? }` | expédition mise à jour |

`ContributionData` contient les métadonnées éditoriales, descriptions, type,
catégorie, localisation, période, langue, impact, relations, activation quiz ou
expédition, calendrier, tags, références, sources, liens, médias et notes
internes. `ExpeditionData` contient l'identité du parcours, ses dates, son mode,
sa difficulté, son public, ses prérequis, ses étapes ordonnées et sa récompense.

### Gouvernance, communications et administration

| Méthode | Route | Corps ou paramètres | Réponse |
|---|---|---|---|
| `GET` | `/messages` | `userId`, `workspaceIds`, `box`, `page`, `pageSize` | messages accessibles et états personnels |
| `POST` | `/messages` | `{ actor, recipientIds, recipientNames, subject, body, priority, threadId?, parentMessageId?, relatedResource? }` | `201`, message + notification + audit |
| `POST` | `/messages/{id}/read` | `{ userId }` | `200`, état mis à jour |
| `POST` | `/messages/{id}/important` | `{ userId, enabled? }` | `200`, état mis à jour |
| `POST` | `/messages/{id}/archive` | `{ userId, enabled? }` | `200`, état mis à jour |
| `GET` | `/notifications` | `userId`, `workspaceIds`, `unreadOnly`, pagination | notifications paginées |
| `PATCH` | `/notifications/{id}` | `{ userId, read }` | notification mise à jour |
| `POST` | `/notifications/mark-all` | `{ userId, workspaceIds }` | nombre mis à jour |
| `GET` | `/activity` | `workspaceIds?`, `action?`, `resourceType?`, pagination | audit paginé |
| `GET` | `/assignments` | `userId`, `workspaceIds`, `canSuperviseAll` | missions accessibles |
| `POST` | `/assignments` | `{ actor, title, description, assigneeId, assigneeName, priority, dueAt?, relatedResource? }` | `201`, mission + message + notification + audit |
| `PATCH` | `/assignments/{id}` | `{ actor, status }` | mission mise à jour |
| `GET` | `/user-update-requests` | aucun | demandes de modification |
| `POST` | `/user-update-requests` | `{ actor, targetUserId, targetUserName, field, previousValue, proposedValue, justification }` | `201`, demande + notification + audit |
| `POST` | `/user-update-requests/{id}/review` | `{ actor, approved }` | décision persistée |
| `GET` | `/internal-admins` | `workspaceId?` | administrateurs internes |
| `POST` | `/internal-admins` | `{ actor, userId, name, email, title, role, scope, permissions }` | `201`, invitation persistée |
| `PATCH` | `/internal-admins/{id}/permissions` | `{ actor, permissions }` | permissions mises à jour |
| `GET` | `/institutions` | `status?`, `type?`, `search?` | institutions et métadonnées de documents privés |
| `PATCH` | `/institutions/{id}/status` | `{ actor, status, justification }` | statut + notification + audit |
| `GET` | `/events` | flux `text/event-stream` | invalidations temps réel |

## Workflow, concurrence et droits

```text
DRAFT → SUBMITTED → UNDER_REVIEW → APPROVED → PUBLISHED
                    └────────────→ REVISION_REQUIRED
                    └────────────→ REJECTED
état autorisé ───────────────────→ ARCHIVED → restauration
```

Les sources institutionnelles, communautaires ou expertes créent, modifient et
soumettent leurs ressources dans leur espace. La revue, l'approbation, le rejet
et la publication exigent un acteur central HERITIA et la permission du
domaine. Un module unique valide les transitions des contributions et des
expéditions.

Chaque mise à jour emploie `version` comme verrou optimiste. Une écriture sur
une version périmée reçoit `409 VERSION_CONFLICT`; l'interface recharge la
ressource au lieu d'écraser une modification concurrente.

## Atomicité et traçabilité

Les opérations liées s'exécutent dans une transaction Prisma :

- statut + workflow + revue/publication + audit + notification ;
- mission + message interne + notification + audit ;
- statut d'institution + audit + notification ;
- demande de modification utilisateur + décision + audit.

La suppression physique n'est pas exposée. L'archivage conserve l'état
précédent et le journal. Les messages possèdent un état de lecture, importance
et archivage séparé par utilisateur, y compris pour l'expéditeur.

## Modèle opérationnel

Les modèles Prisma ajoutés dans `heritia-api` sont : `Contribution`,
`Expedition`, `ExpeditionStep`, `ExpeditionPrerequisite`, `ExpeditionReward`,
`WorkflowEvent`, `Review`, `Publication`, `Attachment`, `MessageThread`,
`AdministrativeMessage`, `MessageRecipient`, `MessageUserState`,
`Notification`, `ActivityEvent`, `Assignment`, `Institution`,
`InstitutionDocument`, `UserUpdateRequest` et `InternalAdmin`.

Ce modèle ne remplace pas le modèle de connaissance de `heritia-docs`. Une
future ingestion transformera les publications validées en révisions du graphe
de connaissance sans mélanger données éditoriales, identité et progression
joueur.

## Exécution locale et vérification

1. démarrer PostgreSQL 16 ;
2. configurer `DATABASE_URL` dans `heritia-api` ;
3. appliquer `prisma migrate deploy`, puis exécuter le seed ;
4. lancer l'API sur le port `3000` ;
5. définir `VITE_HERITIA_API_URL=http://localhost:3000/api/v1` dans l'admin ;
6. lancer l'admin et sélectionner un compte de démonstration.

Le seed des institutions est idempotent. Les contrôles attendus sont la
validation Prisma, le typecheck, le lint, le build, les tests du workflow, le
build Docker et un scénario HTTP création → soumission → revue → approbation →
publication → archivage → restauration.
