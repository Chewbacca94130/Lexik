<?php
declare(strict_types=1);

// Révision espacée : algorithme FSRS (version 5), celui d'Anki.
// Pour chaque membre et chaque fiche, deux valeurs résument la mémoire :
//   - la stabilité S (en jours) : le temps au bout duquel on a encore 90 % de chances de se souvenir ;
//   - la difficulté D (de 1 à 10) : à quel point cette fiche est dure pour ce membre.
// Après chaque réponse (note 1 À revoir, 2 Difficile, 3 Bien, 4 Facile), S et D sont recalculées,
// et la prochaine révision est fixée au moment où la mémoire risque de flancher.
// SUPPOSITION : FSRS directement (pas SM-2), avec les paramètres par défaut publiés pour FSRS-5,
// et 90 % de réussite visée. Les paramètres pourront être ajustés plus tard à partir de l'historique.

const FSRS_W = [
    0.40255, 1.18385, 3.173, 15.69105, 7.1949, 0.5345, 1.4604, 0.0046, 1.54575, 0.1192,
    1.01925, 1.9395, 0.11, 0.29605, 2.2698, 0.2315, 2.9898, 0.51655, 0.6621,
];
const FSRS_DECROISSANCE = -0.5;
const FSRS_FACTEUR = 19 / 81;          // = 0,9^(1/DECROISSANCE) - 1
const FSRS_RETENTION = 0.9;            // réussite visée
const FSRS_INTERVALLE_MAX = 3650;      // 10 ans

function fsrs_borner(float $v, float $min, float $max): float
{
    return max($min, min($max, $v));
}

/** Probabilité de se souvenir après $jours, pour une stabilité $s. */
function fsrs_retenabilite(float $jours, float $s): float
{
    if ($s <= 0) return 0.0;
    return (1 + FSRS_FACTEUR * $jours / $s) ** FSRS_DECROISSANCE;
}

function fsrs_stabilite_initiale(int $note): float
{
    return max(0.1, FSRS_W[$note - 1]);
}

function fsrs_difficulte_initiale(int $note): float
{
    return fsrs_borner(FSRS_W[4] - exp(FSRS_W[5] * ($note - 1)) + 1, 1, 10);
}

function fsrs_difficulte_suivante(float $d, int $note): float
{
    $delta = -FSRS_W[6] * ($note - 3);
    $d2 = $d + $delta * (10 - $d) / 9;                                  // amortie près de 10
    $d3 = FSRS_W[7] * fsrs_difficulte_initiale(4) + (1 - FSRS_W[7]) * $d2; // léger retour vers la moyenne
    return fsrs_borner($d3, 1, 10);
}

function fsrs_stabilite_apres_succes(float $d, float $s, float $r, int $note): float
{
    $penalite = $note === 2 ? FSRS_W[15] : 1.0;
    $bonus = $note === 4 ? FSRS_W[16] : 1.0;
    return $s * (1 + exp(FSRS_W[8]) * (11 - $d) * $s ** (-FSRS_W[9]) * (exp(FSRS_W[10] * (1 - $r)) - 1) * $penalite * $bonus);
}

function fsrs_stabilite_apres_oubli(float $d, float $s, float $r): float
{
    $sOubli = FSRS_W[11] * $d ** (-FSRS_W[12]) * (($s + 1) ** FSRS_W[13] - 1) * exp(FSRS_W[14] * (1 - $r));
    return min($sOubli, $s);
}

/** Révision le jour même (fiche revue plusieurs fois dans la journée). */
function fsrs_stabilite_meme_jour(float $s, int $note): float
{
    return $s * exp(FSRS_W[17] * ($note - 3 + FSRS_W[18]));
}

/** Nombre de jours avant la prochaine révision, pour une stabilité $s. */
function fsrs_intervalle(float $s): int
{
    $jours = $s / FSRS_FACTEUR * (FSRS_RETENTION ** (1 / FSRS_DECROISSANCE) - 1);
    return (int) fsrs_borner(round($jours), 1, FSRS_INTERVALLE_MAX);
}

/**
 * Applique une réponse à l'état d'une fiche pour un membre.
 * $etat : ['etat', 'stabilite', 'difficulte', 'repetitions', 'oublis', 'derniere_le'] (ligne de lexik_progression, ou null si jamais revue).
 * Renvoie le nouvel état, avec 'prochaine_le' (DateTimeImmutable).
 */
function fsrs_repondre(?array $etat, int $note, DateTimeImmutable $maintenant): array
{
    $note = (int) fsrs_borner($note, 1, 4);
    $repetitions = (int) ($etat['repetitions'] ?? 0);
    $oublis = (int) ($etat['oublis'] ?? 0);
    $s = (float) ($etat['stabilite'] ?? 0);
    $d = (float) ($etat['difficulte'] ?? 0);
    $derniere = !empty($etat['derniere_le']) ? new DateTimeImmutable($etat['derniere_le']) : null;

    if ($repetitions === 0 || $s <= 0 || $derniere === null) {
        // Première vraie réponse.
        $s = fsrs_stabilite_initiale($note);
        $d = fsrs_difficulte_initiale($note);
    } else {
        $jours = max(0, ($maintenant->getTimestamp() - $derniere->getTimestamp()) / 86400);
        if ($jours < 1 && $derniere->format('Y-m-d') === $maintenant->format('Y-m-d')) {
            $s = fsrs_stabilite_meme_jour($s, $note);
        } else {
            $r = fsrs_retenabilite($jours, $s);
            $s = $note === 1 ? fsrs_stabilite_apres_oubli($d, $s, $r) : fsrs_stabilite_apres_succes($d, $s, $r, $note);
        }
        $d = fsrs_difficulte_suivante($d, $note);
    }
    $s = fsrs_borner($s, 0.1, 36500);

    if ($note === 1) {
        // Oubliée : elle revient dans 10 minutes (dans la même séance si elle continue).
        if ($repetitions > 0) $oublis++;
        $nouvelEtat = ($etat['etat'] ?? 'nouvelle') === 'revision' ? 'reapprentissage' : 'apprentissage';
        $prochaine = $maintenant->modify('+10 minutes');
    } else {
        $nouvelEtat = 'revision';
        $prochaine = $maintenant->modify('+' . fsrs_intervalle($s) . ' days')->setTime(4, 0);   // disponible dès 4 h du matin
    }

    return [
        'etat' => $nouvelEtat,
        'stabilite' => round($s, 4),
        'difficulte' => round($d, 4),
        'repetitions' => $repetitions + 1,
        'oublis' => $oublis,
        'derniere_le' => $maintenant,
        'prochaine_le' => $prochaine,
    ];
}
