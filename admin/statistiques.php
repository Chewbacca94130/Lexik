<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
exiger_acces('statistiques');
$pdo = db();

const PERIODES = [7 => '7 jours', 30 => '30 jours', 90 => '90 jours', 365 => '12 mois'];   // traduits à l'affichage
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
  FROM lexik_activite a WHERE $depuis")[0];
$revisions = (int) (lignes("SELECT COUNT(*) n FROM lexik_revisions a WHERE $depuis")[0]['n'] ?? 0);

$parMembre = lignes("SELECT u.nom, u.role,
    SUM(a.type = 'connexion') AS connexions,
    COUNT(DISTINCT DATE(a.cree_le)) AS jours,
    MAX(a.cree_le) AS dernier,
    (SELECT COUNT(*) FROM lexik_revisions r WHERE r.utilisateur_id = u.id AND r.cree_le >= CURDATE() - INTERVAL " . ($jours - 1) . " DAY) AS reponses
  FROM lexik_utilisateurs u LEFT JOIN lexik_activite a ON a.utilisateur_id = u.id AND $depuis
  WHERE u.actif = 1 GROUP BY u.id ORDER BY jours DESC, u.nom");

$parJour = lignes("SELECT DATE(a.cree_le) AS jour, COUNT(DISTINCT a.utilisateur_id) AS membres, COUNT(*) AS evenements
  FROM lexik_activite a WHERE $depuis AND a.utilisateur_id IS NOT NULL GROUP BY jour ORDER BY jour");
$maxJour = max([1, ...array_map(fn($j) => (int) $j['membres'], $parJour)]);

$appareils = lignes("SELECT a.appareil, COUNT(*) n FROM lexik_activite a WHERE $depuis AND a.type = 'connexion' AND a.appareil <> '' GROUP BY a.appareil ORDER BY n DESC");
// Avant la 0.43, la page d'un thème était enregistrée sous le nom « paquet ».
$pages = lignes("SELECT IF(a.cible = 'paquet', 'theme', a.cible) AS page, COUNT(*) n FROM lexik_activite a WHERE $depuis AND a.type = 'page' GROUP BY page ORDER BY n DESC LIMIT 10");
$journal = lignes("SELECT a.cree_le, a.type, a.cible, a.appareil, u.nom FROM lexik_activite a LEFT JOIN lexik_utilisateurs u ON u.id = a.utilisateur_id
  WHERE a.type <> 'page' ORDER BY a.id DESC LIMIT 40");

entete(t('Statistiques d’utilisation'), 'statistiques');
?>
<h1><?= h(t('Statistiques d’utilisation')) ?></h1>
<nav class="onglets" aria-label="<?= h(t('Période')) ?>">
  <?php foreach (PERIODES as $n => $libelle): ?><a href="?jours=<?= $n ?>" class="<?= $n === $jours ? 'actif' : '' ?>"><?= h(t($libelle)) ?></a><?php endforeach; ?>
</nav>
<div class="tuiles">
  <div class="tuile"><strong><?= (int) $totaux['actifs'] ?></strong><span><?= h(t('membres actifs')) ?></span></div>
  <div class="tuile"><strong><?= (int) $totaux['connexions'] ?></strong><span><?= h(t('connexions')) ?></span></div>
  <div class="tuile"><strong><?= (int) $totaux['jours_utilisation'] ?></strong><span><?= h(t('jours d’utilisation (tous membres)')) ?></span></div>
  <div class="tuile"><strong><?= $revisions ?></strong><span><?= h(t('réponses en révision')) ?></span></div>
</div>
<?php if ((int) $totaux['echecs'] > 0): ?><p class="aide"><?= h(t('%d tentative(s) de connexion refusée(s) sur la période.', (int) $totaux['echecs'])) ?></p><?php endif; ?>

<h2><?= h(t('Par membre')) ?></h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Membre')) ?></th><th><?= h(t('Rôle')) ?></th><th><?= h(t('Jours d’utilisation')) ?></th><th><?= h(t('Connexions')) ?></th><th><?= h(t('Réponses')) ?></th><th><?= h(t('Dernière activité')) ?></th></tr></thead>
  <tbody><?php foreach ($parMembre as $p): ?>
    <tr><td><?= h($p['nom']) ?></td><td><?= h(libelle_role($p['role'])) ?></td><td class="centre"><?= (int) $p['jours'] ?></td>
      <td class="centre"><?= (int) $p['connexions'] ?></td><td class="centre"><?= (int) $p['reponses'] ?></td><td><?= date_fr($p['dernier']) ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>

<h2><?= h(t('Membres actifs par jour')) ?></h2>
<?php if (!$parJour): ?><p><?= h(t('Aucune activité sur la période.')) ?></p><?php else: ?>
<div class="barres" role="img" aria-label="<?= h(t('Nombre de membres actifs par jour')) ?>">
  <?php foreach ($parJour as $j): ?>
    <div class="barre-jour" title="<?= h(date_fr($j['jour'], false)) ?> : <?= h(t('%d membre(s)', (int) $j['membres'])) ?>">
      <span style="height: <?= round((int) $j['membres'] / $maxJour * 100) ?>%"></span><small><?= h(date('d/m', strtotime($j['jour']))) ?></small>
    </div>
  <?php endforeach; ?>
</div>
<?php endif; ?>

<div class="deux-colonnes">
  <section><h2><?= h(t('Appareils (connexions)')) ?></h2>
    <?php if (!$appareils): ?><p>—</p><?php endif; ?>
    <ul class="liste-puces"><?php foreach ($appareils as $a): ?><li><?= h(ucfirst(t($a['appareil']))) ?> : <?= (int) $a['n'] ?></li><?php endforeach; ?></ul>
  </section>
  <section><h2><?= h(t('Écrans les plus ouverts')) ?></h2>
    <?php if (!$pages): ?><p>—</p><?php endif; ?>
    <ul class="liste-puces"><?php foreach ($pages as $p): ?><li><?= h($p['page']) ?> : <?= (int) $p['n'] ?></li><?php endforeach; ?></ul>
  </section>
</div>

<h2><?= h(t('Journal récent')) ?></h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Date')) ?></th><th><?= h(t('Membre')) ?></th><th><?= h(t('Événement')) ?></th><th><?= h(t('Détail')) ?></th><th><?= h(t('Appareil')) ?></th></tr></thead>
  <tbody><?php foreach ($journal as $e): ?>
    <tr><td><?= date_fr($e['cree_le']) ?></td><td><?= h($e['nom'] ?? '—') ?></td><td><?= h(isset(TYPES_ACTIVITE[$e['type']]) ? t(TYPES_ACTIVITE[$e['type']]) : $e['type']) ?></td><td><?= h($e['cible']) ?></td><td><?= h($e['appareil'] !== '' ? t($e['appareil']) : '') ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>
<?php pied();
