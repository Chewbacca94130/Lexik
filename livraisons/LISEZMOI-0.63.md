# Mise en ligne de Lexik 0.63 (mise à jour de la 0.61 ou de la 0.62)

Cette version ajoute deux réglages : le sens des questions (anglais → français, français → anglais ou en alternance) et le nombre de nouvelles fiches apprises à la suite. Elle contient aussi la 0.62 (ordre aléatoire, choix des thèmes) : peu importe que la 0.62 soit déjà en ligne.

| Élément | Rôle |
|---|---|
| `base/migration_004_sens_et_groupes.sql` | Ajoute deux colonnes à `lexik_utilisateurs` (à lancer **avant** de téléverser) |
| `site/` | Les fichiers modifiés depuis la 0.61, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau (aussi dans `site/`, pour la page Nouveautés) |

## 1. Base de données (d'abord)

1. Ouvrez phpMyAdmin et choisissez la base de Lexik (celle qui contient les tables `lexik_…`).
2. Onglet **Importer** : choisissez `base/migration_004_sens_et_groupes.sql`, puis **Exécuter**.
3. Si vous ne savez plus si c'est fait, relancez-la : elle ne fait rien la deuxième fois.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- `api/_boot.php`, `api/accueil.php`, `api/reglages.php`, `api/revision.php` ;
- `includes/revision.php`, `includes/session.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient ni `includes/config.php` ni `.htaccess` : ceux du serveur restent en place.

## 3. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.63** (sinon, attendez quelques minutes puis Ctrl + F5).
2. Dans **Réglages**, choisissez *Toujours français → anglais* et *Nouvelles fiches apprises à la suite : 2*, puis **Enregistrer**.
3. Lancez une séance avec des nouvelles fiches : vous découvrez 2 fiches, puis 2 questions « Comment dit-on en anglais », puis 2 nouvelles fiches, etc.
