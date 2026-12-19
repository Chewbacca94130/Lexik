<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
require_once __DIR__ . '/../includes/transparence.php';
$m = exiger_acces(null);
$pdo = db();

calculer_transparences_manquantes();
$seuil = seuil_transparence();
$chiffres = [
    t('Membres actifs') => (int) $pdo->query('SELECT COUNT(*) FROM lexik_utilisateurs WHERE actif = 1')->fetchColumn(),
    t('Paquets') => (int) $pdo->query('SELECT COUNT(*) FROM lexik_paquets')->fetchColumn(),
    t('Fiches') => (int) $pdo->query('SELECT COUNT(*) FROM lexik_fiches WHERE actif = 1')->fetchColumn(),
    t('Exemples') => (int) $pdo->query('SELECT COUNT(*) FROM lexik_exemples')->fetchColumn(),
];
$st = $pdo->prepare("SELECT COUNT(*) FROM lexik_fiches WHERE actif = 1 AND statut_transparence = 'auto' AND type <> 'faux_ami' AND transparence >= ?");
$st->execute([$seuil]);
$aValider = (int) $st->fetchColumn();

entete(t('Tableau de bord'));
?>
<h1><?= h(t('Bonjour %s', $m['nom'])) ?></h1>
<div class="tuiles">
  <?php foreach ($chiffres as $libelle => $n): ?>
    <div class="tuile"><strong><?= $n ?></strong><span><?= h($libelle) ?></span></div>
  <?php endforeach; ?>
</div>
<?php if (a_le_droit($m, 'valider') && $aValider > 0): ?>
  <p class="encadre"><?= h(t('%d fiches semblent trop évidentes (score ≥ %d) et attendent votre avis.', $aValider, $seuil)) ?>
    <a href="evidents.php"><?= h(t('Les passer en revue')) ?></a></p>
<?php endif; ?>
<h2><?= h(t('Ce que votre rôle permet')) ?></h2>
<ul class="liste-puces">
  <?php foreach (droits_du_role($m['role']) as $d): ?><li><?= h(libelle_droit($d)) ?></li><?php endforeach; ?>
</ul>
<?php pied();
