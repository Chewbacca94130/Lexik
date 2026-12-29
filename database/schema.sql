-- Lexik : structure complète de la base, pour une NOUVELLE installation.
-- À exécuter une fois dans phpMyAdmin (onglet Importer), dans la base choisie pour Lexik.
-- Toutes les tables commencent par « lexik_ » : la base peut donc être partagée avec un autre site.
-- Ensuite, importer database/donnees_initiales.sql (le dictionnaire de départ).
-- Une base déjà installée se met à jour avec les fichiers migration_NNN_*.sql, jamais avec ce fichier.
--
-- Principe : le CONTENU (paquets, fiches, exemples) est commun à la famille ;
-- la PROGRESSION est propre à chaque membre (une ligne par membre et par fiche).

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Membres, rôles et accès
-- ---------------------------------------------------------------------------

-- role : admin (tout) | contributeur (apprend + ajoute du vocabulaire) | apprenant (apprend seulement).
-- Les droits de chaque rôle sont définis dans includes/roles.php.
CREATE TABLE IF NOT EXISTS lexik_utilisateurs (
  id                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom                  VARCHAR(80)  NOT NULL,
  courriel             VARCHAR(190) NOT NULL,
  mot_de_passe_hash    VARCHAR(255) NOT NULL,
  role                 VARCHAR(20)  NOT NULL DEFAULT 'apprenant',
  actif                TINYINT(1)   NOT NULL DEFAULT 1,
  nouvelles_par_jour   SMALLINT UNSIGNED NOT NULL DEFAULT 10,   -- nouvelles fiches proposées chaque jour
  objectif_quotidien   SMALLINT UNSIGNED NOT NULL DEFAULT 20,   -- réponses visées par jour
  accent               CHAR(2)      NOT NULL DEFAULT 'uk',      -- uk | us (prononciation)
  afficher_transparents TINYINT(1)  NOT NULL DEFAULT 0,         -- 1 = réviser aussi les fiches trop évidentes
  sens_revision        VARCHAR(10)  NOT NULL DEFAULT 'alterne', -- alterne | en-fr | fr-en (sens des questions, 0.63)
  taille_groupe        TINYINT UNSIGNED NOT NULL DEFAULT 3,     -- nouvelles fiches découvertes à la suite avant le QCM (0.63)
  derniere_connexion   DATETIME     NULL,
  cree_le              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_utilisateurs_courriel (courriel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Invitations : pas d'inscription libre, un lien à usage unique choisi par l'administrateur.
CREATE TABLE IF NOT EXISTS lexik_invitations (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  jeton_hash   CHAR(64)     NOT NULL,
  courriel     VARCHAR(190) NOT NULL DEFAULT '',           -- facultatif : adresse où l'invitation est envoyée
  role         VARCHAR(20)  NOT NULL DEFAULT 'apprenant',
  cree_par     INT UNSIGNED NOT NULL,
  expire_le    DATETIME     NOT NULL,
  envoyee_le   DATETIME     NULL,                          -- dernier envoi par courriel (0.64)
  utilisee_le  DATETIME     NULL,
  utilisee_par INT UNSIGNED NULL,
  cree_le      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_invitations_jeton (jeton_hash)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- « Rester connecté » : jetons hachés, 60 jours.
CREATE TABLE IF NOT EXISTS lexik_jetons_connexion (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  utilisateur_id  INT UNSIGNED NOT NULL,
  jeton_hash      CHAR(64)     NOT NULL,
  expire_le       DATETIME     NOT NULL,
  cree_le         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_jetons_hash (jeton_hash),
  KEY idx_jetons_utilisateur (utilisateur_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Limite de tentatives de connexion (par adresse IP).
CREATE TABLE IF NOT EXISTS lexik_tentatives_connexion (
  id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  ip       VARCHAR(45)  NOT NULL,
  essai_le DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tentatives (ip, essai_le)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Contenu : paquets, fiches, exemples, étiquettes
-- ---------------------------------------------------------------------------

-- proprietaire_id NULL = paquet commun à la famille.
CREATE TABLE IF NOT EXISTS lexik_paquets (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom              VARCHAR(100) NOT NULL,
  description      VARCHAR(500) NOT NULL DEFAULT '',
  proprietaire_id  INT UNSIGNED NULL,
  partage          TINYINT(1)   NOT NULL DEFAULT 1,       -- paquet personnel visible par la famille
  langue_source    CHAR(2)      NOT NULL DEFAULT 'en',
  langue_cible     CHAR(2)      NOT NULL DEFAULT 'fr',
  position         SMALLINT     NOT NULL DEFAULT 0,
  cree_le          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_paquets_proprietaire (proprietaire_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- type : mot | verbe_particule | collocation | idiome | proverbe | faux_ami
-- registre : familier | courant | soutenu | argot ; variante : uk | us | les_deux ; niveau : A2…C2
-- transparence : 0 à 100 (100 = identique dans les deux langues), NULL = pas encore calculée.
-- statut_transparence : auto (suivre le score) | masquee (validée trop évidente) | gardee (validée utile).
CREATE TABLE IF NOT EXISTS lexik_fiches (
  id                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  paquet_id            INT UNSIGNED NOT NULL,
  terme                VARCHAR(190) NOT NULL,                 -- en anglais
  traduction           VARCHAR(255) NOT NULL,                 -- en français ; plusieurs sens séparés par « / »
  type                 VARCHAR(20)  NOT NULL DEFAULT 'mot',
  sens_litteral        VARCHAR(255) NOT NULL DEFAULT '',      -- idiomes : traduction mot à mot
  sens_reel            VARCHAR(500) NOT NULL DEFAULT '',      -- idiomes : ce que ça veut vraiment dire
  equivalent           VARCHAR(255) NOT NULL DEFAULT '',      -- expression française équivalente
  registre             VARCHAR(10)  NOT NULL DEFAULT 'courant',
  variante             VARCHAR(10)  NOT NULL DEFAULT 'les_deux',
  niveau               CHAR(2)      NOT NULL DEFAULT '',
  phonetique           VARCHAR(120) NOT NULL DEFAULT '',
  notes                VARCHAR(1000) NOT NULL DEFAULT '',
  categorie            VARCHAR(60)  NOT NULL DEFAULT '',      -- sous-thème libre (ex. Finance, Avion)
  transparence         TINYINT UNSIGNED NULL,
  statut_transparence  VARCHAR(10)  NOT NULL DEFAULT 'auto',
  origine              VARCHAR(10)  NOT NULL DEFAULT 'manuelle', -- manuelle | import | ia
  actif                TINYINT(1)   NOT NULL DEFAULT 1,
  cree_par             INT UNSIGNED NULL,
  cree_le              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  modifie_le           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_fiches_paquet (paquet_id, actif),
  KEY idx_fiches_terme (terme)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS lexik_exemples (
  id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  fiche_id  INT UNSIGNED NOT NULL,
  phrase    VARCHAR(500) NOT NULL,                  -- en anglais
  traduction VARCHAR(500) NOT NULL DEFAULT '',      -- en français (vide tant que personne ne l'a saisie)
  position  TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_exemples_fiche (fiche_id, position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS lexik_etiquettes (
  id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom  VARCHAR(60)  NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_etiquettes_nom (nom)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS lexik_fiche_etiquettes (
  fiche_id     INT UNSIGNED NOT NULL,
  etiquette_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (fiche_id, etiquette_id),
  KEY idx_fe_etiquette (etiquette_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Progression (propre à chaque membre) — utilisée à partir du lot 3
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS lexik_utilisateur_paquets (
  utilisateur_id INT UNSIGNED NOT NULL,
  paquet_id      INT UNSIGNED NOT NULL,
  ajoute_le      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (utilisateur_id, paquet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- etat : nouvelle | apprentissage | revision | reapprentissage | connue (« Je connais déjà ») | suspendue
-- stabilite / difficulte : paramètres de mémorisation de l'algorithme de révision espacée (FSRS).
CREATE TABLE IF NOT EXISTS lexik_progression (
  utilisateur_id  INT UNSIGNED NOT NULL,
  fiche_id        INT UNSIGNED NOT NULL,
  etat            VARCHAR(16)  NOT NULL DEFAULT 'nouvelle',
  prochaine_le    DATETIME     NULL,
  stabilite       DECIMAL(10,4) NOT NULL DEFAULT 0,
  difficulte      DECIMAL(6,4)  NOT NULL DEFAULT 0,
  repetitions     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  oublis          SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  derniere_le     DATETIME     NULL,
  note_perso      VARCHAR(500) NOT NULL DEFAULT '',
  PRIMARY KEY (utilisateur_id, fiche_id),
  KEY idx_progression_echeance (utilisateur_id, etat, prochaine_le)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Une ligne par réponse donnée. note : 1 À revoir, 2 Difficile, 3 Bien, 4 Facile.
CREATE TABLE IF NOT EXISTS lexik_revisions (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  utilisateur_id  INT UNSIGNED NOT NULL,
  fiche_id        INT UNSIGNED NOT NULL,
  exercice        VARCHAR(20)  NOT NULL,        -- decouverte | qcm | saisie | trous | dictee | idiome
  sens            CHAR(5)      NOT NULL DEFAULT 'en-fr',
  note            TINYINT UNSIGNED NOT NULL,
  juste           TINYINT(1)   NOT NULL,
  reponse         VARCHAR(255) NOT NULL DEFAULT '',
  duree_ms        INT UNSIGNED NOT NULL DEFAULT 0,
  cree_le         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_revisions_utilisateur (utilisateur_id, cree_le),
  KEY idx_revisions_fiche (fiche_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Statistiques d'utilisation, IA, réglages
-- ---------------------------------------------------------------------------

-- Journal d'utilisation (section Statistiques de l'administration).
-- type : connexion | connexion_echec | deconnexion | page | invitation_creee | inscription | fiche_creee | fiche_modifiee | transparence | role_modifie …
CREATE TABLE IF NOT EXISTS lexik_activite (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  utilisateur_id  INT UNSIGNED NULL,
  type            VARCHAR(30)  NOT NULL,
  cible           VARCHAR(120) NOT NULL DEFAULT '',
  appareil        VARCHAR(12)  NOT NULL DEFAULT '',   -- mobile | tablette | ordinateur
  cree_le         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_activite_type (type, cree_le),
  KEY idx_activite_utilisateur (utilisateur_id, cree_le)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Consommation de l'aide IA (lot 5) : sert à afficher le coût et à appliquer un plafond mensuel.
CREATE TABLE IF NOT EXISTS lexik_ia_consommation (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  utilisateur_id   INT UNSIGNED NOT NULL,
  usage_type       VARCHAR(20)  NOT NULL,            -- suggestion | lot
  modele           VARCHAR(60)  NOT NULL,
  jetons_entree    INT UNSIGNED NOT NULL DEFAULT 0,
  jetons_sortie    INT UNSIGNED NOT NULL DEFAULT 0,
  cout_estime_usd  DECIMAL(10,5) NOT NULL DEFAULT 0,
  cree_le          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ia_date (cree_le)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Réglages généraux modifiables dans l'administration (clé → valeur).
CREATE TABLE IF NOT EXISTS lexik_parametres (
  cle    VARCHAR(60)  NOT NULL,
  valeur TEXT         NOT NULL,
  PRIMARY KEY (cle)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO lexik_parametres (cle, valeur) VALUES
  ('seuil_transparence', '80'),
  ('version_base', '001');
