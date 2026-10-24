# Exemples d'appels API

URL locale : `http://localhost:8080/v1`.

## HERITIA Web — ouvrir une fiche

```http
GET /v1/subjects/peuples-mbuti-ituri?include=claims,citations,relations HTTP/1.1
Host: localhost:8080
Accept: application/json
Authorization: Bearer <web-service-token>
```

## HERITIA Web — rechercher

```http
GET /v1/search?q=Kitawala&status=VERIFIED&limit=20 HTTP/1.1
Host: localhost:8080
Accept: application/json
Authorization: Bearer <web-service-token>
```

## Gardien — demander un contexte sûr

```http
POST /v1/guardian/context HTTP/1.1
Host: localhost:8080
Content-Type: application/json
Authorization: Bearer <guardian-service-token>

{
  "question": "Le mot Mbuti désigne-t-il un seul peuple et une seule langue ?",
  "locale": "fr-CD",
  "subjectSlugs": ["peuples-mbuti-ituri"],
  "includeContested": true,
  "maxClaims": 12
}
```

La réponse doit contenir les identifiants des affirmations et leurs citations. Le Gardien renvoie ces références à l'utilisateur au lieu de présenter le texte généré comme source.

## Graphe — voisinage d'un sujet

```http
GET /v1/graph/nodes/KN-PEUPLES-MBUTI-ITURI/neighbors?depth=1&relationType=EST_SITUE_DANS HTTP/1.1
Host: localhost:8080
Authorization: Bearer <web-service-token>
```

## Codes importants

- `400` : paramètres invalides ;
- `401` : jeton absent ou invalide ;
- `403` : audience non autorisée ;
- `404` : ressource absente ou non publiable pour ce client ;
- `409` : version de contenu incompatible ;
- `429` : limite de débit ;
- `503` : projection indisponible.

## HERITIA Admin — créer une nouvelle révision

```http
POST /admin/v1/editorial-items/ED-KN-MBUTI/revisions HTTP/1.1
Host: localhost:8080
Content-Type: application/json
Authorization: Bearer <admin-author-token>

{
  "origin": "ADMIN_EDITOR",
  "schemaVersion": "1.0.0",
  "payload": {
    "externalId": "KN-PEUPLES-MBUTI-ITURI",
    "status": "NEEDS_REVIEW"
  }
}
```

## Gameplay — soumettre une tentative

```http
POST /v1/quiz-attempts/ATTEMPT_ID/submit HTTP/1.1
Host: localhost:8080
Authorization: Bearer <player-token>
Idempotency-Key: 8ae57f03-2f26-47ea-a304-59e11ddd8f26
```

Le serveur calcule le score et l'XP ; aucune valeur de score envoyée par le client n'est acceptée.

