<?php
declare(strict_types=1);

// Résumé affiché sur l'écran d'accueil du membre connecté.
//   GET [?themes=3,7] : chiffres du jour pour ces thèmes seulement (sinon tous les thèmes étudiés).

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/revision.php';

$m = exiger_membre('apprendre');
$pdo = db();
calculer_transparences_manquantes();   // fiches importées ou ajoutées sans score
$seuil = seuil_transparence();

// Paquets visibles : communs, ou personnels partagés, ou les siens.
$paquets = $pdo->prepare(
    'SELECT p.id, p.nom, p.description, p.proprietaire_id,
            COUNT(f.id) AS fiches,
            SUM(f.type <> \'faux_ami\' AND (f.statut_transparence = \'masquee\'
                OR (f.statut_transparence = \'auto\' AND f.transparence >= ?))) AS evidentes
     FROM lexik_paquets p
     LEFT JOIN lexik_fiches f ON f.paquet_id = p.id AND f.actif = 1
     WHERE p.proprietaire_id IS NULL OR p.partage = 1 OR p.proprietaire_id = ?
     GROUP BY p.id ORDER BY p.position, p.nom'
);
$paquets->execute([$seuil, $m['id']]);
$etudies = paquets_etudies($m);
$liste = array_map(fn($p) => [
    'id' => (int) $p['id'], 'nom' => $p['nom'], 'description' => $p['description'], 'commun' => $p['proprietaire_id'] === null,
    'fiches' => (int) $p['fiches'], 'evidentes' => (int) $p['evidentes'], 'etudie' => in_array((int) $p['id'], $etudies, true),
], $paquets->fetchAll());

journaliser((int) $m['id'], 'page', 'accueil');
repondre([
    'paquets' => $liste,
    'total_fiches' => array_sum(array_column($liste, 'fiches')),
    'total_evidentes' => array_sum(array_column($liste, 'evidentes')),
    'aujourdhui' => resume_du_jour($m, paquets_seance($m, $_GET['themes'] ?? '')) + ['objectif' => (int) $m['objectif_quotidien']],
]);
