<?php
declare(strict_types=1);

// Vocabulaire : paquets et fiches. Règles de visibilité et de modification, validation des fiches.
//
// - Paquet commun (proprietaire_id NULL) : visible par tous, modifiable avec le droit « vocabulaire ».
// - Paquet personnel : modifiable par son propriétaire seulement (droit « fiches_perso »),
//   visible par la famille s'il est partagé.
// SUPPOSITION : même l'administrateur ne modifie pas les paquets personnels des autres (chacun garde la main sur les siens).

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/roles.php';
require_once __DIR__ . '/transparence.php';

const TYPES_FICHE = ['mot', 'verbe_particule', 'collocation', 'idiome', 'proverbe', 'faux_ami'];
const REGISTRES = ['familier', 'courant', 'soutenu', 'argot'];
const VARIANTES = ['les_deux', 'uk', 'us'];
const NIVEAUX = ['', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
// SUPPOSITION : 10 exemples au plus par fiche, c'est largement assez pour apprendre.
const MAX_EXEMPLES = 10;

/** Le paquet (avec le nom de son propriétaire), s'il est visible par ce membre ; sinon null. */
function paquet_visible(array $m, int $id): ?array
{
    $st = db()->prepare(
        'SELECT p.*, u.nom AS proprietaire_nom FROM lexik_paquets p
         LEFT JOIN lexik_utilisateurs u ON u.id = p.proprietaire_id
         WHERE p.id = ? AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)'
    );
    $st->execute([$id, $m['id']]);
    return $st->fetch() ?: null;
}

function peut_modifier_paquet(array $m, array $p): bool
{
    if ($p['proprietaire_id'] === null) return a_le_droit($m, 'vocabulaire');
    return (int) $p['proprietaire_id'] === (int) $m['id'] && a_le_droit($m, 'fiches_perso');
}

/** Texte nettoyé (espaces en trop retirés) et coupé à la longueur maximale de la colonne. */
function texte_propre(mixed $v, int $max): string
{
    $v = is_scalar($v) ? (string) $v : '';
    $v = trim(preg_replace('/\s+/u', ' ', $v) ?? '');
    return mb_substr($v, 0, $max);
}

function choix(mixed $v, array $permis, string $defaut): string
{
    $v = is_string($v) ? $v : '';
    return in_array($v, $permis, true) ? $v : $defaut;
}

/**
 * Valide les champs envoyés par le formulaire de fiche.
 * Renvoie [champs, exemples, message d'erreur ou ''].
 */
function valider_fiche(array $d): array
{
    $f = [
        'terme'         => texte_propre($d['terme'] ?? '', 190),
        'traduction'    => texte_propre($d['traduction'] ?? '', 255),
        'type'          => choix($d['type'] ?? '', TYPES_FICHE, 'mot'),
        'sens_litteral' => texte_propre($d['sens_litteral'] ?? '', 255),
        'sens_reel'     => texte_propre($d['sens_reel'] ?? '', 500),
        'equivalent'    => texte_propre($d['equivalent'] ?? '', 255),
        'registre'      => choix($d['registre'] ?? '', REGISTRES, 'courant'),
        'variante'      => choix($d['variante'] ?? '', VARIANTES, 'les_deux'),
        'niveau'        => choix($d['niveau'] ?? '', NIVEAUX, ''),
        'phonetique'    => texte_propre($d['phonetique'] ?? '', 120),
        'notes'         => texte_propre($d['notes'] ?? '', 1000),
        'categorie'     => texte_propre($d['categorie'] ?? '', 60),
    ];
    $exemples = [];
    foreach (is_array($d['exemples'] ?? null) ? $d['exemples'] : [] as $e) {
        if (!is_array($e)) continue;
        $phrase = texte_propre($e['phrase'] ?? '', 500);
        if ($phrase === '') continue;   // ligne laissée vide : ignorée
        $exemples[] = ['phrase' => $phrase, 'traduction' => texte_propre($e['traduction'] ?? '', 500)];
    }
    if ($f['terme'] === '') return [$f, $exemples, t('Indiquez le mot ou l’expression en anglais.')];
    if ($f['traduction'] === '') return [$f, $exemples, t('Indiquez la traduction en français.')];
    if (count($exemples) > MAX_EXEMPLES) return [$f, $exemples, t('%d exemples au maximum par fiche.', MAX_EXEMPLES)];
    return [$f, $exemples, ''];
}

/**
 * Fiches visibles par le membre qui ont le même terme anglais (sans accents ni majuscules).
 * Sert à prévenir avant de créer un doublon.
 */
function doublons_fiche(array $m, string $terme, int $saufId = 0): array
{
    $cle = normaliser_terme($terme);
    if ($cle === '') return [];
    $st = db()->prepare(
        'SELECT f.id, f.terme, f.traduction, p.id AS paquet_id, p.nom AS paquet_nom FROM lexik_fiches f
         JOIN lexik_paquets p ON p.id = f.paquet_id
         WHERE f.actif = 1 AND f.id <> ? AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)
           AND f.terme LIKE ?'
    );
    // Premier tri grossier en SQL (premières lettres), puis comparaison exacte une fois normalisé.
    $st->execute([$saufId, $m['id'], mb_substr(trim($terme), 0, 2) . '%']);
    $res = [];
    foreach ($st->fetchAll() as $r) {
        if (normaliser_terme($r['terme']) === $cle) {
            $res[] = ['id' => (int) $r['id'], 'terme' => $r['terme'], 'traduction' => $r['traduction'],
                      'paquet_id' => (int) $r['paquet_id'], 'paquet_nom' => $r['paquet_nom']];
        }
    }
    return $res;
}
