<?php
declare(strict_types=1);

// Connexion, déconnexion, inscription par invitation et installation (premier administrateur).
//   GET  ?action=etat                      → membre connecté (ou null), jeton CSRF, installation à faire ?
//   GET  ?action=invitation&jeton=…        → invitation valable ? (courriel prérempli, rôle)
//   POST action=connexion|deconnexion|inscription|installation

require __DIR__ . '/_boot.php';
require_once __DIR__ . '/../includes/invitations.php';

demarrer_session();
$action = (string) ($_GET['action'] ?? '');

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if ($action === 'etat') {
        $m = membre_connecte();
        repondre([
            'membre' => $m ? profil_public($m) : null,
            'csrf' => jeton_csrf(),
            'installation' => nombre_membres() === 0,
            'version' => VERSION_APP,
            'langue' => langue_courante(),
        ]);
    }
    if ($action === 'invitation') {
        $inv = invitation_valide((string) ($_GET['jeton'] ?? ''));
        if (!$inv) erreur(t('Cette invitation n’est plus valable. Demandez-en une nouvelle.'), 404);
        repondre(['courriel' => $inv['courriel'], 'role' => $inv['role'], 'role_libelle' => libelle_role($inv['role'])]);
    }
    erreur(t('Action inconnue.'), 404);
}

$d = donnees_requete();
exiger_post_csrf($d);
$action = (string) ($d['action'] ?? '');
$pdo = db();

/** Vérifie nom, courriel et mot de passe d'un nouveau compte ; renvoie [nom, courriel, hash]. */
function champs_nouveau_compte(array $d): array
{
    $nom = trim((string) ($d['nom'] ?? ''));
    $courriel = mb_strtolower(trim((string) ($d['courriel'] ?? '')));
    $mdp = (string) ($d['mot_de_passe'] ?? '');
    if ($nom === '' || mb_strlen($nom) > 80) erreur(t('Indiquez votre prénom (80 caractères au plus).'));
    if (!courriel_valide($courriel)) erreur(t('Adresse courriel invalide.'));
    if (($e = erreur_mot_de_passe($mdp)) !== '') erreur($e);
    $st = db()->prepare('SELECT 1 FROM lexik_utilisateurs WHERE courriel = ?');
    $st->execute([$courriel]);
    if ($st->fetchColumn()) erreur(t('Un compte existe déjà avec cette adresse.'));
    return [$nom, $courriel, password_hash($mdp, PASSWORD_DEFAULT)];
}

switch ($action) {
    case 'connexion':
        $ip = ip_client();
        if (limite_atteinte($ip)) erreur(t('Trop de tentatives. Réessayez dans 15 minutes.'), 429);
        $courriel = mb_strtolower(trim((string) ($d['courriel'] ?? '')));
        $st = $pdo->prepare('SELECT id, mot_de_passe_hash, actif FROM lexik_utilisateurs WHERE courriel = ?');
        $st->execute([$courriel]);
        $u = $st->fetch();
        if (!$u || !password_verify((string) ($d['mot_de_passe'] ?? ''), $u['mot_de_passe_hash'])) {
            noter_tentative($ip);
            journaliser($u ? (int) $u['id'] : null, 'connexion_echec', $courriel);
            erreur(t('Courriel ou mot de passe incorrect.'), 401);
        }
        if ((int) $u['actif'] !== 1) erreur(t('Ce compte a été désactivé. Parlez-en à l’administrateur.'), 403);
        if (password_needs_rehash($u['mot_de_passe_hash'], PASSWORD_DEFAULT)) {
            $pdo->prepare('UPDATE lexik_utilisateurs SET mot_de_passe_hash = ? WHERE id = ?')
                ->execute([password_hash((string) $d['mot_de_passe'], PASSWORD_DEFAULT), $u['id']]);
        }
        ouvrir_session((int) $u['id'], !empty($d['souvenir']));
        journaliser((int) $u['id'], 'connexion');
        break;

    case 'deconnexion':
        $m = membre_connecte();
        if ($m) journaliser((int) $m['id'], 'deconnexion');
        fermer_session();
        repondre(['ok' => true, 'csrf' => jeton_csrf()]);

    case 'inscription':
        $inv = invitation_valide((string) ($d['jeton'] ?? ''));
        if (!$inv) erreur(t('Cette invitation n’est plus valable. Demandez-en une nouvelle.'), 404);
        [$nom, $courriel, $hash] = champs_nouveau_compte($d);
        $pdo->beginTransaction();
        $pdo->prepare('INSERT INTO lexik_utilisateurs (nom, courriel, mot_de_passe_hash, role) VALUES (?, ?, ?, ?)')
            ->execute([$nom, $courriel, $hash, $inv['role']]);
        $id = (int) $pdo->lastInsertId();
        $pdo->prepare('UPDATE lexik_invitations SET utilisee_le = NOW(), utilisee_par = ? WHERE id = ? AND utilisee_le IS NULL')
            ->execute([$id, $inv['id']]);
        $pdo->commit();
        ouvrir_session($id, true);
        journaliser($id, 'inscription', libelle_role($inv['role']));
        break;

    case 'installation':
        // Seulement tant qu'aucun membre n'existe : la première personne devient administrateur.
        if (nombre_membres() > 0) erreur(t('L’installation est déjà faite.'), 409);
        [$nom, $courriel, $hash] = champs_nouveau_compte($d);
        $pdo->prepare("INSERT INTO lexik_utilisateurs (nom, courriel, mot_de_passe_hash, role) VALUES (?, ?, ?, 'admin')")
            ->execute([$nom, $courriel, $hash]);
        $id = (int) $pdo->lastInsertId();
        ouvrir_session($id, true);
        journaliser($id, 'inscription', 'Administrateur (installation)');
        break;

    default:
        erreur(t('Action inconnue.'), 404);
}

$m = membre_connecte();
repondre(['membre' => $m ? profil_public($m) : null, 'csrf' => jeton_csrf()]);
