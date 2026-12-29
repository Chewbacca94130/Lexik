<?php
declare(strict_types=1);

// Invitations : un lien à usage unique, valable 14 jours, qui fixe le rôle du futur membre.
// Il part par courriel si une adresse est donnée, sinon il est affiché pour être copié.

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/roles.php';
require_once __DIR__ . '/securite.php';
require_once __DIR__ . '/courriel.php';

const JOURS_INVITATION = 14;

/** Crée une invitation et renvoie son id et le lien complet (le jeton n'est stocké que haché). */
function creer_invitation(int $parId, string $role, string $courriel = ''): array
{
    if (!role_valide($role)) throw new InvalidArgumentException('Rôle inconnu.');
    $jeton = bin2hex(random_bytes(24));
    db()->prepare('INSERT INTO lexik_invitations (jeton_hash, courriel, role, cree_par, expire_le) VALUES (?, ?, ?, ?, NOW() + INTERVAL ' . JOURS_INVITATION . ' DAY)')
        ->execute([hash('sha256', $jeton), $courriel, $role, $parId]);
    return ['id' => (int) db()->lastInsertId(), 'lien' => lien_invitation($jeton)];
}

/**
 * Donne un nouveau lien à une invitation pas encore utilisée (même expirée) et la prolonge.
 * L'ancien lien ne marche plus : seul son hachage est stocké, on ne peut donc pas le renvoyer.
 * Renvoie le nouveau lien, ou null si l'invitation a été utilisée ou annulée entre-temps.
 */
function renouveler_invitation(int $id, string $courriel): ?string
{
    $jeton = bin2hex(random_bytes(24));
    $st = db()->prepare('UPDATE lexik_invitations SET jeton_hash = ?, courriel = ?, expire_le = NOW() + INTERVAL ' . JOURS_INVITATION . ' DAY
                         WHERE id = ? AND utilisee_le IS NULL');
    $st->execute([hash('sha256', $jeton), $courriel, $id]);
    return $st->rowCount() === 1 ? lien_invitation($jeton) : null;
}

/**
 * Envoie le lien par courriel et note la date d'envoi. Les réponses vont à la personne qui invite.
 * SUPPOSITION : le message est écrit dans la langue de l'interface de la personne qui invite.
 */
function envoyer_invitation(int $id, string $courriel, string $lien, array $par): bool
{
    $sujet = t('%s vous invite sur Lexik', $par['nom']);
    $lignes = [
        t('Bonjour,'),
        t('%s vous invite à rejoindre Lexik, l’application familiale pour apprendre le vocabulaire et les expressions anglaises.', $par['nom']),
        t('Pour commencer, créez votre compte avec ce lien :'),
    ];
    $fin = t('Ce lien est personnel, ne sert qu’une fois et reste valable %d jours.', JOURS_INVITATION);
    $e = fn (string $v): string => htmlspecialchars($v, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');

    $texte = implode("\n\n", [...$lignes, $lien, $fin]) . "\n";
    $html = '<!doctype html><html lang="' . langue_courante() . '"><body style="font:16px/1.5 sans-serif;color:#1f2a37">'
        . implode('', array_map(fn ($l) => '<p>' . $e($l) . '</p>', $lignes))
        . '<p><a href="' . $e($lien) . '" style="display:inline-block;background:#2f5bd3;color:#ffffff;padding:12px 20px;border-radius:8px;text-decoration:none">' . $e(t('Créer mon compte')) . '</a></p>'
        . '<p style="font-size:14px;color:#5b6676">' . $e($fin) . '<br><a href="' . $e($lien) . '" style="word-break:break-all">' . $e($lien) . '</a></p></body></html>';

    if (!envoyer_courriel($courriel, $sujet, $texte, $html, courriel_expediteur(url_site()), (string) $par['courriel'])) return false;
    db()->prepare('UPDATE lexik_invitations SET envoyee_le = NOW() WHERE id = ?')->execute([$id]);
    return true;
}

function lien_invitation(string $jeton): string
{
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
