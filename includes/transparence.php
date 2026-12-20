<?php
declare(strict_types=1);

// Score de transparence : à quel point un terme anglais ressemble à sa traduction française.
// 100 = identique (ex. « Buffet » / « Buffet »), 0 = rien à voir. Au-dessus du seuil (réglage
// « seuil_transparence », 80 par défaut), la fiche est jugée trop évidente et masquée des révisions,
// sauf si quelqu'un l'a validée comme utile, ou si c'est un faux ami.

/** Minuscules, sans accents, sans parenthèses ni ponctuation. */
function normaliser_terme(string $t): string
{
    $t = preg_replace('/\([^)]*\)/u', ' ', $t);
    $t = mb_strtolower($t, 'UTF-8');
    $t = strtr($t, [
        'à' => 'a', 'â' => 'a', 'ä' => 'a', 'á' => 'a', 'ç' => 'c', 'é' => 'e', 'è' => 'e', 'ê' => 'e', 'ë' => 'e',
        'î' => 'i', 'ï' => 'i', 'í' => 'i', 'ô' => 'o', 'ö' => 'o', 'ó' => 'o', 'ù' => 'u', 'û' => 'u', 'ü' => 'u',
        'ú' => 'u', 'ÿ' => 'y', 'ñ' => 'n', 'œ' => 'oe', 'æ' => 'ae', '’' => "'",
    ]);
    $t = preg_replace("/[^a-z0-9' -]+/", ' ', $t);
    return trim(preg_replace('/\s+/', ' ', $t));
}

/** Transforme les terminaisons anglaises régulières en leur équivalent français (mot par mot). */
function terminaisons_francaises(string $t): string
{
    $regles = [
        '/ization$/' => 'isation',
        '/ity$/' => 'ite', '/ize$/' => 'iser', '/ise$/' => 'iser', '/ized$/' => 'ise',
        '/ical$/' => 'ique', '/ic$/' => 'ique', '/ous$/' => 'eux', '/ism$/' => 'isme', '/ist$/' => 'iste',
        '/ary$/' => 'aire', '/ory$/' => 'oire', '/ive$/' => 'if', '/y$/' => 'ie', '/er$/' => 're',
        '/ate$/' => 'er', '/ed$/' => 'e',
    ];
    $mots = explode(' ', $t);
    foreach ($mots as &$m) {
        if (strlen($m) < 5) continue;
        foreach ($regles as $motif => $rempl) {
            $nouveau = preg_replace($motif, $rempl, $m);
            if ($nouveau !== $m) { $m = $nouveau; break; }
        }
    }
    unset($m);
    return implode(' ', $mots);
}

/**
 * Enlève les petits mots de début qui faussent la comparaison : « to » des verbes et articles anglais,
 * articles français. Ex. « to alleviate » / « soulager », « a census » / « un recensement ».
 * SUPPOSITION : même liste que les débuts non exigés dans les réponses tapées (app/src/verification.js).
 */
function sans_petits_mots(string $t, string $langue): string
{
    $motif = $langue === 'en' ? "/^(to |a |an |the )+/" : "/^(le |la |les |l'|un |une |des |du |de la |de l')/";
    return trim((string) preg_replace($motif, '', $t));
}

function similarite(string $a, string $b): float
{
    if ($a === '' || $b === '') return 0.0;
    if ($a === $b) return 1.0;
    // levenshtein() compte des octets : les termes sont normalisés en ASCII juste avant.
    $max = max(strlen($a), strlen($b));
    return 1 - levenshtein(substr($a, 0, 255), substr($b, 0, 255)) / $max;
}

/** Score de 0 à 100. La traduction peut proposer plusieurs sens séparés par « / » : on garde le plus proche. */
function score_transparence(string $terme, string $traduction): int
{
    $en = sans_petits_mots(normaliser_terme($terme), 'en');
    $enFr = terminaisons_francaises($en);
    $meilleur = 0.0;
    foreach (explode('/', $traduction) as $sens) {
        $fr = sans_petits_mots(normaliser_terme($sens), 'fr');
        $meilleur = max($meilleur, similarite($en, $fr), similarite($enFr, $fr));
    }
    return (int) round($meilleur * 100);
}

function seuil_transparence(): int
{
    $s = (int) parametre('seuil_transparence', '80');
    return max(50, min(100, $s));
}

/** La fiche est-elle masquée des révisions parce que trop évidente ? */
function fiche_trop_evidente(array $fiche, ?int $seuil = null): bool
{
    if (($fiche['type'] ?? '') === 'faux_ami') return false;
    $statut = $fiche['statut_transparence'] ?? 'auto';
    if ($statut === 'masquee') return true;
    if ($statut === 'gardee') return false;
    return $fiche['transparence'] !== null && (int) $fiche['transparence'] >= ($seuil ?? seuil_transparence());
}

/** Calcule le score des fiches qui n'en ont pas encore. Renvoie le nombre de fiches mises à jour. */
function calculer_transparences_manquantes(): int
{
    $pdo = db();
    $fiches = $pdo->query('SELECT id, terme, traduction FROM lexik_fiches WHERE transparence IS NULL')->fetchAll();
    $maj = $pdo->prepare('UPDATE lexik_fiches SET transparence = ? WHERE id = ?');
    foreach ($fiches as $f) {
        $maj->execute([score_transparence($f['terme'], $f['traduction']), $f['id']]);
    }
    return count($fiches);
}
