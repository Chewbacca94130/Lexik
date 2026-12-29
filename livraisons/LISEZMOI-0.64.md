# Mise en ligne de Lexik 0.64 (mise à jour de la 0.61, de la 0.62 ou de la 0.63)

Avec cette version, les invitations partent par courriel et peuvent être relancées. Elle contient aussi la 0.62 et la 0.63 : peu importe qu'elles soient déjà en ligne.

## 1. Base de données (d'abord)

Dans phpMyAdmin, choisissez la base de Lexik, puis dans l'onglet **Importer**, lancez dans l'ordre :

1. `base/migration_004_sens_et_groupes.sql` (déjà faite si la 0.63 est en ligne) ;
2. `base/migration_005_envoi_invitations.sql`.

Si vous ne savez plus ce qui est fait, relancez les deux : elles ne font rien la deuxième fois.

## 2. Téléverser

Envoyez **tout le contenu** de `site/` dans le dossier de Lexik sur le serveur, en remplaçant les fichiers existants. `site/` ne contient ni `includes/config.php` ni `.htaccess` : ceux du serveur restent en place.

## 3. Adresse d'expéditeur (facultatif)

Les courriels partent de `lexik@` suivi du domaine principal (ex. `lexik@exemple.com`). Pour une autre adresse, ajoutez dans `includes/config.php` du serveur, avant la dernière ligne :

```php
    'courriel_expediteur' => 'adresse@votre-domaine',
```

Le domaine de cette adresse doit être rattaché à l'hébergement OVH (Hébergements → Multisite).

## 4. Vérifier

1. Le pied de page de l'administration doit afficher **version 0.64**.
2. **Administration → Membres et invitations** : invitez une de vos autres adresses. Le courriel doit arriver en quelques minutes (regardez aussi dans les indésirables).
3. Dans « Invitations en attente », cliquez sur **Relancer** : un deuxième courriel arrive, et seul son lien fonctionne.
4. Annulez cette invitation de test.

Si rien n'arrive : espace client OVH → **Hébergements** → votre hébergement → onglet **Script emails**. On y voit les envois en erreur et si l'envoi est bloqué.
