<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
exiger_acces('statistiques');
$pdo = db();

const PERIODES = [7 => '7 jours', 30 => '30 jours', 90 => '90 jours', 365 => '12 mois'];
$jours = (int) ($_GET['jours'] ?? 30);
if (!isset(PERIODES[$jours])) $jours = 30;
$depuis = 'a.cree_le >= CURDATE() - INTERVAL ' . ($jours - 1) . ' DAY';

function lignes(string $sql, array $p = []): array
{
    $st = db()->prepare($sql);
    $st->execute($p);
    return $st->fetchAll();
}

$totaux = lignes("SELECT
    COUNT(DISTINCT CASE WHEN a.type IN ('connexion','page') THEN a.utilisateur_id END) AS actifs,
    SUM(a.type = 'connexion') AS connexions,
    COUNT(DISTINCT CASE WHEN a.type = 'page' THEN CONCAT(a.utilisateur_id, '-', DATE(a.cree_le)) END) AS jours_utilisation,
    SUM(a.type = 'connexion_echec') AS echecs
  FROM activite a WHERE $depuis")[0];
$revisions = (int) (lignes("SELECT COUNT(*) n FROM revisions a WHERE $depuis")[0]['n'] ?? 0);

$parMembre = lignes("SELECT u.nom, u.role,
    SUM(a.type = 'connexion') AS connexions,
    COUNT(DISTINCT DATE(a.cree_le)) AS jours,
    MAX(a.cree_le) AS dernier,
    (SELECT COUNT(*) FROM revisions r WHERE r.utilisateur_id = u.id AND r.cree_le >= CURDATE() - INTERVAL " . ($jours - 1) . " DAY) AS reponses
  FROM utilisateurs u LEFT JOIN activite a ON a.utilisateur_id = u.id AND $depuis
  WHERE u.actif = 1 GROUP BY u.id ORDER BY jours DESC, u.nom");

$parJour = lignes("SELECT DATE(a.cree_le) AS jour, COUNT(DISTINCT a.utilisateur_id) AS membres, COUNT(*) AS evenements
  FROM activite a WHERE $depuis AND a.utilisateur_id IS NOT NULL GROUP BY jour ORDER BY jour");
$maxJour = max([1, ...array_map(fn($j) => (int) $j['membres'], $parJour)]);

$appareils = lignes("SELECT a.appareil, COUNT(*) n FROM activite a WHERE $depuis AND a.type = 'connexion' AND a.appareil <> '' GROUP BY a.appareil ORDER BY n DESC");
$pages = lignes("SELECT a.cible, COUNT(*) n FROM activite a WHERE $depuis AND a.type = 'page' GROUP BY a.cible ORDER BY n DESC LIMIT 10");
$journal = lignes("SELECT a.cree_le, a.type, a.cible, a.appareil, u.nom FROM activite a LEFT JOIN utilisateurs u ON u.id = a.utilisateur_id
  WHERE a.type <> 'page' ORDER BY a.id DESC LIMIT 40");

entete('Statistiques d’utilisation', 'statistiques');
?>
<h1>Statistiques d’utilisation</h1>
<nav class="onglets" aria-label="Période">
  <?php foreach (PERIODES as $n => $libelle): ?><a href="?jours=<?= $n ?>" class="<?= $n === $jours ? 'actif' : '' ?>"><?= h($libelle) ?></a><?php endforeach; ?>
</nav>
<div class="tuiles">
  <div class="tuile"><strong><?= (int) $totaux['actifs'] ?></strong><span>membres actifs</span></div>
  <div class="tuile"><strong><?= (int) $totaux['connexions'] ?></strong><span>connexions</span></div>
  <div class="tuile"><strong><?= (int) $totaux['jours_utilisation'] ?></strong><span>jours d’utilisation (tous membres)</span></div>
  <div class="tuile"><strong><?= $revisions ?></strong><span>réponses en révision</span></div>
</div>
<?php if ((int) $totaux['echecs'] > 0): ?><p class="aide"><?= (int) $totaux['echecs'] ?> tentative(s) de connexion refusée(s) sur la période.</p><?php endif; ?>

<h2>Par membre</h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th>Membre</th><th>Rôle</th><th>Jours d’utilisation</th><th>Connexions</th><th>Réponses</th><th>Dernière activité</th></tr></thead>
  <tbody><?php foreach ($parMembre as $p): ?>
    <tr><td><?= h($p['nom']) ?></td><td><?= h(libelle_role($p['role'])) ?></td><td class="centre"><?= (int) $p['jours'] ?></td>
      <td class="centre"><?= (int) $p['connexions'] ?></td><td class="centre"><?= (int) $p['reponses'] ?></td><td><?= date_fr($p['dernier']) ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>

<h2>Membres actifs par jour</h2>
<?php if (!$parJour): ?><p>Aucune activité sur la période.</p><?php else: ?>
<div class="barres" role="img" aria-label="Nombre de membres actifs par jour">
  <?php foreach ($parJour as $j): ?>
    <div class="barre-jour" title="<?= h(date_fr($j['jour'], false)) ?> : <?= (int) $j['membres'] ?> membre(s)">
      <span style="height: <?= round((int) $j['membres'] / $maxJour * 100) ?>%"></span><small><?= h(date('d/m', strtotime($j['jour']))) ?></small>
    </div>
  <?php endforeach; ?>
</div>
<?php endif; ?>

<div class="deux-colonnes">
  <section><h2>Appareils (connexions)</h2>
    <?php if (!$appareils): ?><p>—</p><?php endif; ?>
    <ul class="liste-puces"><?php foreach ($appareils as $a): ?><li><?= h(ucfirst($a['appareil'])) ?> : <?= (int) $a['n'] ?></li><?php endforeach; ?></ul>
  </section>
  <section><h2>Écrans les plus ouverts</h2>
    <?php if (!$pages): ?><p>—</p><?php endif; ?>
    <ul class="liste-puces"><?php foreach ($pages as $p): ?><li><?= h($p['cible']) ?> : <?= (int) $p['n'] ?></li><?php endforeach; ?></ul>
  </section>
</div>

<h2>Journal récent</h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th>Date</th><th>Membre</th><th>Événement</th><th>Détail</th><th>Appareil</th></tr></thead>
  <tbody><?php foreach ($journal as $e): ?>
    <tr><td><?= date_fr($e['cree_le']) ?></td><td><?= h($e['nom'] ?? '—') ?></td><td><?= h(TYPES_ACTIVITE[$e['type']] ?? $e['type']) ?></td><td><?= h($e['cible']) ?></td><td><?= h($e['appareil']) ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>
<?php pied();
