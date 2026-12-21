-- Lexik 0.63 : deux nouveaux réglages personnels pour les révisions.
-- À exécuter UNE fois dans phpMyAdmin (onglet Importer ou SQL), AVANT de téléverser le code de la version 0.63.
-- Ne touche qu'à la table lexik_utilisateurs. Peut être relancé sans danger (une colonne déjà là est sautée).
--   sens_revision : alterne (anglais → français et français → anglais, par défaut) | en-fr | fr-en
--   taille_groupe : nombre de nouvelles fiches découvertes à la suite avant d'être interrogé dessus (3 par défaut)

SET NAMES utf8mb4;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'lexik_utilisateurs' AND COLUMN_NAME = 'sens_revision');
SET @sql = IF(@existe = 0,
  "ALTER TABLE lexik_utilisateurs ADD COLUMN sens_revision VARCHAR(10) NOT NULL DEFAULT 'alterne' AFTER afficher_transparents",
  'DO 0');
PREPARE requete FROM @sql; EXECUTE requete; DEALLOCATE PREPARE requete;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'lexik_utilisateurs' AND COLUMN_NAME = 'taille_groupe');
SET @sql = IF(@existe = 0,
  'ALTER TABLE lexik_utilisateurs ADD COLUMN taille_groupe TINYINT UNSIGNED NOT NULL DEFAULT 3 AFTER sens_revision',
  'DO 0');
PREPARE requete FROM @sql; EXECUTE requete; DEALLOCATE PREPARE requete;
