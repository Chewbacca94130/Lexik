<?php
declare(strict_types=1);

// Connexion à la base MySQL et lecture de la configuration.

const FUSEAU_APP = 'America/Toronto';
date_default_timezone_set(FUSEAU_APP);

function config(): array
{
    static $config = null;
    if ($config === null) {
        $fichier = __DIR__ . '/config.php';
        if (!is_file($fichier)) {
            throw new RuntimeException('Fichier includes/config.php manquant (copiez config.exemple.php).');
        }
        $config = require $fichier;
    }
    return $config;
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $c = config();
        $pdo = new PDO(
            "mysql:host={$c['db_host']};dbname={$c['db_name']};charset=utf8mb4",
            $c['db_user'],
            $c['db_password'],
            [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]
        );
        // MySQL suit le même fuseau que PHP. S'il ne connaît pas les noms de fuseaux, on lui donne le décalage du moment.
        try {
            $pdo->exec("SET time_zone = '" . FUSEAU_APP . "'");
        } catch (PDOException $e) {
            $pdo->exec("SET time_zone = '" . date('P') . "'");
        }
    }
    return $pdo;
}

/** Réglage général (table lexik_parametres), avec une valeur par défaut. */
function parametre(string $cle, string $defaut = ''): string
{
    try {
        $st = db()->prepare('SELECT valeur FROM lexik_parametres WHERE cle = ?');
        $st->execute([$cle]);
        $v = $st->fetchColumn();
        return $v === false ? $defaut : (string) $v;
    } catch (PDOException $e) {
        return $defaut;
    }
}

function enregistrer_parametre(string $cle, string $valeur): void
{
    db()->prepare('INSERT INTO lexik_parametres (cle, valeur) VALUES (?, ?) ON DUPLICATE KEY UPDATE valeur = VALUES(valeur)')
        ->execute([$cle, $valeur]);
}
