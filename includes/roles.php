<?php
declare(strict_types=1);

require_once __DIR__ . '/langue.php';

// Rôles et droits. Un membre a un seul rôle ; chaque rôle donne une liste de droits.
// Pour créer un nouveau rôle, il suffit de l'ajouter ici (aucune migration nécessaire).
//
// Décision d'Olivier (19/12/2026) : tout le monde, apprenant compris, peut créer ses propres fiches
// dans un paquet personnel. Le droit « vocabulaire » concerne le vocabulaire COMMUN à la famille.
// Les libellés sont en français et traduits par t() (includes/langue.php).

const DROITS = [
    'apprendre'    => 'Réviser et suivre sa progression',
    'fiches_perso' => 'Créer ses propres fiches (paquets personnels)',
    'vocabulaire'  => 'Ajouter et modifier le vocabulaire commun (fiches et paquets)',
    'valider'      => 'Valider les mots trop évidents et les doublons',
    'membres'      => 'Inviter des membres et changer leurs rôles',
    'statistiques' => 'Voir les statistiques d’utilisation',
    'reglages'     => 'Modifier les réglages généraux et l’aide de l’IA',
];

const ROLES = [
    'admin' => [
        'libelle' => 'Administrateur',
        'description' => 'Accès complet : membres, rôles, vocabulaire, statistiques et réglages.',
        'droits' => ['apprendre', 'fiches_perso', 'vocabulaire', 'valider', 'membres', 'statistiques', 'reglages'],
    ],
    'contributeur' => [
        'libelle' => 'Contributeur',
        'description' => 'Apprend et enrichit le vocabulaire commun (fiches, paquets, mots trop évidents).',
        'droits' => ['apprendre', 'fiches_perso', 'vocabulaire', 'valider'],
    ],
    'apprenant' => [
        'libelle' => 'Apprenant',
        'description' => 'Apprend à son rythme et crée ses propres fiches, sans modifier le vocabulaire commun.',
        'droits' => ['apprendre', 'fiches_perso'],
    ],
];

function role_valide(string $role): bool
{
    return isset(ROLES[$role]);
}

function libelle_role(string $role): string
{
    return isset(ROLES[$role]) ? t(ROLES[$role]['libelle']) : $role;
}

function libelle_droit(string $droit): string
{
    return isset(DROITS[$droit]) ? t(DROITS[$droit]) : $droit;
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

/** L'administration est ouverte à quiconque a au moins un droit en plus d'apprendre et de créer ses propres fiches. */
function acces_administration(array $membre): bool
{
    return count(array_diff(droits_du_role($membre['role']), ['apprendre', 'fiches_perso'])) > 0;
}
