-- Lexik 0.43 : 12 grands thèmes à la place des 122 paquets communs.
-- À exécuter UNE fois dans phpMyAdmin (onglet Importer), APRÈS migration_002 et AVANT de téléverser le code de la version 0.43.
-- Données seulement : aucune table n'est modifiée. Ne touche qu'aux tables lexik_.
--
-- Pour chaque thème : le créer, y déplacer les fiches des anciens paquets, reprendre le choix « J'étudie » de chaque membre,
-- puis supprimer les anciens paquets devenus vides.
-- - Les fiches gardent leur identifiant : la progression et l'historique de chacun ne bougent pas.
-- - Le nom de l'ancien paquet du livre devient le sous-thème de ses fiches (colonne « categorie »).
--   Une catégorie modifiée à la main, et celles du dictionnaire de départ, sont gardées.
-- - Les paquets personnels, et les paquets communs créés ou renommés par la famille, ne sont pas touchés.
-- - Peut être relancé sans danger : un thème dont les anciens paquets n'existent plus est sauté.

SET NAMES utf8mb4;

-- 1. Expressions et idiomes (1 ancien paquet)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Expressions et idiomes', 'Idiomes, proverbes et tournures de tous les jours.', NULL, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Expressions et idiomes')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Expressions'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Expressions et idiomes');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Expressions');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Expressions');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Expressions');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Expressions');
COMMIT;

-- 2. Vie quotidienne (1 ancien paquet)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Vie quotidienne', 'La maison, les achats, les relations et les petites choses de tous les jours.', NULL, 2 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Vie quotidienne')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Quotidien'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Vie quotidienne');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Quotidien');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Quotidien');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Quotidien');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Quotidien');
COMMIT;

-- 3. Cuisine et alimentation (1 ancien paquet)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Cuisine et alimentation', 'Cuisiner, manger, aller au restaurant.', NULL, 3 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Cuisine et alimentation')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Nourriture'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Cuisine et alimentation');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Nourriture');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Nourriture');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Nourriture');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Nourriture');
COMMIT;

-- 4. Voyages et transports (7 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Voyages et transports', 'Partir en voyage, prendre l’avion, circuler en ville et sur la route.', NULL, 4 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Voyages et transports')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Voyage', 'La circulation urbaine', 'La voiture', 'Les transports urbains', 'La sécurité routière', 'Le transport aérien', 
    'Voyages et tourisme'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Voyages et transports');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Voyage', 'La circulation urbaine', 'La voiture', 'Les transports urbains', 'La sécurité routière', 'Le transport aérien', 
    'Voyages et tourisme');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Voyage', 'La circulation urbaine', 'La voiture', 'Les transports urbains', 'La sécurité routière', 'Le transport aérien', 
    'Voyages et tourisme');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Voyage', 'La circulation urbaine', 'La voiture', 'Les transports urbains', 'La sécurité routière', 'Le transport aérien', 
    'Voyages et tourisme');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Voyage', 'La circulation urbaine', 'La voiture', 'Les transports urbains', 'La sécurité routière', 'Le transport aérien', 
    'Voyages et tourisme');
COMMIT;

-- 5. Société et famille (25 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Société et famille', 'La population, la famille, l’éducation, la ville et la vie en société.', NULL, 5 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Société et famille')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('La population mondiale', 'La pauvreté', 'Les inégalités dans le monde', 'La famine', 'Les sans-abri', 
    'L’immigration', 'Le racisme', 'La maltraitance des enfants', 'La maltraitance des femmes', 'L’égalité des sexes', 
    'L’avortement', 'Les femmes au foyer', 'Les femmes et le travail', 'La famille', 'La dénatalité', 'Les jeunes aujourd’hui', 
    'La ville', 'La vie urbaine', 'L’euthanasie', 'La recherche du bonheur', 'L’ère de la vitesse', 'L’importance de l’anglais', 
    'L’éducation (1)', 'L’éducation (2)', 'La religion'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Société et famille');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La population mondiale', 'La pauvreté', 'Les inégalités dans le monde', 'La famine', 'Les sans-abri', 
    'L’immigration', 'Le racisme', 'La maltraitance des enfants', 'La maltraitance des femmes', 'L’égalité des sexes', 
    'L’avortement', 'Les femmes au foyer', 'Les femmes et le travail', 'La famille', 'La dénatalité', 'Les jeunes aujourd’hui', 
    'La ville', 'La vie urbaine', 'L’euthanasie', 'La recherche du bonheur', 'L’ère de la vitesse', 'L’importance de l’anglais', 
    'L’éducation (1)', 'L’éducation (2)', 'La religion');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La population mondiale', 'La pauvreté', 'Les inégalités dans le monde', 'La famine', 'Les sans-abri', 
    'L’immigration', 'Le racisme', 'La maltraitance des enfants', 'La maltraitance des femmes', 'L’égalité des sexes', 
    'L’avortement', 'Les femmes au foyer', 'Les femmes et le travail', 'La famille', 'La dénatalité', 'Les jeunes aujourd’hui', 
    'La ville', 'La vie urbaine', 'L’euthanasie', 'La recherche du bonheur', 'L’ère de la vitesse', 'L’importance de l’anglais', 
    'L’éducation (1)', 'L’éducation (2)', 'La religion');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La population mondiale', 'La pauvreté', 'Les inégalités dans le monde', 'La famine', 'Les sans-abri', 
    'L’immigration', 'Le racisme', 'La maltraitance des enfants', 'La maltraitance des femmes', 'L’égalité des sexes', 
    'L’avortement', 'Les femmes au foyer', 'Les femmes et le travail', 'La famille', 'La dénatalité', 'Les jeunes aujourd’hui', 
    'La ville', 'La vie urbaine', 'L’euthanasie', 'La recherche du bonheur', 'L’ère de la vitesse', 'L’importance de l’anglais', 
    'L’éducation (1)', 'L’éducation (2)', 'La religion');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La population mondiale', 'La pauvreté', 'Les inégalités dans le monde', 'La famine', 'Les sans-abri', 
    'L’immigration', 'Le racisme', 'La maltraitance des enfants', 'La maltraitance des femmes', 'L’égalité des sexes', 
    'L’avortement', 'Les femmes au foyer', 'Les femmes et le travail', 'La famille', 'La dénatalité', 'Les jeunes aujourd’hui', 
    'La ville', 'La vie urbaine', 'L’euthanasie', 'La recherche du bonheur', 'L’ère de la vitesse', 'L’importance de l’anglais', 
    'L’éducation (1)', 'L’éducation (2)', 'La religion');
COMMIT;

-- 6. Politique, justice et droits (9 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Politique, justice et droits', 'La vie politique, la justice, la criminalité et les droits de chacun.', NULL, 6 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Politique, justice et droits')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Le terrorisme', 'La lutte contre le terrorisme', 'Délinquance et criminalité', 'La peine de mort', 'Les droits de l’homme', 
    'Les droits des animaux', 'L’atteinte à la vie privée', 'La justice', 'Les systèmes politiques, la vie politique'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Politique, justice et droits');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Le terrorisme', 'La lutte contre le terrorisme', 'Délinquance et criminalité', 'La peine de mort', 'Les droits de l’homme', 
    'Les droits des animaux', 'L’atteinte à la vie privée', 'La justice', 'Les systèmes politiques, la vie politique');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Le terrorisme', 'La lutte contre le terrorisme', 'Délinquance et criminalité', 'La peine de mort', 'Les droits de l’homme', 
    'Les droits des animaux', 'L’atteinte à la vie privée', 'La justice', 'Les systèmes politiques, la vie politique');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Le terrorisme', 'La lutte contre le terrorisme', 'Délinquance et criminalité', 'La peine de mort', 'Les droits de l’homme', 
    'Les droits des animaux', 'L’atteinte à la vie privée', 'La justice', 'Les systèmes politiques, la vie politique');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Le terrorisme', 'La lutte contre le terrorisme', 'Délinquance et criminalité', 'La peine de mort', 'Les droits de l’homme', 
    'Les droits des animaux', 'L’atteinte à la vie privée', 'La justice', 'Les systèmes politiques, la vie politique');
COMMIT;

-- 7. Environnement (16 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Environnement', 'Le climat, la nature, l’énergie et le recyclage.', NULL, 7 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Environnement')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('L’état de la planète', 'La prise de conscience écologique', 'Le réchauffement de la planète', 'Les océans en danger', 
    'La crise de l’eau', 'Les espèces en danger', 'Les forêts en danger', 'Les catastrophes climatiques', 'L’invasion du plastique', 
    'La société de gaspillage', 'Le gaspillage alimentaire', 'Le recyclage', 'Les énergies fossiles', 'La pollution de l’air', 
    'Les énergies renouvelables', 'L’énergie nucléaire'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Environnement');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('L’état de la planète', 'La prise de conscience écologique', 'Le réchauffement de la planète', 'Les océans en danger', 
    'La crise de l’eau', 'Les espèces en danger', 'Les forêts en danger', 'Les catastrophes climatiques', 'L’invasion du plastique', 
    'La société de gaspillage', 'Le gaspillage alimentaire', 'Le recyclage', 'Les énergies fossiles', 'La pollution de l’air', 
    'Les énergies renouvelables', 'L’énergie nucléaire');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('L’état de la planète', 'La prise de conscience écologique', 'Le réchauffement de la planète', 'Les océans en danger', 
    'La crise de l’eau', 'Les espèces en danger', 'Les forêts en danger', 'Les catastrophes climatiques', 'L’invasion du plastique', 
    'La société de gaspillage', 'Le gaspillage alimentaire', 'Le recyclage', 'Les énergies fossiles', 'La pollution de l’air', 
    'Les énergies renouvelables', 'L’énergie nucléaire');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('L’état de la planète', 'La prise de conscience écologique', 'Le réchauffement de la planète', 'Les océans en danger', 
    'La crise de l’eau', 'Les espèces en danger', 'Les forêts en danger', 'Les catastrophes climatiques', 'L’invasion du plastique', 
    'La société de gaspillage', 'Le gaspillage alimentaire', 'Le recyclage', 'Les énergies fossiles', 'La pollution de l’air', 
    'Les énergies renouvelables', 'L’énergie nucléaire');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('L’état de la planète', 'La prise de conscience écologique', 'Le réchauffement de la planète', 'Les océans en danger', 
    'La crise de l’eau', 'Les espèces en danger', 'Les forêts en danger', 'Les catastrophes climatiques', 'L’invasion du plastique', 
    'La société de gaspillage', 'Le gaspillage alimentaire', 'Le recyclage', 'Les énergies fossiles', 'La pollution de l’air', 
    'Les énergies renouvelables', 'L’énergie nucléaire');
COMMIT;

-- 8. Économie, travail et affaires (21 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Économie, travail et affaires', 'L’entreprise, l’emploi, l’argent et le commerce.', NULL, 8 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Économie, travail et affaires')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Affaires', 'La situation économique', 'La crise économique', 'Le chômage', 'Le monde du travail', 'La révolution du travail', 
    'Le monde de l’entreprise', 'Salaires et agitation sociale', 'La protection sociale', 'La retraite', 'L’économie souterraine', 
    'Une société fondée sur l’argent', 'La publicité', 'Le commerce mondial', 'Le commerce : la distribution', 
    'Le transport des marchandises', 'L’agriculture', 'Le commerce équitable', 'Consumérisme et décroissance', 
    'La mondialisation', 'L’altermondialisme'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Économie, travail et affaires');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Affaires', 'La situation économique', 'La crise économique', 'Le chômage', 'Le monde du travail', 'La révolution du travail', 
    'Le monde de l’entreprise', 'Salaires et agitation sociale', 'La protection sociale', 'La retraite', 'L’économie souterraine', 
    'Une société fondée sur l’argent', 'La publicité', 'Le commerce mondial', 'Le commerce : la distribution', 
    'Le transport des marchandises', 'L’agriculture', 'Le commerce équitable', 'Consumérisme et décroissance', 
    'La mondialisation', 'L’altermondialisme');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Affaires', 'La situation économique', 'La crise économique', 'Le chômage', 'Le monde du travail', 'La révolution du travail', 
    'Le monde de l’entreprise', 'Salaires et agitation sociale', 'La protection sociale', 'La retraite', 'L’économie souterraine', 
    'Une société fondée sur l’argent', 'La publicité', 'Le commerce mondial', 'Le commerce : la distribution', 
    'Le transport des marchandises', 'L’agriculture', 'Le commerce équitable', 'Consumérisme et décroissance', 
    'La mondialisation', 'L’altermondialisme');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Affaires', 'La situation économique', 'La crise économique', 'Le chômage', 'Le monde du travail', 'La révolution du travail', 
    'Le monde de l’entreprise', 'Salaires et agitation sociale', 'La protection sociale', 'La retraite', 'L’économie souterraine', 
    'Une société fondée sur l’argent', 'La publicité', 'Le commerce mondial', 'Le commerce : la distribution', 
    'Le transport des marchandises', 'L’agriculture', 'Le commerce équitable', 'Consumérisme et décroissance', 
    'La mondialisation', 'L’altermondialisme');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Affaires', 'La situation économique', 'La crise économique', 'Le chômage', 'Le monde du travail', 'La révolution du travail', 
    'Le monde de l’entreprise', 'Salaires et agitation sociale', 'La protection sociale', 'La retraite', 'L’économie souterraine', 
    'Une société fondée sur l’argent', 'La publicité', 'Le commerce mondial', 'Le commerce : la distribution', 
    'Le transport des marchandises', 'L’agriculture', 'Le commerce équitable', 'Consumérisme et décroissance', 
    'La mondialisation', 'L’altermondialisme');
COMMIT;

-- 9. Science et technologie (10 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Science et technologie', 'L’informatique, la recherche, les robots et l’espace.', NULL, 9 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Science et technologie')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Technologie', 'Les progrès de la médecine', 'Les manipulations génétiques', 'La biotechnologie', 'La révolution robotique', 
    'Travailler à l’heure de la haute technologie', 'L’ère informatique, l’ère numérique', 'Le téléphone', 
    'L’exploration spatiale', 'Destination Mars'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Science et technologie');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Technologie', 'Les progrès de la médecine', 'Les manipulations génétiques', 'La biotechnologie', 'La révolution robotique', 
    'Travailler à l’heure de la haute technologie', 'L’ère informatique, l’ère numérique', 'Le téléphone', 
    'L’exploration spatiale', 'Destination Mars');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Technologie', 'Les progrès de la médecine', 'Les manipulations génétiques', 'La biotechnologie', 'La révolution robotique', 
    'Travailler à l’heure de la haute technologie', 'L’ère informatique, l’ère numérique', 'Le téléphone', 
    'L’exploration spatiale', 'Destination Mars');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Technologie', 'Les progrès de la médecine', 'Les manipulations génétiques', 'La biotechnologie', 'La révolution robotique', 
    'Travailler à l’heure de la haute technologie', 'L’ère informatique, l’ère numérique', 'Le téléphone', 
    'L’exploration spatiale', 'Destination Mars');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Technologie', 'Les progrès de la médecine', 'Les manipulations génétiques', 'La biotechnologie', 'La révolution robotique', 
    'Travailler à l’heure de la haute technologie', 'L’ère informatique, l’ère numérique', 'Le téléphone', 
    'L’exploration spatiale', 'Destination Mars');
COMMIT;

-- 10. Santé (12 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Santé', 'Les soins, les maladies et le bien-être.', NULL, 10 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Santé')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('La santé : les soins médicaux', 'Principaux problèmes de santé', 'Les maladies infectieuses', 'La covid-19', 
    'Le sida', 'L’obésité', 'La drogue', 'L’alcoolisme', 'Le tabac', 'La sexualité', 'La vieillesse', 'Comment vivre jusqu’à cent ans'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Santé');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La santé : les soins médicaux', 'Principaux problèmes de santé', 'Les maladies infectieuses', 'La covid-19', 
    'Le sida', 'L’obésité', 'La drogue', 'L’alcoolisme', 'Le tabac', 'La sexualité', 'La vieillesse', 'Comment vivre jusqu’à cent ans');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La santé : les soins médicaux', 'Principaux problèmes de santé', 'Les maladies infectieuses', 'La covid-19', 
    'Le sida', 'L’obésité', 'La drogue', 'L’alcoolisme', 'Le tabac', 'La sexualité', 'La vieillesse', 'Comment vivre jusqu’à cent ans');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La santé : les soins médicaux', 'Principaux problèmes de santé', 'Les maladies infectieuses', 'La covid-19', 
    'Le sida', 'L’obésité', 'La drogue', 'L’alcoolisme', 'Le tabac', 'La sexualité', 'La vieillesse', 'Comment vivre jusqu’à cent ans');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La santé : les soins médicaux', 'Principaux problèmes de santé', 'Les maladies infectieuses', 'La covid-19', 
    'Le sida', 'L’obésité', 'La drogue', 'L’alcoolisme', 'Le tabac', 'La sexualité', 'La vieillesse', 'Comment vivre jusqu’à cent ans');
COMMIT;

-- 11. Sport, loisirs et médias (8 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Sport, loisirs et médias', 'Le sport, la télévision et la presse.', NULL, 11 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Sport, loisirs et médias')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('La presse', 'Le sport', 'Les jeux olympiques', 'Le football', 'Les sports extrêmes', 'Sport, technologie et argent', 
    'Le dopage', 'La télévision'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Sport, loisirs et médias');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La presse', 'Le sport', 'Les jeux olympiques', 'Le football', 'Les sports extrêmes', 'Sport, technologie et argent', 
    'Le dopage', 'La télévision');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La presse', 'Le sport', 'Les jeux olympiques', 'Le football', 'Les sports extrêmes', 'Sport, technologie et argent', 
    'Le dopage', 'La télévision');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La presse', 'Le sport', 'Les jeux olympiques', 'Le football', 'Les sports extrêmes', 'Sport, technologie et argent', 
    'Le dopage', 'La télévision');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('La presse', 'Le sport', 'Les jeux olympiques', 'Le football', 'Les sports extrêmes', 'Sport, technologie et argent', 
    'Le dopage', 'La télévision');
COMMIT;

-- 12. Pays et continents (11 anciens paquets)
START TRANSACTION;
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position)
SELECT 'Pays et continents', 'Les États-Unis, le Royaume-Uni, l’Europe et le reste du monde.', NULL, 12 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Pays et continents')
  AND EXISTS (SELECT 1 FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom IN ('Les États-Unis d’Amérique', 'Les institutions et la vie politique américaines', 'La violence et les armes aux États-Unis', 
    'Le Royaume-Uni', 'Le Royaume-Uni : le Brexit', 'Les institutions et la vie politique britanniques', 'La monarchie britannique', 
    'L’Europe', 'L’Inde', 'L’Afrique', 'La Chine'));
SET @t = (SELECT MIN(id) FROM lexik_paquets WHERE proprietaire_id IS NULL AND nom = 'Pays et continents');
UPDATE lexik_fiches f JOIN lexik_paquets p ON p.id = f.paquet_id
SET f.categorie = IF(p.nom NOT IN ('Expressions', 'Quotidien', 'Nourriture', 'Voyage', 'Affaires', 'Technologie') AND f.categorie IN ('', 'Les grands problèmes actuels', 'L’environnement', 'L’économie', 'Science et technologie', 'La santé', 'Sport et loisirs', 'Continents et pays'), p.nom, f.categorie),
    f.paquet_id = @t
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Les États-Unis d’Amérique', 'Les institutions et la vie politique américaines', 'La violence et les armes aux États-Unis', 
    'Le Royaume-Uni', 'Le Royaume-Uni : le Brexit', 'Les institutions et la vie politique britanniques', 'La monarchie britannique', 
    'L’Europe', 'L’Inde', 'L’Afrique', 'La Chine');
INSERT IGNORE INTO lexik_utilisateur_paquets (utilisateur_id, paquet_id)
SELECT up.utilisateur_id, @t FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Les États-Unis d’Amérique', 'Les institutions et la vie politique américaines', 'La violence et les armes aux États-Unis', 
    'Le Royaume-Uni', 'Le Royaume-Uni : le Brexit', 'Les institutions et la vie politique britanniques', 'La monarchie britannique', 
    'L’Europe', 'L’Inde', 'L’Afrique', 'La Chine');
DELETE up FROM lexik_utilisateur_paquets up JOIN lexik_paquets p ON p.id = up.paquet_id
WHERE p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Les États-Unis d’Amérique', 'Les institutions et la vie politique américaines', 'La violence et les armes aux États-Unis', 
    'Le Royaume-Uni', 'Le Royaume-Uni : le Brexit', 'Les institutions et la vie politique britanniques', 'La monarchie britannique', 
    'L’Europe', 'L’Inde', 'L’Afrique', 'La Chine');
DELETE p FROM lexik_paquets p LEFT JOIN lexik_fiches f ON f.paquet_id = p.id
WHERE f.id IS NULL AND p.proprietaire_id IS NULL AND @t IS NOT NULL AND p.id <> @t AND p.nom IN ('Les États-Unis d’Amérique', 'Les institutions et la vie politique américaines', 'La violence et les armes aux États-Unis', 
    'Le Royaume-Uni', 'Le Royaume-Uni : le Brexit', 'Les institutions et la vie politique britanniques', 'La monarchie britannique', 
    'L’Europe', 'L’Inde', 'L’Afrique', 'La Chine');
COMMIT;
