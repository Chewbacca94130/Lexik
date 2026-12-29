-- Lexik 0.64 : date du dernier envoi par courriel de chaque invitation.
-- À exécuter UNE fois dans phpMyAdmin (onglet Importer ou SQL), AVANT de téléverser le code de la version 0.64.
-- Ne touche qu'à la table lexik_invitations. Peut être relancé sans danger (une colonne déjà là est sautée).
--   envoyee_le : dernier envoi réussi (création ou relance) ; NULL = jamais envoyée par Lexik (lien copié à la main)

SET NAMES utf8mb4;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'lexik_invitations' AND COLUMN_NAME = 'envoyee_le');
SET @sql = IF(@existe = 0,
  'ALTER TABLE lexik_invitations ADD COLUMN envoyee_le DATETIME NULL AFTER expire_le',
  'DO 0');
PREPARE requete FROM @sql; EXECUTE requete; DEALLOCATE PREPARE requete;
