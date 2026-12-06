# HERITIA DOCS


> La mémoire documentaire de HERITIA — une base de connaissances historique, culturelle et patrimoniale dédiée à la République Démocratique du Congo.


---


## À propos


`heritia-docs` est le repository documentaire officiel de HERITIA.


Il rassemble, structure, vérifie et organise les connaissances historiques, culturelles, géographiques et patrimoniales qui alimenteront la plateforme HERITIA.


Ce repository n'a pas pour objectif de stocker simplement des livres, des articles ou des documents.


Son objectif est de transformer différentes sources documentaires en une **mémoire structurée, vérifiable et interconnectée**, capable d'alimenter les différentes expériences de HERITIA.


Les sources sont utilisées pour reconstruire la mémoire.


La mémoire est ensuite organisée en connaissances.


Les connaissances sont reliées entre elles.


Ces relations permettent finalement à HERITIA de transformer l'information en exploration, en apprentissage et en aventure.


---


# La philosophie de HERITIA


HERITIA ne doit pas être une encyclopédie dans laquelle l'utilisateur vient simplement lire des informations.


L'objectif est de lui permettre de **partir à la découverte de son histoire**.


Une information peut devenir :

```
- une découverte ;
- une question ;
- un indice ;
- une rencontre avec un personnage ;
- un lieu à explorer ;
- un événement à comprendre ;
- une connexion avec une autre période ;
- une mission ;
- un quiz ;
- une expédition ;
- un élément de patrimoine à découvrir.
```

Le contenu documentaire constitue donc la base invisible de l'expérience utilisateur.


---


# Le principe fondamental


HERITIA-DOCS suit une séparation fondamentale entre quatre niveaux :

```
SOURCE
   │
   ▼
CONNAISSANCE
   │
   ▼
RELATIONS
   │
   ▼
EXPÉRIENCE
```
## 1. Source

La source est le document à partir duquel une information est obtenue.
```
Exemples :

livre ;
article scientifique ;
archive ;
document officiel ;
témoignage ;
recherche universitaire ;
musée ;
site institutionnel ;
autre source fiable.
```
Une source doit toujours être identifiable.

## 2. Connaissance

La connaissance correspond aux informations extraites et structurées à partir des sources.
```
Elle peut concerner :

une période ;
un événement ;
une personne ;
un lieu ;
une organisation ;
un peuple ;
un royaume ;
une tradition ;
une langue ;
un monument ;
un objet ;
une pratique culturelle ;
etc.
```
Une connaissance ne doit pas être simplement copiée depuis une source.

Elle doit être comprise, structurée, contextualisée et accompagnée de sa provenance.

## 3. Relations

Les connaissances de HERITIA ne doivent pas rester isolées.

Elles doivent pouvoir être reliées.
```
Par exemple :

PERSONNAGE
    │
    ├── a vécu à → LIEU
    │
    ├── a participé à → ÉVÉNEMENT
    │
    ├── appartient à → GROUPE
    │
    └── est associé à → PATRIMOINE

Ou :

ÉVÉNEMENT
    │
    ├── se déroule pendant → PÉRIODE
    │
    ├── se déroule à → LIEU
    │
    ├── implique → PERSONNAGES
    │
    └── provoque → CONSÉQUENCES

Ces relations permettront progressivement de construire un véritable graphe de connaissances HERITIA.
```

## 4. Expérience

Les connaissances et leurs relations alimentent ensuite les expériences proposées par HERITIA.

Elles peuvent être utilisées dans :
```
les articles ;
la chronologie ;
les musées ;
les expéditions ;
les quiz ;
le passeport culturel ;
la carte interactive ;
les galeries ;
la recherche intelligente ;
le Gardien de la Mémoire ;
les futures expériences éducatives et interactives.
Le Gardien de la Mémoire
```
Le Gardien de la Mémoire est l'une des principales raisons pour lesquelles cette documentation doit être structurée correctement.

Le Gardien ne doit pas simplement réciter des informations.

Il doit pouvoir utiliser les connaissances documentées pour guider l'utilisateur à travers une histoire.
```
Par exemple :

Découverte
    ↓
Question
    ↓
Indice
    ↓
Exploration
    ↓
Explication
    ↓
Connexion
    ↓
Nouvelle découverte

Une connaissance peut donc devenir le point de départ d'une nouvelle aventure.

Le Gardien doit également pouvoir retrouver les relations entre les informations.

Par exemple :

Lieu
 ↓
Personnage
 ↓
Événement
 ↓
Période
 ↓
Patrimoine
 ↓
Nouvelle histoire
```
La documentation doit donc être suffisamment structurée pour permettre au Gardien de naviguer dans la mémoire plutôt que de simplement rechercher des paragraphes.

Les sources ne définissent pas la mémoire

Une règle fondamentale de heritia-docs est :

Les sources servent à construire la mémoire. Elles ne définissent pas l'organisation de la mémoire.

Un livre peut couvrir plusieurs siècles.

Un article peut parler simultanément d'un personnage, d'un événement et d'un lieu.

Une archive peut apporter une information concernant plusieurs périodes.

Nous ne devons donc pas organiser HERITIA uniquement selon les documents utilisés.
```
Par exemple, nous ne voulons pas construire :

livre-1/
livre-2/
livre-3/
```

Nous voulons plutôt extraire les connaissances et les organiser selon les sujets auxquels elles appartiennent.

La source reste néanmoins conservée comme référence afin de garantir la traçabilité.

# Architecture du repository
```
heritia-docs/
│
├── README.md
│
├── 00-guides/
│   ├── research-model.md
│   ├── classification.md
│   ├── naming-conventions.md
│   ├── quality-control.md
│   ├── adventure-model.md
│   └── extraction-publication-workflow.md
│
├── 01-prehistoire/
│
├── 02-antiquite-et-premieres-civilisations/
│
├── 03-royaumes-et-societes-precoloniales/
│
├── 04-traite-atlantique-et-mondes-connectes/
│
├── 05-periode-coloniale/
│
├── 06-lutte-et-independance/
│
├── 07-premiere-republique/
│
├── 08-zaire/
│
├── 09-rdc-contemporaine/
│
├── 10-grands-evenements/
│
├── 11-themes-transversaux/
│
├── 12-personnages/
│
├── 13-lieux-et-territoires/
│
├── 14-patrimoine/
│
├── 15-sources/
│   ├── livres/
│   ├── articles/
│   ├── archives/
│   ├── recherches-academiques/
│   ├── documents-officiels/
│   ├── temoignages/
│   └── sites-web/
│
├── 16-index/
    ├── people.md
    ├── places.md
    ├── events.md
    ├── periods.md
    ├── heritage.md
    └── relationships.md
│
└── 17-technique/
    ├── api/
    ├── database/
    └── ingestion/
```

# 00 — Guides

Le dossier 00-guides contient les règles communes à toute l'équipe.

Il définit comment :

effectuer une recherche ;
classer une information ;
nommer les fichiers ;
vérifier les informations ;
transformer une connaissance en aventure.

Les documents de ce dossier constituent les règles de référence pour les chercheurs.

01 à 09 — Grandes périodes historiques

Ces dossiers organisent principalement les connaissances selon les grandes périodes de l'histoire de la RDC et des territoires concernés.

Ils permettent de conserver une progression historique cohérente.
```
Les périodes peuvent contenir des recherches concernant :

des sociétés ;
des royaumes ;
des migrations ;
des événements ;
des personnages ;
des lieux ;
des transformations politiques ;
des transformations économiques ;
des transformations sociales ;
des transformations culturelles.
```

Une recherche peut couvrir plusieurs périodes.

Dans ce cas, elle ne doit pas être forcée dans une seule période.

Les connaissances pertinentes doivent être réparties dans les sujets correspondants tout en conservant la source originale.

# 10 — Grands événements

Ce dossier regroupe les événements suffisamment importants pour constituer des sujets historiques majeurs ou traverser plusieurs périodes.
```
Exemples possibles :

10-grands-evenements/
├── independance/
├── crises-politiques-majeures/
├── grands-conflits/
└── grands-mouvements-sociaux/
```
Cette catégorie doit être utilisée lorsqu'un événement possède une importance particulière dans la mémoire collective et mérite d'être retrouvé indépendamment de sa période historique.

# 11 — Thèmes transversaux

Certains sujets ne peuvent pas être correctement représentés par une seule période.

Ils peuvent traverser plusieurs siècles ou plusieurs régions.
```
Exemples :

langues ;
traditions orales ;
migrations ;
systèmes économiques ;
religions et croyances ;
musique ;
danse ;
gastronomie ;
artisanat ;
pratiques sociales ;
transmission des savoirs ;
échanges culturels.

Ces sujets doivent être regroupés dans 11-themes-transversaux.
```
# 12 — Personnages

Ce dossier permet de retrouver les personnes importantes pour la mémoire HERITIA.
```
Une personne peut être liée à :

plusieurs périodes ;
plusieurs événements ;
plusieurs lieux ;
plusieurs organisations ;
plusieurs sujets.
```
Les informations détaillées sur une personne peuvent être conservées ici lorsque celle-ci constitue un sujet autonome.

Les références vers les recherches historiques concernées doivent être conservées.

# 13 — Lieux et territoires

Ce dossier regroupe les lieux importants pour la mémoire historique et culturelle.
```
Exemples :

villes ;
territoires ;
provinces ;
régions historiques ;
royaumes ;
sites archéologiques ;
sites historiques ;
lieux culturels ;
lieux de mémoire ;
paysages patrimoniaux.

Un lieu peut être associé à plusieurs périodes et plusieurs événements.
```
# 14 — Patrimoine
```
Le patrimoine comprend notamment :

Patrimoine matériel
monuments ;
bâtiments ;
sites ;
objets ;
musées ;
artefacts ;
sites archéologiques.
Patrimoine immatériel
traditions ;
langues ;
musiques ;
danses ;
contes ;
pratiques ;
cérémonies ;
gastronomie ;
artisanat ;
connaissances traditionnelles.

Le patrimoine doit être documenté avec son contexte historique et culturel.
```
# 15 — Sources

Ce dossier conserve la provenance documentaire.
```
15-sources/
├── livres/
├── articles/
├── archives/
├── recherches-academiques/
├── documents-officiels/
├── temoignages/
└── sites-web/
```
Les sources ne constituent pas directement les connaissances finales de HERITIA.

Elles servent de base documentaire et permettent de répondre à une question essentielle :

D'où vient cette information ?

Chaque connaissance importante doit pouvoir être reliée à une ou plusieurs sources.

# 16 — Index

Le dossier 16-index sert à créer des points d'accès rapides aux connaissances.

Il pourra progressivement contenir des index permettant de retrouver :
```
les personnes ;
les lieux ;
les événements ;
les périodes ;
le patrimoine ;
les relations.
```
Les index ne remplacent pas les dossiers de connaissances.

Ils servent à faciliter la navigation et la recherche.

# 17 — Intégration technique

Ce dossier isole les contrats d'échange des contenus : architecture de publication, API versionnée, projection PostgreSQL/Prisma et environnement Docker. Il ne remplace pas les dépôts applicatifs. Les contenus créés dans HERITIA Admin sont conservés comme révisions immuables et auditées ; aucun écran ne modifie silencieusement un contenu publié.

Les deux chemins d'entrée — depuis les fichiers de ce dépôt et depuis HERITIA Admin — jusqu'à la base et aux produits sont documentés dans [`17-technique/ingestion/entree-depuis-le-depot.md`](17-technique/ingestion/entree-depuis-le-depot.md).

Le démarrage local complet de PostgreSQL, Docker et Prisma est documenté dans [`17-technique/database/DEMARRAGE-LOCAL.md`](17-technique/database/DEMARRAGE-LOCAL.md).

Le contrat métier des comptes Web, des joueurs et des affiliations institutionnelles est documenté dans [`17-technique/api/utilisateurs-joueurs-affiliations.md`](17-technique/api/utilisateurs-joueurs-affiliations.md).

Structure d'un sujet

Chaque sujet de recherche important doit suivre une structure cohérente.
```
Exemple :

royaume-du-kongo/
│
├── README.md
│
├── general/
├── chronology/
├── people/
├── organizations/
├── places/
├── events/
├── context/
├── heritage/
├── education/
├── adventure/
├── guardian/
├── relationships/
├── media/
├── sources/
└── verification/
```
Cette structure permet de séparer les différentes dimensions d'une connaissance.

Elle permet également au contenu d'être utilisé progressivement par différentes parties de HERITIA.

Le workflow documentaire
```
Le travail documentaire suit le processus suivant :

1. SOURCE
   ↓
2. RECHERCHE
   ↓
3. EXTRACTION
   ↓
4. STRUCTURATION
   ↓
5. VÉRIFICATION
   ↓
6. CLASSIFICATION
   ↓
7. RELATIONS
   ↓
8. INTÉGRATION
   ↓
9. EXPÉRIENCE
```

### 1. Source

Le chercheur sélectionne une ou plusieurs sources pertinentes.

### 2. Recherche

La source est étudiée avec le modèle officiel de recherche HERITIA.

### 3. Extraction

Les informations pertinentes sont extraites :
```
faits ;
dates ;
personnes ;
lieux ;
événements ;
contexte ;
patrimoine ;
témoignages ;
informations pédagogiques ;
etc.
```
### 4. Structuration

Les informations sont organisées selon le modèle HERITIA.

### 5. Vérification

Les informations importantes doivent être vérifiées.

Les contradictions, incertitudes et limites des sources doivent être conservées lorsqu'elles existent.

### 6. Classification

Les connaissances sont placées dans les dossiers appropriés.

### 7. Relations

Les connexions avec les autres connaissances sont identifiées.

### 8. Intégration

Les documents sont envoyés dans le repository selon les règles de contribution du projet.

### 9. Expérience

Les connaissances peuvent ensuite être utilisées pour construire :
```
des articles ;
des expéditions ;
des quiz ;
des cartes ;
des parcours ;
des expériences interactives ;
des interventions du Gardien de la Mémoire.
```

Principe de provenance

Aucune information importante ne doit perdre sa provenance.

Lorsqu'une connaissance est extraite d'une source, nous devons pouvoir retrouver :
```
Connaissance
    ↓
Source
    ↓
Auteur
    ↓
Document
    ↓
Référence
```
Lorsqu'une information provient de plusieurs sources, les différentes sources doivent être indiquées.

La provenance est essentielle pour :
```
la fiabilité ;
la vérification ;
la recherche future ;
la maintenance ;
le travail scientifique ;
les corrections ;
l'évolution du système d'IA.
Principe de prudence historique
```
HERITIA ne doit pas transformer une information incertaine en vérité absolue.

Lorsqu'une source présente :
```
une hypothèse ;
une interprétation ;
une tradition orale ;
un témoignage ;
une estimation ;
une controverse ;
une contradiction entre sources ;
```

cela doit être indiqué.

La documentation doit distinguer autant que possible :
```
FAIT
INTERPRÉTATION
TÉMOIGNAGE
TRADITION
HYPOTHÈSE
INCERTITUDE
CONTROVERSE
```
L'objectif n'est pas de supprimer la complexité de l'histoire.

L'objectif est de la rendre compréhensible.

Documentation et aventure

Une information documentaire n'est pas nécessairement destinée à devenir immédiatement une page visible par l'utilisateur.

Elle peut servir de base à une aventure future.
```
Par exemple :

Connaissance historique
        ↓
Personnage
        ↓
Lieu
        ↓
Événement
        ↓
Indice
        ↓
Question
        ↓
Exploration
        ↓
Découverte

Le contenu doit donc être suffisamment riche pour permettre plusieurs utilisations.

Une même connaissance peut être utilisée dans :

un article ;
une chronologie ;
une expédition ;
un quiz ;
une carte ;
une conversation avec le Gardien ;
une autre aventure.
```

# Rôle des chercheurs

Les chercheurs sont responsables de la construction de la mémoire documentaire.

Ils doivent :
```
rechercher ;
comparer ;
documenter ;
citer ;
vérifier ;
contextualiser ;
structurer ;
signaler les incertitudes ;
identifier les relations ;
proposer des utilisations pédagogiques ;
proposer des possibilités d'aventure.
```

Le travail du chercheur ne consiste donc pas uniquement à trouver des informations.

Il consiste à contribuer à la construction d'une mémoire utilisable.

Qualité avant quantité

HERITIA privilégie :

une information bien documentée plutôt qu'une grande quantité d'informations mal vérifiées.

Une recherche doit être :
```
compréhensible ;
structurée ;
traçable ;
vérifiable ;
contextualisée ;
réutilisable.
```
La quantité de contenu ne doit jamais remplacer la qualité documentaire.

Évolution du repository

heritia-docs est destiné à évoluer avec HERITIA.

La structure actuelle constitue une base.

De nouvelles catégories, périodes, index et relations pourront être ajoutés lorsque le volume de connaissances augmentera.

Toute modification importante de la structure doit cependant rester cohérente avec les principes fondamentaux du repository.

# Vision

HERITIA-DOCS n'est pas seulement une documentation.

C'est la base de connaissances qui permettra à HERITIA de raconter l'histoire de la République Démocratique du Congo de manière :
```
documentée ;
accessible ;
connectée ;
pédagogique ;
interactive ;
exploratoire.
```

Notre objectif final est de permettre à chaque utilisateur de ne pas simplement lire l'histoire, mais de pouvoir la découvrir.
```
La chaîne HERITIA
RECHERCHER
    ↓
COMPRENDRE
    ↓
VÉRIFIER
    ↓
STRUCTURER
    ↓
RELIER
    ↓
TRANSMETTRE
    ↓
EXPLORER
```
Les chercheurs construisent la mémoire.
Les relations donnent vie à la mémoire.
Le Gardien guide à travers la mémoire.
L'aventure permet de la découvrir.

## Licence

Ce projet est protégé par la **HERITIA Proprietary Software License (HPSL 1.0)**.

Le code source est publiquement accessible à des fins de consultation et de transparence. HERITIA demeure un logiciel propriétaire et ne constitue pas un projet Open Source.

Toute réutilisation ou exploitation du code propriétaire, en dehors des permissions expressément accordées, nécessite une autorisation écrite du titulaire des droits.

Les contributions officielles sont réservées aux collaborateurs invités ou autorisés par HERITIA.

Pour plus d'informations, veuillez consulter le fichier [LICENSE.md](./LICENSE.md).

Pour toute demande d'autorisation ou de partenariat : [contact@heritia.org](mailto:contact@heritia.org).

**Copyright © 2026 HERITIA. Tous droits réservés.**

La structure et les règles documentaires sont progressivement établies afin d'assurer une base cohérente, fiable et évolutive pour l'ensemble du projet HERITIA.

Le lot initial inventorié le 24 octobre 2026 est décrit dans [`15-sources/corpus-register.md`](15-sources/corpus-register.md). Les premières fiches intégrées sont volontairement marquées selon leur niveau réel de vérification ; un fichier recensé ou partiellement lu n'est jamais présenté comme intégralement traité.
