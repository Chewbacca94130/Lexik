# Mise en ligne de Lexik 0.4 (mise à jour de la 0.3)

Cette version ajoute l'écran Progression (série de jours, état des paquets, prévision, calendrier, mots ratés). **La base de données ne change pas** : rien à faire dans phpMyAdmin.

| Élément | Rôle |
|---|---|
| `site/` | Seulement les fichiers nouveaux ou modifiés depuis la 0.3, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (conseillée)

Par FTP, copiez sur votre ordinateur le dossier `assets/` et le fichier `index.html` du serveur. Ils permettent de revenir à la 0.3 en cas de souci.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur (ex. `lexik/`), en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- `api/progression.php` (nouveau), `api/revision.php` ;
- `includes/revision.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient pas `includes/config.php` : celui du serveur reste en place, n'y touchez pas.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/` (ils ne servent plus). Ce n'est pas obligatoire.

## 3. Vérifier

1. Rechargez Lexik dans le navigateur : le pied de page doit afficher **version 0.4**. Sinon, rechargez en forçant (Ctrl + F5).
2. Ouvrez **Progression** en haut de la page : la série de jours, les barres par paquet, la prévision et le calendrier s'affichent.
3. Si des mots ont été ratés, cliquez sur **Réviser mes mots ratés** : une séance démarre avec ces fiches.
4. Administration → Analyse → **Nouveautés** affiche la version 0.4.
