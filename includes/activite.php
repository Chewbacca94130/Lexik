<?php
declare(strict_types=1);

// Statistiques d'utilisation : une ligne par événement (connexion, page ouverte, fiche créée…).
// Usage familial : on garde le membre concerné, jamais l'adresse IP. Ne doit jamais bloquer l'application.

require_once __DIR__ . '/db.php';

const TYPES_ACTIVITE = [
    'connexion'        => 'Connexion',
    'connexion_echec'  => 'Connexion refusée',
    'deconnexion'      => 'Déconnexion',
    'page'             => 'Page ouverte',
    'inscription'      => 'Inscription par invitation',
    'invitation_creee' => 'Invitation créée',
    'invitation_relancee' => 'Invitation relancée',
    'role_modifie'     => 'Rôle modifié',
    'membre_desactive' => 'Membre désactivé',
    'membre_reactive'  => 'Membre réactivé',
    'transparence'     => 'Mot trop évident validé',
    'fiche_creee'      => 'Fiche créée',
    'fiche_modifiee'   => 'Fiche modifiée',
    'fiche_supprimee'  => 'Fiche supprimée',
    'paquet_cree'      => 'Thème créé',
    'paquet_modifie'   => 'Thème modifié',
    'paquet_supprime'  => 'Thème supprimé',
    'seance_terminee'  => 'Séance de révision terminée',
    'fiche_connue'     => 'Fiche marquée « Je connais déjà »',
    'fiche_reprise'    => 'Fiche reprise en révision',
    'ia_suggestion'    => 'Suggestion de l’IA',
    'reglages'         => 'Réglages modifiés',
];

function appareil_client(): string
{
    $ua = strtolower((string) ($_SERVER['HTTP_USER_AGENT'] ?? ''));
    if ($ua === '') return '';
    if (str_contains($ua, 'ipad') || str_contains($ua, 'tablet') || (str_contains($ua, 'android') && !str_contains($ua, 'mobile'))) return 'tablette';
    if (str_contains($ua, 'mobi') || str_contains($ua, 'iphone') || str_contains($ua, 'android')) return 'mobile';
    return 'ordinateur';
}

function journaliser(?int $utilisateurId, string $type, string $cible = ''): void
{
    try {
        db()->prepare('INSERT INTO lexik_activite (utilisateur_id, type, cible, appareil) VALUES (?, ?, ?, ?)')
            ->execute([$utilisateurId, mb_substr($type, 0, 30), mb_substr($cible, 0, 120), appareil_client()]);
    } catch (Throwable $e) {
        error_log('[activite] ' . $e->getMessage());
    }
}
