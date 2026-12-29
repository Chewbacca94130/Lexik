<?php
declare(strict_types=1);

// Session des membres, partagée par l'application (api/) et l'administration (admin/).

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/securite.php';
require_once __DIR__ . '/roles.php';
require_once __DIR__ . '/activite.php';

const COOKIE_SOUVENIR = 'lexik_souvenir';
const JOURS_SOUVENIR = 60;

function demarrer_session(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) return;
    session_name('lexik');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'secure'   => connexion_https(),
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

function jeton_csrf(): string
{
    if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(32));
    return $_SESSION['csrf'];
}

function csrf_valide(string $jeton): bool
{
    return $jeton !== '' && hash_equals(jeton_csrf(), $jeton);
}

/** Le membre connecté (ligne de la table lexik_utilisateurs, sans le mot de passe), ou null. */
function membre_connecte(): ?array
{
    static $cache = false;
    if ($cache !== false) return $cache;
    demarrer_session();
    $id = (int) ($_SESSION['membre_id'] ?? 0);
    if ($id === 0) $id = reprendre_avec_souvenir();
    $cache = null;
    if ($id > 0) {
        $st = db()->prepare('SELECT id, nom, courriel, role, actif, nouvelles_par_jour, objectif_quotidien, accent, afficher_transparents, sens_revision, taille_groupe
                             FROM lexik_utilisateurs WHERE id = ?');
        $st->execute([$id]);
        $m = $st->fetch();
        if ($m && (int) $m['actif'] === 1 && role_valide($m['role'])) {
            $cache = $m;
        } else {
            fermer_session();
        }
    }
    return $cache;
}

function ouvrir_session(int $id, bool $souvenir): void
{
    demarrer_session();
    session_regenerate_id(true);
    $_SESSION['membre_id'] = $id;
    $_SESSION['csrf'] = bin2hex(random_bytes(32));
    db()->prepare('UPDATE lexik_utilisateurs SET derniere_connexion = NOW() WHERE id = ?')->execute([$id]);
    if ($souvenir) creer_souvenir($id);
}

function fermer_session(): void
{
    $jeton = (string) ($_COOKIE[COOKIE_SOUVENIR] ?? '');
    if ($jeton !== '') {
        db()->prepare('DELETE FROM lexik_jetons_connexion WHERE jeton_hash = ?')->execute([hash('sha256', $jeton)]);
        poser_cookie_souvenir('', time() - 3600);
    }
    $_SESSION = [];
    if (session_status() === PHP_SESSION_ACTIVE) session_regenerate_id(true);
}

function poser_cookie_souvenir(string $valeur, int $expire): void
{
    setcookie(COOKIE_SOUVENIR, $valeur, [
        'expires' => $expire, 'path' => '/', 'secure' => connexion_https(), 'httponly' => true, 'samesite' => 'Lax',
    ]);
}

function creer_souvenir(int $id): void
{
    $jeton = bin2hex(random_bytes(32));
    db()->prepare('INSERT INTO lexik_jetons_connexion (utilisateur_id, jeton_hash, expire_le) VALUES (?, ?, NOW() + INTERVAL ' . JOURS_SOUVENIR . ' DAY)')
        ->execute([$id, hash('sha256', $jeton)]);
    poser_cookie_souvenir($jeton, time() + JOURS_SOUVENIR * 86400);
}

/** Reconnecte grâce au cookie « rester connecté » ; le jeton est changé à chaque usage. Renvoie l'id ou 0. */
function reprendre_avec_souvenir(): int
{
    $jeton = (string) ($_COOKIE[COOKIE_SOUVENIR] ?? '');
    if (!preg_match('/^[a-f0-9]{64}$/', $jeton)) return 0;
    $pdo = db();
    $pdo->exec('DELETE FROM lexik_jetons_connexion WHERE expire_le < NOW()');
    $st = $pdo->prepare('SELECT id, utilisateur_id FROM lexik_jetons_connexion WHERE jeton_hash = ?');
    $st->execute([hash('sha256', $jeton)]);
    $ligne = $st->fetch();
    if (!$ligne) {
        poser_cookie_souvenir('', time() - 3600);
        return 0;
    }
    $pdo->prepare('DELETE FROM lexik_jetons_connexion WHERE id = ?')->execute([$ligne['id']]);
    $id = (int) $ligne['utilisateur_id'];
    session_regenerate_id(true);
    $_SESSION['membre_id'] = $id;
    creer_souvenir($id);
    return $id;
}

/** Nombre de membres : 0 = installation pas encore faite (création du premier administrateur). */
function nombre_membres(): int
{
    return (int) db()->query('SELECT COUNT(*) FROM lexik_utilisateurs')->fetchColumn();
}
