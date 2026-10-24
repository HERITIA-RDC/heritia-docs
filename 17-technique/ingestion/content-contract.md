# Contrat d'ingestion documentaire

## Source d'autorité

Les fichiers Markdown et JSON validés dans Git sont une origine éditoriale. HERITIA Admin en est une seconde. Toute entrée devient une `ContentRevision` immuable avec son origine, son auteur et son checksum. Les tables de diffusion sont une projection reconstruisible des révisions approuvées ; les tables de progression joueur sont transactionnelles et ne sont jamais reconstruites par l'ingestion éditoriale.

## Enveloppe de sujet

```json
{
  "externalId": "KN-PEUPLES-MBUTI-ITURI",
  "slug": "peuples-mbuti-ituri",
  "type": "TOPIC",
  "title": "Peuples mbuti de la forêt de l'Ituri",
  "status": "NEEDS_REVIEW",
  "sourceRevision": "git-commit-sha",
  "claims": [],
  "relations": [],
  "contentBlocks": []
}
```

## Règles de transformation

- `externalId` est la clé d'upsert ;
- un slug est unique et stable, avec redirection explicite en cas de renommage ;
- un tableau Markdown d'affirmations devient une collection `Claim` ;
- toute affirmation publiable doit avoir au moins une `ClaimCitation` avec `locator` ;
- une relation devient `Relation`, jamais une simple chaîne dans le corps ;
- les vingt sections HERITIA deviennent des `ContentBlock` ordonnés ;
- un fichier de quiz conforme devient `Quiz`, `QuizQuestion`, `QuizOption` et `QuizQuestionClaim` ;
- une révision Admin conserve le payload complet avant matérialisation ;
- le contenu absent n'est pas généré automatiquement ;
- les fichiers `duplicate` du manifeste créent un seul `Source` et plusieurs `SourceAsset` si leur conservation est utile ;
- les chemins locaux sont transformés en identifiants d'actifs internes et ne sortent pas par l'API.

## Zone d'extraction

Chaque opération OCR, texte natif ou transcription crée un `ExtractionRun`. Les passages utiles deviennent des `ExtractedFragment` avec fichier, méthode, outil, page ou repère temporel, checksum et statut de revue. Une `ClaimCitation` peut viser ce fragment tout en conservant la source et le locator lisible.

Cette zone ne doit pas devenir une copie intégrale d'un ouvrage protégé : elle conserve des fragments nécessaires à la vérification et des notes reformulées. Les scans ou transcriptions longues restent dans le stockage documentaire autorisé.

## Validation bloquante

L'ingestion refuse :

- un identifiant dupliqué ou mal formé ;
- une relation vers un nœud absent sans déclaration de référence externe ;
- un contenu `VERIFIED` sans source ;
- une citation sans repère ;
- un média publiable sans état de droits ;
- une affirmation `FACT` qui ne possède qu'une note IA exclue comme preuve ;
- un statut public pour une source marquée `needs_ocr` sans contrôle humain.
- une question de quiz sans `claimIds` et `sourceIds` ;
- un quiz public fondé sur une affirmation non vérifiée, inconnue ou rejetée ;
- une publication Admin sans révision approuvée.

## Suppression et archivage

La disparition d'un fichier n'efface pas immédiatement l'historique. Le service marque les enregistrements `ARCHIVED`; une purge physique fait l'objet d'une opération séparée, journalisée et réversible par sauvegarde.

## Idempotence

Chaque lot porte `(sourceRevision, schemaVersion)`. Réexécuter exactement le même lot ne crée aucun doublon. L'empreinte normalisée d'un bloc permet de recalculer uniquement les embeddings modifiés.

La soumission d'une tentative de quiz porte une clé d'idempotence distincte. Elle garantit qu'un même résultat ne crédite l'XP qu'une fois.

