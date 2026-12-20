# Mise en ligne de Lexik 0.5 (mise à jour de la 0.42)

Cette version ajoute l'aide de l'IA pour remplir les fiches (bouton « ✨ Suggérer avec l'IA »), avec un plafond de dépense mensuel. **La base de données ne change pas** : rien à faire dans phpMyAdmin.

| Élément | Rôle |
|---|---|
| `site/` | Seulement les fichiers nouveaux ou modifiés depuis la 0.42, à téléverser par FTP |
| `CHANGELOG.md` | Ce qui est nouveau dans cette version (aussi dans `site/`, pour la page Nouveautés) |

## 1. Sauvegarde (conseillée)

Par FTP, copiez sur votre ordinateur le dossier `assets/`, le fichier `index.html` et `includes/config.php` du serveur. Ils permettent de revenir à la 0.42 en cas de souci.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur (ex. `lexik/`), en remplaçant les fichiers existants :

- `index.html` et le dossier `assets/` (l'application) ;
- `api/ia.php` (nouveau), `api/_boot.php` ;
- `admin/ia.php` (nouveau), `admin/_init.php`, `admin/admin.css` ;
- `includes/ia.php` (nouveau), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
- `CHANGELOG.md`.

`site/` ne contient pas `includes/config.php` : celui du serveur reste en place.

Ensuite, vous pouvez supprimer du serveur les anciens fichiers de `assets/` qui ne sont pas dans `site/assets/`. Ce n'est pas obligatoire.

À ce stade, Lexik fonctionne comme avant : sans clé, le bouton de l'IA n'apparaît pas.

## 3. Activer l'IA (quand vous le souhaitez)

1. Allez sur **console.anthropic.com** et connectez-vous (ou créez un compte).
2. Dans **Billing**, ajoutez un moyen de paiement et un petit crédit (5 $ suffisent pour commencer). Vous pouvez aussi y fixer une limite de dépense mensuelle, en plus de celle de Lexik.
3. Dans **API Keys**, cliquez sur *Create Key*, nommez-la « Lexik » et copiez la clé (elle commence par `sk-ant-`). Elle ne s'affiche qu'une fois.
4. Par FTP, ouvrez `includes/config.php` **sur le serveur** et ajoutez cette ligne avant le `];` final (ou complétez-la si elle existe déjà) :

   ```php
   'cle_api_claude' => 'sk-ant-...votre clé...',
   ```

5. Enregistrez le fichier sur le serveur. Ne partagez jamais cette clé (ni dans un courriel, ni dans la conversation).

## 4. Vérifier

1. Rechargez Lexik : le pied de page doit afficher **version 0.5**. Sinon, rechargez en forçant (Ctrl + F5).
2. Administration → Réglages → **Aide de l'IA** : l'état indique « Active », le modèle et le plafond (2 $ par défaut). Ajustez-les si besoin.
3. Dans un paquet, cliquez sur *Ajouter une fiche*, tapez par exemple `break the ice`, puis **✨ Suggérer avec l'IA** : après quelques secondes, les champs se remplissent. Relisez, puis enregistrez (ou annulez).
4. De retour sur la page Aide de l'IA, la suggestion apparaît dans la consommation du mois.
5. Administration → Analyse → **Nouveautés** affiche la version 0.5.

En cas de message « La clé de l'API Claude est refusée », vérifiez qu'elle a été copiée en entier, sans espace.
