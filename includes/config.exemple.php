<?php
// Copiez ce fichier en « config.php » (même dossier) et remplissez vos accès OVH.
// config.php n'est jamais envoyé sur GitHub (voir .gitignore) et ne doit jamais être écrasé lors d'une mise en ligne.
// Les accès se trouvent dans l'espace client OVH : Hébergements → votre hébergement → Bases de données.

return [
    'db_host'     => 'xxxxx.mysql.db',   // « Serveur » de la base OVH
    'db_name'     => 'nom_de_la_base',   // base de Lexik ; peut être partagée avec un autre site (tables « lexik_… »)
    'db_user'     => 'utilisateur',
    'db_password' => 'mot_de_passe',

    // Adresse publique de l'application, avec la barre finale : sert à construire les liens d'invitation.
    'url_site' => 'https://lexik.exemple.com/',

    // Expéditeur des courriels d'invitation. Le domaine doit être rattaché à l'hébergement OVH.
    // Vide = lexik@ suivi du domaine principal (ex. lexik@exemple.com).
    'courriel_expediteur' => '',

    // Aide de l'IA (lot 5). Laisser vide pour la désactiver.
    'cle_api_claude' => '',
];
