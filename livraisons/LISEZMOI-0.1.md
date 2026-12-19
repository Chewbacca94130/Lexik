# Mise en ligne de Lexik 0.1 (première installation)

Ce paquet contient :

| Élément | Rôle |
|---|---|
| `site/` | Les fichiers à téléverser par FTP : l'application déjà construite (`index.html`, `icon.svg`, `assets/`), l'API (`api/`), l'administration (`admin/`) et le code partagé (`includes/`) |
| `base/schema.sql` | La structure de la base (tables) |
| `base/donnees_initiales.sql` | Le dictionnaire de départ : 6 paquets, 432 fiches, 370 exemples |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

L'ancienne application (Lexique) n'est pas touchée : installez Lexik dans un dossier et un sous-domaine à part.

## 1. Choisir la base

Lexik s'installe dans la base OVH existante, celle qui contient déjà les données de debacker.ca. Toutes ses tables commencent par `lexik_` : elles sont regroupées dans phpMyAdmin et ne se mélangent pas avec les autres.

1. Espace client OVH → **Hébergements → votre hébergement → Bases de données** : repérez la base de debacker.ca.
2. Notez le **serveur**, le **nom de la base**, l'**utilisateur** et le **mot de passe**.
3. **Faites une sauvegarde** de cette base avant de continuer : phpMyAdmin → onglet **Exporter** → **Exécuter**.
4. Vérifiez qu'aucune table ne commence déjà par `lexik_`.

## 2. Remplir la base

1. Ouvrez phpMyAdmin sur cette base (lien dans l'espace client OVH).
2. Onglet **Importer** → choisissez `base/schema.sql` → **Exécuter**.
3. Onglet **Importer** → choisissez `base/donnees_initiales.sql` → **Exécuter**.
4. Vérification : l'onglet **Structure** doit montrer 15 nouvelles tables `lexik_…`, et la table `lexik_fiches` 432 lignes.

## 3. Préparer la configuration

Dans `site/includes/`, copiez `config.exemple.php` en `config.php` et remplissez :

- `db_host`, `db_name`, `db_user`, `db_password` : les accès notés à l'étape 1 ;
- `url_site` : l'adresse publique de Lexik, avec la barre finale (ex. `https://lexik.debacker.ca/`). Elle sert à construire les liens d'invitation.

## 4. Déclarer le site (si nouveau sous-domaine)

1. Espace client OVH → **Hébergements → Multisite → Ajouter un domaine**, par exemple `lexik.debacker.ca`, dossier racine `lexik`.
2. Activez le **SSL** et attendez que le domaine soit actif.

## 5. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier racine choisi (ex. `lexik/`), y compris les fichiers cachés `.htaccess` (à la racine et dans `includes/`). Vérifiez que `includes/config.php` est bien arrivé.

## 6. Premier lancement

1. Ouvrez l'adresse du site en HTTPS : l'écran **Installation de Lexik** apparaît.
2. Créez votre compte : il devient automatiquement **administrateur**. Cet écran disparaît ensuite pour toujours.
3. Allez dans **Administration → Famille → Membres et invitations** pour inviter chaque membre de la famille avec le bon rôle, puis envoyez-lui le lien.
4. Allez dans **Administration → Vocabulaire → Mots trop évidents** pour trier les ~80 fiches proposées.

## En cas de problème

- **« Erreur du serveur »** : le plus souvent, `includes/config.php` manque ou contient de mauvais accès.
- **Page blanche ou erreur 500** : vérifiez que l'hébergement utilise PHP 8.1 ou plus (espace client OVH → Hébergements → Informations générales → Version PHP).
- Pour tester `includes/` : l'adresse `https://…/includes/config.php` doit répondre « Forbidden ».
