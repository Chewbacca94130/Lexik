# CLAUDE.md — Lexik

## Le projet
- Application familiale pour apprendre le vocabulaire et les expressions idiomatiques anglaises (V2 de l'ancien dépôt Lexique).
- Pile : HTML/CSS/JS sans framework ni outil de build (modules JavaScript), PHP 8.1+, MySQL (base dédiée). Hébergé chez OVH.
- Plan d'ensemble et découpage en lots : document « Lexik V2 : plan technique ».

## Langue
- Olivier écrit en français : répondre en français, simplement, sans jargon.
- Code, commentaires, messages de commit, CHANGELOG et docs : en français. L'interface est en français.

## Façon de travailler
- Faire d'abord une première version, puis **marquer les suppositions** (commentaire `SUPPOSITION` dans le code + liste dans la réponse) et les faire confirmer.
- Pousser la branche et ouvrir la PR sans demander (une branche et une PR par sujet, vers `main`).
- Ne fusionner une PR que lorsqu'Olivier le demande.
- Toute donnée venant du serveur s'affiche avec `textContent` dans le JavaScript, et avec `h()` dans les pages PHP.

## Rôles
- Définis dans `includes/roles.php` (aucune migration pour en ajouter un) : `admin`, `contributeur`, `apprenant`.
- Chaque page d'administration appelle `exiger_acces('<droit>')`, chaque API `exiger_membre('<droit>')`. Le menu de l'administration se filtre tout seul selon les droits.
- Il doit toujours rester au moins un administrateur actif.

## Versions
- Numérotation 0.x jusqu'au lancement officiel (0.1 = lot 1, 0.2 = lot 2…). Une petite livraison entre deux versions : 0.11, 0.12…
- À chaque version, mettre à jour : `includes/version.php` (`VERSION_APP`), le pied de page de `index.html` (`id="app-version"`), le `?v=` des CSS/JS dans `index.html`, et le `CHANGELOG.md`.
- CHANGELOG : une section par version, écrite pour Olivier (ce qui change pour la famille), suivie de **« Pour la mise en ligne »** : migrations à lancer, puis liste exacte des fichiers à téléverser. Il est affiché dans Administration → Nouveautés.

## Base de données
- Nouvelle installation : `database/schema.sql` puis `database/donnees_initiales.sql`.
- Toute modification de structure = nouvelle migration `database/migration_NNN_sujet.sql` (à partir de 002), numérotée à la suite ; vérifier le dernier numéro sur `main` et dans les PR ouvertes. Mettre aussi à jour `schema.sql`.
- En-tête de migration : à exécuter une fois dans phpMyAdmin, **avant** de téléverser le code.

## Statistiques d'utilisation
- `journaliser($idMembre, $type, $cible)` (`includes/activite.php`) pour chaque événement utile ; ajouter tout nouveau type dans `TYPES_ACTIVITE`. Pas d'adresse IP conservée.

## Déploiement (manuel)
- Pas de déploiement automatique : Olivier lance les migrations dans phpMyAdmin puis téléverse les fichiers par FTP.
- Toujours préparer un dossier de livraison `a-envoyer-0.X/` (ignoré par Git) : `site/` avec seulement les fichiers nouveaux ou modifiés, `base/` avec les scripts SQL, **le `CHANGELOG.md`**, et un `LISEZMOI.md` avec l'ordre des étapes. Le joindre aussi en archive .zip dans la conversation.
- Ne jamais écraser `includes/config.php` ni le `.htaccess` du serveur s'il a été adapté.

## Vérifications avant de livrer
- `node --check` sur les JS modifiés, `php -l` sur les PHP modifiés.
- Tester les parcours sur une base MySQL locale (installation, invitation, connexion, droits de chaque rôle).
- Ouvrir la page à 390 px de large : pas de défilement horizontal.
