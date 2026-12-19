<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
require_once __DIR__ . '/../includes/invitations.php';
$moi = exiger_acces('membres');
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifier_csrf();
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    // Garde-fou : il doit toujours rester au moins un administrateur actif.
    $autresAdmins = function (int $sauf) use ($pdo): int {
        $st = $pdo->prepare("SELECT COUNT(*) FROM utilisateurs WHERE role = 'admin' AND actif = 1 AND id <> ?");
        $st->execute([$sauf]);
        return (int) $st->fetchColumn();
    };

    if ($action === 'inviter') {
        $role = (string) ($_POST['role'] ?? '');
        $courriel = mb_strtolower(trim((string) ($_POST['courriel'] ?? '')));
        if (!role_valide($role)) { flash('Rôle inconnu.', 'erreur'); rediriger('membres.php'); }
        if ($courriel !== '' && !courriel_valide($courriel)) { flash('Adresse courriel invalide.', 'erreur'); rediriger('membres.php'); }
        $_SESSION['dernier_lien'] = creer_invitation((int) $moi['id'], $role, $courriel);
        journaliser((int) $moi['id'], 'invitation_creee', libelle_role($role) . ($courriel ? " · $courriel" : ''));
        flash('Invitation créée. Copiez le lien ci-dessous et envoyez-le à la personne (valable ' . JOURS_INVITATION . ' jours).');
    } elseif ($action === 'revoquer') {
        $pdo->prepare('DELETE FROM invitations WHERE id = ? AND utilisee_le IS NULL')->execute([$id]);
        flash('Invitation annulée.');
    } elseif ($action === 'role') {
        $role = (string) ($_POST['role'] ?? '');
        if (!role_valide($role)) { flash('Rôle inconnu.', 'erreur'); rediriger('membres.php'); }
        if ($role !== 'admin' && $autresAdmins($id) === 0) { flash('Il doit rester au moins un administrateur.', 'erreur'); rediriger('membres.php'); }
        $pdo->prepare('UPDATE utilisateurs SET role = ? WHERE id = ?')->execute([$role, $id]);
        journaliser((int) $moi['id'], 'role_modifie', "membre $id → " . libelle_role($role));
        flash('Rôle modifié.');
    } elseif ($action === 'desactiver' || $action === 'reactiver') {
        $actif = $action === 'reactiver' ? 1 : 0;
        if (!$actif && $autresAdmins($id) === 0) { flash('Il doit rester au moins un administrateur actif.', 'erreur'); rediriger('membres.php'); }
        $pdo->prepare('UPDATE utilisateurs SET actif = ? WHERE id = ?')->execute([$actif, $id]);
        if (!$actif) $pdo->prepare('DELETE FROM jetons_connexion WHERE utilisateur_id = ?')->execute([$id]);
        journaliser((int) $moi['id'], $actif ? 'membre_reactive' : 'membre_desactive', "membre $id");
        flash($actif ? 'Membre réactivé.' : 'Membre désactivé : il ne peut plus se connecter. Sa progression est conservée.');
    }
    rediriger('membres.php');
}

$membres = $pdo->query('SELECT id, nom, courriel, role, actif, derniere_connexion, cree_le FROM utilisateurs ORDER BY actif DESC, nom')->fetchAll();
$invitations = $pdo->query('SELECT i.id, i.courriel, i.role, i.expire_le, i.cree_le, u.nom AS par
                            FROM invitations i LEFT JOIN utilisateurs u ON u.id = i.cree_par
                            WHERE i.utilisee_le IS NULL AND i.expire_le > NOW() ORDER BY i.cree_le DESC')->fetchAll();
$lien = $_SESSION['dernier_lien'] ?? null;
unset($_SESSION['dernier_lien']);

function choix_roles(string $actuel): string
{
    $html = '';
    foreach (ROLES as $cle => $r) $html .= '<option value="' . h($cle) . '"' . ($cle === $actuel ? ' selected' : '') . '>' . h($r['libelle']) . '</option>';
    return $html;
}

entete('Membres et invitations', 'membres');
?>
<h1>Membres et invitations</h1>

<?php if ($lien): ?>
  <div class="encadre">
    <label for="lien">Lien d’invitation à envoyer (par courriel, texto…)</label>
    <input id="lien" class="champ-lien" type="text" readonly value="<?= h($lien) ?>" onclick="this.select()">
  </div>
<?php endif; ?>

<h2>Inviter un membre</h2>
<form method="post" class="formulaire-ligne">
  <?= champ_csrf() ?><input type="hidden" name="action" value="inviter">
  <label>Rôle <select name="role"><?= choix_roles('apprenant') ?></select></label>
  <label>Courriel (facultatif) <input type="email" name="courriel" maxlength="190" placeholder="prérempli dans le formulaire"></label>
  <button>Créer le lien d’invitation</button>
</form>
<p class="aide">Il n’y a pas d’inscription libre : seule une personne qui a reçu un lien peut créer son compte. Voir le détail des <a href="roles.php">rôles</a>.</p>

<?php if ($invitations): ?>
<h2>Invitations en attente</h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th>Courriel</th><th>Rôle</th><th>Créée par</th><th>Expire le</th><th></th></tr></thead>
  <tbody>
  <?php foreach ($invitations as $i): ?>
    <tr><td><?= h($i['courriel'] ?: '—') ?></td><td><?= h(libelle_role($i['role'])) ?></td><td><?= h($i['par']) ?></td><td><?= date_fr($i['expire_le'], false) ?></td>
      <td><form method="post"><?= champ_csrf() ?><input type="hidden" name="action" value="revoquer"><input type="hidden" name="id" value="<?= (int) $i['id'] ?>"><button class="lien">Annuler</button></form></td></tr>
  <?php endforeach; ?>
  </tbody>
</table></div>
<?php endif; ?>

<h2>Membres</h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th>Nom</th><th>Courriel</th><th>Rôle</th><th>Dernière connexion</th><th></th></tr></thead>
  <tbody>
  <?php foreach ($membres as $u): ?>
    <tr class="<?= $u['actif'] ? '' : 'inactif' ?>">
      <td><?= h($u['nom']) ?><?= (int) $u['id'] === (int) $moi['id'] ? ' <small>(vous)</small>' : '' ?></td>
      <td><?= h($u['courriel']) ?></td>
      <td>
        <form method="post" class="en-ligne"><?= champ_csrf() ?><input type="hidden" name="action" value="role"><input type="hidden" name="id" value="<?= (int) $u['id'] ?>">
          <select name="role" aria-label="Rôle de <?= h($u['nom']) ?>"><?= choix_roles($u['role']) ?></select> <button class="petit">Changer</button>
        </form>
      </td>
      <td><?= date_fr($u['derniere_connexion']) ?></td>
      <td><?php if ((int) $u['id'] !== (int) $moi['id']): ?>
        <form method="post"><?= champ_csrf() ?><input type="hidden" name="id" value="<?= (int) $u['id'] ?>">
          <button class="lien" name="action" value="<?= $u['actif'] ? 'desactiver' : 'reactiver' ?>"><?= $u['actif'] ? 'Désactiver' : 'Réactiver' ?></button></form>
      <?php endif; ?></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table></div>
<?php pied();
