<?php
declare(strict_types=1);

// Vocabulaire : consulter, créer et modifier les paquets et les fiches.
//   GET  ?action=paquets             → paquets visibles (communs, partagés, les siens)
//   GET  ?action=paquet&id=…         → un paquet et ses fiches
//   GET  ?action=fiche&id=…          → une fiche complète, avec ses exemples
//   POST action=paquet_enregistrer | paquet_supprimer | fiche_enregistrer | fiche_supprimer

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/revision.php';

$m = exiger_membre('apprendre');
$pdo = db();
$action = (string) ($_GET['action'] ?? '');

function paquet_ou_404(array $m, int $id): array
{
    $p = paquet_visible($m, $id);
    if (!$p) erreur(t('Ce paquet n’existe pas ou n’est pas visible.'), 404);
    return $p;
}

function paquet_public(array $m, array $p): array
{
    return [
        'id' => (int) $p['id'],
        'nom' => $p['nom'],
        'description' => $p['description'],
        'commun' => $p['proprietaire_id'] === null,
        'a_moi' => $p['proprietaire_id'] !== null && (int) $p['proprietaire_id'] === (int) $m['id'],
        'proprietaire_nom' => $p['proprietaire_nom'] ?? null,
        'partage' => (bool) $p['partage'],
        'modifiable' => peut_modifier_paquet($m, $p),
    ];
}

/** La fiche (active) et son paquet, si le membre peut la voir. */
function fiche_ou_404(array $m, int $id): array
{
    $st = db()->prepare('SELECT * FROM lexik_fiches WHERE id = ? AND actif = 1');
    $st->execute([$id]);
    $f = $st->fetch();
    $p = $f ? paquet_visible($m, (int) $f['paquet_id']) : null;
    if (!$f || !$p) erreur(t('Cette fiche n’existe pas ou n’est pas visible.'), 404);
    return [$f, $p];
}

// ---------------------------------------------------------------------------
// Lecture
// ---------------------------------------------------------------------------
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if ($action === 'paquets') {
        calculer_transparences_manquantes();
        $st = $pdo->prepare(
            'SELECT p.*, u.nom AS proprietaire_nom, COUNT(f.id) AS fiches,
                    SUM(f.type <> \'faux_ami\' AND (f.statut_transparence = \'masquee\'
                        OR (f.statut_transparence = \'auto\' AND f.transparence >= ?))) AS evidentes
             FROM lexik_paquets p
             LEFT JOIN lexik_utilisateurs u ON u.id = p.proprietaire_id
             LEFT JOIN lexik_fiches f ON f.paquet_id = p.id AND f.actif = 1
             WHERE p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?
             GROUP BY p.id ORDER BY p.proprietaire_id IS NOT NULL, p.position, p.nom'
        );
        $st->execute([seuil_transparence(), $m['id']]);
        $liste = array_map(fn($p) => paquet_public($m, $p) + [
            'fiches' => (int) $p['fiches'], 'evidentes' => (int) $p['evidentes'],
        ], $st->fetchAll());
        journaliser((int) $m['id'], 'page', 'vocabulaire');
        repondre([
            'paquets' => $liste,
            'peut_creer_commun' => a_le_droit($m, 'vocabulaire'),
            'peut_creer_perso' => a_le_droit($m, 'fiches_perso'),
        ]);
    }

    if ($action === 'paquet') {
        calculer_transparences_manquantes();
        $p = paquet_ou_404($m, (int) ($_GET['id'] ?? 0));
        $st = $pdo->prepare(
            'SELECT f.id, f.terme, f.traduction, f.type, f.categorie, f.transparence, f.statut_transparence,
                    (SELECT COUNT(*) FROM lexik_exemples e WHERE e.fiche_id = f.id) AS exemples
             FROM lexik_fiches f WHERE f.paquet_id = ? AND f.actif = 1 ORDER BY f.terme'
        );
        $st->execute([$p['id']]);
        $seuil = seuil_transparence();
        $fiches = array_map(fn($f) => [
            'id' => (int) $f['id'], 'terme' => $f['terme'], 'traduction' => $f['traduction'], 'type' => $f['type'],
            'categorie' => $f['categorie'], 'exemples' => (int) $f['exemples'],
            'evidente' => fiche_trop_evidente($f, $seuil),
        ], $st->fetchAll());
        journaliser((int) $m['id'], 'page', 'paquet');
        // État de chaque fiche pour le membre (nouvelle, en cours, connue…).
        $st = $pdo->prepare('SELECT pr.fiche_id, pr.etat FROM lexik_progression pr JOIN lexik_fiches f ON f.id = pr.fiche_id
                             WHERE pr.utilisateur_id = ? AND f.paquet_id = ?');
        $st->execute([$m['id'], $p['id']]);
        $etats = array_column($st->fetchAll(), 'etat', 'fiche_id');
        foreach ($fiches as &$f) $f['etat'] = $etats[$f['id']] ?? 'nouvelle';
        unset($f);
        repondre([
            'paquet' => paquet_public($m, $p) + ['etudie' => in_array((int) $p['id'], paquets_etudies($m), true)],
            'fiches' => $fiches,
        ]);
    }

    if ($action === 'fiche') {
        [$f, $p] = fiche_ou_404($m, (int) ($_GET['id'] ?? 0));
        $st = $pdo->prepare('SELECT phrase, traduction FROM lexik_exemples WHERE fiche_id = ? ORDER BY position, id');
        $st->execute([$f['id']]);
        $champs = ['terme', 'traduction', 'type', 'sens_litteral', 'sens_reel', 'equivalent', 'registre', 'variante',
                   'niveau', 'phonetique', 'notes', 'categorie'];
        $fiche = ['id' => (int) $f['id'], 'paquet_id' => (int) $f['paquet_id']];
        foreach ($champs as $c) $fiche[$c] = $f[$c];
        $fiche['exemples'] = $st->fetchAll();
        $fiche['evidente'] = fiche_trop_evidente($f);
        $fiche['transparence'] = $f['transparence'] === null ? null : (int) $f['transparence'];
        $pr = progression((int) $m['id'], (int) $f['id']);
        $fiche['progression'] = [
            'etat' => $pr['etat'] ?? 'nouvelle',
            'prochaine_le' => $pr['prochaine_le'] ?? null,
            'repetitions' => (int) ($pr['repetitions'] ?? 0),
            'oublis' => (int) ($pr['oublis'] ?? 0),
        ];
        repondre(['fiche' => $fiche, 'paquet' => paquet_public($m, $p)]);
    }

    erreur(t('Action inconnue.'));
}

// ---------------------------------------------------------------------------
// Modifications
// ---------------------------------------------------------------------------
$d = donnees_requete();
exiger_post_csrf($d);
$action = (string) ($d['action'] ?? '');

if ($action === 'paquet_enregistrer') {
    $id = (int) ($d['id'] ?? 0);
    $nom = texte_propre($d['nom'] ?? '', 100);
    $description = texte_propre($d['description'] ?? '', 500);
    $partage = !empty($d['partage']) ? 1 : 0;
    if ($nom === '') erreur(t('Donnez un nom au paquet.'));

    if ($id > 0) {
        $p = paquet_ou_404($m, $id);
        if (!peut_modifier_paquet($m, $p)) erreur(t('Vous ne pouvez pas modifier ce paquet.'), 403);
        $pdo->prepare('UPDATE lexik_paquets SET nom = ?, description = ?, partage = ? WHERE id = ?')
            ->execute([$nom, $description, $p['proprietaire_id'] === null ? 1 : $partage, $id]);
        journaliser((int) $m['id'], 'paquet_modifie', $nom);
    } else {
        $commun = !empty($d['commun']);
        if ($commun && !a_le_droit($m, 'vocabulaire')) erreur(t('Votre rôle ne permet pas de créer un paquet commun.'), 403);
        if (!$commun && !a_le_droit($m, 'fiches_perso')) erreur(t('Votre rôle ne permet pas cette action.'), 403);
        // Nouveau paquet placé après les autres.
        $position = (int) $pdo->query('SELECT COALESCE(MAX(position), 0) + 1 FROM lexik_paquets')->fetchColumn();
        $pdo->prepare('INSERT INTO lexik_paquets (nom, description, proprietaire_id, partage, position) VALUES (?, ?, ?, ?, ?)')
            ->execute([$nom, $description, $commun ? null : (int) $m['id'], $commun ? 1 : $partage, $position]);
        $id = (int) $pdo->lastInsertId();
        journaliser((int) $m['id'], 'paquet_cree', $nom);
    }
    repondre(['paquet' => paquet_public($m, paquet_ou_404($m, $id))]);
}

if ($action === 'paquet_supprimer') {
    $p = paquet_ou_404($m, (int) ($d['id'] ?? 0));
    if (!peut_modifier_paquet($m, $p)) erreur(t('Vous ne pouvez pas modifier ce paquet.'), 403);
    // SUPPOSITION : un paquet ne se supprime que vide, pour ne jamais perdre de fiches (ni la progression de la famille) par erreur.
    $st = $pdo->prepare('SELECT COUNT(*) FROM lexik_fiches WHERE paquet_id = ? AND actif = 1');
    $st->execute([$p['id']]);
    if ((int) $st->fetchColumn() > 0) erreur(t('Le paquet contient encore des fiches : supprimez-les ou déplacez-les d’abord.'));
    $pdo->prepare('DELETE FROM lexik_paquets WHERE id = ?')->execute([$p['id']]);
    $pdo->prepare('DELETE FROM lexik_utilisateur_paquets WHERE paquet_id = ?')->execute([$p['id']]);
    journaliser((int) $m['id'], 'paquet_supprime', $p['nom']);
    repondre(['ok' => true]);
}

if ($action === 'fiche_enregistrer') {
    $id = (int) ($d['id'] ?? 0);
    $paquet = paquet_ou_404($m, (int) ($d['paquet_id'] ?? 0));
    if (!peut_modifier_paquet($m, $paquet)) erreur(t('Vous ne pouvez pas modifier ce paquet.'), 403);
    $ancienne = null;
    if ($id > 0) {
        [$ancienne, $paquetActuel] = fiche_ou_404($m, $id);
        if (!peut_modifier_paquet($m, $paquetActuel)) erreur(t('Vous ne pouvez pas modifier cette fiche.'), 403);
    }

    [$f, $exemples, $probleme] = valider_fiche($d);
    if ($probleme !== '') erreur($probleme);

    // Doublon possible : on prévient, le membre peut confirmer (« confirmer_doublon »).
    $termeChange = !$ancienne || normaliser_terme($ancienne['terme']) !== normaliser_terme($f['terme']);
    if ($termeChange && empty($d['confirmer_doublon'])) {
        $doublons = doublons_fiche($m, $f['terme'], $id);
        if ($doublons) repondre(['doublons' => $doublons], 409);
    }

    $pdo->beginTransaction();
    $colonnes = array_keys($f);
    if ($ancienne) {
        $sets = implode(', ', array_map(fn($c) => "$c = ?", $colonnes));
        $valeurs = array_values($f);
        // Terme ou traduction changés : le score de ressemblance est recalculé.
        $recalcul = $ancienne['terme'] !== $f['terme'] || $ancienne['traduction'] !== $f['traduction'];
        $pdo->prepare("UPDATE lexik_fiches SET $sets, paquet_id = ?" . ($recalcul ? ', transparence = ?' : '') . ' WHERE id = ?')
            ->execute(array_merge($valeurs, [$paquet['id']], $recalcul ? [score_transparence($f['terme'], $f['traduction'])] : [], [$id]));
        $pdo->prepare('DELETE FROM lexik_exemples WHERE fiche_id = ?')->execute([$id]);
    } else {
        $liste = implode(', ', $colonnes);
        $marques = implode(', ', array_fill(0, count($colonnes), '?'));
        $pdo->prepare("INSERT INTO lexik_fiches ($liste, paquet_id, transparence, origine, cree_par) VALUES ($marques, ?, ?, 'manuelle', ?)")
            ->execute(array_merge(array_values($f), [$paquet['id'], score_transparence($f['terme'], $f['traduction']), $m['id']]));
        $id = (int) $pdo->lastInsertId();
    }
    $ajout = $pdo->prepare('INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position) VALUES (?, ?, ?, ?)');
    foreach ($exemples as $i => $e) $ajout->execute([$id, $e['phrase'], $e['traduction'], $i]);
    $pdo->commit();

    journaliser((int) $m['id'], $ancienne ? 'fiche_modifiee' : 'fiche_creee', $f['terme']);
    $st = $pdo->prepare('SELECT * FROM lexik_fiches WHERE id = ?');
    $st->execute([$id]);
    repondre(['id' => $id, 'paquet_id' => (int) $paquet['id'], 'evidente' => fiche_trop_evidente($st->fetch())]);
}

if ($action === 'fiche_supprimer') {
    [$f, $p] = fiche_ou_404($m, (int) ($d['id'] ?? 0));
    if (!peut_modifier_paquet($m, $p)) erreur(t('Vous ne pouvez pas modifier cette fiche.'), 403);
    // Suppression « douce » : la fiche disparaît pour tout le monde mais reste en base (avec la progression liée).
    $pdo->prepare('UPDATE lexik_fiches SET actif = 0 WHERE id = ?')->execute([$f['id']]);
    journaliser((int) $m['id'], 'fiche_supprimee', $f['terme']);
    repondre(['ok' => true, 'paquet_id' => (int) $p['id']]);
}

erreur(t('Action inconnue.'));
