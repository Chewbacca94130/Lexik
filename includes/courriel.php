<?php
declare(strict_types=1);

// Envoi des courriels de Lexik avec la fonction mail() de l'hébergement (OVH : aucun mot de passe à configurer).
// Suivi des envois : espace client OVH → Hébergements → onglet « Script emails ».

require_once __DIR__ . '/securite.php';

/**
 * Adresse d'expéditeur : « courriel_expediteur » de config.php, sinon lexik@<domaine principal>.
 * SUPPOSITION : Lexik est sur un sous-domaine (lexik.exemple.com) d'un domaine rattaché au même hébergement.
 * OVH n'accepte que les domaines rattachés, et délivre mal les courriels envoyés au nom d'un sous-domaine.
 */
function courriel_expediteur(string $urlSite): string
{
    $adresse = trim((string) (config()['courriel_expediteur'] ?? ''));
    if ($adresse !== '') return $adresse;
    $parties = explode('.', (string) parse_url($urlSite, PHP_URL_HOST));
    return 'lexik@' . implode('.', array_slice($parties, -2));
}

/**
 * Envoie un courriel en deux formats (texte et HTML). true = accepté par le serveur d'envoi,
 * ce qui ne garantit pas qu'il arrive dans la boîte de réception.
 */
function envoyer_courriel(string $a, string $sujet, string $texte, string $html, string $de, string $repondreA = ''): bool
{
    if (!courriel_valide($a) || !courriel_valide($de)) {
        error_log('[courriel] adresse du destinataire ou de l’expéditeur invalide');
        return false;
    }
    $separateur = 'lexik-' . bin2hex(random_bytes(12));
    $entetes = [
        'From'         => "Lexik <$de>",
        'MIME-Version' => '1.0',
        'Content-Type' => "multipart/alternative; boundary=\"$separateur\"",
    ];
    if (courriel_valide($repondreA)) $entetes['Reply-To'] = $repondreA;

    $corps = '';
    foreach (['text/plain' => $texte, 'text/html' => $html] as $type => $contenu) {
        $corps .= "--$separateur\r\nContent-Type: $type; charset=UTF-8\r\nContent-Transfer-Encoding: base64\r\n\r\n"
            . chunk_split(base64_encode($contenu));
    }
    $corps .= "--$separateur--\r\n";

    try {
        return mail($a, mb_encode_mimeheader($sujet, 'UTF-8', 'B', "\r\n", 9), $corps, $entetes);
    } catch (Throwable $e) {
        error_log('[courriel] ' . $e->getMessage());
        return false;
    }
}
