# Journal des versions — Lexik

## Version 0.2 (en préparation, 19 décembre 2026) : créer et modifier les fiches et les paquets

Chacun peut maintenant enrichir le vocabulaire depuis l'application, sur ordinateur comme sur téléphone.

- **Nouvel écran Vocabulaire** (lien en haut de l'application) : les paquets sont classés en *Mes paquets*, *Paquets communs* et *Paquets partagés par la famille*, avec le nombre de fiches de chacun. Les paquets de l'accueil sont aussi cliquables.
- **Paquets personnels pour tous**, apprenants compris : chacun crée ses paquets et y ajoute ses propres mots et expressions. Une case *Visible par la famille* (cochée par défaut) permet de le partager en lecture ou de le garder pour soi. Personne d'autre ne peut modifier un paquet personnel, pas même l'administrateur.
- **Paquets communs** : l'administrateur et les contributeurs peuvent en créer, les renommer et modifier toutes leurs fiches. Un paquet ne se supprime que lorsqu'il est vide, pour ne jamais perdre de fiches par erreur.
- **Fiche complète** : anglais, français (plusieurs sens séparés par « / »), type (mot, verbe à particule, expression courante, expression idiomatique, proverbe, faux ami) et jusqu'à 10 exemples avec leur traduction. Le lien *Plus de détails* ouvre les autres champs : sens mot à mot, ce que ça veut dire, équivalent français, registre (familier, soutenu…), anglais britannique ou américain, niveau (A1 à C2), thème, prononciation et notes.
- **Doublons évités** : si le mot anglais existe déjà dans un paquet visible, l'application le signale avec un lien vers la fiche existante. On peut alors annuler ou *Enregistrer quand même*.
- **Mots trop évidents** : le score de ressemblance est calculé dès qu'une fiche est créée ou que son anglais ou son français change. Une fiche trop évidente apparaît en grisé et reste à valider dans Administration → Vocabulaire, comme les autres.
- **Dans un paquet** : recherche (accents et majuscules ignorés) dans l'anglais, le français et le thème, filtre par type, et case pour afficher ou cacher les mots trop évidents.
- **Déplacer ou supprimer une fiche** depuis l'écran de modification. Une fiche supprimée disparaît pour tout le monde mais reste dans la base, avec la progression qui s'y rattache.
- **Statistiques** : les créations, modifications et suppressions de fiches et de paquets apparaissent dans le journal (Administration → Statistiques).
- **Livraison** : le paquet de livraison se crée maintenant aussi sous Windows (l'archive .zip ne se faisait pas).

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/vocabulaire.php` (**nouveau**) ;
  - `includes/vocabulaire.php` (**nouveau**), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.1 (mise en ligne le 19 décembre 2026) : comptes de la famille, rôles et dictionnaire de départ

Première version de la nouvelle application. Elle pose les fondations ; les révisions arrivent dans les versions suivantes.

- **Comptes sur invitation.** Pas d'inscription libre : l'administrateur crée un lien d'invitation (valable 14 jours, utilisable une seule fois) et l'envoie à la personne, qui choisit son prénom et son mot de passe. Le premier compte créé sur un site neuf devient administrateur.
- **Trois rôles** : *Administrateur* (accès complet), *Contributeur* (apprend et enrichit le vocabulaire commun) et *Apprenant* (apprend à son rythme). **Tout le monde peut créer ses propres fiches** dans un paquet personnel (l'écran de création arrive avec la version 0.2) ; seuls l'administrateur et les contributeurs modifient le vocabulaire commun. Le tableau des droits est visible dans Administration → Famille → Rôles. Le rôle se change à tout moment ; il reste toujours au moins un administrateur.
- **Rester connecté** : case cochée par défaut, la connexion dure 60 jours sur l'appareil. Après 8 mauvais mots de passe, il faut attendre 15 minutes.
- **Dictionnaire de départ** : les 432 fiches de l'ancienne application, réparties en 6 paquets communs (Affaires, Expressions, Nourriture, Quotidien, Technologie, Voyage). Les exemples (« Ex: … ») deviennent de vrais exemples (370), les explications des idiomes (« Signifie: … ») deviennent le sens réel, et le type de chaque fiche (idiome, proverbe, verbe à particule…) est déduit automatiquement.
- **Mots trop évidents** (Administration → Vocabulaire) : chaque fiche reçoit un score de ressemblance entre l'anglais et le français, de 0 à 100. À partir de 80, elle est proposée à la validation : *Masquer* (trop évident, ne sera pas révisé), *Garder* (utile malgré la ressemblance) ou *Faux ami* (jamais masqué). Environ 80 fiches sont concernées au départ (Buffet, Brunch, Algorithm…). Un onglet signale aussi les doublons possibles. Seul l'administrateur peut changer le seuil.
- **Statistiques d'utilisation** (Administration → Analyse) : membres actifs, connexions, jours d'utilisation par membre, appareils, écrans les plus ouverts et journal des derniers événements, sur 7 jours à 12 mois. Aucune adresse IP n'est conservée.
- **Nouveautés** (Administration → Analyse) : ce journal des versions, consultable dans l'application.
- **Accueil** : nombre de fiches à apprendre (hors mots trop évidents) et liste des paquets.
- **Français ou anglais** : un bouton FR/EN en haut de l'application et de l'administration change la langue de l'interface. Le choix est retenu sur l'appareil ; au premier passage, la langue du navigateur est utilisée. Le contenu (fiches, noms des paquets) et ce journal des versions restent tels qu'ils ont été saisis.
- **Application construite avec Vue**, un outil moderne qui facilitera l'ajout des écrans de révision. Rien à installer sur le serveur : le paquet de livraison contient l'application déjà prête.

### Pour la mise en ligne
- Nouvelle installation : choisir la base MySQL (celle de debacker.ca convient : toutes les tables de Lexik commencent par `lexik_` et ne se mélangent pas avec les autres), en faire une sauvegarde, puis importer `database/schema.sql` et ensuite `database/donnees_initiales.sql` dans phpMyAdmin.
- Copier `includes/config.exemple.php` en `includes/config.php` et le remplir (accès à la base, adresse du site).
- Téléverser tout le dossier `site/` du paquet de livraison (premier envoi : tous les fichiers sont nouveaux, dont `index.html`, `icon.svg` et le dossier `assets/`).
- Ouvrir l'adresse du site et créer le compte administrateur.
