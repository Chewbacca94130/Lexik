# Mise en ligne de Lexik 0.6 (mise à jour de la 0.5)

Cette version ajoute la dictée, l'exercice sur les expressions, l'installation de Lexik sur l'écran d'accueil et la poursuite d'une séance sans réseau. **La base de données ne change pas** : rien à faire dans phpMyAdmin.

| Élément | Rôle |
|---|---|
| `site/` | Seulement les fichiers nouveaux ou modifiés depuis la 0.5, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (conseillée)

Par FTP, copiez sur votre ordinateur le dossier `assets/` et le fichier `index.html` du serveur. Ils permettent de revenir à la 0.5 en cas de souci.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- à la racine, à côté de `index.html` (nouveaux) : `manifest.webmanifest`, `sw.js`, `icone-192.png`, `icone-512.png`, `icone-masquable-512.png`, `apple-touch-icon.png` ;
- `api/revision.php` ;
- `includes/revision.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient ni `includes/config.php` ni `.htaccess` : ceux du serveur restent en place.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`.

## 3. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.6** (sinon, attendez quelques minutes puis Ctrl + F5).
2. **Réglages** : en bas, la carte « Lexik sur cet appareil ». Sur Chrome ou Edge, le bouton *Installer Lexik* apparaît (parfois après une ou deux visites). Sur iPhone, ouvrez Lexik dans Safari, bouton Partager, « Sur l'écran d'accueil ».
3. Lancez une séance avec des fiches déjà révisées plusieurs fois : la dictée (« Écoutez, puis écrivez… ») et, pour les expressions, « Que veut vraiment dire cette expression ? » apparaissent au fil des révisions.
4. Sans réseau : pendant une séance sur le téléphone, passez en mode avion, répondez à une ou deux fiches (un message dit que les réponses sont gardées), puis réactivez le réseau. Elles partent toutes seules.
5. Administration → Analyse → **Nouveautés** affiche la version 0.6.

Les nouveaux exercices ne concernent que les fiches **en révision** (déjà vues plusieurs fois) : les fiches en cours d'apprentissage gardent le QCM.
