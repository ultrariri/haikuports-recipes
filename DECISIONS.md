# sqlcipher — décisions

Mise à jour de la recette HaikuPorts de SQLCipher (4.4.2 → 4.22.0), pour les paquets
`sqlcipher` (x86_64) et `sqlcipher_x86` (x86_gcc2) dont dépend Financial.

| Date | Décision | Raison |
|---|---|---|
| 2026-12-22 | Projet à part dans le dépôt `haiku-dev` : `sqlcipher/`, qui suit l'arborescence de HaikuPorts (`dev-db/sqlcipher/`). Point de départ : la recette `sqlcipher-4.4.2.recipe` et `patches/sqlcipher-4.4.2.patchset` de HaikuPorts (commit a19031768e, 2024-08-24, « sqlcipher: update to openssl 3 »). | Choix du propriétaire : SQLCipher dans un paquet à part, construit avec haikuporter. |
| 2026-12-22 | La recette est modifiée sur le Mac et arrive sur les machines de compilation par Git, comme le code ; l'arbre HaikuPorts des machines n'en reçoit qu'un lien. | Règle du dépôt : le code passe par Git uniquement. |
| 2026-12-22 | haikuporter 1.5.3 installé depuis HaikuPorts sur `haiku64` et `haiku32` (`pkgman install haikuporter`). | Demande du propriétaire. |
| 2026-12-22 | Pull request vers `haikuports/haikuports` : plus tard, sur décision du propriétaire, depuis son compte GitHub. | Demande du propriétaire (« nous verrons ensuite la publication d'une PR »). |

## Licences
- SQLCipher : BSD (3 clauses), Zetetic LLC.
- Recettes HaikuPorts : licence MIT du dépôt HaikuPorts.

## Points en attente
- Recette 4.22.0 : nouvelle version, somme SHA256, correctif à revoir.
- Construction sur `haiku64` (x86_64) et `haiku32` (x86_gcc2, architecture secondaire x86).
- Financial : dépendre de `lib:libsqlcipher` / `lib:libsqlcipher_x86` au lieu de `~/config/non-packaged`.
