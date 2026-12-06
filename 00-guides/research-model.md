# Modèle de recherche HERITIA

Ce document traduit le protocole éditorial fourni dans `HERITIA-promt.pdf` en règles opérationnelles pour ce dépôt.

Le passage de l'extraction à HERITIA Admin, aux quiz, à la progression et au Gardien est défini dans [`extraction-publication-workflow.md`](extraction-publication-workflow.md).

## Principes non négociables

1. Ne jamais inventer une information absente des sources.
2. Séparer explicitement : fait documenté, interprétation d'auteur, témoignage, hypothèse, date approximative, contradiction, inconnu et élément à vérifier.
3. Atomiser : une affirmation importante doit pouvoir être citée, révisée ou réfutée indépendamment.
4. Conserver la provenance : identifiant de source, page ou section, et niveau de confiance.
5. Ne pas recopier une source entière. HERITIA extrait, reformule, contextualise et relie.
6. Préserver les désaccords au lieu de produire une fausse synthèse.
7. Employer les noms que les communautés utilisent pour elles-mêmes quand ils sont documentés, et signaler les catégories externes ou historiquement chargées.

## Unité minimale : l'affirmation

Chaque affirmation structurante comporte au minimum :

```yaml
id: CLM-...
type: fait | interpretation | temoignage | hypothese | date-approximative | contradiction | inconnu | a-verifier
texte: "..."
confiance: faible | moyenne | forte
statut: brouillon | a-verifier | verifie | conteste | rejete
sources:
  - source_id: SRC-...
    localisation: "p. 12" # ou section/chapitre/repère temporel
    note: "Ce que cette source permet réellement d'établir"
```

Une affirmation sans localisation reste `a-verifier`. Une répétition entre deux sites qui se copient ne constitue pas une corroboration indépendante.

## Fiche HERITIA — vingt sections

Un petit sujet peut conserver ces sections dans un seul fichier. Un grand sujet les répartit dans des sous-dossiers, tout en gardant un `README.md` synthétique.

1. Identification du sujet
2. Résumé vérifié
3. Statut historiographique et limites
4. Localisation
5. Chronologie
6. Personnes
7. Organisations, communautés et institutions
8. Contexte
9. Événements
10. Vie sociale, politique, économique ou culturelle
11. Importance historique
12. Héritage matériel et immatériel
13. Mémoire, controverses et représentations
14. Médias et objets documentaires
15. Sources et localisations
16. Vérification, contradictions et lacunes
17. Usages HERITIA
18. Pédagogie
19. Aventure ou expérience
20. Gardien de la Mémoire et relations

## Workflow

```text
source -> inventaire -> extraction -> affirmations -> corroboration
       -> classement -> relations -> validation éditoriale -> usages produit
```

### 1. Inventaire

- calculer l'empreinte du fichier ;
- détecter les doublons ;
- identifier auteur, titre, date, éditeur, type et langue ;
- noter si le texte est exploitable, partiel, scanné ou absent ;
- déterminer le territoire effectivement traité.

### 2. Extraction

- travailler par sujet, pas par ordre des fichiers ;
- conserver le numéro de page PDF et, si différent, le numéro imprimé ;
- distinguer la voix de l'auteur des propos rapportés ;
- ne pas transformer une absence de preuve en preuve d'absence.

### 3. Vérification

- privilégier une source académique, archivistique ou institutionnelle identifiable ;
- vérifier les faits sensibles par au moins une seconde source indépendante ;
- appliquer une prudence renforcée aux chiffres, aux étymologies, aux origines, aux identités, aux violences et aux récits de mort ;
- dater les informations susceptibles d'évoluer.

### 4. Publication

- une fiche `brouillon` n'alimente pas une réponse factuelle du Gardien sans avertissement ;
- une fiche `a-verifier` peut alimenter une piste de recherche, jamais une certitude ;
- une fiche `verifie` peut être affichée par HERITIA Web avec ses citations ;
- une fiche `conteste` présente les positions concurrentes et leurs sources.

## Relations

Toute relation adopte la forme :

```text
SOURCE --TYPE_DE_RELATION--> CIBLE
```

Elle porte sa propre provenance et son propre statut. Les verbes vagues (`lié à`, `associé à`) sont évités quand une relation plus précise est connue.
