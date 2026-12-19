<?php
declare(strict_types=1);

// Langue de l'interface : français (par défaut) ou anglais.
// Le texte français sert de clé : t('Membres') renvoie « Members » en anglais, le français sinon.
// Les traductions anglaises sont dans includes/textes_en.php. Un texte absent reste en français.
//
// Choix de la langue, dans l'ordre : paramètre ?langue=fr|en (mémorisé dans le témoin lexik_langue),
// en-tête X-Langue (envoyé par l'application Vue), témoin lexik_langue, langue du navigateur.

const LANGUES = ['fr' => 'Français', 'en' => 'English'];
const COOKIE_LANGUE = 'lexik_langue';

function langue_courante(): string
{
    static $langue = null;
    if ($langue !== null) return $langue;
    $demandee = (string) ($_GET['langue'] ?? '');
    if (isset(LANGUES[$demandee])) {
        setcookie(COOKIE_LANGUE, $demandee, ['expires' => time() + 365 * 86400, 'path' => '/', 'samesite' => 'Lax']);
        return $langue = $demandee;
    }
    foreach ([(string) ($_SERVER['HTTP_X_LANGUE'] ?? ''), (string) ($_COOKIE[COOKIE_LANGUE] ?? '')] as $l) {
        if (isset(LANGUES[$l])) return $langue = $l;
    }
    $nav = strtolower(substr((string) ($_SERVER['HTTP_ACCEPT_LANGUAGE'] ?? ''), 0, 2));
    return $langue = ($nav === 'en' ? 'en' : 'fr');
}

/** Traduit un texte français (avec des %s / %d facultatifs, comme sprintf). */
function t(string $fr, string|int|float ...$valeurs): string
{
    static $en = null;
    $texte = $fr;
    if (langue_courante() === 'en') {
        $en ??= require __DIR__ . '/textes_en.php';
        $texte = $en[$fr] ?? $fr;
    }
    return $valeurs ? sprintf($texte, ...$valeurs) : $texte;
}
