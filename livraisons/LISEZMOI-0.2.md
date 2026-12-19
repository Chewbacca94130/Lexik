# Mise en ligne de Lexik 0.2 (mise à jour de la 0.1)

Cette version ajoute la création et la modification des fiches et des paquets. **La base de données ne change pas** : rien à faire dans phpMyAdmin.

| Élément | Rôle |
|---|---|
| `site/` | Seulement les fichiers nouveaux ou modifiés depuis la 0.1, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (conseillée)

Par FTP, copiez sur votre ordinateur le dossier `assets/` et le fichier `index.html` du serveur. Ils permettent de revenir à la 0.1 en cas de souci.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur (ex. `lexik/`), en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- `api/vocabulaire.php` (nouveau) ;
- `includes/vocabulaire.php` (nouveau), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient pas `includes/config.php` : celui du serveur reste en place, n'y touchez pas.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/` (ils ne servent plus). Ce n'est pas obligatoire.

## 3. Vérifier

1. Rechargez Lexik dans le navigateur : le pied de page doit afficher **version 0.2**. Sinon, rechargez en forçant (Ctrl + F5).
2. Ouvrez **Vocabulaire** en haut de la page : les 6 paquets communs apparaissent.
3. Créez un paquet personnel, ajoutez-y une fiche, puis modifiez-la.
4. Administration → Analyse → **Nouveautés** affiche la version 0.2.
