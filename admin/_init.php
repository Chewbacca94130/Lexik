<?php
declare(strict_types=1);

// Socle de l'administration : session (la même que l'application), droits, mise en page.

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/version.php';

header('X-Frame-Options: DENY');
header('X-Content-Type-Options: nosniff');
header('Referrer-Policy: same-origin');
header('Cache-Control: no-store');

demarrer_session();

// Menu : thème => [section => [libellé, page, droit nécessaire]]. Un membre ne voit que ce que son rôle permet.
const MENU_ADMIN = [
    'Vocabulaire' => [
        'evidents' => ['Mots trop évidents', 'evidents.php', 'valider'],
    ],
    'Famille' => [
        'membres' => ['Membres et invitations', 'membres.php', 'membres'],
        'roles'   => ['Rôles', 'roles.php', 'membres'],
    ],
    'Analyse' => [
        'statistiques' => ['Statistiques d’utilisation', 'statistiques.php', 'statistiques'],
        'nouveautes'   => ['Nouveautés', 'nouveautes.php', null],
    ],
];

function h(?string $v): string
{
    return htmlspecialchars((string) $v, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function rediriger(string $url): never
{
    header('Location: ' . $url);
    exit;
}

function flash(?string $message = null, string $type = 'ok'): ?array
{
    if ($message !== null) {
        $_SESSION['flash'] = ['message' => $message, 'type' => $type];
        return null;
    }
    $f = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $f;
}

function champ_csrf(): string
{
    return '<input type="hidden" name="csrf" value="' . h(jeton_csrf()) . '">';
}

function verifier_csrf(): void
{
    if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_valide((string) ($_POST['csrf'] ?? ''))) {
        http_response_code(400);
        exit('Requête invalide. Rechargez la page et réessayez.');
    }
}

/** Le membre doit être connecté et avoir le droit demandé (null = n'importe quel accès à l'administration). */
function exiger_acces(?string $droit): array
{
    $m = membre_connecte();
    if (!$m) rediriger('../?retour=admin');
    $autorise = $droit === null ? acces_administration($m) : a_le_droit($m, $droit);
    if (!$autorise) {
        http_response_code(403);
        entete('Accès refusé');
        echo '<h1>Accès refusé</h1><p>Votre rôle (' . h(libelle_role($m['role'])) . ') ne donne pas accès à cette page.</p>';
        pied();
        exit;
    }
    $action = $_SERVER['REQUEST_METHOD'] === 'POST' ? ':' . (string) ($_POST['action'] ?? 'enregistrer') : '';
    journaliser((int) $m['id'], 'page', 'admin/' . basename((string) $_SERVER['SCRIPT_NAME'], '.php') . $action);
    return $m;
}

/** L'administration est ouverte à quiconque a au moins un droit autre qu'« apprendre ». */
function acces_administration(array $m): bool
{
    return count(array_diff(droits_du_role($m['role']), ['apprendre'])) > 0;
}

function menu_visible(array $m): array
{
    $menu = [];
    foreach (MENU_ADMIN as $theme => $sections) {
        foreach ($sections as $cle => [$libelle, $page, $droit]) {
            if ($droit === null || a_le_droit($m, $droit)) $menu[$theme][$cle] = [$libelle, $page];
        }
    }
    return $menu;
}

function date_fr(?string $date, bool $heure = true): string
{
    if (!$date) return '—';
    $t = strtotime($date);
    return $t ? date($heure ? 'd/m/Y H:i' : 'd/m/Y', $t) : '—';
}

function entete(string $titre, string $actif = ''): void
{
    $m = membre_connecte();
    $flash = flash();
    $menu = $m ? menu_visible($m) : [];
    ?>
<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex, nofollow">
  <title><?= h($titre) ?> · Administration Lexik</title>
  <link rel="icon" href="../images/icon.svg" type="image/svg+xml">
  <link rel="stylesheet" href="admin.css?v=<?= (int) @filemtime(__DIR__ . '/admin.css') ?>">
</head>
<body>
<header class="barre">
  <a class="marque" href="index.php">Lexik <small>administration</small></a>
  <?php if ($m): ?>
  <nav class="menu" aria-label="Administration">
    <?php foreach ($menu as $theme => $sections): ?>
      <div class="menu-groupe"><span><?= h($theme) ?></span>
        <?php foreach ($sections as $cle => [$libelle, $page]): ?>
          <a href="<?= h($page) ?>" class="<?= $cle === $actif ? 'actif' : '' ?>" <?= $cle === $actif ? 'aria-current="page"' : '' ?>><?= h($libelle) ?></a>
        <?php endforeach; ?>
      </div>
    <?php endforeach; ?>
  </nav>
  <div class="barre-actions">
    <span><?= h($m['nom']) ?> · <?= h(libelle_role($m['role'])) ?></span>
    <a href="../">Retour à l’application</a>
    <form method="post" action="deconnexion.php"><?= champ_csrf() ?><button class="lien">Déconnexion</button></form>
  </div>
  <?php endif; ?>
</header>
<main class="contenu">
  <?php if ($flash): ?>
    <div class="flash flash-<?= h($flash['type']) ?>" role="status"><?= h($flash['message']) ?></div>
  <?php endif; ?>
<?php
}

function pied(): void
{
    echo "</main>\n<footer class=\"version-pied\">Lexik · version " . h(VERSION_APP) . "</footer>\n</body>\n</html>\n";
}
