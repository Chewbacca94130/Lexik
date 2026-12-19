# Lexik

Application familiale pour apprendre le vocabulaire et les expressions idiomatiques anglaises, à son rythme, avec révision espacée.

- **Pile** : HTML, CSS et JavaScript sans outil de build ; API et administration en PHP 8.1+ ; base MySQL. Conçu pour l'hébergement mutualisé OVH.
- **Rôles** : administrateur, contributeur, apprenant (voir `includes/roles.php`).
- **Historique** : `CHANGELOG.md` (aussi affiché dans Administration → Nouveautés).
- **Conventions et déploiement** : `CLAUDE.md`.

## Organisation

```
index.html, css/, js/, images/   Application (écrans des membres)
api/                             API JSON utilisée par l'application
admin/                           Administration (pages PHP), filtrée selon le rôle
includes/                        Code partagé (base, session, rôles, statistiques, score de transparence) — protégé par .htaccess
database/                        schema.sql (installation), donnees_initiales.sql (dictionnaire), migrations
outils/                          Scripts de préparation (ex. conversion du dictionnaire de la V1)
```

## Installer une nouvelle copie

1. Créer une base MySQL (utf8mb4) chez OVH.
2. Dans phpMyAdmin, importer `database/schema.sql`, puis `database/donnees_initiales.sql`.
3. Copier `includes/config.exemple.php` en `includes/config.php` et le remplir.
4. Téléverser les fichiers par FTP, ouvrir le site en HTTPS et créer le compte administrateur.

## Essayer sur un ordinateur

Avec PHP 8.1+ et MySQL ou MariaDB installés : importer les deux fichiers SQL dans une base locale, remplir `includes/config.php`, puis lancer `php -S localhost:8080` à la racine et ouvrir http://localhost:8080.

## Regénérer le dictionnaire de départ

`python3 outils/generer_donnees_initiales.py chemin/vers/dictionnaire.json` réécrit `database/donnees_initiales.sql` à partir du dictionnaire de l'ancienne application.
