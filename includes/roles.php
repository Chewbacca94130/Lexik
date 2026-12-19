<?php
declare(strict_types=1);

// Rôles et droits. Un membre a un seul rôle ; chaque rôle donne une liste de droits.
// Pour créer un nouveau rôle, il suffit de l'ajouter ici (aucune migration nécessaire).
//
// SUPPOSITION : l'apprenant ne peut pas créer de fiches, même personnelles (« apprentissage seul »).
// Il peut quand même écrire une note personnelle sur une fiche et dire « Je connais déjà ».

const DROITS = [
    'apprendre'    => 'Réviser et suivre sa progression',
    'vocabulaire'  => 'Ajouter et modifier des fiches et des paquets',
    'valider'      => 'Valider les mots trop évidents et les doublons',
    'membres'      => 'Inviter des membres et changer leurs rôles',
    'statistiques' => 'Voir les statistiques d’utilisation',
    'reglages'     => 'Modifier les réglages généraux et l’aide de l’IA',
];

const ROLES = [
    'admin' => [
        'libelle' => 'Administrateur',
        'description' => 'Accès complet : membres, rôles, vocabulaire, statistiques et réglages.',
        'droits' => ['apprendre', 'vocabulaire', 'valider', 'membres', 'statistiques', 'reglages'],
    ],
    'contributeur' => [
        'libelle' => 'Contributeur',
        'description' => 'Apprend et enrichit le vocabulaire commun (fiches, paquets, mots trop évidents).',
        'droits' => ['apprendre', 'vocabulaire', 'valider'],
    ],
    'apprenant' => [
        'libelle' => 'Apprenant',
        'description' => 'Apprend à son rythme, sans modifier le vocabulaire.',
        'droits' => ['apprendre'],
    ],
];

function role_valide(string $role): bool
{
    return isset(ROLES[$role]);
}

function libelle_role(string $role): string
{
    return ROLES[$role]['libelle'] ?? $role;
}

/** Le membre (tableau avec la clé « role ») possède-t-il ce droit ? */
function a_le_droit(?array $membre, string $droit): bool
{
    if (!$membre) return false;
    return in_array($droit, ROLES[$membre['role']]['droits'] ?? [], true);
}

function droits_du_role(string $role): array
{
    return ROLES[$role]['droits'] ?? [];
}
