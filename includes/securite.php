<?php
declare(strict_types=1);

// Outils de sécurité partagés par l'administration et l'API.

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/langue.php';

const TENTATIVES_MAX = 8;          // échecs de connexion permis…
const TENTATIVES_MINUTES = 15;     // … par adresse IP sur cette durée

/** Limite simple par IP : true si la limite est atteinte. */
function limite_atteinte(string $ip, int $max = TENTATIVES_MAX, int $minutes = TENTATIVES_MINUTES): bool
{
    $pdo = db();
    $pdo->prepare('DELETE FROM lexik_tentatives_connexion WHERE essai_le < NOW() - INTERVAL 1 DAY')->execute();
    $st = $pdo->prepare('SELECT COUNT(*) FROM lexik_tentatives_connexion WHERE ip = ? AND essai_le > NOW() - INTERVAL ' . (int) $minutes . ' MINUTE');
    $st->execute([$ip]);
    return (int) $st->fetchColumn() >= $max;
}

function noter_tentative(string $ip): void
{
    db()->prepare('INSERT INTO lexik_tentatives_connexion (ip) VALUES (?)')->execute([$ip]);
}

function ip_client(): string
{
    return substr((string) ($_SERVER['REMOTE_ADDR'] ?? ''), 0, 45);
}

function connexion_https(): bool
{
    return (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');
}

function courriel_valide(string $courriel): bool
{
    return mb_strlen($courriel) <= 190 && filter_var($courriel, FILTER_VALIDATE_EMAIL) !== false;
}

/** Règle commune des mots de passe : au moins 8 caractères. Renvoie un message d'erreur ou ''. */
function erreur_mot_de_passe(string $mdp): string
{
    if (mb_strlen($mdp) < 8) return t('Le mot de passe doit contenir au moins 8 caractères.');
    if (strlen($mdp) > 200) return t('Le mot de passe est trop long.');
    return '';
}
