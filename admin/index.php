<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
require_once __DIR__ . '/../includes/transparence.php';
$m = exiger_acces(null);
$pdo = db();

calculer_transparences_manquantes();
$seuil = seuil_transparence();
$chiffres = [
    'Membres actifs' => (int) $pdo->query('SELECT COUNT(*) FROM utilisateurs WHERE actif = 1')->fetchColumn(),
    'Paquets' => (int) $pdo->query('SELECT COUNT(*) FROM paquets')->fetchColumn(),
    'Fiches' => (int) $pdo->query('SELECT COUNT(*) FROM fiches WHERE actif = 1')->fetchColumn(),
    'Exemples' => (int) $pdo->query('SELECT COUNT(*) FROM exemples')->fetchColumn(),
];
$st = $pdo->prepare("SELECT COUNT(*) FROM fiches WHERE actif = 1 AND statut_transparence = 'auto' AND type <> 'faux_ami' AND transparence >= ?");
$st->execute([$seuil]);
$aValider = (int) $st->fetchColumn();

entete('Tableau de bord');
?>
<h1>Bonjour <?= h($m['nom']) ?></h1>
<div class="tuiles">
  <?php foreach ($chiffres as $libelle => $n): ?>
    <div class="tuile"><strong><?= $n ?></strong><span><?= h($libelle) ?></span></div>
  <?php endforeach; ?>
</div>
<?php if (a_le_droit($m, 'valider') && $aValider > 0): ?>
  <p class="encadre"><strong><?= $aValider ?> fiches</strong> semblent trop évidentes (score ≥ <?= $seuil ?>) et attendent votre avis.
    <a href="evidents.php">Les passer en revue</a></p>
<?php endif; ?>
<h2>Ce que votre rôle permet</h2>
<ul class="liste-puces">
  <?php foreach (droits_du_role($m['role']) as $d): ?><li><?= h(DROITS[$d]) ?></li><?php endforeach; ?>
</ul>
<?php pied();
