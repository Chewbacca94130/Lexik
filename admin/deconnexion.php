<?php
declare(strict_types=1);
require __DIR__ . '/_init.php';
verifier_csrf();
$m = membre_connecte();
if ($m) journaliser((int) $m['id'], 'deconnexion');
fermer_session();
rediriger('../');
