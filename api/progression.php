<?php
declare(strict_types=1);

// Progression du membre connecté : où il en est par paquet, mots ratés, série de jours, prévision, calendrier.
//   GET → tout l'écran Progression en une réponse

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/revision.php';

$m = exiger_membre('apprendre');
$pdo = db();
$id = (int) $m['id'];

// SUPPOSITION : une fiche est « maîtrisée » quand sa stabilité dépasse 21 jours (comme le « mature » d'Anki).
const SEUIL_MAITRISE = 21;

calculer_transparences_manquantes();
$ids = paquets_etudies($m);
$pasEvidente = condition_pas_evidente($m);

// --- État des fiches, par paquet étudié ---
$parPaquet = [];
$totaux = ['nouvelles' => 0, 'en_cours' => 0, 'maitrisees' => 0, 'connues' => 0];
if ($ids) {
    $liste = implode(',', $ids);
    $st = $pdo->prepare(
        "SELECT p.id, p.nom,
                SUM(pr.fiche_id IS NULL OR pr.etat = 'nouvelle') AS nouvelles,
                SUM(pr.etat IN ('apprentissage', 'reapprentissage') OR (pr.etat = 'revision' AND pr.stabilite < " . SEUIL_MAITRISE . ")) AS en_cours,
                SUM(pr.etat = 'revision' AND pr.stabilite >= " . SEUIL_MAITRISE . ") AS maitrisees,
                SUM(pr.etat = 'connue') AS connues
         FROM lexik_paquets p
         JOIN lexik_fiches f ON f.paquet_id = p.id AND f.actif = 1
         LEFT JOIN lexik_progression pr ON pr.fiche_id = f.id AND pr.utilisateur_id = ?
         WHERE p.id IN ($liste) AND $pasEvidente
         GROUP BY p.id ORDER BY p.proprietaire_id IS NOT NULL, p.position, p.nom"
    );
    $st->execute([$id]);
    foreach ($st->fetchAll() as $r) {
        $ligne = ['id' => (int) $r['id'], 'nom' => $r['nom']];
        foreach (array_keys($totaux) as $c) {
            $ligne[$c] = (int) $r[$c];
            $totaux[$c] += (int) $r[$c];
        }
        $parPaquet[] = $ligne;
    }
}

// --- Activité par jour (réponses, découvertes exclues), sur 12 semaines ---
$st = $pdo->prepare(
    "SELECT DATE(cree_le) AS jour, COUNT(*) AS reponses, SUM(juste) AS justes
     FROM lexik_revisions WHERE utilisateur_id = ? AND exercice <> 'decouverte' AND cree_le >= CURDATE() - INTERVAL 83 DAY
     GROUP BY DATE(cree_le)"
);
$st->execute([$id]);
$parJour = [];
foreach ($st->fetchAll() as $r) $parJour[$r['jour']] = ['reponses' => (int) $r['reponses'], 'justes' => (int) $r['justes']];
$calendrier = [];
$aujourdhui = new DateTimeImmutable('today');
for ($i = 83; $i >= 0; $i--) {
    $jour = $aujourdhui->modify("-$i days")->format('Y-m-d');
    $calendrier[] = ['jour' => $jour, 'reponses' => $parJour[$jour]['reponses'] ?? 0];
}

// --- Série de jours consécutifs (avec au moins une réponse) ---
// La série continue tant qu'aujourd'hui n'est pas fini : elle compte depuis hier si rien n'a encore été fait aujourd'hui.
$st = $pdo->prepare("SELECT DISTINCT DATE(cree_le) AS jour FROM lexik_revisions WHERE utilisateur_id = ? AND exercice <> 'decouverte' ORDER BY jour DESC LIMIT 400");
$st->execute([$id]);
$jours = array_flip($st->fetchAll(PDO::FETCH_COLUMN));
$serie = 0;
$curseur = isset($jours[$aujourdhui->format('Y-m-d')]) ? $aujourdhui : $aujourdhui->modify('-1 day');
while (isset($jours[$curseur->format('Y-m-d')])) {
    $serie++;
    $curseur = $curseur->modify('-1 day');
}
// Meilleure série
$meilleure = 0;
$courante = 0;
$precedent = null;
foreach (array_reverse(array_keys($jours)) as $j) {
    $d = new DateTimeImmutable($j);
    $courante = ($precedent && $precedent->modify('+1 day')->format('Y-m-d') === $j) ? $courante + 1 : 1;
    $meilleure = max($meilleure, $courante);
    $precedent = $d;
}

// --- Prévision des révisions sur 7 jours (aujourd'hui inclut le retard) ---
$prevision = [];
if ($ids) {
    $liste = implode(',', $ids);
    $st = $pdo->prepare(
        "SELECT GREATEST(DATEDIFF(pr.prochaine_le, CURDATE()), 0) AS dans, COUNT(*) AS n
         FROM lexik_progression pr JOIN lexik_fiches f ON f.id = pr.fiche_id
         WHERE pr.utilisateur_id = ? AND f.actif = 1 AND f.paquet_id IN ($liste) AND $pasEvidente
           AND pr.etat IN ('apprentissage', 'revision', 'reapprentissage') AND pr.prochaine_le < CURDATE() + INTERVAL 7 DAY
         GROUP BY dans"
    );
    $st->execute([$id]);
    $parDans = array_column($st->fetchAll(), 'n', 'dans');
    for ($i = 0; $i < 7; $i++) {
        $prevision[] = ['jour' => $aujourdhui->modify("+$i days")->format('Y-m-d'), 'revisions' => (int) ($parDans[$i] ?? 0)];
    }
}

// --- Mots les plus ratés sur 30 jours ---
$st = $pdo->prepare(
    "SELECT f.id, f.terme, f.traduction, COUNT(*) AS erreurs, MAX(r.cree_le) AS derniere
     FROM lexik_revisions r JOIN lexik_fiches f ON f.id = r.fiche_id AND f.actif = 1
     JOIN lexik_paquets p ON p.id = f.paquet_id AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)
     WHERE r.utilisateur_id = ? AND r.juste = 0 AND r.exercice <> 'decouverte' AND r.cree_le >= NOW() - INTERVAL 30 DAY
     GROUP BY f.id ORDER BY erreurs DESC, derniere DESC LIMIT 10"
);
$st->execute([$id, $id]);
$rates = array_map(fn($r) => ['id' => (int) $r['id'], 'terme' => $r['terme'], 'traduction' => $r['traduction'], 'erreurs' => (int) $r['erreurs']], $st->fetchAll());

// --- Réussite sur 30 jours ---
$st = $pdo->prepare("SELECT COUNT(*) AS n, COALESCE(SUM(juste), 0) AS justes FROM lexik_revisions
                     WHERE utilisateur_id = ? AND exercice <> 'decouverte' AND cree_le >= NOW() - INTERVAL 30 DAY");
$st->execute([$id]);
$reussite = $st->fetch();

journaliser($id, 'page', 'progression');
repondre([
    'totaux' => $totaux,
    'par_paquet' => $parPaquet,
    'serie' => $serie,
    'meilleure_serie' => $meilleure,
    'fait_aujourdhui' => isset($jours[$aujourdhui->format('Y-m-d')]),
    'calendrier' => $calendrier,
    'prevision' => $prevision,
    'rates' => $rates,
    'reussite_30j' => (int) $reussite['n'] ? (int) round(100 * $reussite['justes'] / $reussite['n']) : null,
    'reponses_30j' => (int) $reussite['n'],
    'seuil_maitrise' => SEUIL_MAITRISE,
]);
