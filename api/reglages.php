<?php
declare(strict_types=1);

// Réglages personnels du membre connecté (rythme d'apprentissage, accent, mots trop évidents).
//   POST {nouvelles_par_jour, objectif_quotidien, accent, afficher_transparents} → profil mis à jour

require __DIR__ . '/_boot.php';

$m = exiger_membre('apprendre');
$d = donnees_requete();
exiger_post_csrf($d);

// SUPPOSITION : de 0 à 50 nouvelles fiches par jour et de 5 à 500 réponses visées par jour.
$nouvelles = max(0, min(50, (int) ($d['nouvelles_par_jour'] ?? $m['nouvelles_par_jour'])));
$objectif = max(5, min(500, (int) ($d['objectif_quotidien'] ?? $m['objectif_quotidien'])));
$accent = ($d['accent'] ?? $m['accent']) === 'us' ? 'us' : 'uk';
$transparents = !empty($d['afficher_transparents']) ? 1 : 0;

db()->prepare('UPDATE lexik_utilisateurs SET nouvelles_par_jour = ?, objectif_quotidien = ?, accent = ?, afficher_transparents = ? WHERE id = ?')
    ->execute([$nouvelles, $objectif, $accent, $transparents, $m['id']]);
journaliser((int) $m['id'], 'reglages', '');
$m = array_merge($m, ['nouvelles_par_jour' => $nouvelles, 'objectif_quotidien' => $objectif, 'accent' => $accent, 'afficher_transparents' => $transparents]);
repondre(['membre' => profil_public($m)]);
