# Extraction, quiz et publication

Ce workflow complète le modèle de recherche. Il relie les documents sources, HERITIA Admin, les expériences de jeu, HERITIA Web et le Gardien de la Mémoire.

## 1. Réception et inventaire

1. calculer l'empreinte du fichier ;
2. détecter les doublons ;
3. relever auteur, titre, édition, date, langue et territoire ;
4. qualifier le support : texte, scan, page web, image, audio ou vidéo ;
5. attribuer un statut réel : exploitable, partiel, OCR requis, transcription requise, hors périmètre ou exclu comme preuve.

Le fichier source n'est jamais directement transformé en contenu public.

## 2. Extraction contrôlée

L'extracteur travaille par sujet et produit des affirmations atomiques `CLM-*`. Chaque affirmation conserve :

- son type : fait, interprétation, témoignage, hypothèse, contradiction, inconnu ou élément à vérifier ;
- le texte reformulé sans copie extensive ;
- un niveau de confiance ;
- une ou plusieurs sources ;
- une page, section ou plage temporelle ;
- une note expliquant ce que la source permet réellement d'établir.

Un OCR ou une transcription automatique reste un brouillon jusqu'au contrôle humain sur le support original.

## 3. Structuration HERITIA

Les affirmations sont regroupées dans les vingt sections de la fiche HERITIA, puis reliées aux personnes, lieux, événements, organisations, langues et éléments patrimoniaux concernés.

La relation `SOURCE → TYPE_DE_RELATION → CIBLE` possède sa propre citation. Une relation n'hérite pas automatiquement de la confiance du sujet.

## 4. Vérification éditoriale

Avant soumission dans HERITIA Admin :

- les faits sensibles sont corroborés ;
- les contradictions restent visibles ;
- les droits des médias sont documentés ;
- les informations hors périmètre sont isolées ;
- les contenus concernant une communauté vivante reçoivent la revue culturelle nécessaire.

## 5. Création des quiz

Un quiz est dérivé des affirmations, jamais directement d'un PDF.

Chaque question doit contenir :

- un identifiant stable `QST-*` ;
- un ou plusieurs `claimIds` ;
- les `sourceIds` correspondants ;
- une difficulté et un nombre de points ;
- les choix et retours pédagogiques ;
- une explication qui ne dépasse pas les affirmations citées.

Une affirmation `UNKNOWN`, `NEEDS_VERIFICATION` ou rejetée ne peut pas déterminer une bonne réponse. Une affirmation contestée peut être utilisée uniquement dans une question qui enseigne explicitement la controverse.

## 6. Cycle HERITIA Admin

```text
DRAFT
  -> SUBMITTED
  -> IN_REVIEW
  -> APPROVED -> SCHEDULED -> PUBLISHED
  -> CHANGES_REQUESTED -> nouvelle révision
  -> REJECTED ou WITHDRAWN
```

Chaque sauvegarde significative crée une révision immuable. L'identité externe de l'auteur, du relecteur et du publieur est journalisée. En production, une même personne ne devrait pas approuver seule une modification sensible qu'elle vient de créer.

Le système accepte deux origines :

- `GIT_IMPORT` pour les dossiers documentaires validés ;
- `ADMIN_EDITOR` pour les contenus créés dans HERITIA Admin.

Dans les deux cas, la publication matérialise un snapshot approuvé. Le Gardien ne lit jamais le brouillon de travail.

## 7. Publication multicanal

Une révision approuvée est publiée séparément vers :

- `WEB` : fiches, cartes, chronologies et patrimoine ;
- `GUARDIAN` : affirmations, citations, contradictions et garde-fous ;
- `GAMEPLAY` : quiz et expériences validés ;
- `ADMIN_PREVIEW` : prévisualisation non publique.

Dépublier un canal ne supprime ni la révision, ni les sources, ni l'historique d'audit.

## 8. Progression des joueurs

- le serveur calcule le score ; le client ne décide jamais du résultat ;
- la tentative conserve la version exacte du quiz ;
- un identifiant d'idempotence empêche de créditer deux fois la même soumission ;
- l'XP est émise par des événements immuables ;
- les répétitions peuvent consolider la maîtrise, mais leur XP est plafonnée ;
- un quiz non publié ne produit pas d'XP ;
- les données de joueur utilisent un identifiant pseudonyme externe, sans stocker l'email dans la base de connaissances.

## 9. Gardien de la Mémoire

Le Gardien reçoit uniquement un contexte matérialisé pour le canal `GUARDIAN`. Ce contexte indique les affirmations autorisées, leurs citations, leurs statuts, les contradictions et les consignes propres au sujet. Si aucune réponse suffisamment vérifiée n'existe, le Gardien le dit explicitement.

