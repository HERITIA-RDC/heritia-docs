# Conventions de nommage

## Fichiers et dossiers

- minuscules, caractères ASCII, mots séparés par des tirets ;
- pas d'espace, d'accent ou de ponctuation décorative ;
- un nom stable décrit le sujet, pas le fichier importé ;
- `README.md` est le point d'entrée humain d'un sujet modulaire.

Exemples : `peuples-mbuti-ituri`, `paul-panda-farnana`, `etat-independant-du-congo`.

## Identifiants

| Objet | Forme |
|---|---|
| source | `SRC-AUTEUR-ANNEE-MOTCLE` |
| affirmation | `CLM-SUJET-NNN` |
| nœud de connaissance | `KN-SUJET` |
| relation | `REL-SUJET-NNN` |
| média | `MED-SUJET-NNN` |

L'identifiant ne change pas quand le titre d'affichage est corrigé.

## Dates

- date complète : `YYYY-MM-DD` ;
- mois connu : `YYYY-MM` ;
- année connue : `YYYY` ;
- intervalle : champs `start` et `end` ;
- date incertaine : conserver la valeur proposée avec `precision: approximate` et une note.

## Pages et repères

- `PDF p. 14` désigne la page du fichier ;
- `p. 111 (imprimée)` désigne la pagination de l'ouvrage ;
- une page web utilise le titre de section et la date de consultation ;
- une vidéo utilise `HH:MM:SS-HH:MM:SS` après transcription.

## Relations

Les types de relations sont en majuscules et expriment un sens précis : `EST_SITUE_DANS`, `PARTICIPE_A`, `APPARTIENT_A`, `INFLUENCE`, `SUCCEDE_A`, `DOCUMENTE`, `PARLE_LANGUE`, `A_POUR_PATRIMOINE`.
