<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
exiger_acces(null);

// Journal des versions : lu dans CHANGELOG.md (à la racine du site) et affiché version par version.

function md_inline(string $t): string
{
    $t = h($t);
    $t = preg_replace('/`([^`]+)`/', '<code>$1</code>', $t);
    $t = preg_replace('/\*\*(.+?)\*\*/', '<strong>$1</strong>', $t);
    $t = preg_replace('/(?<![\w*])\*([^*\s][^*]*?)\*(?![\w*])/', '<em>$1</em>', $t);
    // Liens : seules les adresses https sont cliquables ; les chemins de fichiers du dépôt restent du texte.
    return preg_replace_callback('/\[([^\]]+)\]\(([^)]+)\)/', fn($m) =>
        str_starts_with($m[2], 'https://') ? '<a href="' . $m[2] . '" target="_blank" rel="noopener">' . $m[1] . '</a>' : $m[1], $t);
}

/** Convertit un bloc Markdown simple (titres, listes, tableaux, paragraphes) en HTML. */
function md_bloc(array $lignes): string
{
    $html = '';
    $niveau = 0;      // 0 = pas de liste, 1 = liste, 2 = sous-liste
    $tableau = [];
    $fermerListes = function (int $vers) use (&$html, &$niveau) {
        while ($niveau > $vers) { $html .= '</ul>'; $niveau--; }
    };
    $viderTableau = function () use (&$html, &$tableau) {
        if (!$tableau) return;
        $html .= '<div class="table-defilante"><table class="tableau"><thead><tr>';
        foreach (array_shift($tableau) as $c) $html .= '<th>' . md_inline($c) . '</th>';
        $html .= '</tr></thead><tbody>';
        foreach ($tableau as $l) {
            $html .= '<tr>';
            foreach ($l as $c) $html .= '<td>' . md_inline($c) . '</td>';
            $html .= '</tr>';
        }
        $html .= '</tbody></table></div>';
        $tableau = [];
    };
    foreach ($lignes as $l) {
        $l = rtrim($l);
        if (str_starts_with($l, '|')) {
            $fermerListes(0);
            $cells = array_map('trim', explode('|', trim($l, '|')));
            if (!preg_match('/^[-:\s|]+$/', $l)) $tableau[] = $cells;
            continue;
        }
        $viderTableau();
        if ($l === '' || $l === '---') { $fermerListes(0); continue; }
        if (preg_match('/^###\s+(.*)/', $l, $m)) { $fermerListes(0); $html .= '<h3>' . md_inline($m[1]) . '</h3>'; continue; }
        if (preg_match('/^(\s*)-\s+(.*)/', $l, $m)) {
            $cible = strlen($m[1]) >= 2 ? 2 : 1;
            while ($niveau < $cible) { $html .= '<ul class="liste-puces">'; $niveau++; }
            $fermerListes($cible);
            $html .= '<li>' . md_inline($m[2]) . '</li>';
            continue;
        }
        $fermerListes(0);
        $html .= '<p>' . md_inline($l) . '</p>';
    }
    $viderTableau();
    $fermerListes(0);
    return $html;
}

$fichier = __DIR__ . '/../CHANGELOG.md';
$versions = [];
if (is_file($fichier)) {
    $titre = null;
    foreach (preg_split('/\R/', (string) file_get_contents($fichier)) as $ligne) {
        if (preg_match('/^##\s+(.*)/', $ligne, $m)) { $titre = $m[1]; $versions[$titre] = []; continue; }
        if ($titre !== null) $versions[$titre][] = $ligne;
    }
}

entete(t('Nouveautés'), 'nouveautes');
?>
<h1><?= h(t('Nouveautés')) ?></h1>
<p class="aide"><?= h(t('Ce qui a changé à chaque version de Lexik. Vous utilisez la version %s.', VERSION_APP)) ?>
  <?php if (langue_courante() === 'en'): ?><?= h(t('Le journal des versions est rédigé en français.')) ?><?php endif; ?></p>

<?php if (!$versions): ?>
  <div class="flash flash-erreur"><?= h(t('Le journal des versions est introuvable : envoyez le fichier CHANGELOG.md à la racine du site.')) ?></div>
<?php endif; ?>

<?php $premiere = true; foreach ($versions as $titre => $lignes): ?>
<details class="carte version" <?= $premiere ? 'open' : '' ?>>
  <summary><?= md_inline($titre) ?></summary>
  <div class="notes"><?= md_bloc($lignes) ?></div>
</details>
<?php $premiere = false; endforeach; ?>
<?php pied();
