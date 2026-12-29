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
        $st = $pdo->prepare("SELECT COUNT(*) FROM lexik_utilisateurs WHERE role = 'admin' AND actif = 1 AND id <> ?");
        $st->execute([$sauf]);
        return (int) $st->fetchColumn();
    };

    // Un membre déjà inscrit n'a pas besoin d'invitation.
    $dejaMembre = function (string $courriel) use ($pdo): bool {
        $st = $pdo->prepare('SELECT COUNT(*) FROM lexik_utilisateurs WHERE courriel = ?');
        $st->execute([$courriel]);
        return (int) $st->fetchColumn() > 0;
    };

    if ($action === 'inviter') {
        $role = (string) ($_POST['role'] ?? '');
        $courriel = mb_strtolower(trim((string) ($_POST['courriel'] ?? '')));
        if (!role_valide($role)) { flash(t('Rôle inconnu.'), 'erreur'); rediriger('membres.php'); }
        if ($courriel !== '' && !courriel_valide($courriel)) { flash(t('Adresse courriel invalide.'), 'erreur'); rediriger('membres.php'); }
        if ($courriel !== '' && $dejaMembre($courriel)) { flash(t('%s a déjà un compte.', $courriel), 'erreur'); rediriger('membres.php'); }
        $inv = creer_invitation((int) $moi['id'], $role, $courriel);
        journaliser((int) $moi['id'], 'invitation_creee', libelle_role($role) . ($courriel ? " · $courriel" : ''));
        if ($courriel === '') {
            $_SESSION['dernier_lien'] = $inv['lien'];
            flash(t('Invitation créée. Copiez le lien ci-dessous et envoyez-le à la personne (valable %d jours).', JOURS_INVITATION));
        } elseif (envoyer_invitation($inv['id'], $courriel, $inv['lien'], $moi)) {
            flash(t('Invitation envoyée à %s (valable %d jours).', $courriel, JOURS_INVITATION));
        } else {
            $_SESSION['dernier_lien'] = $inv['lien'];
            flash(t('Invitation créée, mais le courriel n’a pas pu partir. Copiez le lien ci-dessous et envoyez-le vous-même.'), 'erreur');
        }
    } elseif ($action === 'relancer') {
        // Une invitation créée sans adresse peut en recevoir une au moment de la relance.
        $courriel = mb_strtolower(trim((string) ($_POST['courriel'] ?? '')));
        if (!courriel_valide($courriel)) { flash(t('Adresse courriel invalide.'), 'erreur'); rediriger('membres.php'); }
        if ($dejaMembre($courriel)) { flash(t('%s a déjà un compte.', $courriel), 'erreur'); rediriger('membres.php'); }
        $lien = renouveler_invitation($id, $courriel);
        if ($lien === null) { flash(t('Cette invitation a déjà été utilisée ou annulée.'), 'erreur'); rediriger('membres.php'); }
        journaliser((int) $moi['id'], 'invitation_relancee', $courriel);
        if (envoyer_invitation($id, $courriel, $lien, $moi)) {
            flash(t('Invitation renvoyée à %s avec un nouveau lien, valable %d jours. L’ancien lien ne marche plus.', $courriel, JOURS_INVITATION));
        } else {
            $_SESSION['dernier_lien'] = $lien;
            flash(t('Le courriel n’a pas pu partir. Copiez le nouveau lien ci-dessous et envoyez-le vous-même : l’ancien ne marche plus.'), 'erreur');
        }
    } elseif ($action === 'revoquer') {
        $pdo->prepare('DELETE FROM lexik_invitations WHERE id = ? AND utilisee_le IS NULL')->execute([$id]);
        flash(t('Invitation annulée.'));
    } elseif ($action === 'role') {
        $role = (string) ($_POST['role'] ?? '');
        if (!role_valide($role)) { flash(t('Rôle inconnu.'), 'erreur'); rediriger('membres.php'); }
        if ($role !== 'admin' && $autresAdmins($id) === 0) { flash(t('Il doit rester au moins un administrateur.'), 'erreur'); rediriger('membres.php'); }
        $pdo->prepare('UPDATE lexik_utilisateurs SET role = ? WHERE id = ?')->execute([$role, $id]);
        journaliser((int) $moi['id'], 'role_modifie', "membre $id → " . libelle_role($role));
        flash(t('Rôle modifié.'));
    } elseif ($action === 'desactiver' || $action === 'reactiver') {
        $actif = $action === 'reactiver' ? 1 : 0;
        if (!$actif && $autresAdmins($id) === 0) { flash(t('Il doit rester au moins un administrateur actif.'), 'erreur'); rediriger('membres.php'); }
        $pdo->prepare('UPDATE lexik_utilisateurs SET actif = ? WHERE id = ?')->execute([$actif, $id]);
        if (!$actif) $pdo->prepare('DELETE FROM lexik_jetons_connexion WHERE utilisateur_id = ?')->execute([$id]);
        journaliser((int) $moi['id'], $actif ? 'membre_reactive' : 'membre_desactive', "membre $id");
        flash($actif ? t('Membre réactivé.') : t('Membre désactivé : il ne peut plus se connecter. Sa progression est conservée.'));
    }
    rediriger('membres.php');
}

$membres = $pdo->query('SELECT id, nom, courriel, role, actif, derniere_connexion, cree_le FROM lexik_utilisateurs ORDER BY actif DESC, nom')->fetchAll();
$invitations = $pdo->query('SELECT i.id, i.courriel, i.role, i.expire_le, i.envoyee_le, i.expire_le <= NOW() AS expiree, u.nom AS par
                            FROM lexik_invitations i LEFT JOIN lexik_utilisateurs u ON u.id = i.cree_par
                            WHERE i.utilisee_le IS NULL ORDER BY i.cree_le DESC')->fetchAll();
$lien = $_SESSION['dernier_lien'] ?? null;
unset($_SESSION['dernier_lien']);

function choix_roles(string $actuel): string
{
    $html = '';
    foreach (ROLES as $cle => $r) $html .= '<option value="' . h($cle) . '"' . ($cle === $actuel ? ' selected' : '') . '>' . h(libelle_role($cle)) . '</option>';
    return $html;
}

entete(t('Membres et invitations'), 'membres');
?>
<h1><?= h(t('Membres et invitations')) ?></h1>

<?php if ($lien): ?>
  <div class="encadre">
    <label for="lien"><?= h(t('Lien d’invitation à envoyer (par courriel, texto…)')) ?></label>
    <input id="lien" class="champ-lien" type="text" readonly value="<?= h($lien) ?>" onclick="this.select()">
  </div>
<?php endif; ?>

<h2><?= h(t('Inviter un membre')) ?></h2>
<form method="post" class="formulaire-ligne">
  <?= champ_csrf() ?><input type="hidden" name="action" value="inviter">
  <label><?= h(t('Rôle')) ?> <select name="role"><?= choix_roles('apprenant') ?></select></label>
  <label><?= h(t('Courriel')) ?> <input type="email" name="courriel" maxlength="190" placeholder="<?= h(t('vide = lien à copier')) ?>"></label>
  <button><?= h(t('Inviter')) ?></button>
</form>
<p class="aide"><?= h(t('Avec une adresse, l’invitation part directement par courriel. Sans adresse, vous obtenez un lien à copier.')) ?> <?= h(t('Il n’y a pas d’inscription libre : seule une personne qui a reçu une invitation peut créer son compte.')) ?> <a href="roles.php"><?= h(t('Voir le détail des rôles')) ?></a>.</p>

<?php if ($invitations): ?>
<h2><?= h(t('Invitations en attente')) ?></h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Courriel')) ?></th><th><?= h(t('Rôle')) ?></th><th><?= h(t('Créée par')) ?></th><th><?= h(t('Dernier envoi')) ?></th><th><?= h(t('Expire le')) ?></th><th></th></tr></thead>
  <tbody>
  <?php foreach ($invitations as $i): ?>
    <tr>
      <td><form method="post" class="relance"><?= champ_csrf() ?><input type="hidden" name="action" value="relancer"><input type="hidden" name="id" value="<?= (int) $i['id'] ?>">
        <?php if ($i['courriel'] !== ''): ?><input type="hidden" name="courriel" value="<?= h($i['courriel']) ?>"><span><?= h($i['courriel']) ?></span>
        <?php else: ?><input type="email" name="courriel" required maxlength="190" aria-label="<?= h(t('Courriel')) ?>" placeholder="<?= h(t('adresse où envoyer')) ?>"><?php endif; ?>
        <button class="petit"><?= h($i['courriel'] !== '' ? t('Relancer') : t('Envoyer')) ?></button></form></td>
      <td><?= h(libelle_role($i['role'])) ?></td><td><?= h($i['par']) ?></td><td><?= date_fr($i['envoyee_le']) ?></td>
      <td><?= $i['expiree'] ? h(t('Expirée')) : date_fr($i['expire_le'], false) ?></td>
      <td><form method="post"><?= champ_csrf() ?><input type="hidden" name="action" value="revoquer"><input type="hidden" name="id" value="<?= (int) $i['id'] ?>"><button class="lien"><?= h(t('Annuler')) ?></button></form></td></tr>
  <?php endforeach; ?>
  </tbody>
</table></div>
<?php endif; ?>

<h2><?= h(t('Membres')) ?></h2>
<div class="table-defilante"><table class="tableau">
  <thead><tr><th><?= h(t('Nom')) ?></th><th><?= h(t('Courriel')) ?></th><th><?= h(t('Rôle')) ?></th><th><?= h(t('Dernière connexion')) ?></th><th></th></tr></thead>
  <tbody>
  <?php foreach ($membres as $u): ?>
    <tr class="<?= $u['actif'] ? '' : 'inactif' ?>">
      <td><?= h($u['nom']) ?><?= (int) $u['id'] === (int) $moi['id'] ? ' <small>(' . h(t('vous')) . ')</small>' : '' ?></td>
      <td><?= h($u['courriel']) ?></td>
      <td>
        <form method="post" class="en-ligne"><?= champ_csrf() ?><input type="hidden" name="action" value="role"><input type="hidden" name="id" value="<?= (int) $u['id'] ?>">
          <select name="role" aria-label="<?= h(t('Rôle de %s', $u['nom'])) ?>"><?= choix_roles($u['role']) ?></select> <button class="petit"><?= h(t('Changer')) ?></button>
        </form>
      </td>
      <td><?= date_fr($u['derniere_connexion']) ?></td>
      <td><?php if ((int) $u['id'] !== (int) $moi['id']): ?>
        <form method="post"><?= champ_csrf() ?><input type="hidden" name="id" value="<?= (int) $u['id'] ?>">
          <button class="lien" name="action" value="<?= $u['actif'] ? 'desactiver' : 'reactiver' ?>"><?= h($u['actif'] ? t('Désactiver') : t('Réactiver')) ?></button></form>
      <?php endif; ?></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table></div>
<?php pied();
