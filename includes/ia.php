<?php
declare(strict_types=1);

// Aide de l'IA (API Claude d'Anthropic) : proposer le contenu d'une fiche à partir d'un mot ou d'une expression.
//
// - Appel fait uniquement depuis le serveur : la clé reste dans includes/config.php (« cle_api_claude »),
//   jamais envoyée au navigateur. Sans clé, l'aide est désactivée et le bouton n'apparaît pas.
// - Appel HTTP direct (extension curl de PHP) plutôt que la bibliothèque officielle : l'hébergement mutualisé
//   se met à jour par simple envoi de fichiers, sans Composer.
// - Chaque appel est enregistré dans lexik_ia_consommation (jetons et coût estimé) ; un plafond mensuel en dollars
//   bloque les appels une fois atteint.

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/langue.php';

const IA_VERSION_API = '2026-10-21';

// Modèles proposés dans l'administration, avec leur prix en dollars US par million de jetons (entrée, sortie).
// SUPPOSITION : Claude Opus 5.5 par défaut (le plus capable) ; Sonnet 5.5 et Haiku 5.5 coûtent moins cher.
const IA_MODELES = [
    'claude-opus-5-5'   => ['libelle' => 'Claude Opus 5.5 (le plus précis)', 'entree' => 4.00, 'sortie' => 20.00, 'repli' => true],
    'claude-sonnet-5-5' => ['libelle' => 'Claude Sonnet 5.5 (équilibré)', 'entree' => 2.00, 'sortie' => 10.00, 'repli' => true],
    'claude-haiku-5-5'  => ['libelle' => 'Claude Haiku 5.5 (le moins cher)', 'entree' => 0.10, 'sortie' => 0.50, 'repli' => false],
];
const IA_MODELE_DEFAUT = 'claude-opus-5-5';
// SUPPOSITION : plafond de 2 $ par mois par défaut, et 50 suggestions par membre et par jour.
const IA_PLAFOND_DEFAUT = '2';
const IA_MAX_PAR_JOUR = 50;

function ia_cle(): string
{
    try {
        return trim((string) (config()['cle_api_claude'] ?? ''));
    } catch (Throwable $e) {
        return '';
    }
}

function ia_modele(): string
{
    $m = parametre('ia_modele', IA_MODELE_DEFAUT);
    return isset(IA_MODELES[$m]) ? $m : IA_MODELE_DEFAUT;
}

function ia_plafond(): float
{
    return max(0.0, (float) str_replace(',', '.', parametre('ia_plafond_usd', IA_PLAFOND_DEFAUT)));
}

/** L'aide est utilisable : une clé est configurée et l'administrateur ne l'a pas désactivée. */
function ia_active(): bool
{
    return ia_cle() !== '' && parametre('ia_active', '1') === '1';
}

function ia_depense_du_mois(): float
{
    $v = db()->query("SELECT COALESCE(SUM(cout_estime_usd), 0) FROM lexik_ia_consommation WHERE cree_le >= DATE_FORMAT(NOW(), '%Y-%m-01')")->fetchColumn();
    return (float) $v;
}

function ia_appels_du_jour(int $idMembre): int
{
    $st = db()->prepare('SELECT COUNT(*) FROM lexik_ia_consommation WHERE utilisateur_id = ? AND cree_le >= CURDATE()');
    $st->execute([$idMembre]);
    return (int) $st->fetchColumn();
}

function ia_cout(string $modele, int $entree, int $sortie): float
{
    $p = IA_MODELES[$modele] ?? IA_MODELES[IA_MODELE_DEFAUT];
    return ($entree * $p['entree'] + $sortie * $p['sortie']) / 1_000_000;
}

/** Schéma de la réponse attendue (sortie structurée) : les mêmes champs que le formulaire de fiche. */
function ia_schema_fiche(): array
{
    $texte = ['type' => 'string'];
    return [
        'type' => 'object',
        'additionalProperties' => false,
        'required' => ['terme', 'traduction', 'type', 'sens_litteral', 'sens_reel', 'equivalent', 'registre', 'variante', 'niveau', 'phonetique', 'notes', 'exemples'],
        'properties' => [
            'terme' => $texte,
            'traduction' => $texte,
            'type' => ['type' => 'string', 'enum' => ['mot', 'verbe_particule', 'collocation', 'idiome', 'proverbe', 'faux_ami']],
            'sens_litteral' => $texte,
            'sens_reel' => $texte,
            'equivalent' => $texte,
            'registre' => ['type' => 'string', 'enum' => ['familier', 'courant', 'soutenu', 'argot']],
            'variante' => ['type' => 'string', 'enum' => ['les_deux', 'uk', 'us']],
            'niveau' => ['type' => 'string', 'enum' => ['', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2']],
            'phonetique' => $texte,
            'notes' => $texte,
            'exemples' => [
                'type' => 'array',
                'items' => [
                    'type' => 'object',
                    'additionalProperties' => false,
                    'required' => ['phrase', 'traduction'],
                    'properties' => ['phrase' => $texte, 'traduction' => $texte],
                ],
            ],
        ],
    ];
}

const IA_CONSIGNE = <<<'TXT'
Tu aides une famille francophone (Québec et France) à apprendre l'anglais. On te donne un mot ou une expression en anglais
(parfois avec une traduction déjà saisie). Remplis une fiche de vocabulaire, en français :
- terme : le mot ou l'expression en anglais, orthographe corrigée si besoin (verbe à l'infinitif avec « to »).
- traduction : la ou les traductions françaises les plus courantes, plusieurs sens séparés par « / » (trois au plus).
- type : mot, verbe_particule (phrasal verb), collocation, idiome, proverbe ou faux_ami (le mot ressemble au français mais veut dire autre chose).
- sens_litteral : pour une expression imagée, la traduction mot à mot ; sinon vide.
- sens_reel : pour une expression imagée, ce qu'elle veut vraiment dire, en une phrase ; sinon vide.
- equivalent : l'expression française équivalente s'il y en a une ; sinon vide.
- registre, variante (les_deux, uk, us) et niveau CECR (A1 à C2).
- phonetique : la transcription API entre barres obliques, accent britannique.
- notes : un piège à éviter ou une nuance utile, en une phrase ; sinon vide.
- exemples : exactement 2 phrases naturelles et courantes en anglais, chacune avec sa traduction française.
Si une traduction est fournie, garde-la sauf erreur manifeste.
TXT;

/**
 * Demande à Claude de remplir une fiche. Renvoie [fiche (tableau) ou null, message d'erreur ou ''].
 */
function ia_suggerer_fiche(int $idMembre, string $terme, string $traduction = ''): array
{
    $cle = ia_cle();
    if ($cle === '' || !ia_active()) return [null, t('L’aide de l’IA n’est pas activée.')];
    if (!function_exists('curl_init')) return [null, t('L’extension curl de PHP est absente du serveur.')];
    if (ia_depense_du_mois() >= ia_plafond()) return [null, t('Le plafond mensuel de l’aide de l’IA est atteint. L’administrateur peut le relever.')];
    if (ia_appels_du_jour($idMembre) >= IA_MAX_PAR_JOUR) return [null, t('Vous avez atteint la limite de %d suggestions par jour.', IA_MAX_PAR_JOUR)];

    $modele = ia_modele();
    $demande = "Mot ou expression : $terme" . ($traduction !== '' ? "\nTraduction déjà saisie : $traduction" : '');
    $corps = [
        'model' => $modele,
        'max_tokens' => 4000,
        'system' => IA_CONSIGNE,
        'messages' => [['role' => 'user', 'content' => $demande]],
        // Tâche simple : peu de réflexion, donc moins de jetons facturés.
        'output_config' => ['effort' => 'low', 'format' => ['type' => 'json_schema', 'schema' => ia_schema_fiche()]],
    ];
    $entetes = [
        'Content-Type: application/json',
        'x-api-key: ' . $cle,
        'anthropic-version: ' . IA_VERSION_API,
    ];
    if (IA_MODELES[$modele]['repli']) {
        // Si le modèle refuse par prudence, l'API réessaie elle-même avec un autre modèle adapté.
        $corps['fallbacks'] = 'default';
        $entetes[] = 'anthropic-beta: server-side-fallback-2026-07-01';
    }

    $ch = curl_init('https://api.anthropic.com/v1/messages');
    curl_setopt_array($ch, [
        CURLOPT_POST => true,
        CURLOPT_POSTFIELDS => json_encode($corps, JSON_UNESCAPED_UNICODE),
        CURLOPT_HTTPHEADER => $entetes,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 90,
        CURLOPT_CONNECTTIMEOUT => 10,
    ]);
    $brut = curl_exec($ch);
    $statut = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $erreurReseau = curl_error($ch);
    curl_close($ch);

    if ($brut === false) {
        error_log('[ia] ' . $erreurReseau);
        return [null, t('Impossible de joindre le service d’IA. Réessayez dans un instant.')];
    }
    $rep = json_decode((string) $brut, true);
    if ($statut !== 200 || !is_array($rep)) {
        error_log('[ia] HTTP ' . $statut . ' ' . mb_substr((string) $brut, 0, 500));
        if ($statut === 401) return [null, t('La clé de l’API Claude est refusée. Vérifiez includes/config.php.')];
        if ($statut === 429 || $statut === 529) return [null, t('Le service d’IA est très demandé. Réessayez dans une minute.')];
        return [null, t('Le service d’IA a renvoyé une erreur. Réessayez plus tard.')];
    }

    // Consommation enregistrée même si la réponse est inutilisable : elle est facturée.
    $entree = (int) ($rep['usage']['input_tokens'] ?? 0);
    $sortie = (int) ($rep['usage']['output_tokens'] ?? 0);
    $modeleUtilise = (string) ($rep['model'] ?? $modele);
    db()->prepare('INSERT INTO lexik_ia_consommation (utilisateur_id, usage_type, modele, jetons_entree, jetons_sortie, cout_estime_usd) VALUES (?, ?, ?, ?, ?, ?)')
        ->execute([$idMembre, 'suggestion', mb_substr($modeleUtilise, 0, 60), $entree, $sortie, ia_cout(isset(IA_MODELES[$modeleUtilise]) ? $modeleUtilise : $modele, $entree, $sortie)]);

    $arret = (string) ($rep['stop_reason'] ?? '');
    if ($arret === 'refusal') return [null, t('L’IA a refusé de traiter ce mot.')];
    if ($arret === 'max_tokens') return [null, t('La réponse de l’IA était incomplète. Réessayez.')];
    $texte = '';
    foreach ((array) ($rep['content'] ?? []) as $bloc) {
        if (($bloc['type'] ?? '') === 'text') $texte .= (string) $bloc['text'];
    }
    $fiche = json_decode($texte, true);
    if (!is_array($fiche) || !isset($fiche['traduction'])) {
        error_log('[ia] réponse illisible : ' . mb_substr($texte, 0, 300));
        return [null, t('La réponse de l’IA est illisible. Réessayez.')];
    }
    return [$fiche, ''];
}
