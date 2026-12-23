# haikuports — décisions

Recettes HaikuPorts mises à jour pour Financial, rangées comme dans l'arbre HaikuPorts
(`<catégorie>/<port>/`), une recette par version :

- `dev-db/sqlcipher` : SQLCipher 4.4.2 → 4.22.0, paquets `sqlcipher` (x86_64) et `sqlcipher_x86`
  (x86_gcc2), dont dépend Financial.
- `dev-db/sqlite` : SQLite 3.54.1.0 → 3.55.0.0, la version sur laquelle SQLCipher 4.22.0 est bâti.

| Date | Décision | Raison |
|---|---|---|
| 2026-12-22 | Projet à part dans le dépôt `haiku-dev`, qui suit l'arborescence de HaikuPorts. Point de départ de SQLCipher : `sqlcipher-4.4.2.recipe` et `patches/sqlcipher-4.4.2.patchset` de HaikuPorts (commit a19031768e, 2024-08-24, « sqlcipher: update to openssl 3 »). | Choix du propriétaire : SQLCipher dans un paquet à part, construit avec haikuporter. |
| 2026-12-22 | Les recettes sont modifiées sur le Mac et arrivent sur les machines de compilation par Git, comme le code ; l'arbre HaikuPorts des machines (`/boot/home/dev/haikuports`, clone de `haikuports/haikuports`) n'en reçoit qu'un lien symbolique, à côté des recettes d'origine. | Règle du dépôt : le code passe par Git uniquement. |
| 2026-12-22 | haikuporter 1.5.3 installé depuis HaikuPorts sur `haiku64` et `haiku32` (`pkgman install haikuporter`), réglages dans `~/config/settings/haikuports.conf` (`TREE_PATH`, `PACKAGER`, et sur `haiku32` `SECONDARY_TARGET_ARCHITECTURES="x86"`). | Demande du propriétaire. |
| 2026-12-22 | Pull requests vers `haikuports/haikuports` : plus tard, sur décision du propriétaire, depuis son compte GitHub. | Demande du propriétaire (« nous verrons ensuite la publication d'une PR »). |
| 2026-12-23 | Recette SQLCipher 4.22.0 : construction autosetup de SQLite (depuis SQLCipher 4.7.0) ; `SQLITE_HAS_CODEC`, `SQLITE_EXTRA_INIT` / `SQLITE_EXTRA_SHUTDOWN` et `--with-tempstore=yes` exigés par SQLCipher. La construction produit `libsqlite3` et `sqlite3` : la recette donne à `make` `libsqlite3.DLL.basename=libsqlcipher` (« DLL » est le nom que le Makefile de SQLite donne à la bibliothèque partagée sur tous les systèmes ; extension `.so` sur Haiku) et le soname `libsqlcipher.so.0`, renomme le shell en `sqlcipher` et range les en-têtes dans `include/sqlcipher`, pour s'installer à côté de SQLite sans le masquer. Correctif de 2018 retiré (le code a changé, et les tests Tcl ne sont pas construits) ; `OMIT_MEMLOCK` retiré (Haiku a `mlock`). Version de la bibliothèque : celle de SQLite (3.55.0), comme `libsqlite3`. | Mise à jour demandée par le propriétaire. |
| 2026-12-23 | `ARCHITECTURES="all !x86_gcc2"` gardé, comme la recette SQLite : une recette HaikuPorts ne vise que Haiku (tous ses processeurs) ; nous ne construisons que x86_64 (`haiku64`) et x86 en architecture secondaire (`haiku32`). | Question du propriétaire. |
| 2026-12-23 | Paquets SQLCipher 4.22.0-1 construits : `sqlcipher`, `_devel`, `_debuginfo` (x86_64, `haiku64`) et `sqlcipher_x86`, `_devel`, `_debuginfo` (x86_gcc2, `haiku32`), dans `/boot/home/dev/haikuports/packages`. Vérifiés : soname `libsqlcipher.so.0`, dépendances Haiku, OpenSSL 3 et zlib, SQLite 3.55.0 / SQLCipher 4.22.0 community, fichier chiffré, bonne clé acceptée, mauvaise refusée. Pas installés. | Demande du propriétaire. |
| 2026-12-23 | Projet renommé `haikuports/` (il s'appelait `sqlcipher/`), avec `dev-db/sqlcipher` et `dev-db/sqlite`. | Choix du propriétaire : nomenclature de HaikuPorts. |
| 2026-12-23 | Recette SQLite 3.55.0.0 (sortie le 2026-12-07 ; HaikuPorts en est à 3.54.1.0, aucune pull request pour 3.55.0) : la recette 3.54.1.0 de HaikuPorts, nouvelle somme SHA256 ; archive vérifiée par la somme SHA3-256 publiée par sqlite.org. | Demande du propriétaire : SQLite à jour aussi. |
| 2026-12-23 | Paquets SQLite 3.55.0.0-1 construits : `sqlite`, `_devel`, `_debuginfo` (x86_64, `haiku64`) et `sqlite_x86`, `_devel`, `_debuginfo` (x86_gcc2, `haiku32`). Vérifiés : soname `libsqlite3.so.0`, dépendances identiques à la recette 3.54.1.0 (ncursesw, readline, zlib), shell à 3.55.0 (source 2026-12-07). Pas installés. `readline_devel` et `readline_x86_devel`, demandés par la recette, installés par le propriétaire. | Demande du propriétaire. |
| 2026-12-23 | Paquets construits sur R1/beta6 : ils dépendent de `haiku >= r1~beta6`, et ne s'installent pas sur R1/beta5. Pour R1/beta5, il faudrait des machines R1/beta5 (pas de compilation croisée fiable avec haikuporter). | Question du propriétaire. |
| 2026-12-23 | Publication des paquets : constitution sur demande du propriétaire, sur `haiku64` et `haiku32` ; dépôt dans le dossier NFS partagé (`/boot/home/shared` des VM = `~/haiku-vm/shared` de `lion`) ; envoi automatique de `lion` vers `fevik` par rsync, dès la constitution. Le Mac n'intervient pas dans le transfert. Dépôt Haiku sur `fevik`, dans `/var/www/hpkg.ultrabill.net` (`https://hpkg.ultrabill.net`), chemins `ultrabill/r1beta6/<architecture>/current`. Paquets publiés : Financial, SQLCipher, SQLite, et d'autres selon les besoins. | Choix du propriétaire (hébergement sur un VPS plutôt que sur `lion`). |
| 2026-12-23 | Accès de `lion` à `fevik` : clé dédiée `~/.ssh/fevik_hpkg` de `lion` (ed25519, « lion-hpkg-push »), entrée `fevik-hpkg` de `~/.ssh/config` (compte `www-data`, IPv4 seulement, clé d'hôte vérifiée contre celle déjà connue du Mac). Sur `fevik` : clé dans `/etc/ssh/authorized_keys/www-data` avec `restrict` et `from=` (adresse publique de `lion`), bloc `Match User www-data` avec `ForceCommand /usr/bin/rrsync -wo /var/www/hpkg.ultrabill.net`, mot de passe et terminal refusés. Les fichiers arrivent en `www-data:www-data`. Vérifié : rsync en écriture accepté, shell et lecture refusés. | Demande du propriétaire : clé dédiée à `lion`, fichiers en `www-data:www-data`. |
| 2026-12-23 | SQLCipher 4.22.0 publié sur le dépôt de `fevik` (`sqlcipher`, `sqlcipher_x86` et leurs `_devel`) en attendant la pull request vers HaikuPorts ; sert aussi à essayer DépôtHaiku avec un dépôt tiers. | Choix du propriétaire. |
| 2026-12-23 | Outils de publication dans `haikuports/tools/` : `release.sh` (VM : `git pull`, `jam package` de Financial, copie sur le partage NFS des paquets Financial, SQLCipher et SQLite avec leurs `_devel` — sans `_debuginfo` —, anciennes versions déplacées dans `hpkg-superseded/<arch>`, index `repo.info` / `repo` / `repo.sha256`, puis appel de lion) et `hpkg-push.sh` (lion : envoi rsync vers `fevik-hpkg`, paquets puis `repo` puis `repo.sha256`, un envoi à la fois par `flock`, journal `~/haiku-vm/hpkg-push.log`). Copie sous un nom temporaire puis renommage, pour ne jamais envoyer un fichier à moitié écrit. Dépôt `ultrabill`, `priority 2`, identifiant `tag:ultrabill.net,2026:repositories/ultrabill/r1beta6/<arch>`. | Demande du propriétaire. |
| 2026-12-23 | Appel de lion par les VM : clé `~/config/settings/ssh/hpkg_push` de chaque VM, limitée sur lion à `hpkg-push.sh` (`restrict`, `from="127.0.0.1"` — les connexions du réseau de QEMU arrivent de là —, `command=`), l'architecture passée comme commande SSH et vérifiée. Clé d'hôte de lion vérifiée sur les VM (SHA256:yhhhTv6I…M0w). `hpkg-push.sh` est lancé depuis un clone Git du dépôt sur lion (clé de déploiement en lecture seule), jamais depuis le partage NFS : une VM ne peut pas changer le code que lion exécute. | Règle du dépôt (le code passe par Git) et sécurité de lion. |
| 2026-12-23 | `jam package` refuse un Financial lié à une autre bibliothèque que `libsqlcipher.so.0` du paquet `sqlcipher_devel`. Le Jamfile cherche SQLCipher dans `/boot/system/develop`, puis `/boot/home/config/develop`, puis `~/config/non-packaged`. | Le paquet de Financial dépend de `lib:libsqlcipher`. |

## Licences
- SQLCipher : BSD (3 clauses), Zetetic LLC.
- SQLite : domaine public.
- Recettes HaikuPorts : licence MIT du dépôt HaikuPorts.
| 2026-12-23 | `VENDOR="ultrabill"` dans `~/config/settings/haikuports.conf` des deux VM ; SQLite et SQLCipher reconstruits avec. | `package_repo` exige que chaque paquet ait le même vendor que le dépôt (`ultrabill`) ; haikuporter met « Haiku Project » par défaut. Réglage local : les recettes ne changent pas (sans effet sur la future pull request). |

## Pièges rencontrés
- Sur `fevik`, le bloc `Match User www-data` ne s'appliquait pas au début (`sshd -T -C user=www-data,…`
  montrait l'`AuthorizedKeysFile` par défaut) ; corrigé par le propriétaire. Toujours vérifier avec
  `sshd -T -C`, et lancer rsync avec `ssh -o BatchMode=yes` (pas d'essai de mot de passe).
- `repository/hpkgInfoCache` de l'arbre HaikuPorts peut être abîmé par une écriture interrompue
  (« invalid load key, '\x00' » au lancement de haikuporter) : c'est un cache, haikuporter le refait ;
  il a été mis de côté sous `hpkgInfoCache.damaged` sur les deux machines.
- `package_repo create` refuse un paquet dont le vendor diffère de celui de `repo.info`
  (« package 'sqlcipher' has unexpected vendor 'Haiku Project' (expected 'ultrabill') »).
- `repo.sha256` ne contient que l'empreinte hexadécimale, sans nom de fichier : `sha256sum -c`
  ne sait pas le lire ; comparer avec `sha256sum repo | cut -d' ' -f1`.

## Points en attente
- Financial : dépendre de `lib:libsqlcipher` / `lib:libsqlcipher_x86` au lieu de `~/config/non-packaged`.
