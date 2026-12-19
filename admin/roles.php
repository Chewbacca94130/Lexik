<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
exiger_acces('membres');
$pdo = db();
$compte = [];
foreach ($pdo->query('SELECT role, COUNT(*) n FROM utilisateurs WHERE actif = 1 GROUP BY role') as $r) $compte[$r['role']] = (int) $r['n'];

entete('Rôles', 'roles');
?>
<h1>Rôles</h1>
<p>Chaque membre a un rôle. Pour changer le rôle d’un membre, allez dans <a href="membres.php">Membres et invitations</a>.</p>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th>Droit</th><?php foreach (ROLES as $cle => $r): ?><th><?= h($r['libelle']) ?> <small>(<?= $compte[$cle] ?? 0 ?>)</small></th><?php endforeach; ?></tr></thead>
  <tbody>
  <?php foreach (DROITS as $droit => $libelle): ?>
    <tr><td><?= h($libelle) ?></td>
      <?php foreach (ROLES as $r): ?><td class="centre"><?= in_array($droit, $r['droits'], true) ? '✓' : '—' ?></td><?php endforeach; ?>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table></div>
<ul class="liste-puces">
  <?php foreach (ROLES as $r): ?><li><strong><?= h($r['libelle']) ?></strong> : <?= h($r['description']) ?></li><?php endforeach; ?>
</ul>
<?php pied();
