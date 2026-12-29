<?php
declare(strict_types=1);

// Séance de révision du jour.
//   GET  ?action=seance[&mode=rates|plus] → fiches à réviser puis nouvelles fiches (ou mes mots ratés), avec de quoi faire les exercices
//        mode=plus : 10 nouvelles fiches même si la limite du jour est atteinte ; « encore » : combien on pourra encore en demander.
//        themes=3,7 : seulement ces thèmes (sinon tous les thèmes étudiés).
//   POST action=decouverte  {fiche_id}   → nouvelle fiche vue pour la première fois
//   POST action=repondre    {fiche_id, note 1-4, exercice, sens, juste, reponse, duree_ms[, repondu_le]}
//        repondu_le : moment de la réponse (millisecondes), pour une réponse donnée hors ligne et envoyée plus tard.
//   POST action=connue      {fiche_id, connue: bool}  → « Je connais déjà » (ou reprendre la fiche)
//   POST action=etudier     {paquet_id, etudier: bool} → choisir les paquets étudiés
//   POST action=fin         {reponses, justes}         → fin de séance (statistiques d'utilisation)

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/revision.php';

$m = exiger_membre('apprendre');
$pdo = db();

const EXERCICES = ['decouverte', 'qcm', 'saisie', 'trous', 'dictee', 'idiome'];

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (($_GET['action'] ?? '') === 'seance') {
        calculer_transparences_manquantes();
        $mode = $_GET['mode'] ?? '';
        if ($mode === 'rates') {
            $seance = construire_seance_rates($m);
            $encore = 0;
        } else {
            $ids = paquets_seance($m, $_GET['themes'] ?? '');
            $seance = construire_seance($m, $mode === 'plus' ? NOUVELLES_EN_PLUS : 0, $ids);
            $nouvelles = count(array_filter($seance, fn($f) => $f['etat'] === 'nouvelle'));
            $encore = min(NOUVELLES_EN_PLUS, max(0, compter_non_vues($m, $ids) - $nouvelles));
        }
        journaliser((int) $m['id'], 'page', 'revision');
        repondre([
            'fiches' => array_values($seance),
            'accent' => $m['accent'],
            'encore' => $encore,
            'objectif' => (int) $m['objectif_quotidien'],
            'reponses_du_jour' => reponses_du_jour((int) $m['id']),
        ]);
    }
    erreur(t('Action inconnue.'));
}

$d = donnees_requete();
exiger_post_csrf($d);
$action = (string) ($d['action'] ?? '');

/** La fiche demandée, si elle est active et visible par le membre. */
function fiche_visible(array $m, int $id): array
{
    $st = db()->prepare('SELECT f.* FROM lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
                         WHERE f.id = ? AND f.actif = 1 AND (p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?)');
    $st->execute([$id, $m['id']]);
    $f = $st->fetch();
    if (!$f) erreur(t('Cette fiche n’existe pas ou n’est pas visible.'), 404);
    return $f;
}

if ($action === 'decouverte') {
    $f = fiche_visible($m, (int) ($d['fiche_id'] ?? 0));
    $p = progression((int) $m['id'], (int) $f['id']);
    if (!$p || $p['etat'] === 'nouvelle') {
        // Elle devient « en apprentissage » tout de suite : si la séance s'arrête là, elle reviendra à la prochaine.
        enregistrer_progression((int) $m['id'], (int) $f['id'], [
            'etat' => 'apprentissage', 'prochaine_le' => date('Y-m-d H:i:s'), 'repetitions' => 0,
        ]);
        $pdo->prepare("INSERT INTO lexik_revisions (utilisateur_id, fiche_id, exercice, sens, note, juste) VALUES (?, ?, 'decouverte', 'en-fr', 0, 1)")
            ->execute([$m['id'], $f['id']]);
    }
    repondre(['ok' => true]);
}

if ($action === 'repondre') {
    $f = fiche_visible($m, (int) ($d['fiche_id'] ?? 0));
    $note = (int) ($d['note'] ?? 0);
    if ($note < 1 || $note > 4) erreur(t('Note invalide.'));
    $exercice = in_array($d['exercice'] ?? '', EXERCICES, true) ? $d['exercice'] : 'qcm';
    $sens = in_array($d['sens'] ?? '', ['fr-en', 'audio'], true) ? $d['sens'] : 'en-fr';
    // Réponse donnée hors ligne : on garde son vrai moment (au plus 7 jours en arrière, jamais dans le futur).
    $quand = new DateTimeImmutable();
    if (!empty($d['repondu_le'])) {
        $ts = intdiv((int) $d['repondu_le'], 1000);
        if ($ts >= time() - 7 * 86400 && $ts <= time()) $quand = (new DateTimeImmutable())->setTimestamp($ts);
    }
    $avant = progression((int) $m['id'], (int) $f['id']);
    if ($avant && in_array($avant['etat'], ['connue', 'suspendue'], true)) $avant = null;
    $apres = fsrs_repondre($avant, $note, $quand);
    $pdo->beginTransaction();
    enregistrer_progression((int) $m['id'], (int) $f['id'], $apres);
    $pdo->prepare('INSERT INTO lexik_revisions (utilisateur_id, fiche_id, exercice, sens, note, juste, reponse, duree_ms, cree_le) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)')
        ->execute([$m['id'], $f['id'], $exercice, $sens, $note, !empty($d['juste']) ? 1 : 0,
                   mb_substr(texte_propre($d['reponse'] ?? '', 255), 0, 255), max(0, min(3600000, (int) ($d['duree_ms'] ?? 0))),
                   $quand->format('Y-m-d H:i:s')]);
    $pdo->commit();
    $jours = (int) round(($apres['prochaine_le']->getTimestamp() - time()) / 86400);
    repondre([
        'etat' => $apres['etat'],
        'prochaine_le' => $apres['prochaine_le']->format('Y-m-d H:i'),
        'dans_jours' => max(0, $jours),
        'a_revoir' => $note === 1,   // la fiche revient dans la séance
    ]);
}

if ($action === 'connue') {
    $f = fiche_visible($m, (int) ($d['fiche_id'] ?? 0));
    $connue = !empty($d['connue']);
    $p = progression((int) $m['id'], (int) $f['id']);
    if ($connue) {
        enregistrer_progression((int) $m['id'], (int) $f['id'], [
            'etat' => 'connue', 'prochaine_le' => null, 'stabilite' => $p['stabilite'] ?? 0, 'difficulte' => $p['difficulte'] ?? 0,
            'repetitions' => $p['repetitions'] ?? 0, 'oublis' => $p['oublis'] ?? 0, 'derniere_le' => $p['derniere_le'] ?? null,
        ]);
    } elseif ($p) {
        // Reprendre une fiche : elle redevient nouvelle (ou à réviser tout de suite si elle avait déjà été apprise).
        $deja = (int) $p['repetitions'] > 0 && (float) $p['stabilite'] > 0;
        enregistrer_progression((int) $m['id'], (int) $f['id'], [
            'etat' => $deja ? 'revision' : 'nouvelle', 'prochaine_le' => $deja ? date('Y-m-d H:i:s') : null,
            'stabilite' => $p['stabilite'], 'difficulte' => $p['difficulte'], 'repetitions' => $p['repetitions'],
            'oublis' => $p['oublis'], 'derniere_le' => $p['derniere_le'],
        ]);
    }
    journaliser((int) $m['id'], $connue ? 'fiche_connue' : 'fiche_reprise', $f['terme']);
    repondre(['ok' => true, 'connue' => $connue]);
}

if ($action === 'etudier') {
    $p = paquet_visible($m, (int) ($d['paquet_id'] ?? 0));
    if (!$p) erreur(t('Ce thème n’existe pas ou n’est pas visible.'), 404);
    if (!empty($d['etudier'])) {
        // Premier choix : on part de la sélection par défaut (paquets communs + les siens) pour ne rien retirer par surprise.
        if (!paquets_choisis($m)) {
            $ajout = $pdo->prepare('INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id) VALUES (?, ?)');
            foreach (paquets_etudies($m) as $id) $ajout->execute([$m['id'], $id]);
        }
        $pdo->prepare('INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id) VALUES (?, ?)')->execute([$m['id'], $p['id']]);
    } else {
        if (!paquets_choisis($m)) {
            $ajout = $pdo->prepare('INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id) VALUES (?, ?)');
            foreach (paquets_etudies($m) as $id) $ajout->execute([$m['id'], $id]);
        }
        $pdo->prepare('DELETE FROM lexik_utilisateur_paquets WHERE utilisateur_id = ? AND paquet_id = ?')->execute([$m['id'], $p['id']]);
        // SUPPOSITION : s'il retire tous ses paquets, on revient à la sélection par défaut plutôt que de ne plus rien réviser.
    }
    repondre(['ok' => true, 'etudie' => in_array((int) $p['id'], paquets_etudies($m), true)]);
}

if ($action === 'fin') {
    $reponses = max(0, (int) ($d['reponses'] ?? 0));
    $justes = max(0, min($reponses, (int) ($d['justes'] ?? 0)));
    journaliser((int) $m['id'], 'seance_terminee', sprintf('%d réponses, %d justes', $reponses, $justes));
    repondre(['ok' => true, 'resume' => resume_du_jour($m)]);
}

erreur(t('Action inconnue.'));
