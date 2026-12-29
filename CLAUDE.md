# CLAUDE.md — Lexik

## Le projet
- Application familiale pour apprendre le vocabulaire et les expressions idiomatiques anglaises (V2 de l'ancien dépôt Lexique).
- Pile : application **Vue 3 + Vite** (JavaScript, dossier `app/`, routes en `#/…`), API et administration en PHP 8.1+, MySQL (base partagée avec le site debacker.ca, tables préfixées `lexik_`). Hébergé chez OVH.
- L'administration (`admin/`) reste en pages PHP. SUPPOSITION : elle passera en Vue plus tard si besoin.
- Plan d'ensemble et découpage en lots : document « Lexik V2 : plan technique ».

## Langue
- Olivier écrit en français : répondre en français, simplement, sans jargon.
- Code, commentaires, messages de commit, CHANGELOG et docs : en français.
- **L'interface existe en français et en anglais** (bouton FR/EN, témoin `lexik_langue` partagé par l'application et l'administration). Le texte français sert de clé :
  - Vue : `t("Texte")` (`app/src/i18n.js`), traductions dans `app/src/textes_en.js`, valeurs avec `{0}`.
  - PHP (API et administration) : `t('Texte')` (`includes/langue.php`), traductions dans `includes/textes_en.php`, valeurs avec `%s`/`%d`.
  - Tout nouveau texte visible doit avoir sa traduction anglaise. Le CHANGELOG et les LISEZMOI restent en français.

## Façon de travailler
- Faire d'abord une première version, puis **marquer les suppositions** (commentaire `SUPPOSITION` dans le code + liste dans la réponse) et les faire confirmer.
- Pousser la branche et ouvrir la PR sans demander (une branche et une PR par sujet, vers `main`).
- Ne fusionner une PR que lorsqu'Olivier le demande.
- Toute donnée venant du serveur s'affiche avec `{{ }}` dans Vue (jamais `v-html`), et avec `h()` dans les pages PHP.

## Développer
- `npm install` une fois, puis deux terminaux : `php -S localhost:8080` (API) et `npm run dev` (application sur http://localhost:5173, qui relaie `api/` et `admin/`).
- `npm run build` produit `dist/` (ignoré par Git).

## Rôles
- Définis dans `includes/roles.php` (aucune migration pour en ajouter un) : `admin`, `contributeur`, `apprenant`.
- Tout le monde peut créer ses propres fiches (droit `fiches_perso`) ; le droit `vocabulaire` concerne le vocabulaire commun. L'administration s'ouvre à qui a un droit en plus de `apprendre` et `fiches_perso` (`acces_administration()`).
- Chaque page d'administration appelle `exiger_acces('<droit>')`, chaque API `exiger_membre('<droit>')`. Le menu de l'administration se filtre tout seul selon les droits.
- Il doit toujours rester au moins un administrateur actif.

## Versions
- Numérotation 0.x jusqu'au lancement officiel (0.1 = lot 1, 0.2 = lot 2…). Une petite livraison entre deux versions : 0.11, 0.12…
- À chaque version, mettre à jour : `includes/version.php` (`VERSION_APP`), `version` dans `package.json`, et le `CHANGELOG.md`. Le cache du navigateur est géré par Vite (noms de fichiers changeants dans `assets/`), plus besoin de `?v=`.
- CHANGELOG : une section par version, écrite pour Olivier (ce qui change pour la famille), suivie de **« Pour la mise en ligne »** : migrations à lancer, puis liste exacte des fichiers à téléverser. Il est affiché dans Administration → Nouveautés.

## Base de données
- **Toutes les tables commencent par `lexik_`** (décision d'Olivier, 19/12/2026) : la base OVH contient aussi les données du site debacker.ca. Toute nouvelle table, requête ou migration doit utiliser ce préfixe, et ne jamais toucher à une table sans ce préfixe.
- Nouvelle installation : `database/schema.sql`, `database/donnees_initiales.sql`, puis `database/migration_002_vocabulaire_thematique.sql` (vocabulaire thématique, données seulement, généré par `outils/generer_vocabulaire_thematique.py`), `database/migration_003_grands_themes.sql` (regroupement en 12 thèmes), `database/migration_004_sens_et_groupes.sql` (réglages sens des questions et taille des groupes) et `database/migration_005_envoi_invitations.sql` (date d'envoi des invitations).
- **Vocabulaire de l'interface** : on dit « thème » (*topic*), jamais « paquet » (décision d'Olivier, 20/12/2026). Dans le code et la base, le nom technique reste `paquet` (`lexik_paquets`, `paquet_id`). Le « sous-thème » d'une fiche est la colonne `categorie`.
- Toute modification de structure = nouvelle migration `database/migration_NNN_sujet.sql` numérotée à la suite (prochaine : 006) ; vérifier le dernier numéro sur `main` et dans les PR ouvertes. Mettre aussi à jour `schema.sql`.
- En-tête de migration : à exécuter une fois dans phpMyAdmin, **avant** de téléverser le code.

## Statistiques d'utilisation
- `journaliser($idMembre, $type, $cible)` (`includes/activite.php`) pour chaque événement utile ; ajouter tout nouveau type dans `TYPES_ACTIVITE`. Pas d'adresse IP conservée.

## Déploiement (manuel)
- Pas de déploiement automatique : Olivier lance les migrations dans phpMyAdmin puis téléverse les fichiers par FTP.
- Toujours préparer un dossier de livraison `a-envoyer-0.X/` (ignoré par Git) avec `npm run livraison -- 0.X <référence>` (ex. `main` ou l'étiquette de la version précédente ; sans référence = installation complète). Il contient `site/` (application construite + fichiers PHP nouveaux ou modifiés), `base/` (scripts SQL), **le `CHANGELOG.md`** et le `LISEZMOI.md`, à écrire avant dans `livraisons/LISEZMOI-0.X.md`. Joindre l'archive .zip dans la conversation.
- **Pour chaque PR (chaque version), toujours créer aussi ce dossier (et son .zip) dans le dépôt local d'Olivier, `D:\Dev\Lexik`**, sans attendre qu'il le demande (demande d'Olivier, 19/12/2026, redite le 21/12/2026) : sur son PC (session Remote Control), récupérer la branche de la PR, puis lancer `npm run livraison -- 0.X <référence>`. Si la PR change ensuite, refaire le dossier. Dire dans la réponse que le dossier local est prêt (ou pourquoi il ne l'est pas).
- Quand l'application Vue change, téléverser `index.html` **et** tout le dossier `assets/` (les anciens fichiers de `assets/` peuvent être supprimés du serveur).
- Ne jamais écraser `includes/config.php` ni le `.htaccess` du serveur s'il a été adapté.

## Vérifications avant de livrer
- `npm run build` sans erreur, `php -l` sur les PHP modifiés.
- Tester les parcours sur une base MySQL locale (installation, invitation, connexion, droits de chaque rôle).
- Ouvrir la page à 390 px de large : pas de défilement horizontal, en français et en anglais.
