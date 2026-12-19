# Mise en ligne de Lexik 0.41 (mise à jour de la 0.4)

Cette version ajoute le vocabulaire du livre thématique : 116 paquets, environ 4 200 fiches et 500 exemples traduits. Elle met aussi « to » devant les verbes. **Une migration est à lancer dans phpMyAdmin, avant de téléverser les fichiers.**

| Élément | Rôle |
|---|---|
| `base/` | Le script SQL à exécuter une fois dans phpMyAdmin |
| `site/` | Seulement les fichiers modifiés depuis la 0.4, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (conseillée)

Dans phpMyAdmin, onglet **Exporter**, exportez les tables `lexik_paquets`, `lexik_fiches` et `lexik_exemples`. Elles permettent de revenir en arrière en cas de souci.

## 2. Migration (avant les fichiers)

Dans phpMyAdmin, choisissez la base de Lexik, onglet **Importer**, et envoyez `base/migration_002_vocabulaire_thematique.sql` (environ 600 Ko). L'import prend quelques secondes.

Elle ne touche qu'aux tables `lexik_…`. Si l'import s'arrête en cours de route (délai dépassé), relancez-le : les paquets déjà remplis sont sautés, il n'y aura pas de doublons.

## 3. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application, reconstruite à l'identique avec le nouveau numéro de version) ;
- `includes/transparence.php`, `includes/version.php` ;
- `CHANGELOG.md`.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`. Ce n'est pas obligatoire. `site/` ne contient pas `includes/config.php` : celui du serveur reste en place, n'y touchez pas.

## 4. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.41**.
2. Ouvrez **Vocabulaire** : les paquets *La population mondiale*, *La pauvreté*… jusqu'à *La Chine* apparaissent sous les paquets communs.
3. Ouvrez **Administration** une fois : les scores « mot trop évident » sont recalculés pour toutes les fiches (la page peut mettre une ou deux secondes de plus que d'habitude cette fois-là).
4. Le paquet *Nourriture* montre « to simmer », « to braise »… avec « to » devant.
