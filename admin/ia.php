<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
require_once __DIR__ . '/../includes/ia.php';
$m = exiger_acces('reglages');
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifier_csrf();
    $modele = (string) ($_POST['modele'] ?? '');
    if (!isset(IA_MODELES[$modele])) $modele = IA_MODELE_DEFAUT;
    $plafond = max(0, min(100, round((float) str_replace(',', '.', (string) ($_POST['plafond'] ?? IA_PLAFOND_DEFAUT)), 2)));
    enregistrer_parametre('ia_modele', $modele);
    enregistrer_parametre('ia_plafond_usd', (string) $plafond);
    enregistrer_parametre('ia_active', !empty($_POST['active']) ? '1' : '0');
    journaliser((int) $m['id'], 'reglages', "IA : $modele, plafond $plafond \$");
    flash(t('Réglages de l’IA enregistrés.'));
    rediriger('ia.php');
}

$cle = ia_cle() !== '';
$depense = ia_depense_du_mois();
$plafond = ia_plafond();
$parMembre = $pdo->query(
    "SELECT u.nom, COUNT(*) AS appels, SUM(c.jetons_entree) AS entree, SUM(c.jetons_sortie) AS sortie, SUM(c.cout_estime_usd) AS cout
     FROM lexik_ia_consommation c LEFT JOIN lexik_utilisateurs u ON u.id = c.utilisateur_id
     WHERE c.cree_le >= DATE_FORMAT(NOW(), '%Y-%m-01') GROUP BY c.utilisateur_id ORDER BY cout DESC"
)->fetchAll();
$parMois = $pdo->query(
    "SELECT DATE_FORMAT(cree_le, '%Y-%m') AS mois, COUNT(*) AS appels, SUM(cout_estime_usd) AS cout
     FROM lexik_ia_consommation GROUP BY mois ORDER BY mois DESC LIMIT 12"
)->fetchAll();
$dollars = fn(float $v): string => number_format($v, $v < 1 ? 3 : 2, langue_courante() === 'en' ? '.' : ',', ' ') . ' $';

entete(t('Aide de l’IA'), 'ia');
?>
<h1><?= h(t('Aide de l’IA')) ?></h1>
<p><?= h(t('Le bouton « Suggérer avec l’IA » remplit une fiche (traduction, type, sens, exemples…) à partir d’un mot anglais. Le membre relit et corrige avant d’enregistrer.')) ?></p>

<?php if (!$cle): ?>
  <div class="encadre">
    <strong><?= h(t('L’aide de l’IA est désactivée : aucune clé n’est configurée.')) ?></strong>
    <p><?= h(t('Pour l’activer : créez une clé sur console.anthropic.com (rubrique API Keys), puis copiez-la dans includes/config.php, à la ligne « cle_api_claude ». Ne la partagez jamais.')) ?></p>
  </div>
<?php endif; ?>

<div class="tuiles">
  <div class="tuile"><strong><?= h($dollars($depense)) ?></strong><span><?= h(t('dépensés ce mois-ci')) ?></span></div>
  <div class="tuile"><strong><?= h($dollars($plafond)) ?></strong><span><?= h(t('plafond mensuel')) ?></span></div>
  <div class="tuile"><strong><?= h($cle && ia_active() ? t('Active') : t('Inactive')) ?></strong><span><?= h(t('état de l’aide')) ?></span></div>
</div>
<?php if ($cle && $depense >= $plafond): ?><p class="encadre"><?= h(t('Le plafond est atteint : les suggestions sont bloquées jusqu’au mois prochain, sauf si vous le relevez.')) ?></p><?php endif; ?>

<h2><?= h(t('Réglages')) ?></h2>
<form method="post" class="formulaire">
  <?= champ_csrf() ?>
  <label class="case"><input type="checkbox" name="active" value="1" <?= parametre('ia_active', '1') === '1' ? 'checked' : '' ?>> <?= h(t('Proposer le bouton « Suggérer avec l’IA » aux membres')) ?></label>
  <label><?= h(t('Modèle')) ?>
    <select name="modele">
      <?php foreach (IA_MODELES as $id => $mod): ?>
        <option value="<?= h($id) ?>" <?= $id === ia_modele() ? 'selected' : '' ?>><?= h(t($mod['libelle'])) ?></option>
      <?php endforeach; ?>
    </select>
  </label>
  <p class="aide"><?= h(t('Coût indicatif d’une suggestion : environ 1 centime avec Opus 5.5, 0,5 centime avec Sonnet 5.5, moins de 0,1 centime avec Haiku 5.5.')) ?></p>
  <label><?= h(t('Plafond mensuel (dollars US)')) ?> <input type="number" name="plafond" min="0" max="100" step="0.5" value="<?= h((string) $plafond) ?>"></label>
  <p class="aide"><?= h(t('Une fois le plafond atteint, plus aucune suggestion jusqu’au 1er du mois suivant. Chaque membre est aussi limité à %d suggestions par jour.', IA_MAX_PAR_JOUR)) ?></p>
  <div><button type="submit"><?= h(t('Enregistrer')) ?></button></div>
</form>

<h2><?= h(t('Consommation du mois, par membre')) ?></h2>
<?php if (!$parMembre): ?><p><?= h(t('Aucune suggestion ce mois-ci.')) ?></p><?php else: ?>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Membre')) ?></th><th><?= h(t('Suggestions')) ?></th><th><?= h(t('Jetons (entrée / sortie)')) ?></th><th><?= h(t('Coût estimé')) ?></th></tr></thead>
  <tbody><?php foreach ($parMembre as $p): ?>
    <tr><td><?= h($p['nom'] ?? '—') ?></td><td class="centre"><?= (int) $p['appels'] ?></td>
      <td class="centre"><?= (int) $p['entree'] ?> / <?= (int) $p['sortie'] ?></td><td class="centre"><?= h($dollars((float) $p['cout'])) ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>
<?php endif; ?>

<?php if ($parMois): ?>
<h2><?= h(t('Historique')) ?></h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Mois')) ?></th><th><?= h(t('Suggestions')) ?></th><th><?= h(t('Coût estimé')) ?></th></tr></thead>
  <tbody><?php foreach ($parMois as $p): ?>
    <tr><td><?= h($p['mois']) ?></td><td class="centre"><?= (int) $p['appels'] ?></td><td class="centre"><?= h($dollars((float) $p['cout'])) ?></td></tr>
  <?php endforeach; ?></tbody>
</table></div>
<?php endif; ?>
<p class="aide"><?= h(t('Coûts estimés d’après le nombre de jetons et les prix publics d’Anthropic ; la facture réelle est sur console.anthropic.com.')) ?></p>
<?php pied();
