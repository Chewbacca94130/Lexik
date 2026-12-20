<?php
declare(strict_types=1);

// Socle commun des API : réponses JSON, session, CSRF, droits.

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/version.php';
require_once __DIR__ . '/../includes/ia.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

function repondre(array $donnees, int $statut = 200): never
{
    http_response_code($statut);
    echo json_encode($donnees, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function erreur(string $message, int $statut = 400): never
{
    repondre(['erreur' => $message], $statut);
}

function donnees_requete(): array
{
    $brut = file_get_contents('php://input', false, null, 0, 65536);
    $d = json_decode($brut === false ? '' : $brut, true);
    return is_array($d) ? $d : [];
}

function exiger_post_csrf(array $d): void
{
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') erreur(t('Méthode non permise.'), 405);
    $jeton = (string) ($_SERVER['HTTP_X_CSRF'] ?? ($d['csrf'] ?? ''));
    if (!csrf_valide($jeton)) erreur(t('La session a expiré. Rechargez la page et réessayez.'), 403);
}

function exiger_membre(?string $droit = null): array
{
    $m = membre_connecte();
    if (!$m) erreur(t('Connectez-vous pour continuer.'), 401);
    if ($droit !== null && !a_le_droit($m, $droit)) erreur(t('Votre rôle ne permet pas cette action.'), 403);
    return $m;
}

/** Ce que l'application a besoin de savoir sur le membre connecté. */
function profil_public(array $m): array
{
    return [
        'id' => (int) $m['id'],
        'nom' => $m['nom'],
        'courriel' => $m['courriel'],
        'role' => $m['role'],
        'role_libelle' => libelle_role($m['role']),
        'droits' => droits_du_role($m['role']),
        'administration' => acces_administration($m),
        'ia' => ia_active(),
        'reglages' => [
            'nouvelles_par_jour' => (int) $m['nouvelles_par_jour'],
            'objectif_quotidien' => (int) $m['objectif_quotidien'],
            'accent' => $m['accent'],
            'afficher_transparents' => (bool) $m['afficher_transparents'],
            'sens_revision' => $m['sens_revision'] ?? 'alterne',
            'taille_groupe' => (int) ($m['taille_groupe'] ?? 3),
        ],
    ];
}

set_exception_handler(function (Throwable $e): void {
    error_log('[api] ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['erreur' => t('Erreur du serveur. Réessayez dans un instant.')], JSON_UNESCAPED_UNICODE);
});
