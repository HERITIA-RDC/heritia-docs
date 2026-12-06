# Quiz et progression

Le quiz est un contenu éditorial versionné et une activité de jeu. Ces deux dimensions sont séparées :

- définition : questions, options, affirmations sources, difficulté et règles de score ;
- exécution : tentative, réponses, score, maîtrise et événements d'XP.

Le fichier [`quiz.schema.json`](quiz.schema.json) valide les définitions conservées dans les dossiers de sujets. Les interfaces Admin peuvent produire le même contrat JSON.

## Publication

Seuls les quiz `VERIFIED` et publiés sur le canal `GAMEPLAY` sont envoyés aux joueurs. `DRAFT` et `NEEDS_REVIEW` restent accessibles dans la prévisualisation Admin.

## Progression

- `points` mesure la réussite dans une tentative ;
- `scorePercent` décide de la réussite selon `passingScorePercent` ;
- `XP` fait progresser le profil global ;
- `mastery` mesure la maîtrise d'un sujet entre 0 et 100 ;
- l'XP de répétition est plafonnée par `maxRepeatXp` ;
- les badges et déblocages reposent sur les événements de progression, jamais sur une valeur envoyée par le navigateur.

## Protection des réponses

Les fichiers éditoriaux contiennent `isCorrect` pour permettre la revue. L'API publique de lecture d'un quiz retire ce champ. La correction est effectuée sur le serveur avec la version du quiz enregistrée au début de la tentative.

