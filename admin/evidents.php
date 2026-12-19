<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
require_once __DIR__ . '/../includes/transparence.php';
$m = exiger_acces('valider');
$pdo = db();
calculer_transparences_manquantes();

const VUES = ['a_valider' => 'À valider', 'masquee' => 'Masquées', 'gardee' => 'Gardées', 'doublons' => 'Doublons possibles'];
$vue = (string) ($_GET['vue'] ?? 'a_valider');
if (!isset(VUES[$vue])) $vue = 'a_valider';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifier_csrf();
    $action = (string) ($_POST['action'] ?? '');
    if ($action === 'seuil') {
        if (!a_le_droit($m, 'reglages')) { flash('Seul un administrateur peut changer le seuil.', 'erreur'); rediriger("evidents.php?vue=$vue"); }
        $s = max(50, min(100, (int) ($_POST['seuil'] ?? 80)));
        enregistrer_parametre('seuil_transparence', (string) $s);
        journaliser((int) $m['id'], 'reglages', "seuil de transparence $s");
        flash("Seuil réglé à $s.");
    } else {
        $ids = array_values(array_filter(array_map('intval', (array) ($_POST['ids'] ?? []))));
        if ((int) ($_POST['une'] ?? 0) > 0) $ids = [(int) $_POST['une']];
        $sql = match ($action) {
            'masquer' => "UPDATE fiches SET statut_transparence = 'masquee' WHERE id = ?",
            'garder'  => "UPDATE fiches SET statut_transparence = 'gardee' WHERE id = ?",
            'faux_ami'=> "UPDATE fiches SET statut_transparence = 'gardee', type = 'faux_ami' WHERE id = ?",
            'auto'    => "UPDATE fiches SET statut_transparence = 'auto' WHERE id = ?",
            default   => null,
        };
        if ($sql && $ids) {
            $st = $pdo->prepare($sql);
            foreach ($ids as $id) $st->execute([$id]);
            journaliser((int) $m['id'], 'transparence', $action . ' · ' . count($ids) . ' fiche(s)');
            flash(count($ids) . ' fiche(s) mise(s) à jour.');
        } else {
            flash('Cochez au moins une fiche.', 'erreur');
        }
    }
    rediriger("evidents.php?vue=$vue");
}

$seuil = seuil_transparence();
$colonnes = 'f.id, f.terme, f.traduction, f.type, f.transparence, f.statut_transparence, p.nom AS paquet';
$fiches = [];
$doublons = [];
if ($vue === 'a_valider') {
    $st = $pdo->prepare("SELECT $colonnes FROM fiches f JOIN paquets p ON p.id = f.paquet_id
                         WHERE f.actif = 1 AND f.statut_transparence = 'auto' AND f.type <> 'faux_ami' AND f.transparence >= ?
                         ORDER BY f.transparence DESC, f.terme");
    $st->execute([$seuil]);
    $fiches = $st->fetchAll();
} elseif ($vue === 'doublons') {
    // Même traduction (sans accents ni majuscules) ou même terme anglais, dans des fiches différentes.
    $toutes = $pdo->query("SELECT $colonnes FROM fiches f JOIN paquets p ON p.id = f.paquet_id WHERE f.actif = 1 ORDER BY f.terme")->fetchAll();
    $groupes = [];
    foreach ($toutes as $f) {
        $groupes['en:' . normaliser_terme($f['terme'])][] = $f;
        foreach (explode('/', $f['traduction']) as $sens) {
            $cle = normaliser_terme($sens);
            if (strlen($cle) >= 3) $groupes['fr:' . $cle][] = $f;
        }
    }
    foreach ($groupes as $cle => $g) {
        if (count($g) > 1 && count(array_unique(array_column($g, 'id'))) > 1) $doublons[$cle] = $g;
    }
} else {
    $st = $pdo->prepare("SELECT $colonnes FROM fiches f JOIN paquets p ON p.id = f.paquet_id
                         WHERE f.actif = 1 AND f.statut_transparence = ? ORDER BY f.terme");
    $st->execute([$vue]);
    $fiches = $st->fetchAll();
}

entete('Mots trop évidents', 'evidents');
?>
<h1>Mots trop évidents</h1>
<p>Lexik compare chaque terme anglais à sa traduction (sans accents, en tenant compte des terminaisons régulières comme -tion, -ity/-ité, -ize/-iser).
  Le score va de 0 (rien à voir) à 100 (identique). À partir de <strong><?= $seuil ?></strong>, la fiche est masquée des révisions, sauf si vous la gardez.
  Les faux amis (ex. <em>actually</em> = en fait) ne sont jamais masqués.</p>

<?php if (a_le_droit($m, 'reglages')): ?>
<form method="post" class="formulaire-ligne">
  <?= champ_csrf() ?><input type="hidden" name="action" value="seuil">
  <label>Seuil <input type="number" name="seuil" min="50" max="100" value="<?= $seuil ?>"></label>
  <button class="petit">Enregistrer</button>
</form>
<?php endif; ?>

<nav class="onglets" aria-label="Vues">
  <?php foreach (VUES as $cle => $libelle): ?>
    <a href="?vue=<?= h($cle) ?>" class="<?= $cle === $vue ? 'actif' : '' ?>"><?= h($libelle) ?></a>
  <?php endforeach; ?>
</nav>

<?php if ($vue === 'doublons'): ?>
  <?php if (!$doublons): ?><p>Aucun doublon repéré.</p><?php endif; ?>
  <p class="aide">Fiches qui partagent le même terme anglais ou une même traduction. La fusion des fiches arrivera avec la gestion du vocabulaire (lot 2) ; en attendant, vous pouvez masquer celle qui fait double emploi.</p>
  <?php foreach ($doublons as $cle => $groupe): ?>
    <div class="groupe-doublons"><strong><?= h(str_starts_with($cle, 'en:') ? 'Même terme : ' : 'Même traduction : ') . h(substr($cle, 3)) ?></strong>
      <ul><?php foreach ($groupe as $f): ?><li><?= h($f['terme']) ?> → <?= h($f['traduction']) ?> <small>(<?= h($f['paquet']) ?>)</small>
        <form method="post" class="en-ligne"><?= champ_csrf() ?><button class="lien" name="action" value="masquer">Masquer</button><input type="hidden" name="une" value="<?= (int) $f['id'] ?>"></form></li><?php endforeach; ?></ul>
    </div>
  <?php endforeach; ?>
<?php else: ?>
  <?php if (!$fiches): ?><p>Aucune fiche dans cette vue.</p><?php else: ?>
  <form method="post">
    <?= champ_csrf() ?>
    <div class="actions-groupees">
      <span><?= count($fiches) ?> fiche(s). Pour la sélection :</span>
      <?php if ($vue !== 'masquee'): ?><button name="action" value="masquer">Masquer (trop évident)</button><?php endif; ?>
      <?php if ($vue !== 'gardee'): ?><button name="action" value="garder" class="secondaire">Garder (utile)</button><?php endif; ?>
      <?php if ($vue !== 'a_valider'): ?><button name="action" value="auto" class="secondaire">Revenir au score automatique</button><?php endif; ?>
    </div>
    <div class="table-defilante"><table class="tableau">
      <thead><tr><th><input type="checkbox" aria-label="Tout cocher" onclick="document.querySelectorAll('.coche').forEach(c => c.checked = this.checked)"></th>
        <th>Anglais</th><th>Français</th><th>Paquet</th><th>Score</th><th>Pour cette fiche</th></tr></thead>
      <tbody>
      <?php foreach ($fiches as $f): ?>
        <tr><td><input type="checkbox" class="coche" name="ids[]" value="<?= (int) $f['id'] ?>" <?= $vue === 'a_valider' ? 'checked' : '' ?>></td>
          <td><?= h($f['terme']) ?></td><td><?= h($f['traduction']) ?></td><td><?= h($f['paquet']) ?></td>
          <td class="centre"><?= (int) $f['transparence'] ?></td>
          <td class="boutons-fiche">
            <?php if ($vue !== 'masquee'): ?><button class="lien" name="action" value="masquer" formaction="?vue=<?= h($vue) ?>" onclick="this.form.une.value=<?= (int) $f['id'] ?>">Masquer</button><?php endif; ?>
            <?php if ($vue !== 'gardee'): ?><button class="lien" name="action" value="garder" onclick="this.form.une.value=<?= (int) $f['id'] ?>">Garder</button><?php endif; ?>
            <button class="lien" name="action" value="faux_ami" onclick="this.form.une.value=<?= (int) $f['id'] ?>">Faux ami</button>
          </td></tr>
      <?php endforeach; ?>
      </tbody>
    </table></div>
    <input type="hidden" name="une" value="">
  </form>
  <?php endif; ?>
<?php endif; ?>
<?php pied();
