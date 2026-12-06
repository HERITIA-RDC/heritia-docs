# Les deux entrées de données HERITIA

Ce guide explique les **deux portes d'entrée éditoriales** de l'écosystème HERITIA :

1. l'entrée depuis le dépôt Git `heritia-docs` ;
2. l'entrée directe depuis l'interface HERITIA Admin.

Ces deux entrées ne publient jamais directement sur HERITIA Web. Elles créent toutes les deux une **révision éditoriale** qui doit être contrôlée, approuvée, puis publiée sur un ou plusieurs canaux.

## Vue d'ensemble

```text
ENTRÉE 1 — heritia-docs                    ENTRÉE 2 — HERITIA Admin
Markdown + JSON                            Formulaires + éditeur
        ↓                                           ↓
Parseur et validation                     Validation de l'API Admin
        ↓                                           ↓
Knowledge Bundle JSON                     Payload JSON normalisé
        ↓                                           ↓
Révision GIT_IMPORT                        Révision ADMIN_EDITOR
        └──────────────────────┬────────────────────┘
                               ↓
                  Workflow éditorial commun
             DRAFT → SUBMITTED → IN_REVIEW
                               ↓
             APPROVED ou CHANGES_REQUESTED
                               ↓
                    Publication par canal
                WEB | GUARDIAN | GAMEPLAY
                               ↓
                     Tables PostgreSQL
                               ↓
           HERITIA Web, Gardien et application Quiz
```

| Élément | Entrée depuis `heritia-docs` | Entrée depuis HERITIA Admin |
|---|---|---|
| Utilisateur principal | chercheur, documentaliste, développeur éditorial | rédacteur, relecteur ou administrateur |
| Forme de saisie | fichiers Markdown et JSON | formulaires et éditeurs visuels |
| Contrôle initial | schémas, identifiants, liens et références | validation du formulaire et de l'API |
| Origine enregistrée | `GIT_IMPORT` | `ADMIN_EDITOR` |
| Référence d'origine | commit Git dans `sourceRevision` | identité Admin et journal d'audit |
| Première étape | import d'un Knowledge Bundle | création d'un élément et de sa révision |
| Publication immédiate | non | non |

La version visible par le public n'est donc ni le dernier commit Git, ni le dernier brouillon Admin. C'est la dernière révision **approuvée et affectée à un canal de publication**.

## 1. Entrée depuis le dépôt `heritia-docs`

Cette voie est adaptée au travail documentaire de fond : corpus importants, rédaction longue, citations précises, révision par Git et quiz maintenus comme fichiers.

### Flux du dépôt

```text
Fichiers Markdown et JSON dans heritia-docs
                    ↓
Validation des identifiants, sources, statuts et formats
                    ↓
Création d'un Knowledge Bundle JSON
                    ↓
Création d'une ContentRevision avec origin = GIT_IMPORT
                    ↓
Revue et approbation dans HERITIA Admin
                    ↓
Publication vers WEB, GUARDIAN ou GAMEPLAY
                    ↓
Matérialisation dans les tables PostgreSQL
                    ↓
Lecture par les API HERITIA
```

Le dépôt est une entrée éditoriale versionnée. Un `git commit` identifie le lot importé, mais un commit seul ne rend rien public : la révision doit encore être validée et publiée.

### Les fichiers écrits par les chercheurs

Deux formats sont utilisés :

- Markdown pour les connaissances lisibles et révisables par des humains ;
- JSON pour les objets fortement structurés, notamment les quiz, manifestes et lots d'ingestion.

Les PDF, vidéos, images et documents originaux ne sont pas copiés dans ce dépôt. Le dossier `15-sources` conserve leurs métadonnées, empreintes et statuts.

### Fichier Markdown : une fiche de connaissance

Chaque sujet possède un `README.md`. Un petit sujet peut tenir dans un seul fichier. Un sujet important peut répartir ses sections dans plusieurs fichiers.

Exemple :

```text
03-royaumes-et-societes-precoloniales/
└── peuples-mbuti-ituri/
    ├── README.md
    ├── general.md
    ├── heritage.md
    ├── sources.md
    ├── verification.md
    ├── guardian.md
    ├── relationships.md
    └── quiz/
        └── identites-langues-et-sources.json
```

#### En-tête obligatoire

Le `README.md` commence par un en-tête YAML :

```yaml
---
id: KN-PEUPLES-MBUTI-ITURI
title: Peuples mbuti de la forêt de l'Ituri
kind: topic
status: partially_verified
periods: [longue-duree, precolonial, colonial, contemporary]
places: [foret-de-lituri]
updatedAt: 2026-10-24
---
```

Champs essentiels :

| Champ | Fonction |
|---|---|
| `id` | identifiant stable du nœud, toujours sous la forme `KN-*` |
| `title` | titre public proposé |
| `kind` | type de connaissance : sujet, personne, lieu, langue, événement, patrimoine, etc. |
| `status` | niveau éditorial réel du contenu |
| `periods` | périodes reliées au sujet |
| `places` | lieux reliés au sujet |
| `updatedAt` | date de la dernière révision documentaire |

L'identifiant ne change pas si le titre est corrigé.

#### Corps Markdown

Le corps contient les sections HERITIA pertinentes : résumé, contexte, localisation, chronologie, personnes, événements, héritage, vérification, pédagogie, Gardien et relations.

Les affirmations importantes ne doivent pas rester cachées dans un paragraphe. Elles sont déclarées sous forme atomique :

```markdown
| ID | Type | Affirmation | Confiance | Source |
|---|---|---|---|---|
| `CLM-MBUTI-002` | fait | Les groupes décrits ne parlent pas une langue unique. | forte | `SRC-BAHUCHET-1991-MBUTI`, PDF pp. 5-6 |
```

Pour être importable, une affirmation comporte :

- un identifiant `CLM-*` unique ;
- un type explicite ;
- une phrase compréhensible hors du tableau ;
- un niveau de confiance ;
- un identifiant `SRC-*` existant ;
- un locator : page, section, cote ou repère temporel.

#### Conversion du Markdown

| Markdown | Table cible |
|---|---|
| en-tête du sujet | `KnowledgeNode` |
| alias et variantes de nom | `NodeAlias` |
| sections du dossier | `ContentBlock` |
| ligne `CLM-*` | `Claim` |
| source et page de la ligne | `ClaimCitation` |
| tableau `SOURCE → RELATION → CIBLE` | `Relation` et `RelationCitation` |
| fichier `guardian.md` | `GuardianCard` et `GuardianClaim` |
| proposition d'aventure | `Experience` |

Le parseur ne doit pas deviner un fait manquant. Une section libre sans identifiant peut être affichée comme bloc éditorial, mais elle ne devient pas automatiquement une `Claim` vérifiée.

#### Conversion des statuts Markdown

Les noms humains du dépôt sont normalisés avant insertion :

| Statut du Markdown | Statut PostgreSQL |
|---|---|
| `draft` | `DRAFT` |
| `partially_verified` | `NEEDS_REVIEW` |
| `needs_review` | `NEEDS_REVIEW` |
| `verified` | `VERIFIED` |
| `contested` | `CONTESTED` |
| `archived` | `ARCHIVED` |

`inventory_only`, `needs_ocr`, `needs_transcription` et `metadata_only` sont des statuts de source. Ils ne doivent pas être convertis en contenu public vérifié.

### Fichier JSON : les quiz

Les quiz sont écrits en JSON parce que leurs questions, options, scores et règles de progression doivent être validés sans ambiguïté.

Le contrat officiel est [`../quiz/quiz.schema.json`](../quiz/quiz.schema.json).

Exemple simplifié :

```json
{
  "schemaVersion": "1.0.0",
  "externalId": "QUIZ-MBUTI-IDENTITES-001",
  "slug": "mbuti-identites-langues-et-sources",
  "subjectId": "KN-PEUPLES-MBUTI-ITURI",
  "title": "Noms, langues et histoire de l'Ituri",
  "locale": "fr-CD",
  "status": "NEEDS_REVIEW",
  "passingScorePercent": 70,
  "progression": {
    "baseXp": 30,
    "firstPassBonusXp": 20,
    "maxRepeatXp": 5,
    "masteryTags": ["mbuti", "ituri"]
  },
  "learningObjectives": ["Reconnaître la diversité linguistique documentée."],
  "questions": [
    {
      "externalId": "QST-MBUTI-002",
      "type": "TRUE_FALSE",
      "prompt": "Les groupes décrits parlent tous une seule langue.",
      "difficulty": 1,
      "points": 10,
      "claimIds": ["CLM-MBUTI-002"],
      "sourceIds": ["SRC-BAHUCHET-1991-MBUTI"],
      "options": [
        {"id": "vrai", "text": "Vrai", "isCorrect": false, "feedback": "La source documente plusieurs langues."},
        {"id": "faux", "text": "Faux", "isCorrect": true, "feedback": "La diversité linguistique est documentée."}
      ],
      "explanation": "La source cite notamment kisua, efe et asua."
    }
  ]
}
```

#### Contrôles d'un quiz

L'import est refusé si :

- `subjectId` ne correspond à aucun sujet Markdown ;
- un `claimId` n'existe pas ;
- un `sourceId` n'existe pas ;
- une question à choix unique ne possède pas exactement une bonne réponse ;
- les points, la difficulté ou le seuil sont hors limites ;
- une bonne réponse dépend uniquement d'une affirmation inconnue, rejetée ou non vérifiée ;
- le quiz demande un gain d'XP alors qu'il n'est pas publié sur `GAMEPLAY`.

#### Conversion du quiz

| JSON | Table cible |
|---|---|
| racine du quiz | `Quiz` |
| entrée de `questions` | `QuizQuestion` |
| entrée de `options` | `QuizOption` |
| `claimIds` | `QuizQuestionClaim` |
| tentative future d'un joueur | `QuizAttempt` |
| réponses sélectionnées | `QuizResponse` et `QuizResponseOption` |

`isCorrect` est conservé dans la base privée. Il est supprimé des réponses de l'API publique avant que le joueur soumette sa tentative.

### Fichier JSON : le manifeste des sources

Le fichier [`../../15-sources/manifest.json`](../../15-sources/manifest.json) décrit les fichiers documentaires sans les copier dans Git.

Pour chaque fichier, il conserve notamment :

```json
{
  "name": "Bahuchet-Mbuti-Dapper.pdf",
  "size": 414702,
  "sha256": "6fda4f48...",
  "sourceId": "SRC-BAHUCHET-1991-MBUTI",
  "status": "analyzed"
}
```

Le SHA-256 est l'identifiant technique du fichier. Deux fichiers portant la même empreinte sont des doublons, même si leurs noms diffèrent.

Le manifeste alimente `Source` et `SourceAsset`. Les résultats OCR ou transcriptions alimentent ensuite `ExtractionRun` et `ExtractedFragment`.

Un exemple complet de page web, avec métadonnées HTTP, fiche de connaissance et projection d'ingestion, est disponible dans [`examples/ambardc-web-source-bundle.json`](examples/ambardc-web-source-bundle.json). Une réponse web non archivée conserve son empreinte dans `Source.metadata`; elle ne crée un `SourceAsset` que lorsqu'un instantané est réellement stocké.

### Création du Knowledge Bundle

Le service d'import regroupe les fichiers Markdown et JSON dans un lot conforme à [`bundle.schema.json`](bundle.schema.json).

```json
{
  "schemaVersion": "1.0.0",
  "sourceRevision": "COMMIT_GIT",
  "nodes": [],
  "sources": [],
  "claims": [],
  "relations": [],
  "quizzes": []
}
```

Ce bundle est normalement généré par le futur importeur ; les chercheurs ne doivent pas le reconstruire manuellement à chaque modification.

Le bundle contient uniquement les données structurées nécessaires à l'ingestion. Les fichiers Markdown restent la forme de travail humaine.

### Création de la révision `GIT_IMPORT`

Après validation, l'importeur :

1. lit le commit Git courant ;
2. calcule le checksum normalisé du bundle ;
3. ouvre un `IngestionRun` ;
4. crée ou retrouve un `EditorialItem` pour chaque sujet, quiz ou carte du Gardien ;
5. crée une `ContentRevision` avec `origin = GIT_IMPORT` ;
6. enregistre la version du schéma et le commit dans `sourceRevision` ;
7. termine l'ingestion dans une transaction.

Réexécuter le même commit et le même bundle ne crée pas de doublon.

## 2. Entrée directe depuis HERITIA Admin

Cette voie est adaptée aux ajouts quotidiens : création d'une fiche depuis un formulaire, correction rapide, préparation d'un quiz, ajout d'une carte du Gardien ou gestion d'un média sans modifier Git manuellement.

### Flux de l'interface Admin

```text
Connexion d'un utilisateur autorisé
                    ↓
Choix du type de contenu
                    ↓
Saisie dans un formulaire HERITIA Admin
                    ↓
Validation locale puis validation API
                    ↓
Création ou réutilisation d'un EditorialItem
                    ↓
Création d'une ContentRevision
origin = ADMIN_EDITOR, status = DRAFT
                    ↓
Soumission, revue et approbation
                    ↓
Publication vers WEB, GUARDIAN ou GAMEPLAY
```

### Étape 1 — Choisir le type de contenu

L'interface propose un formulaire adapté à l'objet créé :

| Type Admin | Contenu produit | Canal habituel |
|---|---|---|
| `KNOWLEDGE_NODE` | sujet, personne, lieu, langue, événement ou patrimoine | `WEB` |
| `SOURCE` | référence et métadonnées documentaires | usage interne, puis citations |
| `QUIZ` | quiz, questions, réponses et progression | `GAMEPLAY` |
| `EXPERIENCE` | aventure ou expérience pédagogique | `WEB` ou `GAMEPLAY` |
| `GUARDIAN_CARD` | réponse ou carte contextuelle du Gardien | `GUARDIAN` |
| `MEDIA` | image, audio, vidéo et informations de droits | selon le contenu associé |

Le choix du type détermine les champs visibles, mais les identifiants restent les mêmes que dans le dépôt : `KN-*`, `CLM-*`, `SRC-*`, `QUIZ-*`, etc.

### Étape 2 — Créer l'élément éditorial

Lors du premier enregistrement, l'interface appelle :

```http
POST /admin/v1/editorial-items
```

Exemple de données envoyées par le formulaire :

```json
{
  "externalId": "ED-KN-PEUPLES-MBUTI-ITURI",
  "contentType": "KNOWLEDGE_NODE",
  "targetExternalId": "KN-PEUPLES-MBUTI-ITURI",
  "title": "Peuples mbuti de la forêt de l'Ituri",
  "locale": "fr-CD"
}
```

L'API crée un `EditorialItem`. Cet objet représente le contenu dans le workflow, mais il ne contient pas encore une version publiable.

Si `targetExternalId` existe déjà, l'interface doit ouvrir cet élément au lieu de créer un doublon.

### Étape 3 — Enregistrer un brouillon

Chaque sauvegarde importante crée une nouvelle version par :

```http
POST /admin/v1/editorial-items/{externalId}/revisions
```

Exemple simplifié :

```json
{
  "origin": "ADMIN_EDITOR",
  "schemaVersion": "1.0.0",
  "payload": {
    "externalId": "KN-PEUPLES-MBUTI-ITURI",
    "title": "Peuples mbuti de la forêt de l'Ituri",
    "locale": "fr-CD",
    "status": "NEEDS_REVIEW",
    "blocks": [
      {
        "kind": "SUMMARY",
        "body": "Résumé rédigé dans HERITIA Admin."
      }
    ],
    "claims": [
      {
        "externalId": "CLM-MBUTI-002",
        "statement": "Les groupes décrits ne parlent pas une langue unique.",
        "confidence": "HIGH",
        "citations": [
          {
            "sourceId": "SRC-BAHUCHET-1991-MBUTI",
            "locator": "PDF pp. 5-6"
          }
        ]
      }
    ]
  }
}
```

Le serveur :

1. vérifie l'identité et le rôle de l'utilisateur ;
2. valide la structure du `payload` selon le type de contenu ;
3. contrôle les identifiants, sources, citations et relations ;
4. calcule un checksum SHA-256 du contenu normalisé ;
5. incrémente le numéro de version ;
6. crée une `ContentRevision` avec `origin = ADMIN_EDITOR` et `status = DRAFT` ;
7. écrit un `AdminAuditEvent` avec l'auteur et l'action réalisée.

Un brouillon Admin ne modifie pas automatiquement les fichiers Markdown ou JSON de `heritia-docs`.

### Étape 4 — Ajouter un quiz depuis Admin

Le formulaire de quiz produit le même objet logique que le fichier JSON du dépôt. Il doit demander au minimum :

- l'identifiant `QUIZ-*` et le sujet `KN-*` associé ;
- le titre, la langue et le seuil de réussite ;
- les règles d'XP ;
- les questions et leurs options ;
- les bonnes réponses, explications, `claimIds` et `sourceIds`.

Avant l'enregistrement, l'interface peut signaler les erreurs. L'API refait toujours les mêmes contrôles côté serveur. L'interface ne suffit jamais comme unique protection.

Une révision de quiz approuvée ne devient jouable qu'après sa publication sur le canal `GAMEPLAY`.

### Étape 5 — Soumettre le brouillon

Lorsque le rédacteur estime le contenu prêt :

```http
POST /admin/v1/revisions/{externalId}/submit
```

La révision passe de `DRAFT` à `SUBMITTED`, puis à `IN_REVIEW`. Elle est verrouillée pour empêcher qu'une modification silencieuse change le contenu en cours de contrôle. Une correction demandée produit une nouvelle révision.

## 3. Workflow commun aux deux entrées

À partir de la création de `ContentRevision`, les deux voies utilisent exactement les mêmes règles.

| Propriété | Import du dépôt | Saisie Admin |
|---|---|---|
| `origin` | `GIT_IMPORT` | `ADMIN_EDITOR` |
| `sourceRevision` | commit Git importé | facultatif |
| `createdBy` | identité technique d'import | utilisateur Admin connecté |
| `payload` | produit par le Knowledge Bundle | produit par les formulaires |
| `checksum` | calculé par le service | calculé par le service |
| état initial | `DRAFT` | `DRAFT` |

### Revue dans HERITIA Admin

Une révision importée apparaît dans Admin comme une proposition :

```text
DRAFT → SUBMITTED → IN_REVIEW → APPROVED
```

Le relecteur voit :

- les blocs Markdown ;
- les affirmations et leurs pages ;
- les relations ;
- les règles du Gardien ;
- les quiz et les affirmations utilisées par chaque réponse ;
- les différences avec la version déjà publiée.

Une correction faite dans Admin crée une nouvelle révision `ADMIN_EDITOR`. Elle ne modifie pas silencieusement la révision Git d'origine.

La décision de revue est enregistrée par :

```http
POST /admin/v1/revisions/{externalId}/reviews
```

Les décisions possibles sont `APPROVE`, `REQUEST_CHANGES` et `REJECT`.

### Publication et matérialisation

Après approbation, le publieur choisit les canaux :

```text
WEB           → KnowledgeNode, ContentBlock, Claim, Relation
GUARDIAN      → GuardianCard, GuardianClaim et contexte cité
GAMEPLAY      → Quiz, QuizQuestion et QuizOption
ADMIN_PREVIEW → prévisualisation privée
```

La matérialisation s'effectue dans une transaction : soit toute la nouvelle version devient visible, soit l'ancienne reste active.

Une publication ne modifie pas les tables de progression des joueurs. Les anciennes tentatives conservent le numéro de version du quiz joué.

La publication utilise :

```http
PUT /admin/v1/publications
```

Le couple `EditorialItem + canal` pointe vers une seule révision active. Publier une nouvelle version remplace atomiquement l'ancienne version sur ce canal sans effacer l'historique.

## 4. Quand les deux entrées modifient le même contenu

Les deux voies partagent `targetExternalId`. Par exemple, `KN-PEUPLES-MBUTI-ITURI` désigne le même sujet qu'il arrive de Git ou d'Admin.

Elles ne doivent cependant jamais s'écraser automatiquement :

1. l'import Git crée une révision `GIT_IMPORT` ;
2. une correction Admin crée une autre révision `ADMIN_EDITOR` ;
3. chaque révision garde son auteur, son checksum et son origine ;
4. la comparaison de versions montre les différences ;
5. un relecteur choisit, corrige ou fusionne le contenu ;
6. seule la révision approuvée est publiée.

Il n'existe donc pas de synchronisation bidirectionnelle implicite. Une modification Admin ne réécrit pas Git et un nouvel import Git n'écrase pas un brouillon Admin. Un futur outil d'export pourra proposer une modification du dépôt, mais cette opération devra être explicite et révisée.

## 5. Modifier ou retirer un contenu

### Correction

- conserver le même `KN-*`, `CLM-*` ou `QUIZ-*` si l'objet reste conceptuellement le même ;
- depuis le dépôt : modifier le fichier, créer un commit et relancer l'import ;
- depuis Admin : ouvrir l'élément et créer une nouvelle révision ;
- faire approuver puis publier la nouvelle version.

### Suppression éditoriale

Un fichier supprimé de Git ne provoque pas une suppression physique automatique. Le contenu est d'abord marqué `ARCHIVED` ou dépublié. Les sources, révisions, audits et anciennes tentatives restent conservés.

Depuis Admin, la dépublication utilise :

```http
DELETE /admin/v1/publications/{itemExternalId}/{channel}
```

Elle retire le contenu du canal demandé sans supprimer son historique.

## 6. Résultat dans les applications

| Canal | Consommateur | Données principales |
|---|---|---|
| `WEB` | HERITIA Web | nœuds, blocs, affirmations, sources, relations et médias autorisés |
| `GUARDIAN` | Gardien de la Mémoire | cartes, affirmations citées, contexte et règles de réponse |
| `GAMEPLAY` | moteur de quiz | quiz, questions, options et règles de progression |
| `ADMIN_PREVIEW` | prévisualisation Admin | version privée avant publication publique |

Le moteur de quiz enregistre ensuite les tentatives, réponses, scores, XP et maîtrises dans les tables de progression. Ces données de joueur ne retournent ni dans Git ni dans le contenu éditorial Admin.

## 7. Ce qui existe et ce qui reste à implémenter

Déjà défini et validé dans ce dépôt :

- modèle Markdown des sujets ;
- manifeste des sources ;
- schéma JSON des quiz ;
- schéma JSON du bundle ;
- schéma PostgreSQL/Prisma ;
- API Knowledge, Admin et Gameplay ;
- états de revue et canaux de publication.

Reste à développer dans les dépôts applicatifs :

- parseur Markdown et générateur du bundle ;
- upload vers le stockage documentaire ;
- workers OCR et transcription ;
- service d'ingestion transactionnel ;
- écrans HERITIA Admin ;
- matérialiseur des révisions publiées ;
- implémentation des trois API.

## 8. Checklist pour une entrée depuis le dépôt

- [ ] Le sujet possède un `KN-*` stable.
- [ ] Chaque affirmation importante possède un `CLM-*`.
- [ ] Chaque `CLM-*` possède au moins un `SRC-*` et un locator.
- [ ] Les interprétations et hypothèses sont nommées comme telles.
- [ ] Les relations possèdent source, type, cible et citation.
- [ ] Les médias ont un statut de droits.
- [ ] Les quiz sont conformes au schéma JSON.
- [ ] Chaque question référence des affirmations existantes.
- [ ] Les contenus non vérifiés restent `NEEDS_REVIEW`.
- [ ] Aucun chemin local ou secret n'est destiné à l'API publique.

## 9. Checklist pour une entrée depuis HERITIA Admin

- [ ] L'utilisateur possède le rôle nécessaire.
- [ ] Le bon type de contenu est sélectionné.
- [ ] Le `targetExternalId` est stable et ne crée pas de doublon.
- [ ] Les affirmations importantes possèdent une source et un locator.
- [ ] Les relations pointent vers des identifiants existants.
- [ ] Les droits des médias sont renseignés.
- [ ] Les questions du quiz citent leurs affirmations et leurs sources.
- [ ] La révision est enregistrée comme `ADMIN_EDITOR`.
- [ ] Le brouillon est soumis à une autre étape de revue.
- [ ] Seule une révision approuvée est publiée.
- [ ] Le canal choisi correspond à l'usage attendu.

