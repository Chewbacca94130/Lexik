<?php
declare(strict_types=1);

// Séance de révision du jour : quelles fiches réviser, quelles nouvelles fiches proposer.
//
// Ordre : d'abord les fiches dont la date de révision est passée (les plus en retard en premier),
// puis de nouvelles fiches, dans la limite « nouvelles fiches par jour » du membre.
// Les fiches trop évidentes sont écartées, sauf si le membre a choisi de les réviser quand même.

require_once __DIR__ . '/vocabulaire.php';
require_once __DIR__ . '/fsrs.php';

// SUPPOSITION : 100 révisions au plus par séance, pour qu'une longue absence ne donne pas une séance interminable.
const MAX_REVISIONS_SEANCE = 100;

// « Apprendre 10 fiches de plus » : nouvelles fiches ajoutées à la demande, au-delà de la limite du jour.
const NOUVELLES_EN_PLUS = 10;

/**
 * Paquets étudiés par le membre : ceux qu'il a choisis (« J'étudie ce thème »).
 * SUPPOSITION : tant qu'il n'en a choisi aucun, il étudie tous les paquets communs et ses propres paquets.
 */
function paquets_etudies(array $m): array
{
    $pdo = db();
    $st = $pdo->prepare(
        'SELECT up.paquet_id FROM lexik_utilisateur_paquets up
         JOIN lexik_paquets p ON p.id = up.paquet_id
         WHERE up.utilisateur_id = ? AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)'
    );
    $st->execute([$m['id'], $m['id']]);
    $ids = array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
    if ($ids) return $ids;
    $st = $pdo->prepare('SELECT id FROM lexik_paquets WHERE proprietaire_id IS NULL OR proprietaire_id = ?');
    $st->execute([$m['id']]);
    return array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
}

/**
 * Thèmes de la séance : ceux que le membre a cochés pour cette séance (paramètre « themes », ex. « 3,7,9 »),
 * s'ils lui sont visibles ; sinon, tous les thèmes qu'il étudie.
 * SUPPOSITION : on peut aussi réviser un thème visible qu'on n'étudie pas d'habitude.
 */
function paquets_seance(array $m, mixed $choix): array
{
    $ids = array_values(array_unique(array_filter(array_map('intval', explode(',', is_string($choix) ? $choix : '')), fn($i) => $i > 0)));
    if (!$ids) return paquets_etudies($m);
    $marques = implode(',', array_fill(0, count($ids), '?'));
    $st = db()->prepare("SELECT id FROM lexik_paquets WHERE id IN ($marques) AND (proprietaire_id IS NULL OR partage = 1 OR proprietaire_id = ?)");
    $st->execute([...$ids, $m['id']]);
    $visibles = array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
    return $visibles ?: paquets_etudies($m);
}

function paquets_choisis(array $m): array
{
    $st = db()->prepare('SELECT paquet_id FROM lexik_utilisateur_paquets WHERE utilisateur_id = ?');
    $st->execute([$m['id']]);
    return array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
}

/** Condition SQL « fiche pas trop évidente » (alias f), selon le seuil et le réglage du membre. */
function condition_pas_evidente(array $m): string
{
    if (!empty($m['afficher_transparents'])) return '1 = 1';
    $seuil = seuil_transparence();
    return "(f.type = 'faux_ami' OR f.statut_transparence = 'gardee'
             OR (f.statut_transparence = 'auto' AND (f.transparence IS NULL OR f.transparence < $seuil)))";
}

/** Nombre de nouvelles fiches découvertes aujourd'hui par le membre. */
function nouvelles_du_jour(int $idMembre): int
{
    $st = db()->prepare("SELECT COUNT(DISTINCT fiche_id) FROM lexik_revisions WHERE utilisateur_id = ? AND exercice = 'decouverte' AND cree_le >= CURDATE()");
    $st->execute([$idMembre]);
    return (int) $st->fetchColumn();
}

function reponses_du_jour(int $idMembre): int
{
    $st = db()->prepare("SELECT COUNT(*) FROM lexik_revisions WHERE utilisateur_id = ? AND exercice <> 'decouverte' AND cree_le >= CURDATE()");
    $st->execute([$idMembre]);
    return (int) $st->fetchColumn();
}

/** Nombre de fiches jamais vues dans les thèmes étudiés. */
function compter_non_vues(array $m, ?array $ids = null): int
{
    $ids ??= paquets_etudies($m);
    if (!$ids) return 0;
    $st = db()->prepare(
        "SELECT COUNT(*) FROM lexik_fiches f
         LEFT JOIN lexik_progression pr ON pr.fiche_id = f.id AND pr.utilisateur_id = ?
         WHERE f.actif = 1 AND f.paquet_id IN (" . implode(',', $ids) . ") AND " . condition_pas_evidente($m) . "
           AND (pr.fiche_id IS NULL OR pr.etat = 'nouvelle')"
    );
    $st->execute([$m['id']]);
    return (int) $st->fetchColumn();
}

/**
 * Combien de révisions dues et de nouvelles fiches attendent le membre aujourd'hui.
 * « encore » : fiches qu'il peut apprendre en plus, une fois la limite du jour atteinte.
 */
function resume_du_jour(array $m, ?array $ids = null): array
{
    $ids ??= paquets_etudies($m);
    $resteNouvelles = max(0, (int) $m['nouvelles_par_jour'] - nouvelles_du_jour((int) $m['id']));
    if (!$ids) return ['revisions' => 0, 'nouvelles' => 0, 'encore' => 0, 'reponses' => reponses_du_jour((int) $m['id'])];
    $liste = implode(',', $ids);
    $pasEvidente = condition_pas_evidente($m);
    $pdo = db();
    $st = $pdo->prepare(
        "SELECT COUNT(*) FROM lexik_progression pr JOIN lexik_fiches f ON f.id = pr.fiche_id
         WHERE pr.utilisateur_id = ? AND f.actif = 1 AND f.paquet_id IN ($liste) AND $pasEvidente
           AND pr.etat IN ('apprentissage', 'revision', 'reapprentissage') AND pr.prochaine_le <= NOW()"
    );
    $st->execute([$m['id']]);
    $revisions = min(MAX_REVISIONS_SEANCE, (int) $st->fetchColumn());
    $nonVues = compter_non_vues($m, $ids);
    $nouvelles = min($resteNouvelles, $nonVues);
    return ['revisions' => $revisions, 'nouvelles' => $nouvelles, 'encore' => min(NOUVELLES_EN_PLUS, $nonVues - $nouvelles), 'reponses' => reponses_du_jour((int) $m['id'])];
}

/** Contenu d'une fiche utile pendant la séance. */
function fiches_pour_seance(array $idsFiches): array
{
    if (!$idsFiches) return [];
    $marques = implode(',', array_fill(0, count($idsFiches), '?'));
    $pdo = db();
    $st = $pdo->prepare("SELECT id, paquet_id, terme, traduction, type, sens_litteral, sens_reel, equivalent, registre, variante,
                                phonetique, notes, categorie FROM lexik_fiches WHERE id IN ($marques)");
    $st->execute(array_values($idsFiches));
    $fiches = [];
    foreach ($st->fetchAll() as $f) {
        $f['id'] = (int) $f['id'];
        $f['paquet_id'] = (int) $f['paquet_id'];
        $f['exemples'] = [];
        $fiches[$f['id']] = $f;
    }
    $st = $pdo->prepare("SELECT fiche_id, phrase, traduction FROM lexik_exemples WHERE fiche_id IN ($marques) ORDER BY position, id");
    $st->execute(array_values($idsFiches));
    foreach ($st->fetchAll() as $e) {
        $fiches[(int) $e['fiche_id']]['exemples'][] = ['phrase' => $e['phrase'], 'traduction' => $e['traduction']];
    }
    return $fiches;
}

/**
 * Trois mauvaises réponses plausibles pour le QCM : d'autres fiches du même thème, de préférence du même type puis du même sous-thème.
 * Renvoie ['traductions' => [...], 'termes' => [...]].
 */
function leurres(array $fiche, int $nombre = 3): array
{
    $st = db()->prepare(
        "SELECT terme, traduction, sens_reel FROM lexik_fiches
         WHERE actif = 1 AND id <> ? AND paquet_id = ? AND traduction <> ? AND terme <> ?
         ORDER BY (type = ?) DESC, (categorie = ?) DESC, RAND() LIMIT 12"
    );
    $st->execute([$fiche['id'], $fiche['paquet_id'], $fiche['traduction'], $fiche['terme'], $fiche['type'], $fiche['categorie']]);
    $lignes = $st->fetchAll();
    if (count($lignes) < $nombre) {
        // Petit paquet : on complète avec des fiches communes.
        $st = db()->prepare("SELECT f.terme, f.traduction, f.sens_reel FROM lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
                             WHERE f.actif = 1 AND f.id <> ? AND p.proprietaire_id IS NULL ORDER BY RAND() LIMIT 12");
        $st->execute([$fiche['id']]);
        $lignes = array_merge($lignes, $st->fetchAll());
    }
    $trad = [];
    $termes = [];
    $sens = [];   // « vrais sens » d'autres expressions, pour l'exercice sur les expressions (0.6)
    foreach ($lignes as $l) {
        $t = trim(explode('/', $l['traduction'])[0]);
        if (count($trad) < $nombre && !in_array($t, $trad, true)) $trad[] = $t;
        if (count($termes) < $nombre && !in_array($l['terme'], $termes, true)) $termes[] = $l['terme'];
        $s = trim((string) $l['sens_reel']);
        if ($s !== '' && $s !== trim((string) ($fiche['sens_reel'] ?? '')) && count($sens) < $nombre && !in_array($s, $sens, true)) $sens[] = $s;
    }
    return ['traductions' => $trad, 'termes' => $termes, 'sens' => $sens];
}

/**
 * Construit la séance : liste ordonnée de fiches, avec leur état et de quoi faire un QCM.
 * $enPlus : nombre de nouvelles fiches demandées au-delà de la limite du jour (0 : limite du jour habituelle).
 */
function construire_seance(array $m, int $enPlus = 0, ?array $ids = null): array
{
    $ids ??= paquets_etudies($m);
    if (!$ids) return [];
    $liste = implode(',', $ids);
    $pasEvidente = condition_pas_evidente($m);
    $pdo = db();

    $st = $pdo->prepare(
        "SELECT pr.fiche_id, pr.etat, pr.repetitions FROM lexik_progression pr JOIN lexik_fiches f ON f.id = pr.fiche_id
         WHERE pr.utilisateur_id = ? AND f.actif = 1 AND f.paquet_id IN ($liste) AND $pasEvidente
           AND pr.etat IN ('apprentissage', 'revision', 'reapprentissage') AND pr.prochaine_le <= NOW()
         ORDER BY pr.prochaine_le LIMIT " . MAX_REVISIONS_SEANCE
    );
    $st->execute([$m['id']]);
    $dues = $st->fetchAll();
    // Les plus en retard sont choisies d'abord (au plus MAX_REVISIONS_SEANCE), puis présentées dans le désordre.
    shuffle($dues);

    $reste = $enPlus > 0 ? $enPlus : max(0, (int) $m['nouvelles_par_jour'] - nouvelles_du_jour((int) $m['id']));
    $nouvelles = [];
    if ($reste > 0) {
        // Nouvelles fiches : tirées au hasard dans tous les thèmes de la séance (dans l'ordre de création, elles arrivaient
        // par ordre alphabétique, et un grand thème de plusieurs centaines de fiches aurait fait attendre les autres).
        $st = $pdo->prepare(
            "SELECT f.id AS fiche_id FROM lexik_fiches f
             LEFT JOIN lexik_progression pr ON pr.fiche_id = f.id AND pr.utilisateur_id = ?
             WHERE f.actif = 1 AND f.paquet_id IN ($liste) AND $pasEvidente AND (pr.fiche_id IS NULL OR pr.etat = 'nouvelle')
             ORDER BY RAND() LIMIT $reste"
        );
        $st->execute([$m['id']]);
        $nouvelles = $st->fetchAll();
    }

    $fiches = fiches_pour_seance(array_merge(array_column($dues, 'fiche_id'), array_column($nouvelles, 'fiche_id')));
    $seance = [];
    foreach ($dues as $d) {
        $f = $fiches[(int) $d['fiche_id']] ?? null;
        if (!$f) continue;
        $seance[] = $f + ['etat' => $d['etat'], 'repetitions' => (int) $d['repetitions'], 'leurres' => leurres($f)];
    }
    foreach ($nouvelles as $n) {
        $f = $fiches[(int) $n['fiche_id']] ?? null;
        if (!$f) continue;
        $seance[] = $f + ['etat' => 'nouvelle', 'repetitions' => 0, 'leurres' => leurres($f)];
    }
    return $seance;
}

/**
 * Séance « mes mots ratés » : les fiches ratées ces 30 derniers jours, même si leur révision n'est pas encore due.
 * SUPPOSITION : 20 fiches au plus, les plus ratées d'abord.
 */
function construire_seance_rates(array $m): array
{
    $st = db()->prepare(
        "SELECT r.fiche_id, COUNT(*) AS erreurs FROM lexik_revisions r
         JOIN lexik_fiches f ON f.id = r.fiche_id AND f.actif = 1
         JOIN lexik_paquets p ON p.id = f.paquet_id AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)
         LEFT JOIN lexik_progression pr ON pr.fiche_id = f.id AND pr.utilisateur_id = r.utilisateur_id
         WHERE r.utilisateur_id = ? AND r.juste = 0 AND r.exercice <> 'decouverte' AND r.cree_le >= NOW() - INTERVAL 30 DAY
           AND (pr.etat IS NULL OR pr.etat NOT IN ('connue', 'suspendue'))
         GROUP BY r.fiche_id ORDER BY erreurs DESC, MAX(r.cree_le) DESC LIMIT 20"
    );
    $st->execute([$m['id'], $m['id']]);
    $ids = array_map('intval', array_column($st->fetchAll(), 'fiche_id'));
    $fiches = fiches_pour_seance($ids);
    $seance = [];
    foreach ($ids as $idFiche) {
        $f = $fiches[$idFiche] ?? null;
        if (!$f) continue;
        $p = progression((int) $m['id'], $idFiche);
        $seance[] = $f + ['etat' => $p['etat'] ?? 'apprentissage', 'repetitions' => (int) ($p['repetitions'] ?? 0), 'leurres' => leurres($f)];
    }
    return $seance;
}

/** Ligne de progression du membre pour une fiche (ou null). */
function progression(int $idMembre, int $idFiche): ?array
{
    $st = db()->prepare('SELECT * FROM lexik_progression WHERE utilisateur_id = ? AND fiche_id = ?');
    $st->execute([$idMembre, $idFiche]);
    return $st->fetch() ?: null;
}

function enregistrer_progression(int $idMembre, int $idFiche, array $p): void
{
    db()->prepare(
        'INSERT INTO lexik_progression (utilisateur_id, fiche_id, etat, prochaine_le, stabilite, difficulte, repetitions, oublis, derniere_le)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE etat = VALUES(etat), prochaine_le = VALUES(prochaine_le), stabilite = VALUES(stabilite),
           difficulte = VALUES(difficulte), repetitions = VALUES(repetitions), oublis = VALUES(oublis), derniere_le = VALUES(derniere_le)'
    )->execute([
        $idMembre, $idFiche, $p['etat'],
        $p['prochaine_le'] instanceof DateTimeInterface ? $p['prochaine_le']->format('Y-m-d H:i:s') : $p['prochaine_le'],
        $p['stabilite'] ?? 0, $p['difficulte'] ?? 0, $p['repetitions'] ?? 0, $p['oublis'] ?? 0,
        ($p['derniere_le'] ?? null) instanceof DateTimeInterface ? $p['derniere_le']->format('Y-m-d H:i:s') : ($p['derniere_le'] ?? null),
    ]);
}
