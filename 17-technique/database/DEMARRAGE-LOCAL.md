# Démarrer la base HERITIA en local de A à Z

Ce guide permet de lancer une base HERITIA complète sur Windows avec Docker Desktop, PostgreSQL 18, `pgvector` et Prisma.

Il distingue :

- le **premier démarrage**, qui prépare l'environnement et crée les tables ;
- le **démarrage quotidien**, qui relance simplement la base existante ;
- le **dépannage**, si Docker ou Prisma ne parvient pas à joindre PostgreSQL.

Toutes les commandes de ce guide sont prévues pour PowerShell.

## 1. Ce qui sera lancé

```text
Docker Desktop
      ↓
Conteneur PostgreSQL 18 + pgvector
      ↓
Base heritia sur localhost:5432
      ↓
Migrations Prisma
      ↓
Tables HERITIA et contraintes SQL
```

Les principaux fichiers sont :

| Fichier | Rôle |
|---|---|
| [`docker-compose.yml`](docker-compose.yml) | démarre PostgreSQL 18 et son volume persistant |
| [`.env.example`](.env.example) | modèle de configuration locale |
| [`prisma/schema.prisma`](prisma/schema.prisma) | définition des tables et relations |
| [`prisma/migrations`](prisma/migrations) | historique SQL versionné de la base |
| [`docker/init/001-extensions.sql`](docker/init/001-extensions.sql) | active `vector`, `pg_trgm` et `unaccent` |
| [`sql/post-migration-constraints.sql`](sql/post-migration-constraints.sql) | ajoute les contraintes non représentées par Prisma |

## 2. Prérequis

Installer :

- Docker Desktop avec les conteneurs Linux et WSL 2 ;
- Node.js `22.18` ou plus récent ;
- npm, fourni avec Node.js ;
- Git pour récupérer et versionner le projet.

Vérifier les commandes :

```powershell
docker --version
docker compose version
node --version
npm --version
```

Le fait que `docker --version` fonctionne ne signifie pas encore que le moteur Docker est démarré.

## 3. Démarrer Docker Desktop

Ouvrir Docker Desktop depuis le menu Démarrer et attendre l'indication **Engine running**.

Pour une installation Docker Desktop propre à l'utilisateur, il peut aussi être lancé avec :

```powershell
$dockerDesktop = "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe"
Start-Process $dockerDesktop
```

Si ce chemin n'existe pas, utiliser le menu Démarrer : l'emplacement dépend du mode d'installation de Docker Desktop.

Vérifier ensuite le moteur :

```powershell
docker info
```

La sortie doit contenir une partie `Server`. Le contexte attendu est `desktop-linux` :

```powershell
docker context show
```

## 4. Se placer dans le dossier de la base

```powershell
cd E:\heritia-docs\17-technique\database
```

Toutes les commandes suivantes doivent être lancées depuis ce dossier.

## 5. Créer la configuration locale

Cette étape n'est nécessaire qu'au premier démarrage :

```powershell
Copy-Item .env.example .env
```

Ouvrir `.env` et remplacer le mot de passe d'exemple :

```env
POSTGRES_DB=heritia
POSTGRES_USER=heritia_app
POSTGRES_PASSWORD=remplacer-par-un-secret-local-solide
POSTGRES_PORT=5432
DATABASE_URL=postgresql://heritia_app:remplacer-par-un-secret-local-solide@localhost:5432/heritia?schema=public
```

Règles importantes :

- le mot de passe doit être identique dans `POSTGRES_PASSWORD` et `DATABASE_URL` ;
- les caractères réservés d'une URL, comme `@`, `:`, `/`, `#` ou `%`, doivent être encodés dans `DATABASE_URL` ;
- `.env` contient un secret local et ne doit jamais être ajouté à Git ;
- si le port `5432` est déjà occupé, utiliser par exemple `5433` dans `POSTGRES_PORT` et dans `DATABASE_URL`.

## 6. Installer les dépendances

```powershell
npm install
```

Cette commande installe Prisma et les bibliothèques PostgreSQL définies dans `package.json`.

## 7. Lancer PostgreSQL

```powershell
docker compose up -d
```

Au premier lancement, Docker :

1. télécharge l'image PostgreSQL 18 avec `pgvector` ;
2. crée le volume `heritia-postgres18-data` ;
3. initialise la base `heritia` et l'utilisateur `heritia_app` ;
4. active les extensions `vector`, `pg_trgm` et `unaccent` ;
5. publie PostgreSQL sur `localhost:5432`.

Le volume est monté sur `/var/lib/postgresql`. Ce chemin est obligatoire pour PostgreSQL 18, qui range ses données dans un sous-dossier versionné.

## 8. Attendre que PostgreSQL soit prêt

```powershell
docker compose ps
```

Le service passe normalement par :

```text
starting → healthy
```

Tester directement PostgreSQL :

```powershell
docker compose exec postgres pg_isready -U heritia_app -d heritia
```

Résultat attendu :

```text
/var/run/postgresql:5432 - accepting connections
```

Si le service n'est pas `healthy`, lire ses journaux avant de lancer Prisma :

```powershell
docker compose logs --tail 100 postgres
```

## 9. Générer le client Prisma

```powershell
npm run db:generate
```

Cette commande lit `prisma/schema.prisma` et génère le client qui sera utilisé par les services HERITIA.

Valider le schéma :

```powershell
npm run db:validate
```

## 10. Créer les tables avec les migrations existantes

La migration initiale est déjà présente dans le dépôt. Sur une nouvelle base, l'appliquer avec :

```powershell
npm run db:deploy
```

Cette commande applique les migrations qui ne sont pas encore enregistrées dans la table Prisma `_prisma_migrations`.

Pour vérifier leur état :

```powershell
npx prisma migrate status
```

## 11. Ajouter les contraintes complémentaires

Sur une base neuve, exécuter ce script **une seule fois**, après la migration initiale :

```powershell
docker compose exec -T postgres psql `
  -U heritia_app `
  -d heritia `
  -v ON_ERROR_STOP=1 `
  -f /opt/heritia/sql/post-migration-constraints.sql
```

Il ajoute notamment les contrôles suivants :

- pourcentages compris entre 0 et 100 ;
- XP, scores et tailles non négatifs ;
- difficulté des questions comprise entre 1 et 5 ;
- versions strictement positives ;
- checksums au format SHA-256 ;
- pages, durées et extraits cohérents.

Ne pas le relancer sur une base où ces contraintes existent déjà, car PostgreSQL refuserait de créer deux contraintes portant le même nom.

## 12. Vérifier l'installation complète

### État du conteneur

```powershell
docker compose ps
```

### Extensions PostgreSQL

```powershell
docker compose exec postgres psql -U heritia_app -d heritia -c "\dx"
```

Les extensions `vector`, `pg_trgm` et `unaccent` doivent apparaître.

### Tables HERITIA

```powershell
docker compose exec postgres psql -U heritia_app -d heritia -c "\dt"
```

### Connexion depuis Prisma

```powershell
npx prisma migrate status
```

À ce stade, la base est prête pour les services HERITIA Admin, HERITIA Web, le Gardien et le moteur de quiz.

## 13. Démarrage quotidien

Après le premier démarrage, il n'est pas nécessaire de recréer la configuration ou la migration :

```powershell
cd E:\heritia-docs\17-technique\database
docker compose up -d
docker compose ps
```

Les données précédentes réapparaissent grâce au volume Docker persistant.

## 14. Arrêter la base

Arrêter PostgreSQL en conservant le conteneur :

```powershell
docker compose stop
```

Supprimer le conteneur et le réseau tout en conservant les données :

```powershell
docker compose down
```

Relancer ensuite la même base :

```powershell
docker compose up -d
```

## 15. Créer une nouvelle migration pendant le développement

Après une modification volontaire de `prisma/schema.prisma` :

```powershell
npm run db:migrate -- --name description-courte
```

Exemple :

```powershell
npm run db:migrate -- --name add-guardian-feedback
```

Cette commande est destinée au développement. Elle crée un nouveau dossier dans `prisma/migrations` et applique la migration localement.

Après génération :

```powershell
npm run db:generate
npm run db:validate
```

Les autres environnements appliqueront ensuite cette migration avec `npm run db:deploy`.

## 16. Résoudre les erreurs courantes

### Erreur `dockerDesktopLinuxEngine` introuvable

Message typique :

```text
failed to connect to the docker API at
npipe:////./pipe/dockerDesktopLinuxEngine
```

Cause : Docker Desktop ou son moteur Linux n'est pas démarré.

Solution :

1. démarrer Docker Desktop ;
2. attendre **Engine running** ;
3. vérifier `docker info` ;
4. relancer `docker compose up -d`.

Si Docker ne démarre toujours pas :

```powershell
wsl --shutdown
wsl --update
```

Redémarrer ensuite Windows puis Docker Desktop.

### Erreur Prisma `P1001`

Message typique :

```text
Can't reach database server at localhost:5432
```

Contrôler dans cet ordre :

```powershell
docker info
docker compose ps
docker compose logs --tail 100 postgres
docker compose exec postgres pg_isready -U heritia_app -d heritia
```

Ne lancer Prisma que lorsque le conteneur est `healthy`.

### PostgreSQL redémarre en boucle avec `/var/lib/postgresql/data`

PostgreSQL 18 n'utilise plus l'ancien montage de volume. La configuration correcte du projet est :

```yaml
- heritia-postgres18-data:/var/lib/postgresql
```

Ne pas remplacer ce chemin par `/var/lib/postgresql/data`.

### Le port 5432 est déjà utilisé

Modifier `.env` :

```env
POSTGRES_PORT=5433
DATABASE_URL=postgresql://heritia_app:mot-de-passe@localhost:5433/heritia?schema=public
```

Puis recréer le conteneur :

```powershell
docker compose up -d --force-recreate
```

### Le mot de passe a changé mais la connexion échoue

`POSTGRES_PASSWORD` n'est appliqué que lors de l'initialisation d'un volume neuf. Modifier simplement `.env` ne change pas le mot de passe déjà stocké dans PostgreSQL.

Il faut soit modifier le mot de passe dans PostgreSQL, soit réinitialiser volontairement la base locale si elle ne contient aucune donnée à conserver.

## 17. Réinitialiser complètement la base locale

> **Attention : cette opération supprime toutes les données locales de la base HERITIA.**

Avant de continuer, vérifier que les données peuvent être perdues ou qu'une sauvegarde existe.

```powershell
docker compose down -v
docker compose up -d
docker compose ps
npm run db:deploy
```

Attendre l'état `healthy`, puis appliquer une seule fois les contraintes complémentaires décrites à l'étape 11.

## 18. Sauvegarder et restaurer les données locales

### Sauvegarde

```powershell
docker compose exec -T postgres pg_dump `
  -U heritia_app `
  -d heritia `
  -Fc `
  --file=/tmp/heritia-local.dump

docker compose cp postgres:/tmp/heritia-local.dump .\heritia-local.dump
```

Le fichier de sauvegarde peut contenir des données sensibles et ne doit pas être ajouté automatiquement à Git.

### Restauration

Restaurer uniquement vers une base compatible et après avoir vérifié la cible :

```powershell
docker compose cp .\heritia-local.dump postgres:/tmp/heritia-local.dump

docker compose exec -T postgres pg_restore `
  -U heritia_app `
  -d heritia `
  --clean `
  --if-exists `
  /tmp/heritia-local.dump
```

## 19. Résumé des commandes

Premier démarrage :

```powershell
cd E:\heritia-docs\17-technique\database
Copy-Item .env.example .env
npm install
docker compose up -d
docker compose ps
npm run db:generate
npm run db:validate
npm run db:deploy
```

Puis appliquer une seule fois `sql/post-migration-constraints.sql` comme indiqué à l'étape 11.

Démarrage quotidien :

```powershell
cd E:\heritia-docs\17-technique\database
docker compose up -d
docker compose ps
```

Arrêt sans perte de données :

```powershell
docker compose down
```
