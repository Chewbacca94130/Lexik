# Lexik

Application familiale pour apprendre le vocabulaire et les expressions idiomatiques anglaises, à son rythme, avec révision espacée.

- **Pile** : application Vue 3 (construite avec Vite) ; API et administration en PHP 8.1+ ; base MySQL. Conçu pour l'hébergement mutualisé OVH : seuls les fichiers construits sont téléversés, aucun Node.js n'est nécessaire sur le serveur.
- **Rôles** : administrateur, contributeur, apprenant (voir `includes/roles.php`).
- **Historique** : `CHANGELOG.md` (aussi affiché dans Administration → Nouveautés).
- **Conventions et déploiement** : `CLAUDE.md`.

## Organisation

```
app/                             Application Vue (écrans des membres) → construite dans dist/
api/                             API JSON utilisée par l'application
admin/                           Administration (pages PHP), filtrée selon le rôle
includes/                        Code partagé (base, session, rôles, statistiques, score de transparence) — protégé par .htaccess
database/                        schema.sql (installation), donnees_initiales.sql (dictionnaire), migrations
outils/                          Scripts : conversion du dictionnaire de la V1, préparation des livraisons
livraisons/                      LISEZMOI de chaque version (ordre des étapes de mise en ligne)
```

## Installer une nouvelle copie

1. Créer une base MySQL (utf8mb4) chez OVH.
2. Dans phpMyAdmin, importer `database/schema.sql`, puis `database/donnees_initiales.sql`, puis le vocabulaire thématique `database/migration_002_vocabulaire_thematique.sql` et `database/migration_003_grands_themes.sql` (les autres migrations sont déjà comprises dans `schema.sql`).
3. Copier `includes/config.exemple.php` en `includes/config.php` et le remplir.
4. Téléverser le contenu du dossier `site/` d'une livraison par FTP, ouvrir le site en HTTPS et créer le compte administrateur.

## Essayer sur un ordinateur

Avec Node.js 22, PHP 8.1+ et MySQL ou MariaDB installés : importer les deux fichiers SQL dans une base locale, remplir `includes/config.php`, lancer `npm install`, puis dans deux terminaux `php -S localhost:8080` et `npm run dev`, et ouvrir http://localhost:5173.

## Préparer une livraison

`npm run livraison -- 0.2 main` construit l'application et rassemble dans `a-envoyer-0.2/` (et une archive .zip) les fichiers à téléverser, les migrations, le CHANGELOG et le LISEZMOI de la version.

## Regénérer le dictionnaire de départ

`python3 outils/generer_donnees_initiales.py chemin/vers/dictionnaire.json` réécrit `database/donnees_initiales.sql` à partir du dictionnaire de l'ancienne application.
