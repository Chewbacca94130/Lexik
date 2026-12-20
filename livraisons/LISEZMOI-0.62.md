# Mise en ligne de Lexik 0.62 (mise à jour de la 0.61)

Cette version mélange les fiches des séances et permet de choisir les thèmes à réviser. **La base de données ne change pas** : rien à faire dans phpMyAdmin.

| Élément | Rôle |
|---|---|
| `site/` | Seulement les fichiers modifiés depuis la 0.61, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- `api/accueil.php`, `api/revision.php` ;
- `includes/revision.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient ni `includes/config.php` ni `.htaccess` : ceux du serveur restent en place.

## 2. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.62** (sinon, attendez quelques minutes puis Ctrl + F5).
2. Sur l'accueil, cliquez sur **Thèmes de la séance**, cochez par exemple *Santé* : les chiffres du jour changent. Lancez la séance : seules des fiches de ce thème arrivent, dans le désordre.
3. Cliquez sur *Revenir à tous mes thèmes* pour retrouver la séance habituelle.
