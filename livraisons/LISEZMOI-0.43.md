# Mise en ligne de Lexik 0.43 (mise à jour de la 0.41 ou de la 0.42)

Cette version regroupe les 122 paquets communs en 12 grands thèmes et remplace le mot « paquet » par « thème ». Elle contient aussi la correction des cases à cocher de la 0.42. **Une migration est à lancer dans phpMyAdmin, avant de téléverser les fichiers.**

| Élément | Rôle |
|---|---|
| `base/` | Le script SQL à exécuter une fois dans phpMyAdmin |
| `site/` | Les fichiers modifiés depuis la 0.41, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (importante cette fois)

La migration supprime les anciens paquets une fois vidés. Dans phpMyAdmin, onglet **Exporter**, exportez les tables `lexik_paquets`, `lexik_fiches` et `lexik_utilisateur_paquets` : c'est le seul moyen de revenir aux anciens paquets.

## 2. Migration (avant les fichiers)

La migration de la 0.41 (`migration_002_vocabulaire_thematique.sql`) doit déjà avoir été lancée.

Dans phpMyAdmin, choisissez la base de Lexik, onglet **Importer**, et envoyez `base/migration_003_grands_themes.sql`. Elle ne touche qu'aux tables `lexik_…`. Si l'import s'arrête en cours de route, relancez-le : les thèmes déjà faits sont sautés.

## 3. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants. `site/` ne contient pas `includes/config.php` : celui du serveur reste en place, n'y touchez pas.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`. Ce n'est pas obligatoire.

## 4. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.43**.
2. Ouvrez **Vocabulaire** : 12 thèmes communs, de *Expressions et idiomes* à *Pays et continents*. Un paquet commun que vous aviez créé ou renommé reste affiché à part.
3. Ouvrez *Santé* et choisissez le sous-thème *La covid-19* : ses fiches s'affichent.
4. Ouvrez **Progression** : vos chiffres sont les mêmes qu'avant si vous étudiiez déjà tout.
