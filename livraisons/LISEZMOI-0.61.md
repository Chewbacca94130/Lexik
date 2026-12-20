# Mise en ligne de Lexik 0.61 (mise à jour de la 0.5 ou de la 0.6)

Cette version ajoute le bouton « Apprendre 10 fiches de plus », pour continuer après les nouvelles fiches du jour. Elle contient aussi toute la 0.6 (dictée, expressions, installation) : si la 0.6 n'est pas encore en ligne, envoyez directement la 0.61. **Rien à faire dans phpMyAdmin.**

## 1. Sauvegarde (conseillée)

Par FTP, copiez sur votre ordinateur `index.html`, `assets/`, `api/revision.php`, `includes/revision.php` et `includes/version.php` du serveur. Ils permettent de revenir en arrière.

## 2. Téléverser

La 0.5 ou la 0.6 doit déjà être en ligne. Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants.

`site/` ne contient ni `includes/config.php` ni `.htaccess` : ceux du serveur restent en place. Vous pouvez ensuite supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`.

## 3. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.61**.
2. Une fois vos nouvelles fiches du jour vues, l'accueil et la fin de séance proposent **Apprendre 10 fiches de plus**.
