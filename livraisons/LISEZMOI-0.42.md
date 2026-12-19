# Mise en ligne de Lexik 0.42 (mise à jour de la 0.41)

Cette version corrige l'affichage des cases à cocher : leur texte était écrasé dans une colonne très étroite. **Rien à faire dans phpMyAdmin.**

## 1. Téléverser

La 0.41 doit déjà être en ligne, avec sa migration. Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants :

- `index.html`, `icon.svg` et le dossier `assets/` ;
- `includes/version.php` ;
- `CHANGELOG.md`.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`. Ce n'est pas obligatoire. Ne touchez pas à `includes/config.php`.

## 2. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.42**.
2. Ouvrez un paquet : le texte « J'étudie ce paquet… » tient sur une ligne, à droite de sa case.
3. Ouvrez **Progression** : le calendrier d'activité est inchangé.
