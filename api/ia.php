<?php
declare(strict_types=1);

// Aide de l'IA pour remplir une fiche.
//   POST action=suggerer {terme, traduction?} → contenu proposé pour la fiche (le membre relit avant d'enregistrer)

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/ia.php';
require_once __DIR__ . '/../includes/vocabulaire.php';

$m = exiger_membre();
if (!a_le_droit($m, 'fiches_perso') && !a_le_droit($m, 'vocabulaire')) erreur(t('Votre rôle ne permet pas cette action.'), 403);
$d = donnees_requete();
exiger_post_csrf($d);

if (($d['action'] ?? '') !== 'suggerer') erreur(t('Action inconnue.'));
$terme = texte_propre($d['terme'] ?? '', 190);
$traduction = texte_propre($d['traduction'] ?? '', 255);
if ($terme === '') erreur(t('Indiquez le mot ou l’expression en anglais.'));

[$fiche, $probleme] = ia_suggerer_fiche((int) $m['id'], $terme, $traduction);
if ($fiche === null) erreur($probleme, 422);

// Les valeurs proposées passent par la même validation que le formulaire.
[$f, $exemples] = valider_fiche($fiche);
journaliser((int) $m['id'], 'ia_suggestion', $terme);
repondre(['fiche' => $f + ['exemples' => array_slice($exemples, 0, MAX_EXEMPLES)]]);
