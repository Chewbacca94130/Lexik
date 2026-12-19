<?php
declare(strict_types=1);

// Invitations : un lien à usage unique, valable 14 jours, qui fixe le rôle du futur membre.

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/roles.php';
require_once __DIR__ . '/securite.php';

const JOURS_INVITATION = 14;

/** Crée une invitation et renvoie le lien complet à transmettre (le jeton n'est stocké que haché). */
function creer_invitation(int $parId, string $role, string $courriel = ''): string
{
    if (!role_valide($role)) throw new InvalidArgumentException('Rôle inconnu.');
    $jeton = bin2hex(random_bytes(24));
    db()->prepare('INSERT INTO lexik_invitations (jeton_hash, courriel, role, cree_par, expire_le) VALUES (?, ?, ?, ?, NOW() + INTERVAL ' . JOURS_INVITATION . ' DAY)')
        ->execute([hash('sha256', $jeton), $courriel, $role, $parId]);
    return url_site() . '#/invitation/' . $jeton;
}

function url_site(): string
{
    $url = (string) (config()['url_site'] ?? '');
    if ($url === '') {
        $hote = (string) ($_SERVER['HTTP_HOST'] ?? 'localhost');
        $url = (connexion_https() ? 'https://' : 'http://') . $hote . '/';
    }
    return rtrim($url, '/') . '/';
}

/** Invitation encore valable pour ce jeton, ou null. */
function invitation_valide(string $jeton): ?array
{
    if (!preg_match('/^[a-f0-9]{48}$/', $jeton)) return null;
    $st = db()->prepare('SELECT id, courriel, role FROM lexik_invitations WHERE jeton_hash = ? AND utilisee_le IS NULL AND expire_le > NOW()');
    $st->execute([hash('sha256', $jeton)]);
    return $st->fetch() ?: null;
}
