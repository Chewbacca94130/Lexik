-- Lexik 0.41 : vocabulaire thématique (116 thèmes repris du livre de vocabulaire d'Olivier) et « to » devant les verbes.
-- À exécuter UNE fois dans phpMyAdmin (onglet Importer), AVANT de téléverser le code de la version 0.41.
-- Données seulement : aucune table n'est modifiée. Ne touche qu'aux tables lexik_.
-- Peut être relancé sans créer de doublons (un paquet qui contient déjà des fiches est sauté).
-- Fichier généré par outils/generer_vocabulaire_thematique.py (la partie « to » devant les verbes est écrite à la main).

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- 1. « to » devant les verbes du dictionnaire de départ
--    (seulement si la fiche n'a pas été modifiée depuis : l'identifiant ET le terme doivent correspondre)
-- ---------------------------------------------------------------------------
UPDATE lexik_fiches SET terme = 'to acquiesce', transparence = NULL WHERE id = 5 AND terme = 'Acquiesce';
UPDATE lexik_fiches SET terme = 'to adjudicate', transparence = NULL WHERE id = 8 AND terme = 'Adjudicate';
UPDATE lexik_fiches SET terme = 'to alleviate', transparence = NULL WHERE id = 13 AND terme = 'Alleviate';
UPDATE lexik_fiches SET terme = 'to baste', transparence = NULL WHERE id = 34 AND terme = 'Baste';
UPDATE lexik_fiches SET terme = 'to blanch', transparence = NULL WHERE id = 49 AND terme = 'Blanch';
UPDATE lexik_fiches SET terme = 'to braise', transparence = NULL WHERE id = 60 AND terme = 'Braise';
UPDATE lexik_fiches SET terme = 'to caramelize', transparence = NULL WHERE id = 76 AND terme = 'Caramelize';
UPDATE lexik_fiches SET terme = 'to chop', transparence = NULL WHERE id = 83 AND terme = 'Chop';
UPDATE lexik_fiches SET terme = 'to circumvent', transparence = NULL WHERE id = 84 AND terme = 'Circumvent';
UPDATE lexik_fiches SET terme = 'to clarify', transparence = NULL WHERE id = 85 AND terme = 'Clarify';
UPDATE lexik_fiches SET terme = 'to crave', transparence = NULL WHERE id = 110 AND terme = 'Crave';
UPDATE lexik_fiches SET terme = 'to debug', transparence = NULL WHERE id = 131 AND terme = 'Debug';
UPDATE lexik_fiches SET terme = 'to deglaze', transparence = NULL WHERE id = 135 AND terme = 'Deglaze';
UPDATE lexik_fiches SET terme = 'to dice', transparence = NULL WHERE id = 142 AND terme = 'Dice';
UPDATE lexik_fiches SET terme = 'to drizzle', transparence = NULL WHERE id = 157 AND terme = 'Drizzle';
UPDATE lexik_fiches SET terme = 'to dwindle', transparence = NULL WHERE id = 160 AND terme = 'Dwindle';
UPDATE lexik_fiches SET terme = 'to embark / to disembark', transparence = NULL WHERE id = 166 AND terme = 'Embark / Disembark';
UPDATE lexik_fiches SET terme = 'to empower', transparence = NULL WHERE id = 168 AND terme = 'Empower';
UPDATE lexik_fiches SET terme = 'to emulsify', transparence = NULL WHERE id = 169 AND terme = 'Emulsify';
UPDATE lexik_fiches SET terme = 'to exacerbate', transparence = NULL WHERE id = 178 AND terme = 'Exacerbate';
UPDATE lexik_fiches SET terme = 'to fold', transparence = NULL WHERE id = 192 AND terme = 'Fold';
UPDATE lexik_fiches SET terme = 'to graze', transparence = NULL WHERE id = 217 AND terme = 'Graze';
UPDATE lexik_fiches SET terme = 'to infuse', transparence = NULL WHERE id = 247 AND terme = 'Infuse';
UPDATE lexik_fiches SET terme = 'to juxtapose', transparence = NULL WHERE id = 260 AND terme = 'Juxtapose';
UPDATE lexik_fiches SET terme = 'to macerate', transparence = NULL WHERE id = 282 AND terme = 'Macerate';
UPDATE lexik_fiches SET terme = 'to marinate', transparence = NULL WHERE id = 288 AND terme = 'Marinate';
UPDATE lexik_fiches SET terme = 'to obfuscate', transparence = NULL WHERE id = 307 AND terme = 'Obfuscate';
UPDATE lexik_fiches SET terme = 'to opt in / to opt out', transparence = NULL WHERE id = 316 AND terme = 'Opt-in / Opt-out';
UPDATE lexik_fiches SET terme = 'to outsource', transparence = NULL WHERE id = 319 AND terme = 'Outsource';
UPDATE lexik_fiches SET terme = 'to overbook', transparence = NULL WHERE id = 320 AND terme = 'Overbook';
UPDATE lexik_fiches SET terme = 'to poach', transparence = NULL WHERE id = 335 AND terme = 'Poach';
UPDATE lexik_fiches SET terme = 'to reduce', transparence = NULL WHERE id = 353 AND terme = 'Reduce';
UPDATE lexik_fiches SET terme = 'to relocate', transparence = NULL WHERE id = 355 AND terme = 'Relocate';
UPDATE lexik_fiches SET terme = 'to render', transparence = NULL WHERE id = 356 AND terme = 'Render';
UPDATE lexik_fiches SET terme = 'to sauté', transparence = NULL WHERE id = 366 AND terme = 'Sauté';
UPDATE lexik_fiches SET terme = 'to simmer', transparence = NULL WHERE id = 380 AND terme = 'Simmer';
UPDATE lexik_fiches SET terme = 'to sleep in', transparence = NULL WHERE id = 381 AND terme = 'Sleep in';
UPDATE lexik_fiches SET terme = 'to sync', transparence = NULL WHERE id = 396 AND terme = 'Sync';
UPDATE lexik_fiches SET terme = 'to tidy up', transparence = NULL WHERE id = 405 AND terme = 'Tidy up';
UPDATE lexik_fiches SET terme = 'to troubleshoot', transparence = NULL WHERE id = 409 AND terme = 'Troubleshoot';

-- Le calcul « mot trop évident » ignore désormais « to » et les articles : tous les scores seront
-- recalculés à la prochaine ouverture de l'administration.
UPDATE lexik_fiches SET transparence = NULL;

-- ---------------------------------------------------------------------------
-- 2. Vocabulaire thématique : un paquet commun par thème, avec ses fiches et des exemples traduits
-- ---------------------------------------------------------------------------

-- 1. La population mondiale
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La population mondiale', 'Vocabulaire thématique n° 1 · Les grands problèmes actuels', NULL, 101 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La population mondiale' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La population mondiale' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the world’s population / world population' AS terme, 'la population mondiale' AS traduction, 'mot' AS type
  UNION ALL SELECT 'demography', 'la démographie', 'mot'
  UNION ALL SELECT 'a demographer / a population scientist', 'un démographe', 'mot'
  UNION ALL SELECT 'a census', 'un recensement', 'mot'
  UNION ALL SELECT 'to take a census', 'effectuer un recensement', 'mot'
  UNION ALL SELECT 'the forecast', 'les estimations / les prévisions', 'mot'
  UNION ALL SELECT 'world population growth', 'la croissance démographique mondiale', 'mot'
  UNION ALL SELECT 'the population explosion', 'l’explosion démographique', 'mot'
  UNION ALL SELECT 'overpopulation', 'la surpopulation', 'mot'
  UNION ALL SELECT 'to be overpopulated', 'être surpeuplé', 'mot'
  UNION ALL SELECT 'an age pyramid', 'une pyramide des âges', 'mot'
  UNION ALL SELECT 'an age group', 'une tranche d’âge', 'mot'
  UNION ALL SELECT 'the birth rate', 'le taux de natalité', 'mot'
  UNION ALL SELECT 'the fertility rate', 'le taux de fécondité', 'mot'
  UNION ALL SELECT 'birth control', 'le contrôle des naissances', 'mot'
  UNION ALL SELECT 'to make contraception available to all women', 'rendre la contraception accessible à toutes les femmes', 'mot'
  UNION ALL SELECT 'the death rate / mortality / the mortality rate', 'le taux de mortalité', 'mot'
  UNION ALL SELECT 'the infant mortality rate', 'le taux de mortalité infantile', 'mot'
  UNION ALL SELECT 'life expectancy', 'l’espérance de vie', 'mot'
  UNION ALL SELECT 'a densely populated area / an area of high population density', 'une région fortement peuplée', 'mot'
  UNION ALL SELECT 'a sparsely populated area / an area of low population density', 'une région faiblement peuplée', 'mot'
  UNION ALL SELECT 'to rise by / to increase by / to grow by 5%', 'augmenter de 5 %', 'mot'
  UNION ALL SELECT 'a rise / an increase in world population', 'une augmentation de la population mondiale', 'mot'
  UNION ALL SELECT 'to rise dramatically', 'augmenter de façon spectaculaire', 'mot'
  UNION ALL SELECT 'to soar / to spiral / to skyrocket', 'augmenter en flèche', 'mot'
  UNION ALL SELECT 'to double / to triple or treble', 'doubler / tripler', 'mot'
  UNION ALL SELECT 'to increase fourfold', 'être multiplié par quatre', 'mot'
  UNION ALL SELECT 'to peak at 9 billion', 'culminer à 9 milliards', 'mot'
  UNION ALL SELECT 'the current trend', 'la tendance actuelle', 'mot'
  UNION ALL SELECT 'the reversal of a trend', 'un renversement de tendance', 'mot'
  UNION ALL SELECT 'a baby boom', 'un baby boom', 'mot'
  UNION ALL SELECT 'the baby boomers', 'les enfants du baby boom', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the world’s population / world population' AS terme, 'Demographers predict that world population will peak at 9bn in 2070.' AS phrase, 'Les démographes prédisent que la population mondiale culminera à 9 milliards en 2070.' AS traduction, 0 AS position
  UNION ALL SELECT 'the world’s population / world population', 'The price to pay for the fall in the world’s population will be a very significant ageing of the population in western Europe and Japan.', 'Le prix à payer pour la diminution de la population mondiale sera un vieillissement notoire de la population en Europe de l’Ouest et au Japon.', 1
  UNION ALL SELECT 'world population growth', 'Curbing world population growth is an absolute necessity to save the habitability of our planet from a disaster waiting to happen.', 'Freiner la croissance de la population mondiale est une nécessité absolue pour sauver l’habitabilité de notre planète d’un désastre annoncé.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 2. La pauvreté
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La pauvreté', 'Vocabulaire thématique n° 2 · Les grands problèmes actuels', NULL, 102 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La pauvreté' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La pauvreté' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'poverty' AS terme, 'la pauvreté / le paupérisme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'destitution', 'le dénuement / la misère', 'mot'
  UNION ALL SELECT 'the destitute', 'les indigents / les pauvres', 'mot'
  UNION ALL SELECT 'the poor / poor people / the needy / the have-nots', 'les pauvres', 'mot'
  UNION ALL SELECT 'poor', 'pauvre', 'mot'
  UNION ALL SELECT 'a pauper (old-fashioned) / a poor man', 'un pauvre', 'mot'
  UNION ALL SELECT 'to impoverish', 'paupériser / appauvrir', 'mot'
  UNION ALL SELECT 'the impoverishment (of a population)', 'la paupérisation (d’une population)', 'mot'
  UNION ALL SELECT 'dire poverty / grinding poverty / extreme poverty', 'la misère noire / la misère extrême / la grande pauvreté', 'mot'
  UNION ALL SELECT 'to be poverty-stricken', 'être dans la misère', 'mot'
  UNION ALL SELECT 'to live below the poverty line', 'vivre en dessous du seuil de pauvreté', 'mot'
  UNION ALL SELECT 'the underprivileged / the deprived / the disadvantaged', 'les défavorisés', 'mot'
  UNION ALL SELECT 'to live a hand-to-mouth existence', 'vivre au jour le jour', 'mot'
  UNION ALL SELECT 'precariousness', 'la précarité', 'mot'
  UNION ALL SELECT 'to live a precarious existence', 'vivre une existence précaire', 'mot'
  UNION ALL SELECT 'to make ends meet', 'joindre les deux bouts', 'mot'
  UNION ALL SELECT 'starvation wages', 'un salaire de misère', 'mot'
  UNION ALL SELECT 'to sink into poverty', 'sombrer / basculer dans la pauvreté', 'mot'
  UNION ALL SELECT 'to hit / to reach rock bottom', 'toucher le fond', 'mot'
  UNION ALL SELECT 'to keep the wolf from the door', 'tirer le diable par la queue', 'mot'
  UNION ALL SELECT 'to live at the subsistence level', 'avoir juste de quoi vivre', 'mot'
  UNION ALL SELECT 'to live below the subsistence level', 'ne pas avoir le minimum vital', 'mot'
  UNION ALL SELECT 'the bare necessities (of life)', 'le strict nécessaire', 'mot'
  UNION ALL SELECT 'to be moneyless', 'être sans argent', 'mot'
  UNION ALL SELECT 'to be penniless', 'être sans le sou', 'mot'
  UNION ALL SELECT 'to be short of money / to be pressed for money / strapped for cash', 'être à court d’argent / manquer d’argent', 'mot'
  UNION ALL SELECT 'to be hard up / broke / skint', 'être fauché', 'mot'
  UNION ALL SELECT 'world poverty / global poverty', 'la pauvreté mondiale', 'mot'
  UNION ALL SELECT 'the least developed countries = LDCs', 'les pays les moins avancés', 'mot'
  UNION ALL SELECT 'to get by / to scrape by', 'peiner à s’en sortir', 'verbe_particule'
  UNION ALL SELECT 'to live on a dollar a day', 'vivre avec un dollar par jour', 'mot'
  UNION ALL SELECT 'to alleviate poverty', 'réduire la pauvreté', 'mot'
  UNION ALL SELECT 'to eradicate poverty', 'éradiquer la pauvreté', 'mot'
  UNION ALL SELECT 'to meet a target', 'atteindre un objectif', 'mot'
  UNION ALL SELECT 'a mammoth task / a daunting task', 'une tâche gigantesque / énorme', 'mot'
  UNION ALL SELECT '(the aid of) the World Bank', '(l’aide de) la Banque mondiale', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'poverty' AS terme, 'Poverty is still the world’s greatest killer.' AS phrase, 'La pauvreté est toujours la première cause de mortalité dans le monde.' AS traduction, 0 AS position
  UNION ALL SELECT 'poverty', 'Poverty is bound to worsen if economic growth cannot keep pace with population growth.', 'La pauvreté ne peut qu’empirer si la croissance économique ne va pas de pair avec la croissance démographique.', 1
  UNION ALL SELECT 'the poor / poor people / the needy / the have-nots', '“The world has enough for everyone’s need, but not enough for everyone’s greed.” (Mahatma Gandhi)', '« Il y a assez dans le monde pour les besoins de chacun, mais pas assez pour la cupidité de tous. »', 0
  UNION ALL SELECT 'the poor / poor people / the needy / the have-nots', 'Despite the world leaders’ fine words, the gap betwen the haves and the have-nots is widening, not closing.', 'Malgré les beaux discours des grands de ce monde, le fossé entre les riches et les pauvres ne se comble pas, il se creuse.', 1
  UNION ALL SELECT 'world poverty / global poverty', 'Eradicating global poverty is one of the great challenges of the 21st century. Even halving it is a tall order.', 'Éradiquer la pauvreté dans le monde est l’un des grands défis du XXIe siècle. Même la réduire de moitié relève de la gageure.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 3. Les inégalités dans le monde
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les inégalités dans le monde', 'Vocabulaire thématique n° 3 · Les grands problèmes actuels', NULL, 103 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les inégalités dans le monde' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les inégalités dans le monde' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'inequality / inequalities' AS terme, 'l’inégalité / les inégalités' AS traduction, 'mot' AS type
  UNION ALL SELECT 'poverty / wealth', 'la pauvreté / la richesse', 'mot'
  UNION ALL SELECT 'the haves and the have-nots', 'les riches et les pauvres', 'mot'
  UNION ALL SELECT 'the rich / the poor', 'les riches / les pauvres', 'mot'
  UNION ALL SELECT 'the gap between rich and poor', 'le fossé entre les riches et les pauvres', 'mot'
  UNION ALL SELECT 'glaring / gross inequalities', 'des inégalités criantes', 'mot'
  UNION ALL SELECT 'wide disparities', 'de fortes disparités', 'mot'
  UNION ALL SELECT 'the gap is widening / is narrowing', 'le fossé se creuse / se réduit', 'mot'
  UNION ALL SELECT 'to bridge / to narrow the gap', 'combler / réduire le fossé', 'mot'
  UNION ALL SELECT 'inequality is on the rise', 'les inégalités sont en hausse', 'mot'
  UNION ALL SELECT 'to prevent inequalities from rising', 'empêcher les inégalités d’augmenter', 'mot'
  UNION ALL SELECT 'the struggle against inequalities', 'la lutte contre les inégalités', 'mot'
  UNION ALL SELECT 'wealth / income inequality', 'l’inégalité de richesse / de revenus', 'mot'
  UNION ALL SELECT 'health / education inequality', 'l’inégalité en matière de santé / d’éducation', 'mot'
  UNION ALL SELECT 'racial / gender / age inequality', 'l’inégalité en fonction de la race / du sexe / de l’âge', 'mot'
  UNION ALL SELECT 'inequality of opportunity', 'l’inégalité des chances', 'mot'
  UNION ALL SELECT 'to tackle inequalities', 's’attaquer aux inégalités', 'mot'
  UNION ALL SELECT '(to reintroduce / reinstate) wealth tax', '(rétablir) l’impôt sur la fortune', 'mot'
  UNION ALL SELECT 'to tax the super-rich', 'taxer les ultra-riches', 'mot'
  UNION ALL SELECT 'a better distribution of wealth', 'une meilleure répartition des richesses', 'mot'
  UNION ALL SELECT 'to redistribute wealth', 'redistribuer les richesses', 'mot'
  UNION ALL SELECT 'redistributive fiscal policies', 'des politiques fiscales redistributives', 'mot'
  UNION ALL SELECT 'to share more equitably', 'partager plus équitablement', 'mot'
  UNION ALL SELECT 'to make different policy choices', 'faire des choix de politiques différentes', 'mot'
  UNION ALL SELECT 'to raise inheritance taxes', 'augmenter les droits de succession', 'mot'
  UNION ALL SELECT 'to bridge the social divide', 'réduire la fracture sociale', 'mot'
  UNION ALL SELECT 'to bridge the digital divide', 'réduire la fracture numérique', 'mot'
  UNION ALL SELECT 'to prioritize universal energy access', 'avoir pour priorité l’accès à l’énergie universelle', 'mot'
  UNION ALL SELECT 'to invest in public services', 'investir dans les services publics', 'mot'
  UNION ALL SELECT 'to promote universal access to education', 'promouvoir l’accès universel à l’éducation', 'mot'
  UNION ALL SELECT 'to tackle prejudice and discrimination', 's’attaquer aux préjugés et aux discriminations', 'mot'
  UNION ALL SELECT 'to refuse two-tier societies', 'refuser les sociétés à deux vitesses', 'mot'
  UNION ALL SELECT 'to take concerted action to build fairer societies', 'prendre des mesures concertées pour bâtir des sociétés plus justes', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'inequality / inequalities' AS terme, 'In 2015, almost all the nations in the world decided to make reducing inequality a priority.' AS phrase, 'En 2015, les nations du monde entier ou presque ont décidé de faire de la réduction des inégalités une priorité.' AS traduction, 0 AS position
  UNION ALL SELECT 'inequality / inequalities', 'Rising inequality is affecting more than two-thirds of the globe.', 'L’augmentation des inégalités touche plus des deux-tiers de la planète.', 1
  UNION ALL SELECT 'poverty / wealth', 'The world’s richest 1% have twice as much wealth as 6.9 billion people.', 'Les 1 % les plus fortunés du monde possèdent deux fois plus de richesses que 6,9 milliards de personnes.', 0
  UNION ALL SELECT 'poverty / wealth', 'Only 4 cents in every dollar of tax revenue comes from taxes on wealth.', 'Pour chaque dollar de recette fiscale, seuls 4 cents proviennent des impôts sur la fortune.', 1
  UNION ALL SELECT 'health / education inequality', 'Having money is a passport to better health and a longer life, while being poor often means more sickness and an earlier grave.', 'Avoir de l’argent est la garantie d’une meilleure santé et d’une vie plus longue tandis qu’être pauvre signifie être plus souvent malade et mourir plus tôt.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 4. La famine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La famine', 'Vocabulaire thématique n° 4 · Les grands problèmes actuels', NULL, 104 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La famine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La famine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'hunger / starvation' AS terme, 'la faim / la famine' AS traduction, 'mot' AS type
  UNION ALL SELECT 'world hunger / world famine', 'la faim dans le monde', 'mot'
  UNION ALL SELECT 'to be hungry / to go hungry', 'avoir faim / ne pas manger à sa faim', 'mot'
  UNION ALL SELECT 'malnutrition / undernourishment', 'la malnutrition', 'mot'
  UNION ALL SELECT 'food insecurity', 'l’insécurité alimentaire', 'mot'
  UNION ALL SELECT 'malnourished / undernourished / underfed / food-insecure', 'sous-alimenté / en situation d’insécurité alimentaire', 'mot'
  UNION ALL SELECT 'to be underweight', 'avoir un poids insuffisant', 'mot'
  UNION ALL SELECT 'to die of hunger / to die from hunger / to die of starvation / to starve to death', 'mourir de faim', 'mot'
  UNION ALL SELECT 'starving children / famished children', 'des enfants affamés / faméliques', 'mot'
  UNION ALL SELECT 'emaciated children / scrawny childen', 'des enfants décharnés', 'mot'
  UNION ALL SELECT 'stunting', 'le retard de croissance', 'mot'
  UNION ALL SELECT 'to lack food / to be short of food', 'manquer de nourriture', 'mot'
  UNION ALL SELECT 'the lack of food', 'le manque de nourriture', 'mot'
  UNION ALL SELECT 'the food scarcity / the food shortage', 'la pénurie de nourriture', 'mot'
  UNION ALL SELECT 'to struggle for food', 'lutter pour se nourrir', 'mot'
  UNION ALL SELECT 'to scavenge for food', 'faire les poubelles pour se nourrir', 'mot'
  UNION ALL SELECT 'a scavenger / a gleaner', 'un glaneur', 'mot'
  UNION ALL SELECT 'nutritional deficiencies', 'les carences alimentaires', 'mot'
  UNION ALL SELECT 'vitamin C deficiency', 'la carence en vitamine C', 'mot'
  UNION ALL SELECT 'the food situation', 'la situation alimentaire', 'mot'
  UNION ALL SELECT 'the food crisis', 'la crise alimentaire', 'mot'
  UNION ALL SELECT 'to feed / to feed oneself', 'nourrir / se nourrir', 'mot'
  UNION ALL SELECT 'severe famine / widespread famine', 'une famine étendue', 'mot'
  UNION ALL SELECT 'to be facing famine', 'être confronté à la famine', 'mot'
  UNION ALL SELECT 'a famine area', 'une région frappée par la famine', 'mot'
  UNION ALL SELECT 'the World Food Summit', 'le Sommet mondial de l’alimentation', 'mot'
  UNION ALL SELECT 'the World Food Programme', 'le Programme alimentaire mondial', 'mot'
  UNION ALL SELECT 'food relief / famine relief / food aid', 'l’aide alimentaire', 'mot'
  UNION ALL SELECT 'emergency food aid', 'l’aide alimentaire d’urgence', 'mot'
  UNION ALL SELECT 'a humanitarian organisation', 'une organisation humanitaire', 'mot'
  UNION ALL SELECT 'an NGO', 'une ONG', 'mot'
  UNION ALL SELECT 'humanitarian aid', 'l’aide humanitaire', 'mot'
  UNION ALL SELECT 'a volunteer', 'un bénévole', 'mot'
  UNION ALL SELECT 'to airdrop food supplies', 'larguer des vivres', 'mot'
  UNION ALL SELECT 'to distribute food', 'distribuer de la nourriture', 'mot'
  UNION ALL SELECT 'to raise funds for…', 'collecter des fonds au profit de…', 'mot'
  UNION ALL SELECT 'foodstuffs', 'des denrées alimentaires', 'mot'
  UNION ALL SELECT 'perishable goods / perishables', 'des denrées périssables', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'world hunger / world famine' AS terme, 'All too often politicians do no more than pay lip service to the need to eradicate world hunger and they don’t match words with action.' AS phrase, 'Bien trop souvent les hommes politiques se contentent de parler de la nécessité d’éradiquer la faim dans le monde et leurs paroles ne sont pas suivies d’effet.' AS traduction, 0 AS position
  UNION ALL SELECT 'to be hungry / to go hungry', 'A hungry man, an angry man. (proverb)', 'Ventre affamé n’a point d’oreilles.', 0
  UNION ALL SELECT 'malnourished / undernourished / underfed / food-insecure', 'Across the world some 820 million people are chronically malnourished.', 'Quelque 820 millions de personnes dans le monde souffrent de malnutrition chronique.', 0
  UNION ALL SELECT 'the food crisis', 'Some scientists say that the use of corn for biofuels is exacerbating the food crisis and can trigger off food riots.', 'Certains scientifiques disent que l’utilisation du maïs pour les biocarburants aggrave la crise alimentaire et peut déclencher des émeutes de la faim.', 0
  UNION ALL SELECT 'food relief / famine relief / food aid', 'The distribution of famine relief often trickles in where it is most needed.', 'La distribution d’aide alimentaire arrive souvent au compte-gouttes là où les gens en ont le plus besoin.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 5. Les sans-abri
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les sans-abri', 'Vocabulaire thématique n° 5 · Les grands problèmes actuels', NULL, 105 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les sans-abri' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les sans-abri' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'homelessness' AS terme, 'le sans-abrisme / l’itinérance' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the homeless / street people', 'les sans-abri', 'mot'
  UNION ALL SELECT 'to have no fixed abode', 'être sans domicile fixe', 'mot'
  UNION ALL SELECT 'to be homeless / to be down-and-out', 'être sans abri / être sur le pavé', 'mot'
  UNION ALL SELECT 'a homeless person / a down-and-out / a dosser', 'un sans-abri / un SDF', 'mot'
  UNION ALL SELECT '2 million homeless / the number of homeless', '2 millions de sans-abri / le nombre de sans-abri', 'mot'
  UNION ALL SELECT 'the underclass', 'le quart-monde', 'mot'
  UNION ALL SELECT 'to wander about aimlessly', 'errer sans but', 'mot'
  UNION ALL SELECT 'a vagabond / a vagrant / a wanderer', 'un vagabond', 'mot'
  UNION ALL SELECT 'vagrancy', 'le vagabondage', 'mot'
  UNION ALL SELECT 'begging / (US) panhandling', 'la mendicité', 'mot'
  UNION ALL SELECT 'a beggar / (US) a panhandler', 'un mendiant', 'mot'
  UNION ALL SELECT 'to beg / (US) to panhandle', 'mendier / tendre la main', 'mot'
  UNION ALL SELECT 'to live on handouts', 'vivre de la charité des autres', 'mot'
  UNION ALL SELECT 'a tramp / (US) a bum / a hobo', 'un clochard', 'mot'
  UNION ALL SELECT 'a bag lady', 'une clocharde', 'mot'
  UNION ALL SELECT 'a wino', 'un poivrot (qui vit dans la rue)', 'mot'
  UNION ALL SELECT 'to be reduced to destitution', 'se clochardiser', 'mot'
  UNION ALL SELECT 'to be forced into the streets', 'être condamné à vivre dans la rue', 'mot'
  UNION ALL SELECT 'to live on the streets', 'vivre dans la rue', 'mot'
  UNION ALL SELECT 'to sleep in the streets', 'dormir dans la rue', 'mot'
  UNION ALL SELECT 'to sleep rough', 'dormir à la dure', 'mot'
  UNION ALL SELECT 'a rough sleeper', 'quelqu’un qui dort à la dure', 'mot'
  UNION ALL SELECT 'to bed down for the night', 's’installer pour la nuit', 'mot'
  UNION ALL SELECT 'to sleep in an underground corridor', 'dormir dans un couloir du métro', 'mot'
  UNION ALL SELECT 'a cardboard box', 'un carton', 'mot'
  UNION ALL SELECT 'a vent / an air vent', 'une bouche d’aération', 'mot'
  UNION ALL SELECT 'a sleeping bag', 'un sac de couchage', 'mot'
  UNION ALL SELECT 'to squat a derelict building', 'squatter un immeuble abandonné', 'mot'
  UNION ALL SELECT 'to stay clean', 'rester propre', 'mot'
  UNION ALL SELECT 'to fight off the cold', 'lutter contre le froid', 'mot'
  UNION ALL SELECT 'to take to drinking', 'se mettre à boire', 'mot'
  UNION ALL SELECT 'to fight for survival', 'lutter pour sa survie', 'mot'
  UNION ALL SELECT 'a homeless shelter', 'un centre d’accueil pour sans-abri', 'mot'
  UNION ALL SELECT 'to assist the homeless', 'venir en aide aux sans-abri', 'mot'
  UNION ALL SELECT 'a charity', 'une association caritative', 'mot'
  UNION ALL SELECT 'a voluntary organisation', 'une association de bénévoles', 'mot'
  UNION ALL SELECT 'a soup kitchen', 'une soupe populaire', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'homelessness' AS terme, 'Homelessness is on the rise in many European countries.' AS phrase, 'Il y a de plus en plus de sans-abri dans de nombreux pays européens.' AS traduction, 0 AS position
  UNION ALL SELECT 'homelessness', 'Homelessness is the end of the line in a series of personal disasters.', 'Se retrouver à la rue, c’est l’ultime catastrophe d’une série de graves problèmes personnels.', 1
  UNION ALL SELECT 'the homeless / street people', 'Like many homeless people, he hopes to get back on his feet by selling magazines on the streets.', 'Comme de nombreux SDF, il espère repartir du bon pied en vendant des magazines dans les rues.', 0
  UNION ALL SELECT 'the homeless / street people', 'When he lost his job, his wife kicked him out of the house and he joined the ranks of the homeless.', 'Lorsqu’il s’est retrouvé sans emploi, sa femme l’a mis à la porte et il est allé grossir les rangs des SDF.', 1
  UNION ALL SELECT 'to be homeless / to be down-and-out', 'Homeless people are usually people whose lives have been ruined by the loss of their job, debts, ill luck or illness.', 'Les sans-abri sont généralement des gens dont la vie a été ruinée par la perte de leur emploi, par des dettes, la malchance ou la maladie.', 0
  UNION ALL SELECT 'to be homeless / to be down-and-out', 'Meeting other people’s gaze and coping with loneliness are only some of the difficulties homeless people have to put up with every day.', 'Affronter le regard des autres et faire face à la solitude ne sont que certaines des difficultés dont les sans-abri doivent s’accommoder tous les jours.', 1
  UNION ALL SELECT 'a homeless person / a down-and-out / a dosser', 'The law of the jungle is the rule in the street where it is only a matter of time before a dosser is beaten, robbed or raped.', 'C’est la loi de la jungle qui domine dans la rue où ce n’est qu’une question de temps avant qu’un SDF ne soit battu, volé ou violé.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 6. L’immigration
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’immigration', 'Vocabulaire thématique n° 6 · Les grands problèmes actuels', NULL, 106 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’immigration' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’immigration' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'an immigrant / a migrant' AS terme, 'un immigré / un migrant' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to emigrate / to migrate to Europe', 'émigrer en Europe', 'mot'
  UNION ALL SELECT 'to be attracted to a country', 'être attiré par un pays', 'mot'
  UNION ALL SELECT 'a would-be (im)migrant', 'un candidat à l’immigration', 'mot'
  UNION ALL SELECT 'to push sb to emigrate', 'pousser qn à émigrer', 'mot'
  UNION ALL SELECT 'to flee a country, a regime', 'fuir un pays / un régime', 'mot'
  UNION ALL SELECT 'to escape poverty', 'échapper à la pauvreté', 'mot'
  UNION ALL SELECT 'to seek refuge from the war', 'chercher à fuir la guerre', 'mot'
  UNION ALL SELECT 'to seek a safe heaven', 'chercher refuge dans un endroit sûr', 'mot'
  UNION ALL SELECT 'to apply for / to seek political asylum', 'demander l’asile politique', 'mot'
  UNION ALL SELECT 'an asylum seeker', 'un demandeur d’asile', 'mot'
  UNION ALL SELECT 'to be in search of a better life', 'chercher une vie meilleure', 'mot'
  UNION ALL SELECT 'the lure of well-paid jobs', 'l’attrait d’emplois bien rémunérés', 'mot'
  UNION ALL SELECT 'to look for higher wages', 'chercher des salaires plus élevés', 'mot'
  UNION ALL SELECT 'to break with the past', 'rompre avec le passé', 'mot'
  UNION ALL SELECT 'to start from scratch', 'partir de rien', 'mot'
  UNION ALL SELECT 'to start anew / to start afresh', 'prendre un nouveau départ', 'mot'
  UNION ALL SELECT 'to be faced with / to be confronted with difficulties', 'être confronté à des difficultés', 'mot'
  UNION ALL SELECT 'to be exploited', 'être exploité', 'mot'
  UNION ALL SELECT 'a sweatshop', 'un atelier clandestin', 'mot'
  UNION ALL SELECT 'to overcome obstacles', 'surmonter les obstacles', 'mot'
  UNION ALL SELECT 'the language barrier', 'la barrière de la langue', 'mot'
  UNION ALL SELECT 'to integrate', 's’intégrer', 'mot'
  UNION ALL SELECT 'an immigration policy', 'une politique d’immigration', 'mot'
  UNION ALL SELECT 'selective immigration', 'l’immigration choisie', 'mot'
  UNION ALL SELECT 'to seal one’s borders', 'fermer ses frontières', 'mot'
  UNION ALL SELECT 'to cope with the influx of refugees', 'gérer l’afflux des réfugiés', 'mot'
  UNION ALL SELECT 'to impose quotas', 'imposer des quotas', 'mot'
  UNION ALL SELECT 'to be turned away at the border', 'être refoulé à la frontière', 'mot'
  UNION ALL SELECT 'to be expelled from a country', 'être expulsé d’un pays', 'mot'
  UNION ALL SELECT 'to tighten border controls', 'renforcer les contrôles aux frontières', 'mot'
  UNION ALL SELECT 'to crack down on illegal immigration', 'réprimer l’immigration clandestine', 'mot'
  UNION ALL SELECT 'an illegal immigrant / an illegal alien', 'un immigré clandestin', 'mot'
  UNION ALL SELECT 'a stowaway', 'un passager clandestin', 'mot'
  UNION ALL SELECT 'a guest worker / a migrant worker', 'un travailleur immigré', 'mot'
  UNION ALL SELECT 'to regularize the undocumented', 'régulariser les sans-papiers', 'mot'
  UNION ALL SELECT 'a smuggler', 'un passeur', 'mot'
  UNION ALL SELECT 'a fake passport', 'un faux passeport', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'an immigrant / a migrant' AS terme, 'Immigrants are often prepared to risk their lives because they are convinced that the grass is greener on the other side.' AS phrase, 'Les immigrés sont souvent prêts à risquer leur vie car ils sont convaincus qu’ils seront plus heureux ailleurs.' AS traduction, 0 AS position
  UNION ALL SELECT 'an immigrant / a migrant', 'The Mediterranean has become the world’s most lethal migrant route. Tens of thousands of migrants have already drowned en route to Europe.', 'La Méditerranée est devenue l’itinéraire migratoire le plus meurtrier du monde. Des dizaines de milliers de migrants se sont déjà noyés en voulant gagner l’Europe.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 7. Le terrorisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le terrorisme', 'Vocabulaire thématique n° 7 · Les grands problèmes actuels', NULL, 107 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le terrorisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le terrorisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the plague of terrorism' AS terme, 'le fléau du terrorisme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a terrorist / a gunman', 'un terroriste', 'mot'
  UNION ALL SELECT 'to terrorize', 'terroriser', 'mot'
  UNION ALL SELECT 'to stage a terrorist attack', 'commettre un attentat', 'mot'
  UNION ALL SELECT 'a terrorist group / a terror group', 'un groupe terroriste', 'mot'
  UNION ALL SELECT 'a terrorist organisation', 'une organisation terroriste', 'mot'
  UNION ALL SELECT 'a lone wolf', 'un loup solitaire', 'mot'
  UNION ALL SELECT 'random violence / gratuitous violence', 'la violence aveugle / gratuite', 'mot'
  UNION ALL SELECT 'violence for the sake of violence', 'la violence pour la violence', 'mot'
  UNION ALL SELECT 'Islamic State / Isis', 'l’État islamique / l’EI / Daesh', 'mot'
  UNION ALL SELECT 'a radical Islamist', 'un Islamiste radical', 'mot'
  UNION ALL SELECT 'to radicalize / to become radicalized', 'se radicaliser', 'mot'
  UNION ALL SELECT 'radical Islamic circles', 'les milieux islamistes radicaux', 'mot'
  UNION ALL SELECT 'terrorism is unislamic', 'le terrorisme est contraire à l’Islam', 'mot'
  UNION ALL SELECT 'an act of terrorism', 'un acte de terrorisme', 'mot'
  UNION ALL SELECT 'to plant / to detonate a bomb', 'poser / faire exploser une bombe', 'mot'
  UNION ALL SELECT 'to defuse a bomb', 'désamorcer une bombe', 'mot'
  UNION ALL SELECT 'a bomb attack', 'une attaque à la bombe', 'mot'
  UNION ALL SELECT 'a wave of bombings', 'une vague d’attentats', 'mot'
  UNION ALL SELECT 'a bomb scare', 'une alerte à la bombe', 'mot'
  UNION ALL SELECT 'a bomb threat', 'une menace d’attentat', 'mot'
  UNION ALL SELECT 'a bomb hoax', 'une fausse alerte (à la bombe)', 'mot'
  UNION ALL SELECT 'a car bomb / a parcel bomb', 'une voiture piégée / un colis piégé', 'mot'
  UNION ALL SELECT 'the car was booby-trapped', 'la voiture était piégée', 'mot'
  UNION ALL SELECT 'a bomber', 'un poseur de bombes', 'mot'
  UNION ALL SELECT 'a suicide bomber / a kamikaze', 'un kamikaze', 'mot'
  UNION ALL SELECT 'a suicide bombing', 'une attaque kamikaze', 'mot'
  UNION ALL SELECT 'to blow up a plane', 'faire sauter un avion', 'mot'
  UNION ALL SELECT 'to hijack / to skyjack a plane', 'détourner un avion', 'mot'
  UNION ALL SELECT 'a hijacker / a skyjacker', 'un pirate de l’air', 'mot'
  UNION ALL SELECT 'a plane hijacking', 'un détournement d’avion', 'mot'
  UNION ALL SELECT 'a knife attack', 'une attaque au couteau', 'mot'
  UNION ALL SELECT 'to hold / to behead a hostage', 'détenir / décapiter un otage', 'mot'
  UNION ALL SELECT 'to be taken hostage', 'être pris en otage', 'mot'
  UNION ALL SELECT 'a jihadist', 'un djihadiste', 'mot'
  UNION ALL SELECT 'to do / to wage jihad', 'faire le djihad', 'mot'
  UNION ALL SELECT 'a fanatic / a zealot', 'un fanatique', 'mot'
  UNION ALL SELECT 'to claim responsibility for an attack', 'revendiquer un attentat', 'mot'
  UNION ALL SELECT '9/11', 'le 11 septembre', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a terrorist / a gunman' AS terme, 'Terrorist attacks indiscriminately affect innocent people who just happened to be in the wrong place at the wrong time.' AS phrase, 'Les attentats frappent sans discernement des innocents qui se trouvaient simplement au mauvais endroit au mauvais moment.' AS traduction, 0 AS position
  UNION ALL SELECT 'a terrorist / a gunman', 'What makes terrorists deliberately stab people in the street at random or drive a car into a crowd?', 'Qu’est-ce qui pousse les terroristes à poignarder intentionnellement des gens au hasard dans la rue ou à foncer dans une foule au volant d’une voiture ?', 1
  UNION ALL SELECT 'an act of terrorism', 'Hardly a week goes by without an act of terrorism taking place somewhere in the world.', 'Il ne se passe pratiquement pas une semaine sans qu’un nouvel acte de terrorisme ne soit commis dans le monde.', 0
  UNION ALL SELECT 'to hijack / to skyjack a plane', 'On September 11th , 2001, three US planes hijacked by terrorists crashed into the World Trade Center and the Pentagon, killing almost 3,000 people.', 'Le 11 septembre 2001, trois avions américains détournés par des terroristes se sont écrasés sur le World Trade Center et le Pentagone, faisant près de 3 000 morts.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 8. La lutte contre le terrorisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La lutte contre le terrorisme', 'Vocabulaire thématique n° 8 · Les grands problèmes actuels', NULL, 108 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La lutte contre le terrorisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La lutte contre le terrorisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to combat / to fight terrorism' AS terme, 'lutter contre le terrorisme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to eradicate / to wipe out extremism', 'éradiquer l’extrémisme', 'mot'
  UNION ALL SELECT 'to tighten security', 'renforcer la sécurité', 'mot'
  UNION ALL SELECT 'to raise the terror threat level', 'élever le niveau du plan Vigipirate', 'mot'
  UNION ALL SELECT 'to be on terror alert', 'être en alerte attentat', 'mot'
  UNION ALL SELECT 'to foil a terrorist plot', 'déjouer un complot terroriste', 'mot'
  UNION ALL SELECT 'an anti-terror raid', 'un raid antiterroriste', 'mot'
  UNION ALL SELECT 'anti-terrorism police', 'la police antiterroriste / le RAID', 'mot'
  UNION ALL SELECT 'the special taskforce of the Gendarmerie', 'le GIGN', 'mot'
  UNION ALL SELECT 'the SWAT team', 'l’équivalent américain du GIGN', 'mot'
  UNION ALL SELECT 'an elite unit / a special unit', 'une unité d’élite / une unité spéciale', 'mot'
  UNION ALL SELECT 'to storm (a building)', 'donner l’assaut (dans un bâtiment)', 'mot'
  UNION ALL SELECT 'to launch a manhunt', 'déclencher une chasse à l’homme', 'mot'
  UNION ALL SELECT 'to be killed in a shootout by', 'être tué dans une fusillade avec', 'mot'
  UNION ALL SELECT 'police', 'la police', 'mot'
  UNION ALL SELECT 'to trace a terrorist', 'retrouver la trace d’un terroriste', 'mot'
  UNION ALL SELECT 'to arrest / to kill a terrorist', 'interpeller / neutraliser un terroriste', 'mot'
  UNION ALL SELECT 'counter-terrorism measures', 'des mesures antiterroristes', 'mot'
  UNION ALL SELECT 'to monitor suspects', 'surveiller les suspects', 'mot'
  UNION ALL SELECT 'to tap sb’s phone', 'mettre qn sur écoute', 'mot'
  UNION ALL SELECT 'to strengthen phone surveillance', 'renforcer la surveillance téléphonique', 'mot'
  UNION ALL SELECT 'to pre-empt an attack', 'prévenir un attentat', 'mot'
  UNION ALL SELECT 'to combat cyberterrorism', 'combattre le cyberterrorisme', 'mot'
  UNION ALL SELECT 'to track terrorists online', 'traquer les terroristes sur internet', 'mot'
  UNION ALL SELECT 'to intercept internet communications', 'intercepter les communications sur internet', 'mot'
  UNION ALL SELECT 'to control social networks', 'contrôler les réseaux sociaux', 'mot'
  UNION ALL SELECT 'to share intelligence', 'partager les renseignements', 'mot'
  UNION ALL SELECT 'to create an anti-terrorist file', 'créer un fichier antiterroriste', 'mot'
  UNION ALL SELECT 'to spot sleeper cells', 'repérer les cellules dormantes', 'mot'
  UNION ALL SELECT 'to dismantle a terrorist cell', 'démanteler une cellule terroriste', 'mot'
  UNION ALL SELECT 'to take exceptional measures', 'prendre des mesures d’exception', 'mot'
  UNION ALL SELECT 'to protect the Jewish community', 'protéger la communauté juive', 'mot'
  UNION ALL SELECT 'to deploy the army', 'déployer l’armée', 'mot'
  UNION ALL SELECT 'to declare a state of emergency', 'instaurer l’état d’urgence', 'mot'
  UNION ALL SELECT 'to restore border controls', 'rétablir les contrôles aux frontières', 'mot'
  UNION ALL SELECT 'to confiscate the passport of a suspect', 'confisquer le passeport d’un suspect', 'mot'
  UNION ALL SELECT 'to toughen up sanctions', 'durcir les sanctions', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to eradicate / to wipe out extremism' AS terme, 'If we manage to eradicate famine, poverty, illiteracy, ill-health and injustice, terrorism will have little chance to flourish.' AS phrase, 'Si nous parvenons à éradiquer la famine, la pauvreté, l’analphabétisme, la maladie et l’injustice, le terrorisme aura peu de chances de prospérer.' AS traduction, 0 AS position
  UNION ALL SELECT 'to tighten security', 'Measures aimed at tightening security are sometimes —or often — seen as abuses of power or even violations of human rights.', 'Les mesures destinées à renforcer la sécurité sont parfois, ou souvent, considérées comme des abus de pouvoir, voire des atteintes aux droits de l’homme.', 0
  UNION ALL SELECT 'counter-terrorism measures', 'Civil libertarians are worried tough counter-terrorism measures might restrict individual freedoms.', 'Les libertaires craignent que des mesures antiterroristes fermes ne restreignent les libertés individuelles.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 9. Le racisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le racisme', 'Vocabulaire thématique n° 9 · Les grands problèmes actuels', NULL, 109 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le racisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le racisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'racial discrimination' AS terme, 'la discrimination raciale' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the colour bar / (US) the color line', 'la discrimination raciale', 'mot'
  UNION ALL SELECT '(incitement to) racial hatred', '(incitation à) la haine raciale', 'mot'
  UNION ALL SELECT 'to incite racial hatred', 'inciter à la haine raciale', 'mot'
  UNION ALL SELECT 'racial segregation', 'la ségrégation raciale', 'mot'
  UNION ALL SELECT 'racial prejudice / racial bias', 'les préjugés raciaux', 'mot'
  UNION ALL SELECT 'racial harassment', 'le harcèlement racial', 'mot'
  UNION ALL SELECT 'racial tension', 'les tensions raciales', 'mot'
  UNION ALL SELECT 'a racial attack / a racist attack', 'une attaque raciste', 'mot'
  UNION ALL SELECT 'a hate crime', 'un crime racial', 'mot'
  UNION ALL SELECT 'a racially motivated assault', 'une agression à caractère racial', 'mot'
  UNION ALL SELECT 'racial violence / racist violence', 'la / les violence(s) raciste(s)', 'mot'
  UNION ALL SELECT 'a racist / to be (a) racist', 'un raciste / être raciste', 'mot'
  UNION ALL SELECT 'racist remarks / hate speech', 'des propos racistes', 'mot'
  UNION ALL SELECT 'racist taunts', 'des provocations racistes', 'mot'
  UNION ALL SELECT 'a racist slur', 'une insulte raciste', 'mot'
  UNION ALL SELECT 'to advocate racism', 'prôner le racisme', 'mot'
  UNION ALL SELECT 'to be discriminated against', 'être victime de discrimination', 'mot'
  UNION ALL SELECT 'racially discriminatory laws', 'des lois racistes', 'mot'
  UNION ALL SELECT 'colour-blind laws', 'des lois non racistes', 'mot'
  UNION ALL SELECT 'the fight against racism', 'la lutte contre le racisme', 'mot'
  UNION ALL SELECT 'anti-Semitism / an anti-Semite', 'l’antisémitisme / un antisémite', 'mot'
  UNION ALL SELECT 'an anti-Semitic remark', 'une remarque antisémite', 'mot'
  UNION ALL SELECT 'a Jew / Jewish', 'un Juif / juif', 'mot'
  UNION ALL SELECT 'to desecrate a grave', 'profaner une tombe', 'mot'
  UNION ALL SELECT 'the desecration of a cemetery', 'la profanation d’un cimetière', 'mot'
  UNION ALL SELECT 'anti-Muslim racism', 'le racisme anti-musulman', 'mot'
  UNION ALL SELECT 'a black / 2 blacks', 'un Noir / 2 Noirs', 'mot'
  UNION ALL SELECT 'an Afro-American', 'un Afro-Américain', 'mot'
  UNION ALL SELECT 'the black problem in the USA', 'le problème noir aux États-Unis', 'mot'
  UNION ALL SELECT 'black America / white America', 'l’Amérique des Noirs / des Blancs', 'mot'
  UNION ALL SELECT 'a ghetto', 'un ghetto', 'mot'
  UNION ALL SELECT 'ethnic minorities', 'les minorités ethniques', 'mot'
  UNION ALL SELECT 'racial integration / desegregation', 'l’intégration raciale', 'mot'
  UNION ALL SELECT 'positive discrimination / (US) affirmative action', 'la discrimination positive', 'mot'
  UNION ALL SELECT 'to fight for equality', 'se battre pour l’égalité', 'mot'
  UNION ALL SELECT 'multiculturalism', 'le multiculturalisme', 'mot'
  UNION ALL SELECT 'a multiracial society', 'une société multiraciale', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'racial segregation' AS terme, 'Racial segregation was abolished in the US in 1964 but there are still Americans who advocate white supremacy today.' AS phrase, 'La ségrégation raciale aux États-Unis a été abolie en 1964 mais il y a encore aujourd’hui des Américains qui prônent la suprématie de la race blanche.' AS traduction, 0 AS position
  UNION ALL SELECT 'racial prejudice / racial bias', 'It will be a long time before racial prejudice disappears in a country where slavery existed for more than two centuries.', 'Les préjugés raciaux ne disparaîtront pas de sitôt dans un pays qui a connu l’esclavage pendant plus de deux siècles.', 0
  UNION ALL SELECT 'a black / 2 blacks', 'It is not unusual for the American police to discriminate against black people out of sheer hatred, which often sparks off race riots.', 'Il n’est pas rare que la police américaine fasse preuve de discrimination envers les Noirs par haine pure et simple, ce qui entraîne souvent des émeutes raciales.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 10. La maltraitance des enfants
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La maltraitance des enfants', 'Vocabulaire thématique n° 10 · Les grands problèmes actuels', NULL, 110 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La maltraitance des enfants' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La maltraitance des enfants' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'trafficking / trading in children' AS terme, 'le commerce des enfants' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a child trafficker', 'un trafiquant d’enfants', 'mot'
  UNION ALL SELECT 'to fall victim to traffickers', 'être victime de trafiquants', 'mot'
  UNION ALL SELECT 'to fall into the hands of', 'tomber entre les mains de', 'mot'
  UNION ALL SELECT 'to be abused / to be maltreated', 'être victime de maltraitance', 'mot'
  UNION ALL SELECT 'sexual slavery', 'l’esclavage sexuel', 'mot'
  UNION ALL SELECT 'the child sex industry', 'le commerce à caractère pédophile', 'mot'
  UNION ALL SELECT 'sex tourism', 'le tourisme sexuel', 'mot'
  UNION ALL SELECT 'child sex rings', 'des réseaux pédophiles', 'mot'
  UNION ALL SELECT 'child prostitution', 'la prostitution des enfants', 'mot'
  UNION ALL SELECT 'child prostitutes', 'des enfants qui se prostituent', 'mot'
  UNION ALL SELECT 'a child sex slave', 'un enfant victime de l’esclavage sexuel', 'mot'
  UNION ALL SELECT 'paedophilia / a paedophile', 'la pédophilie / un pédophile', 'mot'
  UNION ALL SELECT 'to crack down on', 'sévir contre', 'mot'
  UNION ALL SELECT 'child slavery', 'l’esclavage des enfants', 'mot'
  UNION ALL SELECT 'child labour', 'le travail des enfants', 'mot'
  UNION ALL SELECT 'a child worker / a child labourer', 'un enfant qu’on fait travailler', 'mot'
  UNION ALL SELECT 'cheap labour', 'la main d’œuvre bon marché', 'mot'
  UNION ALL SELECT 'the children’s plight', 'la situation critique des enfants', 'mot'
  UNION ALL SELECT 'bonded labour', 'la servitude pour dette', 'mot'
  UNION ALL SELECT 'forced labour / marriage', 'le travail / le mariage forcé', 'mot'
  UNION ALL SELECT 'a child soldier', 'un enfant soldat', 'mot'
  UNION ALL SELECT 'to be bought from one’s family', 'être acheté à sa famille', 'mot'
  UNION ALL SELECT 'to abduct / to kidnap a child', 'enlever un enfant', 'mot'
  UNION ALL SELECT 'to batter a child', 'frapper un enfant', 'mot'
  UNION ALL SELECT 'to rape', 'violer', 'mot'
  UNION ALL SELECT 'to torture', 'torturer', 'mot'
  UNION ALL SELECT 'a middleman', 'un intermédiaire', 'mot'
  UNION ALL SELECT 'a brothel', 'un bordel', 'mot'
  UNION ALL SELECT 'a child abuser', 'un auteur de sévices sur enfants', 'mot'
  UNION ALL SELECT 'a child welfare group', 'une association de protection de l’enfance', 'mot'
  UNION ALL SELECT 'to suffer neglect', 'souffrir de négligence', 'mot'
  UNION ALL SELECT 'to protect children', 'protéger les enfants', 'mot'
  UNION ALL SELECT 'to rescue children', 'libérer les enfants', 'mot'
  UNION ALL SELECT 'to improve children’s lives', 'améliorer la vie des enfants', 'mot'
  UNION ALL SELECT 'the International Labour Organisation', 'l’Organisation internationale du travail', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'sex tourism' AS terme, 'Sex tourism is the world’s most sickening trade. It is rapidly becoming a global scourge and hits children and women alike.' AS phrase, 'Le tourisme sexuel est le commerce le plus répugnant qui soit. Il est en train de devenir très vite un fléau mondial et touche les enfants comme les femmes.' AS traduction, 0 AS position
  UNION ALL SELECT 'child prostitution', 'Child prostitution is rife in countries like Senegal and Gabon.', 'La prostitution des enfants est très répandue dans des pays tels que le Sénégal et le Gabon.', 0
  UNION ALL SELECT 'paedophilia / a paedophile', 'Endemic corruption often allows paedophiles to buy their way out of trouble by bribing police or judges.', 'Une corruption endémique permet souvent aux pédophiles d’acheter la police ou les juges pour ne pas avoir d’ennuis.', 0
  UNION ALL SELECT 'child labour', 'Africa has the highest rate of child labour in the world : 41% of 5-to-14 year-olds work in appalling conditions.', 'L’Afrique est l’endroit du monde où il y a le plus d’enfants qui travaillent : 41 % des enfants âgés de 5 à 14 ans travaillent dans des conditions abominables.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 11. La maltraitance des femmes
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La maltraitance des femmes', 'Vocabulaire thématique n° 11 · Les grands problèmes actuels', NULL, 111 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La maltraitance des femmes' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La maltraitance des femmes' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to violate women’s rights' AS terme, 'bafouer les droits de la femme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be maltreated / to be abused', 'être maltraitée', 'mot'
  UNION ALL SELECT 'to be victimized', 'être victime de persécution', 'mot'
  UNION ALL SELECT 'domestic violence', 'la violence conjugale', 'mot'
  UNION ALL SELECT 'to be raped / a rapist', 'être violée / un violeur', 'mot'
  UNION ALL SELECT 'a rape victim', 'la victime d’un viol', 'mot'
  UNION ALL SELECT 'a gang rape', 'un viol collectif / une tournante', 'mot'
  UNION ALL SELECT 'the date rape drug / GHB', 'la drogue du violeur / le GHB', 'mot'
  UNION ALL SELECT 'to be groped', 'être victime d’attouchements', 'mot'
  UNION ALL SELECT 'a groper', 'un frotteur / un frôleur', 'mot'
  UNION ALL SELECT 'sexual abuse', 'des sévices sexuels', 'mot'
  UNION ALL SELECT 'to be sexually abused', 'être victime de sévices sexuels', 'mot'
  UNION ALL SELECT 'to commit marital rape', 'violer son épouse', 'mot'
  UNION ALL SELECT 'a battered woman', 'une femme battue', 'mot'
  UNION ALL SELECT 'an arranged marriage', 'un mariage arrangé / forcé', 'mot'
  UNION ALL SELECT 'stoning / to be stoned', 'la lapidation / être lapidée', 'mot'
  UNION ALL SELECT 'female circumcision / excision', 'l’excision', 'mot'
  UNION ALL SELECT 'to be circumcised', 'être excisée', 'mot'
  UNION ALL SELECT 'female genital mutilation / FGM', 'les mutilations génitales féminines', 'mot'
  UNION ALL SELECT 'an ancestral tradition', 'une tradition ancestrale', 'mot'
  UNION ALL SELECT 'a barbaric practice', 'une pratique barbare', 'mot'
  UNION ALL SELECT 'discriminatory laws', 'des lois discriminatoires', 'mot'
  UNION ALL SELECT 'the sexual exploitation of women', 'l’exploitation sexuelle des femmes', 'mot'
  UNION ALL SELECT 'abusive treatment', 'des sévices', 'mot'
  UNION ALL SELECT 'to be forced to work excessive hours', 'être contrainte de trop travailler', 'mot'
  UNION ALL SELECT 'to overwork sb', 'surmener quelqu’un', 'mot'
  UNION ALL SELECT 'to be confined', 'être enfermée', 'mot'
  UNION ALL SELECT 'to be held in slave-like conditions', 'être pratiquement asservie', 'mot'
  UNION ALL SELECT 'trafficking in women', 'le trafic des femmes', 'mot'
  UNION ALL SELECT 'domestic slavery', 'l’esclavage domestique', 'mot'
  UNION ALL SELECT 'a sex worker', 'une travailleuse du sexe', 'mot'
  UNION ALL SELECT 'sexual harassment', 'le harcèlement sexuel', 'mot'
  UNION ALL SELECT 'to be sexually harassed', 'être harcelée sexuellement', 'mot'
  UNION ALL SELECT 'a sex object', 'un objet sexuel', 'mot'
  UNION ALL SELECT 'sex / sexual discrimination', 'la discrimination sexuelle', 'mot'
  UNION ALL SELECT 'to fight back', 'résister / se rebiffer', 'verbe_particule'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'domestic violence' AS terme, 'Domestic violence respects no social boundaries.' AS phrase, 'La violence conjugale ne connaît pas de frontières sociales.' AS traduction, 0 AS position
  UNION ALL SELECT 'domestic violence', 'Domestic violence must be classed as crime and the criminals punished.', 'La violence conjugale doit être considérée comme un délit et les coupables punis.', 1
  UNION ALL SELECT 'to be raped / a rapist', 'Many rapists claim that in fact their victims had consensual sex with them.', 'De nombreux violeurs prétendent que leurs victimes ont en fait eu avec eux des rapports sexuels consentis.', 0
  UNION ALL SELECT 'domestic slavery', 'More than 4 million women are sold in the world each year and are the victims of domestic slavery.', 'Plus de 4 millions de femmes sont vendues dans le monde chaque année et sont victimes d’esclavage domestique.', 0
  UNION ALL SELECT 'sexual harassment', 'It is high time to clamp down on sexual harassment at work.', 'Il est grand temps de réprimer le harcèlement sexuel au travail.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 12. L’égalité des sexes
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’égalité des sexes', 'Vocabulaire thématique n° 12 · Les grands problèmes actuels', NULL, 112 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’égalité des sexes' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’égalité des sexes' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'women’s liberation' AS terme, 'la libération de la femme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a liberated woman', 'une femme libérée', 'mot'
  UNION ALL SELECT 'equality between men and women / gender equality', 'l’égalité entre les hommes et les femmes', 'mot'
  UNION ALL SELECT 'women’s status', 'la condition féminine', 'mot'
  UNION ALL SELECT 'a patriarchal society', 'une société patriarcale', 'mot'
  UNION ALL SELECT 'sexism in the workplace', 'le sexisme sur le lieu de travail', 'mot'
  UNION ALL SELECT 'a sexist', 'un sexiste', 'mot'
  UNION ALL SELECT 'sexist attitudes', 'des comportements sexistes', 'mot'
  UNION ALL SELECT 'a male chauvinist (pig)', 'un phallocrate / un macho', 'mot'
  UNION ALL SELECT 'machismo / macho (adj.)', 'le machisme / macho (adj.)', 'mot'
  UNION ALL SELECT 'a woman hater / a misogynist', 'un misogyne', 'mot'
  UNION ALL SELECT 'to fill the gender gap', 'combler le fossé hommes-femmes', 'mot'
  UNION ALL SELECT 'feminism / a feminist', 'le féminisme / une féministe', 'mot'
  UNION ALL SELECT 'a women’s rights activist', 'un défenseur des droits des femmes', 'mot'
  UNION ALL SELECT 'equality of opportunity / equal opportunities', 'l’égalité des chances', 'mot'
  UNION ALL SELECT 'to be on an equal footing with sb', 'être sur un pied d’égalité avec qqn', 'mot'
  UNION ALL SELECT 'the Equal Pay Act', 'la loi sur l’égalité des salaires', 'mot'
  UNION ALL SELECT 'to get equal pay', 'avoir un salaire égal', 'mot'
  UNION ALL SELECT 'wage disparities', 'des disparités salariales', 'mot'
  UNION ALL SELECT 'the pay gap', 'les écarts de salaires', 'mot'
  UNION ALL SELECT 'female wages', 'les salaires des femmes', 'mot'
  UNION ALL SELECT 'to lag behind', 'être à la traîne (les salaires)', 'mot'
  UNION ALL SELECT 'a male preserve', 'une chasse gardée des hommes', 'mot'
  UNION ALL SELECT 'to break down barriers', 'faire tomber les barrières', 'mot'
  UNION ALL SELECT 'to be judged on merit', 'être jugé au mérite', 'mot'
  UNION ALL SELECT 'to compete with men', 'rivaliser avec les hommes', 'mot'
  UNION ALL SELECT 'to make the grade', 'être à la hauteur', 'mot'
  UNION ALL SELECT 'to get on with men', 's’entendre avec les hommes', 'mot'
  UNION ALL SELECT 'the right to vote / the right to study', 'le droit de vote / le droit d’étudier', 'mot'
  UNION ALL SELECT 'to take part in political life', 'participer à la vie politique', 'mot'
  UNION ALL SELECT 'to get ahead in politics', 'progresser en politique', 'mot'
  UNION ALL SELECT 'gender equality / parity (in politics)', 'la parité hommes-femmes (en poli.)', 'mot'
  UNION ALL SELECT 'participation in decision-making', 'la participation aux décisions', 'mot'
  UNION ALL SELECT 'a male-dominated profession', 'une profession surtout masculine', 'mot'
  UNION ALL SELECT 'the double day of women', 'la double journée des femmes', 'mot'
  UNION ALL SELECT 'women’s second shift', 'la deuxième journée des femmes', 'mot'
  UNION ALL SELECT 'to help out / to give a hand', 'donner un coup de main', 'mot'
  UNION ALL SELECT 'to pitch in', 'mettre la main à la pâte', 'verbe_particule'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'equality between men and women / gender equality' AS terme, 'Men would be all the better for it if gender equality became a reality in all fields.' AS phrase, 'Les hommes ne s’en porteraient que mieux si l’égalité des sexes devenait une réalité dans tous les domaines.' AS traduction, 0 AS position
  UNION ALL SELECT 'female wages', 'Employers are dragging their heels over increasing female wages.', 'Les patrons trainent les pieds quand il s’agit d’augmenter les salaires des femmes.', 0
  UNION ALL SELECT 'gender equality / parity (in politics)', 'You hear about parity in politics but making it to the top for a woman is fraught with difficulties. They have to prove themselves again and again.', 'On entend parler de parité en politique, mais parvenir au sommet pour une femme est un parcours du combattant. Elles doivent constamment faire leurs preuves.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 13. L’avortement
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’avortement', 'Vocabulaire thématique n° 13 · Les grands problèmes actuels', NULL, 113 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’avortement' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’avortement' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to be pregnant / to get pregnant' AS terme, 'être enceinte / tomber enceinte' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be two months pregnant', 'être enceinte de deux mois', 'mot'
  UNION ALL SELECT 'to be expecting (a baby)', 'attendre un enfant', 'mot'
  UNION ALL SELECT 'pregnancy', 'la grossesse', 'mot'
  UNION ALL SELECT 'a pregnancy test', 'un test de grossesse', 'mot'
  UNION ALL SELECT 'teenage pregnancy', 'la grossesse des adolescentes', 'mot'
  UNION ALL SELECT 'the termination of pregnancy', 'l’IVG', 'mot'
  UNION ALL SELECT 'to have an abortion / to abort', 'se faire avorter', 'mot'
  UNION ALL SELECT 'a backstreet abortion', 'un avortement clandestin', 'mot'
  UNION ALL SELECT 'an abortionist', 'un avorteur', 'mot'
  UNION ALL SELECT 'a botched abortion', 'un avortement bâclé', 'mot'
  UNION ALL SELECT 'an abortion clinic', 'une clinique pratiquant l’avortement', 'mot'
  UNION ALL SELECT 'a family planning clinic', 'un centre de planning familial', 'mot'
  UNION ALL SELECT 'the morning-after pill', 'la pilule du lendemain', 'mot'
  UNION ALL SELECT 'abortion for medical reasons', 'l’avortement thérapeutique', 'mot'
  UNION ALL SELECT 'a late-term abortion', 'un avortement tardif', 'mot'
  UNION ALL SELECT 'to legalise abortion', 'légaliser l’avortement', 'mot'
  UNION ALL SELECT 'an abortion act', 'une loi sur l’avortement', 'mot'
  UNION ALL SELECT 'to perform an abortion', 'pratiquer un avortement', 'mot'
  UNION ALL SELECT 'to be pro-life', 'être contre l’avortement', 'mot'
  UNION ALL SELECT 'to be pro-choice', 'être pour l’avortement', 'mot'
  UNION ALL SELECT 'to be anti-choice', 'être contre la liberté de choix', 'mot'
  UNION ALL SELECT 'a pro-lifer / a pro-life activist / an anti-abortionist', 'un adversaire de l’avortement', 'mot'
  UNION ALL SELECT 'a pro-choicer / a pro-choice activist', 'un partisan de l’avortement', 'mot'
  UNION ALL SELECT 'an abortion rights rally', 'une manifestation pour le droit à l’avortement', 'mot'
  UNION ALL SELECT 'the right to life / to abortion', 'le droit à la vie / à l’avortement', 'mot'
  UNION ALL SELECT 'freedom of choice', 'la liberté de choix', 'mot'
  UNION ALL SELECT 'an embryo', 'un embryon', 'mot'
  UNION ALL SELECT 'the moment of conception', 'l’instant de la conception', 'mot'
  UNION ALL SELECT 'to ban abortion', 'interdire l’avortement', 'mot'
  UNION ALL SELECT 'women’s rights', 'les droits des femmes', 'mot'
  UNION ALL SELECT 'to have a say in the matter', 'avoir voix au chapitre', 'mot'
  UNION ALL SELECT 'to have the final say', 'être celle qui décide', 'mot'
  UNION ALL SELECT 'to control one’s own body', 'être maître de son corps', 'mot'
  UNION ALL SELECT 'abortion, termination on request', 'l’IVG pour convenance personnelle', 'mot'
  UNION ALL SELECT 'parental consent', 'le consentement parental', 'mot'
  UNION ALL SELECT 'a foetal abnormality', 'une malformation fœtale', 'mot'
  UNION ALL SELECT 'sex-selective abortion (in India)', 'l’avortement sélectif (en Inde)', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'pregnancy' AS terme, 'In Britain and the United States most unwanted pregnancies concern teenage girls.' AS phrase, 'En Grande-Bretagne et aux États-Unis, la plupart des grossesses non désirées concernent les adolescentes.' AS traduction, 0 AS position
  UNION ALL SELECT 'pregnancy', 'The abortion pill RU-486 allows women to terminate a pregnancy at home.', 'La pilule abortive RU-486 permet à une femme de mettre fin à une grossesse à domicile.', 1
  UNION ALL SELECT 'to have an abortion / to abort', 'More than 35% of Americans think that abortion should be permitted only in case of rape, of incest or to safeguard the life of the mother.', 'Plus de 35 % des Américains pensent que l’avortement ne devrait être autorisé qu’en cas de viol, d’inceste ou pour protéger la vie de la mère.', 0
  UNION ALL SELECT 'to have an abortion / to abort', '« We cannot let them take over our bodies, » said one of the hundreds of thousands of abortion rights activists in Washington D.C.', '« Nous voulons rester maîtres de notre corps », a dit l’une des centaines de milliers de partisans du droit à l’avortement à Washington.', 1
  UNION ALL SELECT 'a pro-choicer / a pro-choice activist', 'Pro-choicers believe that control over their fertility is an essential part of individual freedom.', 'Les partisans de l’avortement pensent que maîtriser sa fécondité est une partie essentielle de la liberté individuelle.', 0
  UNION ALL SELECT 'the right to life / to abortion', 'Most abortions could be prevented with better contraception.', 'La plupart des avortements pourraient être évités avec une meilleure contraception.', 0
  UNION ALL SELECT 'the right to life / to abortion', 'Recent polls reveal that 61 percent of Americans favour limitations on the abortion licence.', 'De récents sondages montrent que 61 pour cent des Américains sont partisans de limiter le droit à l’avortement.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 14. Les femmes au foyer
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les femmes au foyer', 'Vocabulaire thématique n° 14 · Les grands problèmes actuels', NULL, 114 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les femmes au foyer' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les femmes au foyer' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to get married' AS terme, 'se marier' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to give birth', 'accoucher', 'mot'
  UNION ALL SELECT 'to breastfeed a baby', 'allaiter un bébé', 'mot'
  UNION ALL SELECT 'a feeding bottle', 'un biberon', 'mot'
  UNION ALL SELECT 'a nappy / (US) a diaper', 'une couche', 'mot'
  UNION ALL SELECT 'disposable nappies', 'des couches jetables', 'mot'
  UNION ALL SELECT 'to bring up a child', 'élever un enfant', 'mot'
  UNION ALL SELECT 'to look after the children / the house', 's’occuper des enfants / de la maison', 'mot'
  UNION ALL SELECT 'to devote one’s life to the children', 'consacrer sa vie aux enfants', 'mot'
  UNION ALL SELECT 'to do the cooking', 'faire la cuisine', 'mot'
  UNION ALL SELECT 'to prepare the meals', 'préparer les repas', 'mot'
  UNION ALL SELECT 'a refrigerator / a fridge', 'un réfrigérateur', 'mot'
  UNION ALL SELECT 'a freezer', 'un congélateur', 'mot'
  UNION ALL SELECT 'an oven / a microwave (oven)', 'un four / un (four à) micro-ondes', 'mot'
  UNION ALL SELECT 'a cooker / (US) a stove', 'une cuisinière (l’appareil)', 'mot'
  UNION ALL SELECT 'the sink', 'l’évier', 'mot'
  UNION ALL SELECT 'to do the housework', 'faire le ménage', 'mot'
  UNION ALL SELECT 'to do the cleaning', 'faire le nettoyage', 'mot'
  UNION ALL SELECT 'to tidy the house', 'ranger la maison', 'mot'
  UNION ALL SELECT 'to do the washing', 'faire la lessive', 'mot'
  UNION ALL SELECT 'a washing machine', 'un lave-linge', 'mot'
  UNION ALL SELECT 'to do the washing up', 'faire la vaisselle', 'mot'
  UNION ALL SELECT 'a dishwasher', 'un lave-vaisselle', 'mot'
  UNION ALL SELECT 'to do the ironing / to iron', 'faire le repassage / repasser', 'mot'
  UNION ALL SELECT 'an iron', 'un fer à repasser', 'mot'
  UNION ALL SELECT 'to do the hoovering', 'passer l’aspirateur', 'mot'
  UNION ALL SELECT 'a vacuum (cleaner) / a Hoover', 'un aspirateur', 'mot'
  UNION ALL SELECT 'to clean the windows', 'nettoyer les carreaux', 'mot'
  UNION ALL SELECT 'a cloth', 'un chiffon', 'mot'
  UNION ALL SELECT 'domestic / household appliances', 'les appareils électroménagers', 'mot'
  UNION ALL SELECT 'to share the domestic chores', 'partager les corvées ménagères', 'mot'
  UNION ALL SELECT 'household tasks', 'les tâches ménagères', 'mot'
  UNION ALL SELECT 'to do a room', 'faire une chambre', 'mot'
  UNION ALL SELECT 'to make a bed', 'faire un lit', 'mot'
  UNION ALL SELECT 'to go shopping', 'faire les courses', 'mot'
  UNION ALL SELECT 'to take the children to school', 'emmener les enfants à l’école', 'mot'
  UNION ALL SELECT 'to pick up the children from school', 'aller chercher les enfants à l’école', 'mot'
  UNION ALL SELECT 'to put the children to bed', 'mettre les enfants au lit', 'mot'
  UNION ALL SELECT 'to be tied to the house', 'être coincé à la maison', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to look after the children / the house' AS terme, 'Although it is an exhausting task, most women enjoy actively looking after the children.' AS phrase, 'Bien que ce soit une tâche épuisante, la plupart des femmes aiment énormément s’occuper des enfants.' AS traduction, 0 AS position
  UNION ALL SELECT 'to look after the children / the house', 'Being a housewife seems to be a thing of the past. Conversely, there are more house husbands than there used to be.', 'Être femme au foyer semble appartenir au passé. À l’inverse, il y a plus d’hommes au foyer que dans le temps.', 1
  UNION ALL SELECT 'to do the housework', 'Some women are understandably reluctant to sacrifice a promising career to simply do the housework and look after their children.', 'Il est compréhensible que certaines femmes rechignent à sacrifier une carrière prometteuse pour uniquement faire le ménage et s’occuper de leurs enfants.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 15. Les femmes et le travail
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les femmes et le travail', 'Vocabulaire thématique n° 15 · Les grands problèmes actuels', NULL, 115 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les femmes et le travail' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les femmes et le travail' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'modern woman' AS terme, 'la femme moderne' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a working woman / working mother', 'une femme / mère qui travaille', 'mot'
  UNION ALL SELECT 'to pour into / to flood the job market', 'envahir le marché du travail', 'mot'
  UNION ALL SELECT 'female employment', 'l’emploi féminin', 'mot'
  UNION ALL SELECT 'to have a paid job', 'avoir un emploi rémunéré', 'mot'
  UNION ALL SELECT 'to take up a career', 'embrasser une carrière', 'mot'
  UNION ALL SELECT 'a full time job', 'un emploi à plein temps', 'mot'
  UNION ALL SELECT 'a part time job', 'un emploi à mi-temps', 'mot'
  UNION ALL SELECT 'to work full time / part time', 'travailler à plein temps / à mi-temps', 'mot'
  UNION ALL SELECT 'a part-timer', 'un travailleur à temps partiel', 'mot'
  UNION ALL SELECT 'maternity leave', 'les congés de maternité', 'mot'
  UNION ALL SELECT 'to take time off after a birth', 'prendre un congé après une naissance', 'mot'
  UNION ALL SELECT 'a nanny', 'une nourrice', 'mot'
  UNION ALL SELECT 'a creche / (US) a day care center', 'une crèche', 'mot'
  UNION ALL SELECT 'a nursery', 'une garderie', 'mot'
  UNION ALL SELECT 'flexitime / (US) flextime', 'l’aménagement du temps de travail', 'mot'
  UNION ALL SELECT 'to work child friendly hours', 'avoir des horaires compatibles avec ceux des enfants', 'mot'
  UNION ALL SELECT 'to have school age children', 'avoir des enfants en âge scolaire', 'mot'
  UNION ALL SELECT 'to be economically active', 'avoir une activité professionnelle', 'mot'
  UNION ALL SELECT 'to be economically independent (of)', 'être économiquement indépendante', 'mot'
  UNION ALL SELECT 'to achieve financial independence', 'gagner l’indépendance financière', 'mot'
  UNION ALL SELECT 'to be dependent on one’s husband', 'dépendre de son mari', 'mot'
  UNION ALL SELECT 'to earn one’s own money', 'gagner son propre argent', 'mot'
  UNION ALL SELECT 'a dual-income couple', 'un couple bi-actif', 'mot'
  UNION ALL SELECT 'to be a breadwinner', 'être soutien de famille', 'mot'
  UNION ALL SELECT 'to be underpaid', 'être sous-payée', 'mot'
  UNION ALL SELECT 'to make it to the top', 'arriver au sommet / réussir', 'mot'
  UNION ALL SELECT 'to hold a top job', 'occuper un poste à responsabilité', 'mot'
  UNION ALL SELECT 'a menial job / a lower-status job', 'un emploi subalterne', 'mot'
  UNION ALL SELECT 'to be up to the job / equal to the job', 'faire l’affaire / être à la hauteur', 'mot'
  UNION ALL SELECT 'a career woman', 'une carriériste', 'mot'
  UNION ALL SELECT 'to multitask', 'être capable de mener plusieurs tâches de front', 'mot'
  UNION ALL SELECT 'to combine / to balance / to juggle work and family', 'concilier travail et vie de famille', 'mot'
  UNION ALL SELECT 'to require stamina', 'nécessiter de la résistance', 'mot'
  UNION ALL SELECT 'to be always on the run', 'courir perpétuellement', 'mot'
  UNION ALL SELECT 'self-fulfilment / self-realization', 'l’épanouissement personnel', 'mot'
) x WHERE @vide;

-- 16. La famille
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La famille', 'Vocabulaire thématique n° 16 · Les grands problèmes actuels', NULL, 116 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La famille' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La famille' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the parents / the children' AS terme, 'les parents / les enfants' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the father / the mother', 'le père / la mère', 'mot'
  UNION ALL SELECT 'the husband / the wife', 'le mari / la femme', 'mot'
  UNION ALL SELECT 'a son / a daughter / a brother / a sister', 'un fils / une fille / un frère / une sœur', 'mot'
  UNION ALL SELECT 'a large family', 'une famille nombreuse', 'mot'
  UNION ALL SELECT 'a family member', 'un membre de la famille', 'mot'
  UNION ALL SELECT 'family life', 'la vie de famille / la vie familiale', 'mot'
  UNION ALL SELECT 'a close family / a close-knit family', 'une famille très unie', 'mot'
  UNION ALL SELECT 'to start a family', 'fonder un foyer', 'mot'
  UNION ALL SELECT 'upbringing / parenting', 'l’éducation des enfants', 'mot'
  UNION ALL SELECT 'parental leave', 'le congé parental', 'mot'
  UNION ALL SELECT 'the generation gap', 'le conflit des générations', 'mot'
  UNION ALL SELECT 'to bring up / (US) to raise a child', 'élever un enfant', 'mot'
  UNION ALL SELECT 'the break-up of the family unit', 'la rupture de la cellule familiale', 'mot'
  UNION ALL SELECT 'a single-parent family / a one-parent family', 'une famille monoparentale', 'mot'
  UNION ALL SELECT 'a blended family', 'une famille recomposée', 'mot'
  UNION ALL SELECT 'same-sex parents', 'une famille homoparentale', 'mot'
  UNION ALL SELECT 'an unmarried mother', 'une mère célibataire', 'mot'
  UNION ALL SELECT 'surrogacy', 'la GPA (la gestation pour autrui)', 'mot'
  UNION ALL SELECT 'a surrogate mother', 'une mère porteuse', 'mot'
  UNION ALL SELECT 'to get engaged', 'se fiancer', 'mot'
  UNION ALL SELECT 'marriage', 'le mariage (l’institution)', 'mot'
  UNION ALL SELECT 'to go to a wedding', 'aller à un mariage', 'mot'
  UNION ALL SELECT 'to get married to sb / to marry sb', 'épouser qn', 'mot'
  UNION ALL SELECT 'to be married to sb', 'être marié à qn', 'mot'
  UNION ALL SELECT 'to be single', 'être célibataire', 'mot'
  UNION ALL SELECT 'married life', 'la vie conjugale', 'mot'
  UNION ALL SELECT 'to get on / to get along well with sb', 'bien s’entendre avec qn', 'mot'
  UNION ALL SELECT 'to live together / to cohabit', 'vivre en concubinage', 'mot'
  UNION ALL SELECT 'to be in a relationship', 'avoir qn dans sa vie', 'mot'
  UNION ALL SELECT 'a common-law husband / wife', 'un concubin / une concubine', 'mot'
  UNION ALL SELECT 'a partner', 'un compagnon / une compagne', 'mot'
  UNION ALL SELECT 'civil partnership', 'l’union civile (GB) / le PACS (Fr)', 'mot'
  UNION ALL SELECT 'same-sex marriage / gay marriage', 'le mariage homosexuel / pour tous', 'mot'
  UNION ALL SELECT 'to break up / to split up (with sb)', 'rompre (avec qn)', 'mot'
  UNION ALL SELECT 'divorce / to (get a) divorce', 'le divorce / divorcer', 'mot'
  UNION ALL SELECT 'to have custody of the children', 'avoir la garde des enfants', 'mot'
  UNION ALL SELECT 'to pay alimony', 'verser une pension alimentaire', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the parents / the children' AS terme, 'There are still many stories of couples who get married, have children and live happily ever after.' AS phrase, 'Il y a encore de nombreuses histoires de couples qui se marient, ont des enfants et vivent heureux le restant de leurs jours.' AS traduction, 0 AS position
  UNION ALL SELECT 'the parents / the children', 'When husband and wife live in perfect harmony, the children are bound to benefit from it.', 'Lorsque mari et femme vivent en parfaite intelligence, les enfants ne peuvent qu’en bénéficier.', 1
  UNION ALL SELECT 'the husband / the wife', 'The divorce rate is particularly high in big cities because communication between husband and wife is often very limited.', 'Le taux de divorce est particulièrement élevé dans les grandes villes parce que la communication à l’intérieur du couple est souvent très limitée.', 0
  UNION ALL SELECT 'a large family', 'Large families are few and far between these days. There are more and more single-child families.', 'Les familles nombreuses sont de moins en fréquentes de nos jours. Il y a de plus en plus de familles d’un enfant.', 0
  UNION ALL SELECT 'to bring up / (US) to raise a child', 'There is no reason why same sex-couples shouldn’t be able to bring up properly the children they adopt.', 'Il n’y a pas de raison que les couples homoparentaux ne soient pas capables d’élever correctement les enfants qu’ils adoptent.', 0
  UNION ALL SELECT 'marriage', 'In France and in Britain, one in three marriages ends in divorce.', 'En France et en Grande-Bretagne, un mariage sur trois se termine par un divorce.', 0
  UNION ALL SELECT 'to get married to sb / to marry sb', 'The age at which people get married has been rising steadily for 30 years.', 'L’âge auquel les gens se marient augmente régulièrement depuis 30 ans.', 0
  UNION ALL SELECT 'to live together / to cohabit', 'Many people do not see the point in tying the knot and prefer to cohabit.', 'Beaucoup de gens ne voient pas l’intérêt de se passer la corde au cou et préfèrent vivre en concubinage.', 0
  UNION ALL SELECT 'divorce / to (get a) divorce', 'Among the oft-cited explanations for the high divorce rate are urbanisation, individualism, unfaithfulness and the decline of religion.', 'Parmi les explications au taux de divorce élevé, on cite souvent l’urbanisation, l’individualisme, l’infidélité et le déclin de la religion.', 0
  UNION ALL SELECT 'divorce / to (get a) divorce', 'If people did not live only for themselves and were prepared to make compromises, lots of divorces would be avoided.', 'Si les gens ne vivaient pas que pour eux et étaient prêts à faire des compromis, de nombreux divorces pourraient être évités.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 17. La dénatalité
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La dénatalité', 'Vocabulaire thématique n° 17 · Les grands problèmes actuels', NULL, 117 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La dénatalité' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La dénatalité' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the depopulation crisis' AS terme, 'la dénatalité / la crise de la natalité' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the fall in the birth rate', 'la diminution des naissances', 'mot'
  UNION ALL SELECT 'a demographic crisis', 'une crise démographique', 'mot'
  UNION ALL SELECT 'an unprecedented decline', 'une baisse sans précédent', 'mot'
  UNION ALL SELECT 'to fall by / to shrink by (5%)', 'baisser de / diminuer de (5 %)', 'mot'
  UNION ALL SELECT 'a fall in / a decrease in the population', 'une diminution de la population', 'mot'
  UNION ALL SELECT 'to fall sharply', 'diminuer fortement', 'mot'
  UNION ALL SELECT 'to collapse / to slump', 's’effondrer', 'mot'
  UNION ALL SELECT 'to plummet / to plunge', 'être en chute libre', 'mot'
  UNION ALL SELECT 'a baby bust', 'une chute de la natalité', 'mot'
  UNION ALL SELECT 'a birth dearth', 'un nombre de naissances insuffisant', 'mot'
  UNION ALL SELECT 'the generation replacement rate', 'le taux de remplacement des générations', 'mot'
  UNION ALL SELECT 'an ageing population', 'une population vieillissante', 'mot'
  UNION ALL SELECT 'to delay giving birth', 'avoir des enfants plus tard', 'mot'
  UNION ALL SELECT 'to pursue higher education', 'faire des études supérieures', 'mot'
  UNION ALL SELECT 'to opt against giving birth', 'décider de ne pas avoir d’enfants', 'mot'
  UNION ALL SELECT 'to be reluctant to have children', 'hésiter à avoir des enfants', 'mot'
  UNION ALL SELECT 'to live for oneself', 'vivre pour soi', 'mot'
  UNION ALL SELECT 'effective contraceptive devices', 'des moyens de contraception efficaces', 'mot'
  UNION ALL SELECT 'to be incompatible with a career', 'être incompatible avec une carrière', 'mot'
  UNION ALL SELECT 'the fear of unemployment / the future', 'la peur du chômage / de l’avenir', 'mot'
  UNION ALL SELECT 'prohibitive housing costs', 'des coûts du logement prohibitifs', 'mot'
  UNION ALL SELECT 'to address the crisis', 's’attaquer à la crise', 'mot'
  UNION ALL SELECT 'a strong birth policy', 'une politique nataliste volontariste', 'mot'
  UNION ALL SELECT 'to urge / to encourage people to have more children', 'inciter les gens à avoir plus d’enfants', 'mot'
  UNION ALL SELECT 'to take measures / to take steps', 'prendre des mesures', 'mot'
  UNION ALL SELECT 'incentives', 'des mesures incitatives', 'mot'
  UNION ALL SELECT 'to promote flexitime', 'promouvoir l’aménagement du temps de travail', 'mot'
  UNION ALL SELECT 'to promote long-term employment', 'promouvoir l’emploi pérenne', 'mot'
  UNION ALL SELECT 'early schooling', 'la scolarisation précoce', 'mot'
  UNION ALL SELECT 'to set up childcare facilities', 'bâtir des crèches', 'mot'
  UNION ALL SELECT 'tax breaks', 'des réductions d’impôts', 'mot'
  UNION ALL SELECT 'to extend maternity / paternity leave', 'allonger les congés de maternité / de paternité', 'mot'
  UNION ALL SELECT 'to increase child benefit', 'augmenter les allocations familiales', 'mot'
  UNION ALL SELECT 'maternity benefits / maternity pay', 'les allocations (de) maternité', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a fall in / a decrease in the population' AS terme, 'Population keeps falling in most western countries and keeps rising in the 48 least developed countries. It should be the other way round.' AS phrase, 'La population continue de baisser dans la plupart des pays occidentaux et continue d’augmenter dans les 48 pays les moins développés. Cela devrait être l’inverse.' AS traduction, 0 AS position
  UNION ALL SELECT 'to plummet / to plunge', 'Europe’s plummeting fertility rate (1.55 in 2020) is a time bomb, threatening economic growth and social welfare.', 'L’effondrement du taux de fécondité en Europe (1,55 en 2020) est une bombe à retardement qui menace la croissance économique et la protection sociale.', 0
  UNION ALL SELECT 'the fear of unemployment / the future', 'A country that doesn’t have children, that grows old, is a country without a future.', 'Un pays qui n’a pas d’enfants et qui vieillit est un pays sans avenir.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 18. Délinquance et criminalité
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Délinquance et criminalité', 'Vocabulaire thématique n° 18 · Les grands problèmes actuels', NULL, 118 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Délinquance et criminalité' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Délinquance et criminalité' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'a crime' AS terme, 'un délit' AS traduction, 'mot' AS type
  UNION ALL SELECT 'crime / criminality', 'les délits / la criminalité', 'mot'
  UNION ALL SELECT 'the crime rate', 'le taux de criminalité', 'mot'
  UNION ALL SELECT 'urban violence', 'la violence urbaine', 'mot'
  UNION ALL SELECT '(juvenile) delinquency', 'la délinquance (juvénile)', 'mot'
  UNION ALL SELECT 'a (teenage) delinquent', 'un (jeune) délinquant', 'mot'
  UNION ALL SELECT 'a yob / a yobbo / a thug', 'un voyou / un loubard', 'mot'
  UNION ALL SELECT 'verbal abuse', 'la violence verbale', 'mot'
  UNION ALL SELECT 'aggressiveness', 'l’agressivité', 'mot'
  UNION ALL SELECT 'a law-breaker / a criminal', 'qn qui transgresse la loi', 'mot'
  UNION ALL SELECT 'to break the law', 'transgresser la loi', 'mot'
  UNION ALL SELECT 'a murder', 'un meurtre', 'mot'
  UNION ALL SELECT 'violent crime', 'les délits avec violence', 'mot'
  UNION ALL SELECT 'knife crime', 'les attaques au couteau', 'mot'
  UNION ALL SELECT 'organized crime', 'le crime organisé / grand banditisme', 'mot'
  UNION ALL SELECT 'white-collar crime', 'les délits financiers', 'mot'
  UNION ALL SELECT 'tax evasion / a tax dodger', 'la fraude fiscale / un fraudeur du fisc', 'mot'
  UNION ALL SELECT 'embezzlement', 'le détournement de fonds', 'mot'
  UNION ALL SELECT 'insider dealing / insider trading', 'le délit d’initiés', 'mot'
  UNION ALL SELECT 'money laundering', 'le blanchiment d’argent', 'mot'
  UNION ALL SELECT 'counterfeiting', 'la contrefaçon', 'mot'
  UNION ALL SELECT 'cybercrime', 'la cybercriminalité', 'mot'
  UNION ALL SELECT 'a credit card scam', 'une arnaque à la carte de crédit', 'mot'
  UNION ALL SELECT 'petty crime', 'la petite délinquance', 'mot'
  UNION ALL SELECT 'to turn to crime', 'basculer dans la criminalité', 'mot'
  UNION ALL SELECT 'to commit a murder / a crime', 'commettre un meurtre / un délit', 'mot'
  UNION ALL SELECT 'a mugging', 'une attaque avec violence', 'mot'
  UNION ALL SELECT 'to attack sb / to assault sb / to mug sb', 'attaquer qn / agresser qn', 'mot'
  UNION ALL SELECT 'armed robbery', 'le vol à main armé', 'mot'
  UNION ALL SELECT 'burglary / a burglar', 'le cambriolage / un cambrioleur', 'mot'
  UNION ALL SELECT 'to burgle / (US) to burglarize', 'cambrioler (une maison)', 'mot'
  UNION ALL SELECT 'to break into a place / to raid a bank', 's’introduire par effraction quelque part / braquer une banque', 'mot'
  UNION ALL SELECT 'shoplifting', 'le vol à l’étalage', 'mot'
  UNION ALL SELECT 'to steal sth from sb', 'voler qch à qn', 'mot'
  UNION ALL SELECT 'a theft / a thief', 'un vol / un voleur', 'mot'
  UNION ALL SELECT 'racketeering / a racketeer', 'le racket / un racketteur', 'mot'
  UNION ALL SELECT 'to extort money from sb', 'racketter qn', 'mot'
  UNION ALL SELECT 'a riot / a rioter', 'une émeute / un casseur', 'mot'
  UNION ALL SELECT 'vandalism / to vandalize', 'le vandalisme / vandaliser', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a crime' AS terme, 'Crime figures are perpetually on the increase in developed countries.' AS phrase, 'Les chiffres de la criminalité sont en perpétuelle augmentation dans les pays développés.' AS traduction, 0 AS position
  UNION ALL SELECT 'a crime', 'Zero tolerance may be a good thing but it would be better to address the real causes of crime.', 'La tolérance zéro est peut-être une bonne chose, mais mieux vaudrait s’attaquer aux causes réelles de la criminalité.', 1
  UNION ALL SELECT 'crime / criminality', 'A return to traditional values like hard work and respect might help reduce delinquency and crime.', 'Un retour aux valeurs traditionnelles telles que le travail et le respect contribuerait peut-être à faire diminuer la délinquance et la criminalité.', 0
  UNION ALL SELECT '(juvenile) delinquency', 'Western governments ought to be tougher on delinquency.', 'Les gouvernements occidentaux devraient davantage réprimer la délinquance.', 0
  UNION ALL SELECT '(juvenile) delinquency', 'There are trouble spots and no-go areas where delinquency, drug trafficking and gangkillings are rampant where the police are not welcome.', 'Il y a des quartiers chauds et des zones de non-droit où règnent la délinquance, le trafic de drogue et les règlements de comptes où la police n’est pas la bienvenue.', 1
  UNION ALL SELECT 'petty crime', 'Petty crime in the suburbs makes people’s lives a misery and ought to be cracked down on hard by the police.', 'La petite délinquance dans les banlieues empoisonne la vie des gens et devrait être réprimée sévèrement par la police.', 0
  UNION ALL SELECT 'to burgle / (US) to burglarize', 'Some people will stop at nothing and don’t hesitate to resort to carjacking to steal cars or to ram-raiding to burgle shops.', 'Certains ne reculent devant rien et n’hésitent pas à recourir au carjacking pour voler des voitures ou aux attaques à la voiture bélier pour dévaliser des magasins.', 0
  UNION ALL SELECT 'a theft / a thief', 'The number of car thefts is falling, admittedly, but this is mainly due to more sophisticated car alarms.', 'Certes, les vols de voitures sont en baisse mais c’est surtout parce que les voitures sont équipées d’alarmes plus sophistiquées.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 19. Les jeunes aujourd’hui
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les jeunes aujourd’hui', 'Vocabulaire thématique n° 19 · Les grands problèmes actuels', NULL, 119 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les jeunes aujourd’hui' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les jeunes aujourd’hui' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'childhood' AS terme, 'l’enfance' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a child / children', 'un enfant / des enfants', 'mot'
  UNION ALL SELECT 'adolescence / the teenage years', 'l’adolescence', 'mot'
  UNION ALL SELECT 'an awkward age / a difficult age', 'un âge ingrat', 'mot'
  UNION ALL SELECT 'an adolescent / a teenager', 'un adolescent / un ado', 'mot'
  UNION ALL SELECT 'a teenage boy / a teenage girl', 'un ado / une ado', 'mot'
  UNION ALL SELECT 'youth', 'la jeunesse', 'mot'
  UNION ALL SELECT 'a gang of youths', 'une bande de jeunes (sens péjoratif)', 'mot'
  UNION ALL SELECT 'youth culture', 'la culture des jeunes', 'mot'
  UNION ALL SELECT 'a young person', 'un jeune', 'mot'
  UNION ALL SELECT 'the young / young people', 'les jeunes', 'mot'
  UNION ALL SELECT 'the youth of today / today’s young people', 'la jeunesse d’aujourd’hui / les jeunes d’aujourd’hui', 'mot'
  UNION ALL SELECT 'a Millennial / a generation Yer / a gen Yer', 'un enfant du millénaire / qn qui appartient à la génération Y', 'mot'
  UNION ALL SELECT 'to grow up', 'grandir', 'verbe_particule'
  UNION ALL SELECT 'to be still in one’s teens', 'ne pas encore avoir 20 ans', 'mot'
  UNION ALL SELECT 'to be grown-up', 'être adulte', 'mot'
  UNION ALL SELECT 'a grown-up / an adult', 'un adulte', 'mot'
  UNION ALL SELECT 'adulthood', 'l’âge adulte', 'mot'
  UNION ALL SELECT 'maturity / immaturity', 'la maturité / l’immaturité', 'mot'
  UNION ALL SELECT 'to be mature / to be immature', 'être mûr / être immature', 'mot'
  UNION ALL SELECT 'the malaise in young people', 'le malaise / le mal-être des jeunes', 'mot'
  UNION ALL SELECT 'to feel good / bad about oneself', 'se sentir bien / mal dans sa peau', 'mot'
  UNION ALL SELECT 'teen violence / teenage violence', 'la violence des jeunes', 'mot'
  UNION ALL SELECT 'truancy', 'l’absentéisme scolaire', 'mot'
  UNION ALL SELECT 'juvenile delinquency', 'la délinquance juvénile', 'mot'
  UNION ALL SELECT 'disruptive behaviour', 'des incivilités', 'mot'
  UNION ALL SELECT 'teenage suicide', 'le suicide des jeunes', 'mot'
  UNION ALL SELECT 'to self-harm', 's’auto-mutiler', 'mot'
  UNION ALL SELECT 'bulimia / to be bulimic', 'la boulimie / être boulimique', 'mot'
  UNION ALL SELECT 'anorexia / to be anorexic', 'l’anorexie / être anorexique', 'mot'
  UNION ALL SELECT 'to feel stressed', 'être stressé(e)', 'mot'
  UNION ALL SELECT 'to be disillusioned / disenchanted', 'être désabusé / désenchanté', 'mot'
  UNION ALL SELECT 'desperation', 'la désespérance', 'mot'
  UNION ALL SELECT 'idleness', 'le désœuvrement', 'mot'
  UNION ALL SELECT 'to have no points of reference', 'ne pas avoir de repères', 'mot'
  UNION ALL SELECT 'to integrate into / with society', 's’insérer / s’intégrer dans la société', 'mot'
  UNION ALL SELECT 'prejudice / bias against young people', 'le racisme anti-jeunes', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a child / children' AS terme, 'Children are exposed to aspects of adult life that used to be hidden from them — sex, profanity and violence.' AS phrase, 'Les enfants sont exposés à des aspects de la vie adulte qui leur étaient naguère cachés : le sexe, la grossièreté et la violence.' AS traduction, 0 AS position
  UNION ALL SELECT 'a child / children', 'Illegal drugs and video game addiction top the list of parents’ worries about their children.', 'Les drogues illégales et l’addiction aux jeux vidéo sont les préoccupations majeures des parents au sujet de leurs enfants.', 1
  UNION ALL SELECT 'an adolescent / a teenager', 'Teenagers are under unprecedented social pressures: school-related stress, social networking sites and family breakup among other things.', 'Les ados sont confrontés à des pressions sociales sans précédent : stress lié aux résultats scolaires, réseaux sociaux et rupture de la cellule familiale entre autres.', 0
  UNION ALL SELECT 'an adolescent / a teenager', 'Teenagers do not always have the parental guidance they need.', 'Les parents ne donnent pas toujours aux adolescents les conseils dont ils ont besoin.', 1
  UNION ALL SELECT 'the young / young people', 'Young people are having to cope with unemployment, AIDS, Covid-19 and whatnot, which often accounts for their deep disenchantment.', 'Aujourd’hui, les jeunes sont confrontés au chômage, au sida, à la Covid-19 et que sais-je encore, ce qui explique souvent leur profond désenchantement.', 0
  UNION ALL SELECT 'the young / young people', 'How come that young people feel increasingly depressed these days?', 'Comment se fait-il que les jeunes se sentent de plus en plus déprimés de nos jours ?', 1
  UNION ALL SELECT 'to feel good / bad about oneself', 'Don’t generalize ! Many young people feel good about themselves.', 'Ne généralisez pas ! Beaucoup de jeunes sont bien dans leur peau.', 0
  UNION ALL SELECT 'prejudice / bias against young people', 'No more bias against young people! They need to be trusted.', 'Halte au racisme anti-jeunes ! Ils ont besoin qu’on leur fasse confiance.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 20. La peine de mort
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La peine de mort', 'Vocabulaire thématique n° 20 · Les grands problèmes actuels', NULL, 120 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La peine de mort' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La peine de mort' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'capital punishment' AS terme, 'la peine capitale' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a death sentence', 'une condamnation à mort', 'mot'
  UNION ALL SELECT 'to be punishable by death', 'être passible de mort', 'mot'
  UNION ALL SELECT 'to be condemned / sentenced to death', 'être condamné à mort', 'mot'
  UNION ALL SELECT 'to be on death row (in the USA)', 'être dans le couloir de la mort', 'mot'
  UNION ALL SELECT 'a condemned person / a death row inmate', 'un condamné à mort', 'mot'
  UNION ALL SELECT 'to be granted a reprieve', 'obtenir un sursis / un délai de grâce', 'mot'
  UNION ALL SELECT 'to pardon sb', 'gracier qn', 'mot'
  UNION ALL SELECT 'to be executed', 'être exécuté', 'mot'
  UNION ALL SELECT 'the executioner', 'le bourreau', 'mot'
  UNION ALL SELECT 'to carry out an execution', 'procéder à une exécution', 'mot'
  UNION ALL SELECT 'to be hanged', 'être pendu', 'mot'
  UNION ALL SELECT 'the electric chair / (US) the chair', 'la chaise électrique', 'mot'
  UNION ALL SELECT 'the gas chamber', 'la chambre à gaz', 'mot'
  UNION ALL SELECT 'to be given a lethal injection', 'être exécuté par injection mortelle', 'mot'
  UNION ALL SELECT 'to be sent before the firing squad', 'passer devant le peloton d’exécution', 'mot'
  UNION ALL SELECT 'the abolition of the death penalty', 'l’abolition de la peine de mort', 'mot'
  UNION ALL SELECT 'an abolitionist nation', 'un pays abolitionniste', 'mot'
  UNION ALL SELECT 'to abolish capital punishment', 'abolir la peine capitale', 'mot'
  UNION ALL SELECT 'to reinstate / to restore the death penalty', 'rétablir la peine de mort', 'mot'
  UNION ALL SELECT 'the reinstatement / the restoration of the death penalty', 'le rétablissement de la peine de mort', 'mot'
  UNION ALL SELECT 'the advocates of the death penalty', 'les partisans de la peine de mort', 'mot'
  UNION ALL SELECT 'the opponents to the death penalty', 'les opposants à la peine de mort', 'mot'
  UNION ALL SELECT 'to be in favour of', 'être en faveur de', 'mot'
  UNION ALL SELECT 'to be opposed to', 'être opposé à', 'mot'
  UNION ALL SELECT 'to be guilty (of murder)', 'être coupable (de meurtre)', 'mot'
  UNION ALL SELECT 'guilt', 'la culpabilité', 'mot'
  UNION ALL SELECT 'a culprit', 'un coupable', 'mot'
  UNION ALL SELECT 'a murderer', 'un meurtrier', 'mot'
  UNION ALL SELECT 'a sexual offender / a rapist', 'un délinquant sexuel / un violeur', 'mot'
  UNION ALL SELECT 'innocence / to be innocent', 'l’innocence / être innocent', 'mot'
  UNION ALL SELECT 'a miscarriage of justice', 'une erreur judiciaire', 'mot'
  UNION ALL SELECT 'to deter sb from doing sth', 'dissuader qn de faire qch', 'mot'
  UNION ALL SELECT 'an habitual offender', 'un multirécidiviste', 'mot'
  UNION ALL SELECT 'life imprisonment', 'la prison à vie', 'mot'
  UNION ALL SELECT 'a life sentence', 'une condamnation à perpétuité', 'mot'
  UNION ALL SELECT 'to be jailed for life', 'être condamné à la prison à vie', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'capital punishment' AS terme, 'Capital punishment is a blight on America’s image in the world.' AS phrase, 'La peine capitale ternit l’image de l’Amérique dans le monde.' AS traduction, 0 AS position
  UNION ALL SELECT 'capital punishment', 'Capital punishment does not constitute an effective instrument for fighting murderous crimes.', 'La peine capitale ne constitue pas un instrument efficace de lutte contre les crimes de sang.', 1
  UNION ALL SELECT 'to be on death row (in the USA)', 'After being on death row for 17 years, DNA testing proved he was not the man who had murdered that poor woman.', 'Après avoir passé 17 ans dans le couloir de la mort, les tests ADN ont prouvé qu’il n’était pas l’homme qui avait assassiné cette pauvre femme.', 0
  UNION ALL SELECT 'to be executed', 'Had he been executed, no one would have known he had died for a murder committed by another.', 'S’il avait été exécuté, personne n’aurait su qu’il était mort pour un meurtre commis par un autre.', 0
  UNION ALL SELECT 'the executioner', 'In 2021 the death penalty was still applied in about 50 countries, among which the United States. China remains the world’s top executioner.', 'En 2021, la peine de mort était encore appliquée dans une cinquantaine de pays, dont les États-Unis. La Chine demeure le pays où on exécute le plus dans le monde.', 0
  UNION ALL SELECT 'innocence / to be innocent', 'The execution of an innocent person is the worst act that any community of free men can commit.', 'L’exécution d’un innocent est le pire acte que n’importe quelle communauté d’hommes libres puisse commettre.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 21. La ville
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La ville', 'Vocabulaire thématique n° 21 · Les grands problèmes actuels', NULL, 121 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La ville' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La ville' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the city centre / (US) downtown' AS terme, 'le centre-ville' AS traduction, 'mot' AS type
  UNION ALL SELECT 'inner cities', 'un quartier déshérité du centre-ville', 'mot'
  UNION ALL SELECT 'a city dweller / (US) an urbanite', 'un citadin', 'mot'
  UNION ALL SELECT 'a metropolis / a megalopolis', 'une métropole / une mégalopole', 'mot'
  UNION ALL SELECT 'an urban area', 'une zone urbaine', 'mot'
  UNION ALL SELECT 'to become urbanised', 's’urbaniser', 'mot'
  UNION ALL SELECT 'a built-up area', 'une agglomération (urbaine)', 'mot'
  UNION ALL SELECT 'a housing estate / a housing development', 'un lotissement / une cité', 'mot'
  UNION ALL SELECT 'a council house / a council flat', 'un(e) HLM', 'mot'
  UNION ALL SELECT 'a tower block / a high rise', 'une tour (d’habitation)', 'mot'
  UNION ALL SELECT 'a high-rise estate', 'un grand ensemble', 'mot'
  UNION ALL SELECT 'a block of flats', 'un pâté de maisons', 'mot'
  UNION ALL SELECT 'a pavement / (US) a sidewalk', 'un trottoir', 'mot'
  UNION ALL SELECT 'a skyscraper', 'un gratte-ciel', 'mot'
  UNION ALL SELECT 'a dormitory town / (US) a bedroom community', 'une cité-dortoir', 'mot'
  UNION ALL SELECT 'rural depopulation', 'l’exode rural', 'mot'
  UNION ALL SELECT 'an industrial estate / (US) an industrial park', 'une zone industrielle', 'mot'
  UNION ALL SELECT 'a residential area', 'un quartier d’habitation', 'mot'
  UNION ALL SELECT 'a town planner', 'un urbaniste', 'mot'
  UNION ALL SELECT 'town planning / city planning', 'l’urbanisme', 'mot'
  UNION ALL SELECT 'a cityscape', 'un paysage urbain', 'mot'
  UNION ALL SELECT 'the layout of a town', 'la disposition / conception d’une ville', 'mot'
  UNION ALL SELECT 'an urban renewal programme', 'un programme de rénovation urbaine', 'mot'
  UNION ALL SELECT 'to renovate / to rehabilitate', 'rénover / réhabiliter', 'mot'
  UNION ALL SELECT 'the renovation / the rehabilitation', 'la rénovation / la réhabilitation', 'mot'
  UNION ALL SELECT 'to pull down a building', 'démolir un bâtiment', 'mot'
  UNION ALL SELECT 'urban sprawl', 'la périurbanisation', 'mot'
  UNION ALL SELECT 'a hot spot / a trouble spot', 'un quartier chaud', 'mot'
  UNION ALL SELECT 'a no-go area', 'une zone de non-droit', 'mot'
  UNION ALL SELECT 'a suburb', 'une banlieue / un faubourg', 'mot'
  UNION ALL SELECT 'a neighbourhood', 'un quartier', 'mot'
  UNION ALL SELECT 'a shopping centre / a shopping precinct', 'un centre commercial', 'mot'
  UNION ALL SELECT 'a (shopping) mall', 'une galerie marchande', 'mot'
  UNION ALL SELECT 'the commuter belt', 'la grande banlieue', 'mot'
  UNION ALL SELECT 'green spaces', 'les espaces verts', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'inner cities' AS terme, 'They have put substantial funds into upgrading one of the most run-down inner cities in England.' AS phrase, 'Ils ont investi des sommes considérables pour moderniser l’un des quartiers pauvres les plus délabrés d’Angleterre.' AS traduction, 0 AS position
  UNION ALL SELECT 'a city dweller / (US) an urbanite', 'Many city dwellers in search of a quieter life dream of fleeing the city.', 'De nombreux citadins en quête d’une vie plus calme rêvent de fuir la ville.', 0
  UNION ALL SELECT 'to renovate / to rehabilitate', 'The mayor has asked developers to rehabilitate districts that had been going to rack and ruin for a long time.', 'Le maire a demandé aux promoteurs de réhabiliter des quartiers qui tombaient en ruines depuis longtemps.', 0
  UNION ALL SELECT 'green spaces', 'In many cities concrete is king and there are not enough green spaces.', 'Dans de nombreuses villes, le béton est roi et il n’y a pas assez d’espaces verts.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 22. La vie urbaine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La vie urbaine', 'Vocabulaire thématique n° 22 · Les grands problèmes actuels', NULL, 122 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La vie urbaine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La vie urbaine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to find accommodation' AS terme, 'se loger' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to rent a flat (from sb)', 'louer un appartement (en tant que locataire)', 'mot'
  UNION ALL SELECT 'to let / to rent out a flat (to sb)', 'louer un appartement (en tant que propriétaire)', 'mot'
  UNION ALL SELECT 'to pay a rent', 'payer un loyer', 'mot'
  UNION ALL SELECT 'a tenant / a roommate', 'un locataire / un colocataire', 'mot'
  UNION ALL SELECT 'the owner', 'le propriétaire', 'mot'
  UNION ALL SELECT 'to own a flat', 'posséder un appartement', 'mot'
  UNION ALL SELECT 'the housing shortage / the housing crisis', 'la crise du logement / la crise de l’immobilier', 'mot'
  UNION ALL SELECT 'housing prices', 'les prix de l’immobilier', 'mot'
  UNION ALL SELECT 'to (sky)rocket / to shoot up / to soar', 'augmenter en flèche (prix)', 'mot'
  UNION ALL SELECT 'sky-high prices', 'des prix exorbitants', 'mot'
  UNION ALL SELECT 'a housing policy', 'une politique du logement', 'mot'
  UNION ALL SELECT 'a first-time buyer', 'un primo-accédant', 'mot'
  UNION ALL SELECT 'social housing', 'les logements sociaux', 'mot'
  UNION ALL SELECT 'an estate agency', 'une agence immobilière', 'mot'
  UNION ALL SELECT 'a developer', 'un promoteur', 'mot'
  UNION ALL SELECT 'to share a flat', 'partager un appartement', 'mot'
  UNION ALL SELECT 'a bedsit / a bedsitter / a studio', 'un studio', 'mot'
  UNION ALL SELECT 'a three-room flat', '(un appartement de) trois pièces', 'mot'
  UNION ALL SELECT 'urban evils', 'les maux de la ville', 'mot'
  UNION ALL SELECT 'poor housing', 'le mal-logement', 'mot'
  UNION ALL SELECT 'slums', 'des taudis', 'mot'
  UNION ALL SELECT 'to squat / a squatter', 'squatter / un squatteur', 'mot'
  UNION ALL SELECT 'the cost of living', 'le coût de la vie', 'mot'
  UNION ALL SELECT 'the council tax', 'les impôts locaux', 'mot'
  UNION ALL SELECT 'stress-related problems', 'des problèmes liés au stress', 'mot'
  UNION ALL SELECT 'to breathe polluted air', 'respirer de l’air pollué', 'mot'
  UNION ALL SELECT 'to be exhausted / to be worn out', 'être épuisé', 'mot'
  UNION ALL SELECT 'the lack of communication', 'le manque de communication', 'mot'
  UNION ALL SELECT 'a high divorce rate', 'un taux de divorce élevé', 'mot'
  UNION ALL SELECT 'noise', 'le bruit', 'mot'
  UNION ALL SELECT 'to be noisy', 'être bruyant', 'mot'
  UNION ALL SELECT 'a neighbour', 'un voisin', 'mot'
  UNION ALL SELECT 'noise pollution', 'la pollution sonore', 'mot'
  UNION ALL SELECT 'the lack of sleep', 'le manque de sommeil', 'mot'
  UNION ALL SELECT 'to spend a sleepless night', 'passer une nuit blanche', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'housing prices' AS terme, 'Housing prices in Paris are going through the roof.' AS phrase, 'Les prix de l’immobilier à Paris flambent.' AS traduction, 0 AS position
  UNION ALL SELECT 'to share a flat', 'Rents are so astronomical that people often have to share a flat.', 'Les loyers sont si astronomiques que les gens sont souvent obligés d’être en colocation.', 0
  UNION ALL SELECT 'noise', 'If you want the advantages of city life, you also have to put up with the noise, the pollution and the traffic. You can’t have it both ways.', 'Si vous voulez les avantages de la ville, il faut aussi vous accommoder du bruit, de la pollution et de la circulation. On ne peut pas être gagnant sur tous les tableaux.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 23. La circulation urbaine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La circulation urbaine', 'Vocabulaire thématique n° 23 · Les grands problèmes actuels', NULL, 123 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La circulation urbaine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La circulation urbaine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'car traffic' AS terme, 'la circulation automobile' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a motorist', 'un automobiliste', 'mot'
  UNION ALL SELECT 'the flow / the volume of traffic', 'le flot / le volume de la circulation', 'mot'
  UNION ALL SELECT 'a crossroads', 'un carrefour', 'mot'
  UNION ALL SELECT 'a roundabout', 'un rond-point', 'mot'
  UNION ALL SELECT 'traffic lights', 'des feux de signalisation', 'mot'
  UNION ALL SELECT 'the green light', 'le feu vert', 'mot'
  UNION ALL SELECT 'green / amber / red', 'vert / orange / rouge', 'mot'
  UNION ALL SELECT 'a one-way street', 'une rue à sens unique', 'mot'
  UNION ALL SELECT 'a thoroughfare', 'une artère', 'mot'
  UNION ALL SELECT 'a pedestrian', 'un piéton', 'mot'
  UNION ALL SELECT 'a zebra crossing or a pedestrian crossing / (US) a crosswalk', 'un passage pour piétons', 'mot'
  UNION ALL SELECT 'a subway (UK)', 'un passage souterrain', 'mot'
  UNION ALL SELECT 'traffic congestion', 'les embouteillages', 'mot'
  UNION ALL SELECT 'traffic gridlock', 'la paralysie de la circulation', 'mot'
  UNION ALL SELECT 'at rush hour / during the rush hour', 'aux heures de pointe / d’affluence', 'mot'
  UNION ALL SELECT 'rush-hour traffic', 'la circulation aux heures de pointe', 'mot'
  UNION ALL SELECT 'a traffic jam', 'un embouteillage / un bouchon', 'mot'
  UNION ALL SELECT 'a tailback / a traffic hold-up', 'un bouchon / une retenue', 'mot'
  UNION ALL SELECT 'a bottleneck', 'un goulot d’étranglement', 'mot'
  UNION ALL SELECT 'a busy street / a congested street', 'une rue passante / une rue encombrée', 'mot'
  UNION ALL SELECT 'to crawl (along)', 'avancer au pas', 'mot'
  UNION ALL SELECT 'heavy traffic / light traffic', 'une circulation dense / fluide', 'mot'
  UNION ALL SELECT 'a car park / (US) a parking lot', 'un parking', 'mot'
  UNION ALL SELECT 'a multistorey car park', 'un parking à plusieurs niveaux', 'mot'
  UNION ALL SELECT 'a parking meter', 'un parcmètre', 'mot'
  UNION ALL SELECT 'a parking ticket', 'une contravention (stationnement)', 'mot'
  UNION ALL SELECT 'a traffic warden', 'un(e) contractuel(le)', 'mot'
  UNION ALL SELECT 'to double-park', 'se garer en double file', 'mot'
  UNION ALL SELECT 'to park illegally', 'se garer en interdiction', 'mot'
  UNION ALL SELECT 'to tow away a car', 'emmener une voiture à la fourrière', 'mot'
  UNION ALL SELECT 'to clamp a car', 'immobiliser une voiture avec un sabot', 'mot'
  UNION ALL SELECT 'to introduce urban road pricing', 'introduire un système de péage urbain', 'mot'
  UNION ALL SELECT 'the congestion charge', 'la taxe anti-embouteillages (Londres)', 'mot'
  UNION ALL SELECT 'a pedestrian precinct / zone', 'une zone piétonnière', 'mot'
  UNION ALL SELECT 'the pedestrianization (of a street)', 'la piétonnisation (d’une rue)', 'mot'
  UNION ALL SELECT 'car pooling', 'le covoiturage', 'mot'
  UNION ALL SELECT 'car sharing', 'l’auto-partage', 'mot'
  UNION ALL SELECT 'to use public transport', 'utiliser les transports en commun', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a motorist' AS terme, 'To ease congestion in cities many mayors are tempted to price motorists off the road.' AS phrase, 'Pour décongestionner les villes, de nombreux maires sont tentés de faire payer les automobilistes pour les dissuader d’utiliser leur véhicule.' AS traduction, 0 AS position
  UNION ALL SELECT 'traffic congestion', 'The problems of traffic congestion will not disappear in a hurry.', 'Les problèmes d’embouteillages ne sont pas près de disparaître.', 0
  UNION ALL SELECT 'the congestion charge', 'Thanks to congestion charging the mayor of London managed to slash traffic in the city centre noticeably.', 'Grâce à la taxe anti-embouteillages, le maire de Londres a réussi à réduire sensiblement la circulation dans le centre-ville.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 24. La voiture
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La voiture', 'Vocabulaire thématique n° 24 · Les grands problèmes actuels', NULL, 124 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La voiture' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La voiture' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to revolutionize people’s lives' AS terme, 'révolutionner la vie des gens' AS traduction, 'mot' AS type
  UNION ALL SELECT 'car ownership', 'la possession d’une voiture', 'mot'
  UNION ALL SELECT 'a car / (US an auto(mobile)', 'une voiture', 'mot'
  UNION ALL SELECT 'a saloon / (US) a sedan', 'une berline', 'mot'
  UNION ALL SELECT 'an estate car / (US) a station wagon', 'un break', 'mot'
  UNION ALL SELECT 'an SUV (a sports utility vehicle)', 'un SUV', 'mot'
  UNION ALL SELECT 'a four-by-four / a 4x4 / a four-wheel drive', 'un quatre-quatre / une voiture à quatre roues motrices', 'mot'
  UNION ALL SELECT 'a pick-up truck', 'un pick up', 'mot'
  UNION ALL SELECT 'a sports car', 'une voiture de sport', 'mot'
  UNION ALL SELECT 'a company car', 'une voiture de fonction', 'mot'
  UNION ALL SELECT 'a diesel car / a diesel', 'une voiture diesel', 'mot'
  UNION ALL SELECT 'a hybrid / a hybrid car', 'une voiture hybride', 'mot'
  UNION ALL SELECT 'a plug-in hybrid car', 'une voiture hybride rechargeable', 'mot'
  UNION ALL SELECT 'an electric car', 'une voiture électrique', 'mot'
  UNION ALL SELECT 'a non-electric car', 'une voiture non-électrique', 'mot'
  UNION ALL SELECT 'a fuel cell car', 'une voiture à pile à combustible', 'mot'
  UNION ALL SELECT 'a hydrogen car', 'une voiture à hydrogène', 'mot'
  UNION ALL SELECT 'a fuel-efficient car', 'une voiture qui consomme peu', 'mot'
  UNION ALL SELECT '(US) a gas-guzzler', 'une voiture qui consomme beaucoup', 'mot'
  UNION ALL SELECT 'petrol / (US) gas', 'l’essence', 'mot'
  UNION ALL SELECT 'biofuel / green fuel', 'le biocarburant vert', 'mot'
  UNION ALL SELECT '(bio)ethanol', 'l’/le (bio)éthanol', 'mot'
  UNION ALL SELECT 'sunflower / palm oil', 'le tournesol / l’huile de palme', 'mot'
  UNION ALL SELECT 'a car that runs on diesel', 'une voiture qui roule au diesel', 'mot'
  UNION ALL SELECT 'a polluting car / a clean car', 'une voiture polluante / propre', 'mot'
  UNION ALL SELECT 'car journeys', 'les trajets effectués en voiture', 'mot'
  UNION ALL SELECT 'car sales are soaring', 'les ventes de voitures explosent', 'mot'
  UNION ALL SELECT 'diesel sales are plummeting', 'les ventes de diesels s’effondrent', 'mot'
  UNION ALL SELECT 'to ban diesel cars', 'interdire les voitures diesel', 'mot'
  UNION ALL SELECT 'the death knell of diesel', 'la mort du diesel', 'mot'
  UNION ALL SELECT 'a driverless car / a self-driving car', 'une voiture sans conducteur / une voiture autonome', 'mot'
  UNION ALL SELECT 'the car of the future', 'la voiture de demain', 'mot'
  UNION ALL SELECT 'to be attached to one’s car', 'être attaché à sa voiture', 'mot'
  UNION ALL SELECT 'to have a love affair with one’s car', 'être amoureux de sa voiture', 'mot'
  UNION ALL SELECT 'to be synonymous with flexibility / independence / freedom', 'être synonyme de flexibilité / d’independance / de liberté', 'mot'
  UNION ALL SELECT 'to do without one’s car', 'se passer de sa voiture', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a hybrid / a hybrid car' AS terme, 'Hybrids are catching on but fuel cell cars are widely expected to be the cars of the future.' AS phrase, 'Les voitures hybrides commencent à prendre, mais nombreux sont ceux qui pensent que les voitures à pile à combustible seront sans doute les voitures de demain.' AS traduction, 0 AS position
  UNION ALL SELECT 'to be synonymous with flexibility / independence / freedom', 'The car has been a great enlarger of freedom. It enables people to go wherever they want whenever they want.', 'La voiture a considérablement accru la liberté des gens. Elle leur permet d’aller où ils veulent quand ils veulent.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 25. Les transports urbains
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les transports urbains', 'Vocabulaire thématique n° 25 · Les grands problèmes actuels', NULL, 125 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les transports urbains' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les transports urbains' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'public transport' AS terme, 'les transports en commun' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a (n) (alternative) means of transport', 'un moyen de transport (alternatif)', 'mot'
  UNION ALL SELECT 'a mode of transport', 'un mode de transport', 'mot'
  UNION ALL SELECT 'a transport policy', 'une politique des transports', 'mot'
  UNION ALL SELECT 'the underground', 'le métro', 'mot'
  UNION ALL SELECT 'the tube', 'le métro (de Londres)', 'mot'
  UNION ALL SELECT 'the subway', 'le métro (de New York)', 'mot'
  UNION ALL SELECT 'the metro', 'le métro (parisien)', 'mot'
  UNION ALL SELECT 'a tube station / (US) a subway station', 'une station de métro', 'mot'
  UNION ALL SELECT 'to travel by tube', 'voyager en métro', 'mot'
  UNION ALL SELECT 'to catch / to take the bus, tube, train', 'prendre le bus / le métro / le train', 'mot'
  UNION ALL SELECT 'to get on the bus', 'monter dans le bus', 'mot'
  UNION ALL SELECT 'to get off the bus', 'descendre du bus', 'mot'
  UNION ALL SELECT 'a double-decker (bus)', 'un autobus à double étage', 'mot'
  UNION ALL SELECT 'a bus stop', 'un arrêt de bus', 'mot'
  UNION ALL SELECT 'a bus station', 'une gare routière', 'mot'
  UNION ALL SELECT 'a bus ticket / a bus pass', 'un ticket de bus / une carte de bus', 'mot'
  UNION ALL SELECT 'a bus lane / a bicycle lane', 'un couloir de bus / une piste cyclable', 'mot'
  UNION ALL SELECT 'a railway station / a train station', 'une gare', 'mot'
  UNION ALL SELECT 'a railway line', 'une ligne de chemin de fer', 'mot'
  UNION ALL SELECT 'a commuter', 'un banlieusard', 'mot'
  UNION ALL SELECT 'a commuter train', 'un train de banlieue', 'mot'
  UNION ALL SELECT 'the high speed train', 'le TGV', 'mot'
  UNION ALL SELECT 'to drop sb (off) at the station', 'déposer qqn à la gare', 'mot'
  UNION ALL SELECT 'to pick sb up at the station', 'aller chercher qqn à la gare', 'mot'
  UNION ALL SELECT 'to arrive on time', 'arriver à l’heure (train, etc.)', 'mot'
  UNION ALL SELECT 'to be behind time / behind schedule', 'être en retard (train, etc.)', 'mot'
  UNION ALL SELECT 'to change trains', 'changer de train', 'mot'
  UNION ALL SELECT 'to miss a connection (to)', 'manquer une correspondance (pour)', 'mot'
  UNION ALL SELECT 'a single / a single ticket / (US) a one-way ticket', 'un aller simple', 'mot'
  UNION ALL SELECT 'a return ticket / (US) a round trip ticket', 'un billet aller et retour', 'mot'
  UNION ALL SELECT 'a season ticket', 'une carte d’abonnement (train)', 'mot'
  UNION ALL SELECT 'a travel card', 'une carte de transport', 'mot'
  UNION ALL SELECT 'to beat the traffic', 'éviter les embouteillages', 'mot'
  UNION ALL SELECT 'a tram / (US) a streetcar', 'un tram / un tramway', 'mot'
  UNION ALL SELECT 'a bicycle / a bike / roller skates', 'une bicyclette / un vélo / des rollers', 'mot'
  UNION ALL SELECT 'a river shuttle', 'une navette fluviale', 'mot'
  UNION ALL SELECT 'an urban cable car', 'un téléphérique urbain / un aérotram', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'public transport' AS terme, 'Copenhagen’s efficient public transport system puts most other cities to shame.' AS phrase, 'Le système de transports en commun de Copenhague fait honte par son efficacité à la plupart des autres grandes villes.' AS traduction, 0 AS position
  UNION ALL SELECT 'public transport', 'Some cities in France are considering making public transport free to reduce traffic and air pollution.', 'Certaines villes françaises envisagent de mettre en place la gratuité des transports pour réduire la circulation et la pollution de l’air.', 1
  UNION ALL SELECT 'a bus lane / a bicycle lane', 'In Denmark, the cyclist is king. Copenhagen boasts 200 miles of bicycle lanes and over half its population bikes to work.', 'Au Danemark, le cycliste est roi. Copenhague possède plus de 300 kilomètres de pistes cyclables et plus de la moitié de sa population se rend au travail à vélo.', 0
  UNION ALL SELECT 'a commuter train', 'Traffic is an absolute nightmare every day and he has given up using his car to get to work. The only snag is that commuter trains are packed.', 'La circulation, c’est la galère tous les jours et il a renoncé à utiliser sa voiture pour se rendre à son travail. Le hic, c’est que les trains de banlieue sont bondés.', 0
  UNION ALL SELECT 'a bicycle / a bike / roller skates', 'Non-motorized transport —walking and bicycling— plays an essential role in urban transport in low-income countries.', 'Le transport non-motorisé (la marche et la bicyclette) joue un rôle essentiel dans les transports urbains dans les pays où les revenus sont modestes.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 26. La sécurité routière
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La sécurité routière', 'Vocabulaire thématique n° 26 · Les grands problèmes actuels', NULL, 126 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La sécurité routière' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La sécurité routière' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'a road user' AS terme, 'un usager de la route' AS traduction, 'mot' AS type
  UNION ALL SELECT 'road signs', 'la signalisation routière', 'mot'
  UNION ALL SELECT 'a car crash / a car accident', 'un accident de la route', 'mot'
  UNION ALL SELECT 'an accident blackspot', 'un point noir', 'mot'
  UNION ALL SELECT 'road casualties', 'les victimes de la route', 'mot'
  UNION ALL SELECT 'road fatalities / traffic fatalities', 'les accidents mortels', 'mot'
  UNION ALL SELECT 'to be critically injured', 'être grièvement blessé', 'mot'
  UNION ALL SELECT 'a head-on collision', 'une collision frontale', 'mot'
  UNION ALL SELECT 'to crash head-on into a car', 'rentrer de plein fouet dans une voiture', 'mot'
  UNION ALL SELECT 'to run into a car', 'rentrer dans une voiture', 'mot'
  UNION ALL SELECT 'a motorway pile-up', 'un carambolage sur l’autoroute', 'mot'
  UNION ALL SELECT 'reckless driving', 'la délinquance routière', 'mot'
  UNION ALL SELECT 'driving behaviour', 'le comportement au volant', 'mot'
  UNION ALL SELECT 'a careless driver', 'un conducteur imprudent', 'mot'
  UNION ALL SELECT 'a roadhog', 'un chauffard', 'mot'
  UNION ALL SELECT 'the Highway Code', 'le Code de la route', 'mot'
  UNION ALL SELECT 'a motoring offence', 'une infraction au Code de la route', 'mot'
  UNION ALL SELECT 'road rage', 'l’agressivité au volant', 'mot'
  UNION ALL SELECT 'to jump the lights / to jump a light', 'brûler un feu', 'mot'
  UNION ALL SELECT 'to cross the white line', 'franchir la ligne blanche', 'mot'
  UNION ALL SELECT 'to give way', 'céder le passage', 'mot'
  UNION ALL SELECT 'to have (the) right of way', 'avoir la priorité', 'mot'
  UNION ALL SELECT 'to fasten one’s seat belt', 'attacher sa ceinture de sécurité', 'mot'
  UNION ALL SELECT 'to overtake a car', 'dépasser une voiture', 'mot'
  UNION ALL SELECT 'an unmarked police car', 'une voiture banalisée', 'mot'
  UNION ALL SELECT 'a speed camera', 'un radar automatique', 'mot'
  UNION ALL SELECT 'a speed trap', 'un contrôle radar', 'mot'
  UNION ALL SELECT 'to exceed the speed limit', 'dépasser la limitation de vitesse', 'mot'
  UNION ALL SELECT 'to get caught speeding', 'se faire arrêter pour excès de vitesse', 'mot'
  UNION ALL SELECT 'a speeding ticket', 'une amende pour excès de vitesse', 'mot'
  UNION ALL SELECT 'to have one’s licence suspended', 'se faire retirer son permis', 'mot'
  UNION ALL SELECT 'a sleeping policeman / a speed bump', 'un ralentisseur', 'mot'
  UNION ALL SELECT 'a speed governor / limiter', 'un régulateur / un limiteur de vitesse', 'mot'
  UNION ALL SELECT 'a governed engine', 'un moteur bridé', 'mot'
  UNION ALL SELECT 'a drink driver / (US) a drunk driver', 'un conducteur en état d’ébriété', 'mot'
  UNION ALL SELECT 'driving under the influence / drink driving / (US) drunk driving', 'la conduite en état d’ivresse', 'mot'
  UNION ALL SELECT 'a breathalyser', 'un alcootest / un éthylomètre', 'mot'
  UNION ALL SELECT 'the blood alcohol limit', 'l’alcoolémie', 'mot'
  UNION ALL SELECT 'to have an MOT', 'passer au contrôle technique', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a car crash / a car accident' AS terme, 'Many car crashes could be avoided if motorists behaved more responsibly.' AS phrase, 'De nombreux accidents de voiture pourraient être évités si les automobilistes se comportaient de façon plus responsable.' AS traduction, 0 AS position
  UNION ALL SELECT 'a car crash / a car accident', 'Distracted driving rather than mechanical failure is the prime cause of car crashes, typically exacerbated by speed or alcohol, and often both.', 'La distraction au volant, plus que la défaillance mécanique, est la première cause d’accident, généralement aggravée par la vitesse ou l’alcool et souvent par les deux.', 1
  UNION ALL SELECT 'driving under the influence / drink driving / (US) drunk driving', 'He was not qualified for driving and was driving under the influence.', 'Il conduisait sans permis et était en état d’ivresse.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 27. Les droits de l’homme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les droits de l’homme', 'Vocabulaire thématique n° 27 · Les grands problèmes actuels', NULL, 127 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les droits de l’homme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les droits de l’homme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'fundamental / basic rights' AS terme, 'les droits fondamentaux' AS traduction, 'mot' AS type
  UNION ALL SELECT 'inalienable rights', 'les droits inaliénables', 'mot'
  UNION ALL SELECT 'to be enshrined in the constitution', 'être garanti par la constitution', 'mot'
  UNION ALL SELECT 'the observance of human rights', 'le respect des droits de l’homme', 'mot'
  UNION ALL SELECT 'the United Nations', 'les Nations unies', 'mot'
  UNION ALL SELECT 'a human rights activist / defender', 'un militant des droits de l’homme', 'mot'
  UNION ALL SELECT 'the Rights of the Child', 'les droits de l’enfant', 'mot'
  UNION ALL SELECT 'equal rights', 'l’égalité des droits', 'mot'
  UNION ALL SELECT 'equal opportunities', 'l’égalité des chances', 'mot'
  UNION ALL SELECT 'the right to work / to education', 'le droit au travail / à l’éducation', 'mot'
  UNION ALL SELECT 'the right to own property', 'le droit à la propriété', 'mot'
  UNION ALL SELECT 'civil rights', 'les droits civils', 'mot'
  UNION ALL SELECT 'individual freedom / liberty', 'la liberté individuelle', 'mot'
  UNION ALL SELECT 'the right of asylum', 'le droit d’asile', 'mot'
  UNION ALL SELECT 'human rights violations / abuses', 'les violations des droits de l’homme', 'mot'
  UNION ALL SELECT 'to encroach on / to infringe on individual freedom', 'empiéter sur la liberté individuelle', 'mot'
  UNION ALL SELECT 'an encroachment on freedom of expression / freedom of speech', 'une atteinte à la liberté d’expression', 'mot'
  UNION ALL SELECT 'to trample on sb’s rights', 'bafouer les droits de qn', 'mot'
  UNION ALL SELECT 'political / religious oppression', 'l’oppression politique / religieuse', 'mot'
  UNION ALL SELECT 'oppressed minorities', 'les minorités opprimées', 'mot'
  UNION ALL SELECT 'to be downtrodden', 'être opprimé', 'mot'
  UNION ALL SELECT 'political / religious persecution', 'la persécution politique / religieuse', 'mot'
  UNION ALL SELECT 'to persecute', 'persécuter', 'mot'
  UNION ALL SELECT 'to torture / a torturer', 'torturer / un tortionnaire', 'mot'
  UNION ALL SELECT 'to be held hostage', 'être retenu en otage', 'mot'
  UNION ALL SELECT 'to be enslaved', 'être réduit en esclavage', 'mot'
  UNION ALL SELECT 'a dictatorship / a dictator', 'une dictature / un dictateur', 'mot'
  UNION ALL SELECT 'a repressive regime', 'un régime répressif', 'mot'
  UNION ALL SELECT 'censorship (of the press)', 'la censure (de la presse)', 'mot'
  UNION ALL SELECT 'to censor the press', 'censurer la presse', 'mot'
  UNION ALL SELECT 'to block internet access', 'bloquer l’accès à internet', 'mot'
  UNION ALL SELECT 'to restrict people’s freedom', 'restreindre la liberté des gens', 'mot'
  UNION ALL SELECT 'a political prisoner / detainee', 'un prisonnier politique', 'mot'
  UNION ALL SELECT 'a labour camp', 'un camp de travail', 'mot'
  UNION ALL SELECT 'a crime against humanity', 'un crime contre l’humanité', 'mot'
  UNION ALL SELECT 'a genocide', 'un génocide', 'mot'
  UNION ALL SELECT 'ethnic cleansing', 'le nettoyage ethnique', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'individual freedom / liberty' AS terme, '“Everyone has the right to life, liberty and security of person.” (Art. 3)' AS phrase, '« Tout individu a droit à la vie, à la liberté et à la sûreté de sa personne. »' AS traduction, 0 AS position
  UNION ALL SELECT 'to torture / a torturer', '“No one shall be subjected to torture or to cruel, inhuman or degrading treatment or punishment.” (Art. 5)', '« Nul ne sera soumis à la torture, ni à des peines ou traitements cruels, inhumains ou dégradants. »', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 28. Les droits des animaux
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les droits des animaux', 'Vocabulaire thématique n° 28 · Les grands problèmes actuels', NULL, 128 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les droits des animaux' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les droits des animaux' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the R.S.P.C.A. / (US) the A.S.P.C.A.' AS terme, 'la S. P. A.' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a zoo', 'un zoo', 'mot'
  UNION ALL SELECT 'an animal lover', 'un ami des bêtes', 'mot'
  UNION ALL SELECT 'animal welfare', 'le bien-être animal', 'mot'
  UNION ALL SELECT 'an animal welfarist', 'un militant pour le bien-être animal', 'mot'
  UNION ALL SELECT 'speciesism', 'le spécisme', 'mot'
  UNION ALL SELECT 'cruelty to animals', 'la cruauté envers les animaux', 'mot'
  UNION ALL SELECT 'animal abuse', 'la maltraitance des animaux', 'mot'
  UNION ALL SELECT 'the Animal Liberation Front', 'le Front de libération des animaux', 'mot'
  UNION ALL SELECT 'the animal rights movement', 'le mouvement pour les droits des animaux', 'mot'
  UNION ALL SELECT 'an animal rights activist / campaigner', 'un militant pour les droits des animaux', 'mot'
  UNION ALL SELECT 'an anti-vivisection campaigner', 'un militant contre la vivisection', 'mot'
  UNION ALL SELECT 'the society for the protection of birds', 'la ligue de protection des oiseaux', 'mot'
  UNION ALL SELECT 'animal products', 'les produits d’origine animale', 'mot'
  UNION ALL SELECT 'animal testing', 'les expérimentations animales', 'mot'
  UNION ALL SELECT 'an experiment', 'une expérience', 'mot'
  UNION ALL SELECT 'to do / to conduct / to carry out an experiment', 'faire une expérience', 'mot'
  UNION ALL SELECT 'to experiment on animals', 'faire des expériences sur les animaux', 'mot'
  UNION ALL SELECT 'cosmetics', 'les cosmétiques', 'mot'
  UNION ALL SELECT 'factory farming', 'l’élevage industriel', 'mot'
  UNION ALL SELECT 'a factory farm', 'une ferme industrielle', 'mot'
  UNION ALL SELECT 'a battery hen', 'une poule de batterie', 'mot'
  UNION ALL SELECT 'a cage', 'une cage', 'mot'
  UNION ALL SELECT 'to force-feed a goose', 'gaver une oie', 'mot'
  UNION ALL SELECT 'a live rabbit', 'un lapin vivant', 'mot'
  UNION ALL SELECT 'a mouse / (pl.) mice', 'une souris / des souris', 'mot'
  UNION ALL SELECT 'a rat', 'un rat', 'mot'
  UNION ALL SELECT 'a primate', 'un primate', 'mot'
  UNION ALL SELECT 'a guinea pig', 'un cobaye', 'mot'
  UNION ALL SELECT 'biomedical research', 'la recherche biomédicale', 'mot'
  UNION ALL SELECT 'an animal research laboratory', 'un laboratoire d’expérimentations animales', 'mot'
  UNION ALL SELECT 'alternatives to animal use', 'des solutions de remplacement à l’utilisation des animaux', 'mot'
  UNION ALL SELECT 'to ban hunting with hounds', 'interdire la chasse à courre', 'mot'
  UNION ALL SELECT 'to ban bullfights', 'interdire les corridas', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'animal products' AS terme, 'Vegans exclude from their diets all animal products.' AS phrase, 'Les végans excluent de leur alimentation tous les produits animaux.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 29. L’euthanasie
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’euthanasie', 'Vocabulaire thématique n° 29 · Les grands problèmes actuels', NULL, 129 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’euthanasie' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’euthanasie' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'euthanasia / mercy killing' AS terme, 'l’euthanasie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'passive euthanasia', 'l’euthanasie passive', 'mot'
  UNION ALL SELECT 'the right to die (with dignity)', 'le droit de mourir (dans la dignité)', 'mot'
  UNION ALL SELECT 'assisted suicide / assisted dying', 'le suicide médicalement assisté', 'mot'
  UNION ALL SELECT 'a suicide doctor', 'un docteur qui pratique l’euthanasie', 'mot'
  UNION ALL SELECT 'to be pro-euthanasia', 'être partisan de l’euthanasie', 'mot'
  UNION ALL SELECT 'mercy-killing foes', 'les adversaires de l’euthanasie', 'mot'
  UNION ALL SELECT 'to practise / to carry out euthanasia', 'pratiquer l’euthanasie', 'mot'
  UNION ALL SELECT 'palliative care', 'les soins palliatifs', 'mot'
  UNION ALL SELECT 'to be terminally ill', 'être en phase terminale', 'mot'
  UNION ALL SELECT 'to be on a life support system', 'être sous assistance respiratoire', 'mot'
  UNION ALL SELECT 'to unplug the life support system', 'débrancher le respirateur', 'mot'
  UNION ALL SELECT 'to be kept alive artificially', 'être maintenu en vie artificiellement', 'mot'
  UNION ALL SELECT 'to prolong life needlessly', 'prolonger la vie inutilement', 'mot'
  UNION ALL SELECT 'use of intensive medication to keep sb alive / therapeutic obstinacy', 'l’acharnement thérapeutique', 'mot'
  UNION ALL SELECT 'a degrading treatment', 'un traitement dégradant', 'mot'
  UNION ALL SELECT 'to put an end to sb’s suffering', 'abréger les souffrances de qn', 'mot'
  UNION ALL SELECT 'to alleviate sb’s suffering', 'soulager les souffrances de qn', 'mot'
  UNION ALL SELECT 'to hasten sb’s death', 'accélérer la mort de qn', 'mot'
  UNION ALL SELECT 'to terminate a patient’s life', 'mettre fin à la vie d’un malade', 'mot'
  UNION ALL SELECT 'a pain killer', 'un calmant / un analgésique', 'mot'
  UNION ALL SELECT 'to inject lethal drugs', 'administrer des médicaments mortels', 'mot'
  UNION ALL SELECT 'to die a painless death / peacefully', 'mourir sans souffrir / paisiblement', 'mot'
  UNION ALL SELECT 'the decriminalisation of euthanasia', 'la dépénalisation de l’euthanasie', 'mot'
  UNION ALL SELECT 'to legalise euthanasia', 'légaliser l’euthanasie', 'mot'
  UNION ALL SELECT 'the termination of life', 'l’interruption de la vie', 'mot'
  UNION ALL SELECT 'an incurable disease', 'une maladie incurable', 'mot'
  UNION ALL SELECT 'to be forced fed', 'être alimenté de force', 'mot'
  UNION ALL SELECT 'to disconnect a feeding tube', 'débrancher un tube d’alimentation', 'mot'
  UNION ALL SELECT 'to withhold tube feeding', 'arrêter l’alimentation artificielle', 'mot'
  UNION ALL SELECT 'to have three months to live', 'avoir trois mois à vivre', 'mot'
  UNION ALL SELECT 'to be in a persistent vegetative state', 'être dans un état végétatif persistant', 'mot'
  UNION ALL SELECT 'to be permanently bedridden', 'être grabataire', 'mot'
  UNION ALL SELECT 'to be in a coma', 'être dans le coma', 'mot'
  UNION ALL SELECT 'to be clinically dead', 'être cliniquement mort', 'mot'
  UNION ALL SELECT 'to be brain dead', 'être dans un coma dépassé', 'mot'
  UNION ALL SELECT 'to be allowed to decide for oneself', 'être autorisé à décider soi-même', 'mot'
  UNION ALL SELECT 'to make a living will', 'rédiger un testament de (fin de) vie', 'mot'
  UNION ALL SELECT 'to draw up advance directives', 'rédiger des directives anticipées', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'euthanasia / mercy killing' AS terme, 'Periodically, controversy rages over euthanasia.' AS phrase, 'La polémique fait rage régulièrement au sujet de l’euthanasie.' AS traduction, 0 AS position
  UNION ALL SELECT 'euthanasia / mercy killing', 'Euthanasia has been a highly controversial issue for decades.', 'L’euthanasie est un sujet très controversé depuis des décennies.', 1
  UNION ALL SELECT 'to be terminally ill', 'Many terminally ill people go to Switzerland to take their own lives.', 'Bien des malades en phase terminale vont en Suisse pour mettre fin à leurs jours.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 30. La presse
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La presse', 'Vocabulaire thématique n° 30 · Les grands problèmes actuels', NULL, 130 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La presse' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La presse' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the fourth estate' AS terme, 'le quatrième pouvoir' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a newspaper / a paper', 'un journal', 'mot'
  UNION ALL SELECT 'to have a circulation of 2m copies', 'être tiré à 2 millions d’exemplaires', 'mot'
  UNION ALL SELECT 'a morning / an evening paper', 'un journal du matin / du soir', 'mot'
  UNION ALL SELECT 'the quality press / the quality papers', 'la presse de qualité', 'mot'
  UNION ALL SELECT 'the national press', 'la grande presse', 'mot'
  UNION ALL SELECT 'the popular press', 'la presse à grand tirage', 'mot'
  UNION ALL SELECT 'a broadsheet', 'un journal de qualité', 'mot'
  UNION ALL SELECT 'the gutter press', 'la presse à scandale / à sensation', 'mot'
  UNION ALL SELECT 'a tabloid', 'un tabloïd', 'mot'
  UNION ALL SELECT 'a daily / a weekly', 'un quotidien / un hebdomadaire', 'mot'
  UNION ALL SELECT 'a satirical magazine', 'un journal satirique', 'mot'
  UNION ALL SELECT 'a (pulp) magazine', 'un magazine (à sensation)', 'mot'
  UNION ALL SELECT 'a journal', 'une revue spécialisée', 'mot'
  UNION ALL SELECT 'the local rag', 'le journal local', 'mot'
  UNION ALL SELECT 'a newsstand', 'un kiosque à journaux', 'mot'
  UNION ALL SELECT 'a newsagent', 'un marchand de journaux', 'mot'
  UNION ALL SELECT 'to subscribe to / a subscriber', 's’abonner à / un abonné', 'mot'
  UNION ALL SELECT 'a newspaper cutting / article', 'une coupure / un article de journal', 'mot'
  UNION ALL SELECT 'a news item', 'une information', 'mot'
  UNION ALL SELECT 'current affairs', 'l’actualité (politique)', 'mot'
  UNION ALL SELECT 'news in brief', 'les faits divers', 'mot'
  UNION ALL SELECT 'journalism / a journalist', 'le journalisme / un journaliste', 'mot'
  UNION ALL SELECT 'journalese', 'le jargon journalistique', 'mot'
  UNION ALL SELECT 'a press conference', 'une conférence de presse', 'mot'
  UNION ALL SELECT 'a press agency', 'une agence de presse', 'mot'
  UNION ALL SELECT 'a press baron / tycoon / magnate', 'un baron / un magnat de la presse', 'mot'
  UNION ALL SELECT 'sensationalism', 'le sensationnalisme', 'mot'
  UNION ALL SELECT 'to sensationalize', 'faire du sensationnalisme', 'mot'
  UNION ALL SELECT 'a headline', 'un gros titre / une manchette', 'mot'
  UNION ALL SELECT 'to make / to grab / to hit the headlines', 'faire la une / faire les gros titres', 'mot'
  UNION ALL SELECT 'the front page', 'la première page', 'mot'
  UNION ALL SELECT 'to be in the news', 'être dans les journaux', 'mot'
  UNION ALL SELECT 'press / media coverage', 'la couverture médiatique', 'mot'
  UNION ALL SELECT 'media hype', 'le matraquage médiatique', 'mot'
  UNION ALL SELECT 'a leader / a leading article', 'un éditorial', 'mot'
  UNION ALL SELECT 'the editor', 'le rédacteur en chef', 'mot'
  UNION ALL SELECT 'the publisher / to publish', 'l’éditeur / publier', 'mot'
  UNION ALL SELECT 'to print', 'imprimer', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the fourth estate' AS terme, 'It is essential that the press, called the fourth estate, should be able to play the role of a counter-power to the executive, legislative and judicial powers.' AS phrase, 'Il est essentiel que la presse, qu’on appelle le quatrième pouvoir, puisse jouer le rôle de contre-pouvoir face au pouvoir exécutif, législatif et judiciaire.' AS traduction, 0 AS position
  UNION ALL SELECT 'a newspaper / a paper', 'Although radio and television give you the news as it breaks, many people go on buying newspapers every day.', 'Bien que la radio et la télévision vous informent de ce qui se passe dans l’instant, beaucoup de gens continuent à acheter des journaux tous les jours.', 0
  UNION ALL SELECT 'a tabloid', 'Tabloids think it pays off more to spread rumours or unearth scandals about celebrities or politicians.', 'Les tabloïds pensent que cela rapporte plus de répandre des rumeurs ou de déterrer des scandales sur des personnalités ou sur des hommes politiques.', 0
  UNION ALL SELECT 'journalism / a journalist', 'Journalists will be journalists. They will poke their noses into other people’s business but they never reveal their sources.', 'Les journalistes, on ne les changera jamais. Il faut toujours qu’ils mettent leur nez dans les affaires des autres mais ils ne divulguent jamais leurs sources.', 0
  UNION ALL SELECT 'a headline', 'Eye-catching headlines are often a good way of boosting readership.', 'Des titres accrocheurs sont souvent une bonne façon d’augmenter le nombre de lecteurs.', 0
  UNION ALL SELECT 'the front page', 'His photo was splashed across the front page and he was pilloried by the press.', 'Sa photo a été étalée en première page et il a été victime d’un lynchage médiatique en règle.', 0
  UNION ALL SELECT 'press / media coverage', 'The role of the press is to inform readers objectively about what is happening in the world.', 'Le rôle de la presse est d’informer le lecteur objectivement sur ce qui se passe dans le monde.', 0
  UNION ALL SELECT 'press / media coverage', 'The press has such power that it can make or break someone’s career.', 'La presse a un tel pouvoir qu’elle peut faire ou défaire la carrière de quelqu’un.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 31. La recherche du bonheur
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La recherche du bonheur', 'Vocabulaire thématique n° 31 · Les grands problèmes actuels', NULL, 131 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La recherche du bonheur' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La recherche du bonheur' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to be in pursuit of / in search of happiness' AS terme, 'être à la recherche du bonheur' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be looking for / to seek happiness', 'chercher / rechercher le bonheur', 'mot'
  UNION ALL SELECT 'the quest for happiness', 'la quête du bonheur', 'mot'
  UNION ALL SELECT 'to be happy / to feel happy', 'être heureux / se sentir heureux', 'mot'
  UNION ALL SELECT 'to be happy in your life / in your job', 'être heureux dans la vie / au travail', 'mot'
  UNION ALL SELECT 'to be happy / content with your lot', 'être satisfait / content de son sort', 'mot'
  UNION ALL SELECT 'to equate happiness with money', 'assimiler le bonheur à l’argent', 'mot'
  UNION ALL SELECT 'to make sb happy', 'rendre qn heureux', 'mot'
  UNION ALL SELECT 'bliss', 'le bonheur parfait', 'mot'
  UNION ALL SELECT 'joy / joie de vivre', 'la joie / la gaieté / la joie de vivre', 'mot'
  UNION ALL SELECT 'cheerfulness', 'la gaieté / la bonne humeur', 'mot'
  UNION ALL SELECT 'to be cheerful', 'être gai / joyeux', 'mot'
  UNION ALL SELECT 'to be blissfully happy', 'nager dans le bonheur', 'mot'
  UNION ALL SELECT 'to be overjoyed / to be thrilled', 'être fou de joie', 'mot'
  UNION ALL SELECT 'to be over the moon / on cloud nine', 'être aux anges', 'mot'
  UNION ALL SELECT 'to be full of life', 'être plein de vie', 'mot'
  UNION ALL SELECT 'to have a sense of well-being', 'éprouver un sentiment de bien-être', 'mot'
  UNION ALL SELECT 'to be optimistic / pessimistic by nature', 'être optimiste / pessimiste de nature', 'mot'
  UNION ALL SELECT 'an optimist / a pessimist', 'un optimiste / un pessimiste', 'mot'
  UNION ALL SELECT 'optimism / pessimism', 'l’optimisme / le pessimisme', 'mot'
  UNION ALL SELECT 'to think positive', 'positiver', 'mot'
  UNION ALL SELECT 'to have a positive attitude to life', 'avoir une approche positive de la vie', 'mot'
  UNION ALL SELECT 'to have a happy-go-lucky attitude', 'être heureux de vivre', 'mot'
  UNION ALL SELECT 'to take everything in your stride / to take the rough with the smooth', 'prendre les choses comme elles viennent', 'mot'
  UNION ALL SELECT 'to make the best of it', 'faire contre mauvaise fortune bon cœur', 'mot'
  UNION ALL SELECT 'to grin and bear it', 'le prendre sur soi', 'mot'
  UNION ALL SELECT 'to keep things in perspective', 'relativiser les choses', 'mot'
  UNION ALL SELECT 'to view life through rose-coloured glasses', 'voir la vie en rose', 'mot'
  UNION ALL SELECT 'to be down in the dumps', 'avoir le moral à zéro / broyer du noir', 'mot'
  UNION ALL SELECT 'to be feeling down / to be feeling blue', 'ne pas avoir le moral', 'mot'
  UNION ALL SELECT 'to keep your spirits up', 'garder le moral', 'mot'
  UNION ALL SELECT 'to cheer sb up / to lift sb’s spirits', 'remonter le moral à qn', 'mot'
  UNION ALL SELECT 'it’s good for morale', 'c’est bon pour le moral', 'mot'
  UNION ALL SELECT 'to make the most of life', 'croquer la vie à belles dents', 'mot'
  UNION ALL SELECT 'to enjoy every minute of life', 'profiter de la vie au maximum', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to be happy / to feel happy' AS terme, 'Don’t worry, be happy.' AS phrase, 'Ne vous faites pas de souci, laissez-vous vivre.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 32. L’ère de la vitesse
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’ère de la vitesse', 'Vocabulaire thématique n° 32 · Les grands problèmes actuels', NULL, 132 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’ère de la vitesse' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’ère de la vitesse' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'speed' AS terme, 'la vitesse' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a race against time / a race against the clock', 'une course contre la montre', 'mot'
  UNION ALL SELECT 'to race / to battle against time', 'mener une course contre le temps', 'mot'
  UNION ALL SELECT 'to be continuously on the run', 'être toujours en train de courir', 'mot'
  UNION ALL SELECT 'to run 24-7', 'courir d’un bout à l’autre de la semaine', 'mot'
  UNION ALL SELECT 'to be rushing about / rushing around', 'courir / se presser', 'mot'
  UNION ALL SELECT 'to rush from place to place', 'courir partout', 'mot'
  UNION ALL SELECT 'to live at a frantic pace', 'vivre à un rythme effréné', 'mot'
  UNION ALL SELECT 'to live in the fast lane', 'vivre à cent à l’heure', 'mot'
  UNION ALL SELECT 'the pace of modern life', 'le rythme de la vie moderne', 'mot'
  UNION ALL SELECT 'to lead a hectic life', 'mener une vie trépidante', 'mot'
  UNION ALL SELECT 'to be in a hurry', 'être pressé', 'mot'
  UNION ALL SELECT 'to hurry', 'se dépêcher', 'mot'
  UNION ALL SELECT 'hurry up!', 'dépêche-toi !', 'mot'
  UNION ALL SELECT 'get a move on / get moving / get your skates on', 'grouille-toi ! / magne-toi !', 'mot'
  UNION ALL SELECT 'to be pressed for time', 'être à court de temps', 'mot'
  UNION ALL SELECT 'to have no time to lose', 'ne pas avoir de temps à perdre', 'mot'
  UNION ALL SELECT 'to waste precious time', 'perdre un temps précieux', 'mot'
  UNION ALL SELECT 'to save time', 'gagner du temps', 'mot'
  UNION ALL SELECT 'not to take the time to enjoy life', 'ne pas prendre le temps de vivre', 'mot'
  UNION ALL SELECT 'to rush through a meal', 'manger avec un lance-pierres', 'mot'
  UNION ALL SELECT 'I must dash / I’ve got to rush', 'il faut que je file / il faut que j’y aille', 'mot'
  UNION ALL SELECT 'to leave in a rush', 'partir en catastrophe', 'mot'
  UNION ALL SELECT 'the mad rush not to be late', 'la course effrénée pour ne pas être en retard', 'mot'
  UNION ALL SELECT 'time is flying', 'le temps passe à toute vitesse', 'mot'
  UNION ALL SELECT 'time is at a premium', 'le temps est précieux', 'mot'
  UNION ALL SELECT 'time is running out / time is running short', 'il reste peu de temps', 'mot'
  UNION ALL SELECT 'time is money', 'le temps / c’est de l’argent', 'mot'
  UNION ALL SELECT 'the acceleration of time', 'l’accélération du temps', 'mot'
  UNION ALL SELECT 'the desire to go ever faster', 'le désir d’aller toujours plus vite', 'mot'
  UNION ALL SELECT 'to have a busy timetable', 'avoir un emploi du temps chargé', 'mot'
  UNION ALL SELECT 'to get out of the rat race', 'arrêter de mener une vie de fou', 'mot'
  UNION ALL SELECT 'to take a break', 'prendre le temps de souffler', 'mot'
  UNION ALL SELECT 'No rush!', 'On n’est pas pressé !', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'speed' AS terme, 'Today speed is associated with almost every aspect of life.' AS phrase, 'Aujourd’hui, la vitesse est associée à presque tous les aspects de la vie.' AS traduction, 0 AS position
  UNION ALL SELECT 'speed', 'Speed is the yardstick through which we measure the value of our activities.', 'La vitesse, c’est le critère que nous utilisons pour mesurer la valeur de nos activités.', 1
  UNION ALL SELECT 'a race against time / a race against the clock', 'This race against time is mainly due to an economy dedicated to perpetual growth.', 'Cette course contre la montre est essentiellement due à une économie consacrée à la croissance perpétuelle.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 33. L’atteinte à la vie privée
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’atteinte à la vie privée', 'Vocabulaire thématique n° 33 · Les grands problèmes actuels', NULL, 133 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’atteinte à la vie privée' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’atteinte à la vie privée' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the death of privacy' AS terme, 'la mort de l’intimité / de la vie privée' AS traduction, 'mot' AS type
  UNION ALL SELECT 'confidentiality', 'la confidentialité', 'mot'
  UNION ALL SELECT 'intrusion on / into sb’s private life', 'l’intrusion dans la vie privée de qn', 'mot'
  UNION ALL SELECT 'to intrude on / into sb’s private life', 's’ingérer dans la vie privée de qn', 'mot'
  UNION ALL SELECT 'to infringe on privacy', 'empiéter sur la vie privée', 'mot'
  UNION ALL SELECT 'to violate sb’s privacy', 'porter atteinte à la vie privée de qn', 'mot'
  UNION ALL SELECT 'a snooper', 'un fouineur', 'mot'
  UNION ALL SELECT 'to snoop on sb / to spy on sb', 'espionner qn', 'verbe_particule'
  UNION ALL SELECT 'to poke one’s nose into other people’s business', 'fourrer son nez dans les affaires des autres', 'mot'
  UNION ALL SELECT 'CCTV (= closed-circuit television)', 'la vidéosurveillance', 'mot'
  UNION ALL SELECT 'a surveillance society', 'une société de surveillance', 'mot'
  UNION ALL SELECT 'a surveillance state', 'un État espion', 'mot'
  UNION ALL SELECT 'surveillance', 'la surveillance (policière, militaire)', 'mot'
  UNION ALL SELECT 'to observe sb', 'surveiller qn', 'mot'
  UNION ALL SELECT 'surveillance cameras', 'des caméras de surveillance', 'mot'
  UNION ALL SELECT 'to make personal data available to the police', 'mettre les informations personnelles à la disposition de la police', 'mot'
  UNION ALL SELECT 'to intercept the contents of an e-mail', 'intercepter le contenu d’un courriel', 'mot'
  UNION ALL SELECT 'to monitor sb’s e-mails', 'surveiller les courriels de qn', 'mot'
  UNION ALL SELECT 'a database', 'une base de données', 'mot'
  UNION ALL SELECT 'to retain data / to store data', 'conserver les informations', 'mot'
  UNION ALL SELECT 'to extend state surveillance powers', 'donner à l’État des pouvoirs de surveillance renforcés', 'mot'
  UNION ALL SELECT 'special powers', 'des pouvoirs spéciaux', 'mot'
  UNION ALL SELECT 'civil liberties / individual liberties', 'les libertés individuelles', 'mot'
  UNION ALL SELECT 'to restrict civil liberties', 'restreindre les libertés individuelles', 'mot'
  UNION ALL SELECT 'to erode freedoms', 'rogner les libertés', 'mot'
  UNION ALL SELECT 'to compromise privacy', 'transiger sur la vie privée', 'mot'
  UNION ALL SELECT 'for law-enforcement purposes', 'dans le but de faire appliquer la loi', 'mot'
  UNION ALL SELECT 'wire-tapping / phone-tapping', 'les écoutes téléphoniques', 'mot'
  UNION ALL SELECT 'to bug a room', 'cacher des micros dans une pièce', 'mot'
  UNION ALL SELECT 'to protect one’s privacy / intimacy', 'protéger sa vie privée / son intimité', 'mot'
  UNION ALL SELECT 'the right to privacy', 'le droit à la vie privée', 'mot'
  UNION ALL SELECT 'to enforce data protection legislation', 'faire appliquer la loi sur l’informatique et les libertés', 'mot'
  UNION ALL SELECT 'to safeguard privacy from commercial abuse', 'protéger la vie privée des abus commerciaux', 'mot'
  UNION ALL SELECT 'to have nothing to hide', 'n’avoir rien à cacher', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to retain data / to store data' AS terme, 'Mobile phone operators and internet service providers now have to retain data of all private calls for a year.' AS phrase, 'Les opérateurs de téléphonie mobile et les fournisseurs d’accès à Internet doivent désormais conserver toute information sur les appels personnels pendant un an.' AS traduction, 0 AS position
  UNION ALL SELECT 'civil liberties / individual liberties', 'Some see computing as an enlarger of freedom, others see it as an infringement on privacy and civil liberties.', 'Certains considèrent que l’informatique contribue à la liberté, d’autres y voient une atteinte à la vie privée et aux libertés individuelles.', 0
  UNION ALL SELECT 'civil liberties / individual liberties', 'Terrorism forces governments to reconsider the frontier between security and civil liberties.', 'Le terrorisme force les gouvernements à reconsidérer la frontière entre la sécurité et les libertés individuelles.', 1
  UNION ALL SELECT 'to protect one’s privacy / intimacy', 'Hanging on to privacy and intimacy in a global village of hundreds of millions seems to be somewhat illusory.', 'S’accrocher à la vie privée et à l’intimité dans un village planétaire habité par des centaines de millions de personnes semble quelque peu illusoire.', 0
  UNION ALL SELECT 'the right to privacy', 'Once the right to privacy is taken away, it is never returned.', 'Une fois qu’on vous enlève le droit à la vie privée, on ne vous le rend jamais.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 34. L’importance de l’anglais
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’importance de l’anglais', 'Vocabulaire thématique n° 34 · Les grands problèmes actuels', NULL, 134 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’importance de l’anglais' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’importance de l’anglais' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the English language' AS terme, 'la langue anglaise' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the language of Shakespeare', 'la langue de Shakespeare', 'mot'
  UNION ALL SELECT 'the lingua franca of the world', 'la langue véhiculaire du monde', 'mot'
  UNION ALL SELECT 'standard English', 'l’anglais enseigné dans les écoles', 'mot'
  UNION ALL SELECT 'British English / American English', 'l’anglais britannique / américain', 'mot'
  UNION ALL SELECT 'Queen’s English', 'l’anglais de la Reine', 'mot'
  UNION ALL SELECT 'a variety of English', 'une variété d’anglais', 'mot'
  UNION ALL SELECT 'the use of English', 'l’utilisation de l’anglais', 'mot'
  UNION ALL SELECT 'to overcome the language barrier', 'surmonter la barrière de la langue', 'mot'
  UNION ALL SELECT 'English pronunciation', 'la prononciation anglaise', 'mot'
  UNION ALL SELECT 'Received Pronunciation (RP)', 'la prononciation standard', 'mot'
  UNION ALL SELECT 'a mid atlantic accent', 'un accent mi-anglais mi-américain', 'mot'
  UNION ALL SELECT 'a broad Irish accent', 'un fort accent irlandais', 'mot'
  UNION ALL SELECT 'a cockney accent', 'un accent londonien', 'mot'
  UNION ALL SELECT 'to roll one’s r’s', 'rouler les « r »', 'mot'
  UNION ALL SELECT 'to drop one’s h’s', 'ne pas prononcer les « h »', 'mot'
  UNION ALL SELECT 'English vocabulary', 'le vocabulaire anglais', 'mot'
  UNION ALL SELECT 'English grammar', 'la grammaire anglaise', 'mot'
  UNION ALL SELECT 'to speak good English / to speak English well', 'bien parler anglais', 'mot'
  UNION ALL SELECT 'to be fluent in English / to speak fluent English', 'parler anglais couramment', 'mot'
  UNION ALL SELECT 'to speak fluently', 'parler couramment', 'mot'
  UNION ALL SELECT 'fluency', 'l’aisance', 'mot'
  UNION ALL SELECT 'to be good at / bad at English', 'être bon / mauvais en anglais', 'mot'
  UNION ALL SELECT 'to be proficient in English', 'être compétent en anglais', 'mot'
  UNION ALL SELECT 'to improve one’s English', 'améliorer son anglais', 'mot'
  UNION ALL SELECT 'spoken English / written English', 'l’anglais parlé / l’anglais écrit', 'mot'
  UNION ALL SELECT 'to take an English course', 'suivre des cours d’anglais', 'mot'
  UNION ALL SELECT 'a crash course in English', 'des cours intensifs d’anglais', 'mot'
  UNION ALL SELECT 'an ineffective teaching method', 'une méthode d’enseignement inefficace', 'mot'
  UNION ALL SELECT 'a native speaker of English', 'un anglophone', 'mot'
  UNION ALL SELECT 'a(n) English / non-English speaker', 'qn qui parle / qui ne parle pas anglais', 'mot'
  UNION ALL SELECT 'an English-speaking country', 'un pays anglophone', 'mot'
  UNION ALL SELECT 'to have a smattering of English', 'avoir quelques notions d’anglais', 'mot'
  UNION ALL SELECT 'to get by in English', 'se débrouiller en anglais', 'mot'
  UNION ALL SELECT 'to let one’s English flow freely', 's’exprimer sans complexe en anglais', 'mot'
  UNION ALL SELECT 'to be hopeless at English', 'être nul en anglais', 'mot'
  UNION ALL SELECT 'his English is very poor', 'il est très mauvais en anglais', 'mot'
  UNION ALL SELECT 'pidgin English', 'du mauvais anglais', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a(n) English / non-English speaker' AS terme, 'English, with about 2 billion speakers is far and away the largest global lingua franca.' AS phrase, 'L’anglais, parlé par environ 2 milliards de personnes, est de loin la langue véhiculaire mondiale la plus pratiquée.' AS traduction, 0 AS position
  UNION ALL SELECT 'a(n) English / non-English speaker', 'Only about 375m of the 2bn English speakers are native speakers.', 'Seuls environ 375 millions des 2 milliards de personnes qui parlent anglais sont des locuteurs natifs.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 35. L’éducation (1)
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’éducation (1)', 'Vocabulaire thématique n° 35 · Les grands problèmes actuels', NULL, 135 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’éducation (1)' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’éducation (1)' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the education(al) system' AS terme, 'le système éducatif' AS traduction, 'mot' AS type
  UNION ALL SELECT 'compulsory schooling', 'la scolarité obligatoire', 'mot'
  UNION ALL SELECT 'a school-age child', 'un enfant d’âge scolaire', 'mot'
  UNION ALL SELECT 'providing education for children', 'la scolarisation des enfants', 'mot'
  UNION ALL SELECT 'to educate', 'éduquer / instruire', 'mot'
  UNION ALL SELECT 'the teachers / the members of staff', 'le personnel enseignant', 'mot'
  UNION ALL SELECT 'to teach / teaching', 'enseigner / l’enseignement', 'mot'
  UNION ALL SELECT 'to learn', 'apprendre (soi-même)', 'mot'
  UNION ALL SELECT 'to study', 'étudier / faire des études', 'mot'
  UNION ALL SELECT 'to attend a school', 'fréquenter une école', 'mot'
  UNION ALL SELECT 'school attendance', 'l’assiduité', 'mot'
  UNION ALL SELECT 'school fees', 'les frais de scolarité', 'mot'
  UNION ALL SELECT 'a literacy campaign', 'une campagne d’alphabétisation', 'mot'
  UNION ALL SELECT 'to be literate and numerate', 'savoir lire / écrire et compter', 'mot'
  UNION ALL SELECT 'illiteracy', 'l’illettrisme / l’analphabétisme', 'mot'
  UNION ALL SELECT 'a nursery school', 'une école maternelle', 'mot'
  UNION ALL SELECT 'a primary school', 'une école primaire', 'mot'
  UNION ALL SELECT 'a mixed school / a girls’ school', 'une école mixte / une école de filles', 'mot'
  UNION ALL SELECT 'a state school', 'une école publique', 'mot'
  UNION ALL SELECT 'a secondary school pupil', 'un élève du secondaire', 'mot'
  UNION ALL SELECT 'a comprehensive (school)', 'un établissement secondaire (au RU)', 'mot'
  UNION ALL SELECT 'a grammar school', 'un lycée (avec sélection à l’entrée)', 'mot'
  UNION ALL SELECT 'a high school', 'un lycée (aux USA ou au RU)', 'mot'
  UNION ALL SELECT 'a public school', '(UK) une école privée (prestigieuse)', 'mot'
  UNION ALL SELECT 'a(n) private / independent school', 'une école privée', 'mot'
  UNION ALL SELECT 'a vocational school', 'un lycée professionnel', 'mot'
  UNION ALL SELECT 'a technical college', 'un lycée technique', 'mot'
  UNION ALL SELECT 'further education', 'l’enseignement postscolaire', 'mot'
  UNION ALL SELECT 'higher education', 'l’enseignement supérieur', 'mot'
  UNION ALL SELECT 'a student', 'un(e) étudiant(e)', 'mot'
  UNION ALL SELECT 'to go to university / (US) to college', 'aller à l’université', 'mot'
  UNION ALL SELECT 'tuition fees', 'les frais d’inscription à l’université', 'mot'
  UNION ALL SELECT 'top-up fees', 'les frais complémentaires (à l’univ.)', 'mot'
  UNION ALL SELECT 'a grant', 'une bourse', 'mot'
  UNION ALL SELECT 'Oxbridge', 'les universités d’Oxford et de Cambridge', 'mot'
  UNION ALL SELECT 'the Ivy League', 'le groupe de 8 universités célèbres du nord-est des États-Unis', 'mot'
  UNION ALL SELECT 'a graduate', 'un diplômé / un licencié', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to educate' AS terme, 'Education is still the best way to equip yourself to thrive in a globalised world.' AS phrase, 'L’éducation reste le meilleur moyen d’être armé pour bien s’en sortir à l’heure de la mondialisation.' AS traduction, 0 AS position
  UNION ALL SELECT 'to educate', '“A levels” have been seen for decades as the gold standard of British education.', 'Les « A levels », (examens passés en fin de terminale) sont considérés depuis des décennies comme la référence en matière d’éducation au Royaume-Uni.', 1
  UNION ALL SELECT 'the teachers / the members of staff', 'Much more money should be poured into education to provide more teachers and smaller class sizes.', 'Il faudrait investir beaucoup plus d’argent dans l’éducation pour qu’il y ait plus de professeurs et des classes moins chargées.', 0
  UNION ALL SELECT 'to study', 'According to many studies, the more socially disadvantaged you are, the less likely you are to succeed at school.', 'Selon de nombreuses études, plus on vient d’un milieu social défavorisé, moins on a de chances de réussir à l’école.', 0
  UNION ALL SELECT 'higher education', 'Forty percent of British students in higher education are adults studying for their degree via the Open University.', '40 % des étudiants britanniques du supérieur sont des adultes qui préparent leur licence avec le Centre d’enseignement universitaire par correspondance.', 0
  UNION ALL SELECT 'a graduate', 'She has graduated from the University of London. She has a maths degree.', 'Elle est diplôméee à l’université de Londres. Elle a une licence de maths.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 36. L’éducation (2)
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’éducation (2)', 'Vocabulaire thématique n° 36 · Les grands problèmes actuels', NULL, 136 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’éducation (2)' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’éducation (2)' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'academic standards' AS terme, 'les exigences scolaires / le niveau' AS traduction, 'mot' AS type
  UNION ALL SELECT 'academic failure', 'l’échec scolaire', 'mot'
  UNION ALL SELECT 'to stream', 'faire des groupes de niveau', 'mot'
  UNION ALL SELECT 'mixed ability classes', 'des classes hétérogènes', 'mot'
  UNION ALL SELECT 'dumbing down', 'le nivellement par le bas', 'mot'
  UNION ALL SELECT 'a boarding school / a boarder', 'un internat / un interne', 'mot'
  UNION ALL SELECT 'to skip school / to play truant', 'sécher les cours', 'mot'
  UNION ALL SELECT 'school violence', 'la violence scolaire', 'mot'
  UNION ALL SELECT 'ragging / (US) hazing', 'le bizutage', 'mot'
  UNION ALL SELECT 'a school dropout', 'un décrocheur', 'mot'
  UNION ALL SELECT 'to drop out of school', 'abandonner l’école', 'mot'
  UNION ALL SELECT 'to be academic / academically able', 'être doué pour les études', 'mot'
  UNION ALL SELECT 'a gifted child', 'un surdoué', 'mot'
  UNION ALL SELECT 'to be a high achiever', 'avoir de très bons résultats scolaires', 'mot'
  UNION ALL SELECT 'to be a low achiever', 'être en échec scolaire', 'mot'
  UNION ALL SELECT 'to be an underachiever', 'avoir des résultats décevants', 'mot'
  UNION ALL SELECT 'the school year / a term', 'l’année scolaire / un trimestre', 'mot'
  UNION ALL SELECT 'the timetable / (US) the schedule', 'l’emploi du temps', 'mot'
  UNION ALL SELECT 'the syllabus', 'le programme', 'mot'
  UNION ALL SELECT 'to move up a class', 'passer dans la classe supérieure', 'mot'
  UNION ALL SELECT 'to repeat a year', 'redoubler', 'mot'
  UNION ALL SELECT 'assessment', 'l’évaluation', 'mot'
  UNION ALL SELECT 'to take / to sit an exam', 'passer un examen', 'mot'
  UNION ALL SELECT 'to pass / to fail an exam', 'réussir / échouer à un examen', 'mot'
  UNION ALL SELECT 'a mock exam', 'un examen blanc', 'mot'
  UNION ALL SELECT 'a competitive exam', 'un concours', 'mot'
  UNION ALL SELECT 'cheating during exams', 'la triche aux examens', 'mot'
  UNION ALL SELECT 'cheat sheets', 'des antisèches', 'mot'
  UNION ALL SELECT 'to swot / to cram', 'bachoter', 'mot'
  UNION ALL SELECT 'an examiner / a candidate', 'un examinateur / un candidat', 'mot'
  UNION ALL SELECT 'a remedial course', 'des cours de soutien', 'mot'
  UNION ALL SELECT 'a refresher course', 'des cours de recyclage', 'mot'
  UNION ALL SELECT 'a crash course', 'des cours intensifs', 'mot'
  UNION ALL SELECT 'a sandwich course', 'la formation en alternance', 'mot'
  UNION ALL SELECT 'to take a course in computing', 'suivre des cours d’informatique', 'mot'
  UNION ALL SELECT 'e-learning / distance learning', 'l’enseignement à distance', 'mot'
  UNION ALL SELECT 'homeschooling / unschooling', 'l’instruction à domicile', 'mot'
  UNION ALL SELECT 'vocational training', 'la formation professionnelle', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to be academic / academically able' AS terme, 'Nothing proves that single-sex education improves a child’s academic performance.' AS phrase, 'Rien ne prouve que la non-mixité à l’école améliore les résultats scolaires d’un enfant.' AS traduction, 0 AS position
  UNION ALL SELECT 'homeschooling / unschooling', 'A rising number of families opt for homeschooling for educational, medical, dietary, environmental, or religious reasons.', 'Un nombre croissant de familles optent pour l’instruction à domicile pour des raisons pédagogiques, médicales, alimentaires, environnementales ou religieuses.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 37. La religion
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La religion', 'Vocabulaire thématique n° 37 · Les grands problèmes actuels', NULL, 137 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La religion' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La religion' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'to practise a religion' AS terme, 'pratiquer une religion' AS traduction, 'mot' AS type
  UNION ALL SELECT 'religious beliefs', 'les croyances religieuses', 'mot'
  UNION ALL SELECT 'religious tolerance', 'la tolérance religieuse', 'mot'
  UNION ALL SELECT 'freedom of worship', 'la liberté du culte', 'mot'
  UNION ALL SELECT 'secularism', 'la laïcité', 'mot'
  UNION ALL SELECT 'fundamentalism / a fundamentalist', 'l’intégrisme / un intégriste', 'mot'
  UNION ALL SELECT 'fanaticism / zealotry', 'le fanatisme', 'mot'
  UNION ALL SELECT 'a religious sect', 'une secte religieuse', 'mot'
  UNION ALL SELECT 'faith', 'la foi', 'mot'
  UNION ALL SELECT 'to believe in God', 'croire en Dieu', 'mot'
  UNION ALL SELECT 'Christ / Jesus Christ', 'le Christ / Jésus-Christ', 'mot'
  UNION ALL SELECT 'a believer', 'un croyant', 'mot'
  UNION ALL SELECT 'to be deeply religious', 'être très croyant', 'mot'
  UNION ALL SELECT 'to pray / to say one’s prayers', 'prier / dire ses prières', 'mot'
  UNION ALL SELECT 'good and evil', 'le bien et le mal', 'mot'
  UNION ALL SELECT 'a church / to go to church', 'une église / aller à l’église', 'mot'
  UNION ALL SELECT 'a mosque', 'une mosquée', 'mot'
  UNION ALL SELECT 'a temple', 'un temple', 'mot'
  UNION ALL SELECT 'a synagogue', 'une synagogue', 'mot'
  UNION ALL SELECT 'an atheist', 'un athée', 'mot'
  UNION ALL SELECT 'a pagan', 'un païen', 'mot'
  UNION ALL SELECT 'Christianity / a Christian', 'le christianisme / un chrétien', 'mot'
  UNION ALL SELECT 'Islam / an Islamist', 'l’islam(isme) / un islamiste', 'mot'
  UNION ALL SELECT 'a Muslim / Muslim', 'un musulman / musulman', 'mot'
  UNION ALL SELECT 'Muhammad / Mahomet / Mohammed', 'Mahomet', 'mot'
  UNION ALL SELECT 'the prophet Muhammad', 'le prophète Mahomet', 'mot'
  UNION ALL SELECT 'the Koran / the Qur’an', 'le Coran', 'mot'
  UNION ALL SELECT 'Islamophobia', 'l’islamophobie', 'mot'
  UNION ALL SELECT 'the Islamic headscarf / the niqab', 'le foulard islamique', 'mot'
  UNION ALL SELECT 'the chador / the burqa', 'le tchador / la burqa', 'mot'
  UNION ALL SELECT 'Buddhism / Hinduism', 'le bouddhisme / l’hindouisme', 'mot'
  UNION ALL SELECT 'Judaism', 'le judaïsme', 'mot'
  UNION ALL SELECT 'Catholicism / a catholic', 'le catholicisme / un catholique', 'mot'
  UNION ALL SELECT 'Anglicanism / an Anglican', 'l’anglicanisme / un anglican', 'mot'
  UNION ALL SELECT 'Protestantism / a protestant', 'le protestantisme / un protestant', 'mot'
  UNION ALL SELECT 'the Orthodox Church', 'l’Eglise orthodoxe', 'mot'
  UNION ALL SELECT 'the Bible', 'la Bible', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'faith' AS terme, 'The five pillars of Islam are the testimony of faith, prayer, zakat, fasting during the month of Ramadan and the pilgrimage to Mecca.' AS phrase, 'Les cinq piliers de l’islam sont la profession de foi, la prière, la zakat, le jeûne durant le mois du Ramadan et le pèlerinage à La Mecque.' AS traduction, 0 AS position
  UNION ALL SELECT 'a church / to go to church', 'Henry VIII founded the Church of England in 1534.', 'Henri VIII a fondé l’Église anglicane en 1534.', 0
  UNION ALL SELECT 'a church / to go to church', 'The separation of church and state exists in a number of countries.', 'La séparation de l’Église et de l’État existe dans nombre de pays.', 1
  UNION ALL SELECT 'an atheist', 'Some 850 million people in the world define themselves as secular, non-religious, agnostic or atheistic.', 'Quelque 850 millions de personnes dans le monde se définissent comme laïques, non-croyantes, agnostiques ou athées.', 0
  UNION ALL SELECT 'Christianity / a Christian', 'Christianity is the religion with the largest following in the world. Islam is the fastest growing.', 'Le christianisme est la religion qui a le plus de disciples dans le monde. L’islam est celle qui progresse le plus vite.', 0
  UNION ALL SELECT 'Catholicism / a catholic', 'The catholic Church has always been against the ordination of women into priesthood.', 'L’Eglise catholique a toujours été opposée à l’ordination des femmes.', 0
  UNION ALL SELECT 'Catholicism / a catholic', 'One should bear in mind the atrocities perpetrated during the Inquisition period and St Bartholomew’s Day Massacre were committed by Catholics.', 'Souvenons-nous que les atrocités perpétrées pendant la période de l’Inquisition et le massacre de la Saint-Barthélémy ont été commises par des Catholiques.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 38. La justice
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La justice', 'Vocabulaire thématique n° 38 · Les grands problèmes actuels', NULL, 138 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La justice' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La justice' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'the justice system' AS terme, 'le système judiciaire' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the shortcomings of the justice system', 'le dysfonctionnement de la justice', 'mot'
  UNION ALL SELECT 'to abide by the law', 'respecter la loi', 'mot'
  UNION ALL SELECT 'a law-abiding citizen', 'un citoyen respectueux des lois', 'mot'
  UNION ALL SELECT 'law enforcement', 'le respect de la loi', 'mot'
  UNION ALL SELECT 'to enforce the law', 'faire respecter la loi', 'mot'
  UNION ALL SELECT 'illegal / against the law', 'illégal', 'mot'
  UNION ALL SELECT 'a (clean) criminal record', 'un casier judiciaire (vierge)', 'mot'
  UNION ALL SELECT 'to take sb to court / to bring sb to justice / to sue sb', 'poursuivre qn en justice', 'mot'
  UNION ALL SELECT 'to lodge a complaint against sb', 'porter plainte contre qn', 'mot'
  UNION ALL SELECT 'to take legal advice', 'consulter un avocat', 'mot'
  UNION ALL SELECT 'to be indicted', 'être mis en examen', 'mot'
  UNION ALL SELECT 'to remand sb in custody', 'placer qn en détention provisoire', 'mot'
  UNION ALL SELECT 'to stand trial / to be tried', 'passer en jugement', 'mot'
  UNION ALL SELECT 'a trial (behind closed doors)', 'un procès (à huis clos)', 'mot'
  UNION ALL SELECT 'a case', 'une affaire', 'mot'
  UNION ALL SELECT 'the prosecution / the defence', 'l’accusation / la défense', 'mot'
  UNION ALL SELECT 'the plaintiff / the defendant', 'le plaignant / l’accusé', 'mot'
  UNION ALL SELECT 'a lawyer / (US) an attorney', 'un avocat', 'mot'
  UNION ALL SELECT 'a judge / a juror / the jury', 'un juge / un juré / le jury', 'mot'
  UNION ALL SELECT 'a charge', 'une accusation', 'mot'
  UNION ALL SELECT 'to charge sb with murder', 'accuser qn de meurtre', 'mot'
  UNION ALL SELECT 'to be accused of', 'être accusé de', 'mot'
  UNION ALL SELECT 'the dock', 'le banc des accusés', 'mot'
  UNION ALL SELECT 'a witness / a testimony', 'un témoin / un témoignage', 'mot'
  UNION ALL SELECT 'to take the oath', 'prêter serment', 'mot'
  UNION ALL SELECT 'to give evidence', 'témoigner', 'mot'
  UNION ALL SELECT 'to plead guilty', 'plaider coupable', 'mot'
  UNION ALL SELECT 'to be found guilty / a culprit', 'être reconnu coupable / un coupable', 'mot'
  UNION ALL SELECT 'an old offender', 'un récédiviste', 'mot'
  UNION ALL SELECT 'extenuating circumstances', 'des circonstances atténuantes', 'mot'
  UNION ALL SELECT 'to be acquitted', 'être acquitté', 'mot'
  UNION ALL SELECT 'an acquittal / a conviction', 'un acquittement / une condamnation', 'mot'
  UNION ALL SELECT 'to be released on bail', 'être libéré sous caution', 'mot'
  UNION ALL SELECT 'a prison / a cell', 'une prison / une cellule', 'mot'
  UNION ALL SELECT 'prison overcrowding', 'la surpopulation carcérale', 'mot'
  UNION ALL SELECT 'to jail sb / to imprison sb', 'incarcérer qn', 'mot'
  UNION ALL SELECT 'an inmate', 'un détenu', 'mot'
  UNION ALL SELECT 'a (prison) warder', 'un surveillant de prison', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the justice system' AS terme, 'Many people denounce the leniency of the justice system. It is often accused of being too soft on habitual offenders and sexual offenders.' AS phrase, 'Beaucoup de gens dénoncent le laxisme de la justice. Elle est souvent accusée d’être trop laxiste envers les multirécidivistes et les délinquants sexuels.' AS traduction, 0 AS position
  UNION ALL SELECT 'a trial (behind closed doors)', 'Everybody has a right to a fair trial.', 'Toute personne a droit à un procès équitable.', 0
  UNION ALL SELECT 'a judge / a juror / the jury', 'The judgment is likely to set a precedent.', 'Il y a de grandes chances que le jugement fasse jurisprudence.', 0
  UNION ALL SELECT 'to be accused of', 'A person accused of a crime is presumed innocent until proven guilty.', 'Tout homme accusé d’un crime est présumé innocent jusqu’à ce qu’il ait été déclaré coupable.', 0
  UNION ALL SELECT 'a prison / a cell', 'He was jailed for 25 years and was released from prison when DNA testing proved he had not killed his wife.', 'Il a été détenu pendant 25 ans avant d’être remis en liberté, des tests ADN ayant montré qu’il n’avait pas tué sa femme.', 0
  UNION ALL SELECT 'a prison / a cell', 'Something has to be done to ease congestion in prisons, most of which are bursting at the seams. Why not resort to community service more often?', 'Il faut faire quelque chose pour désengorger les prisons, dont la plupart sont pleines à craquer. Pourquoi ne pas recourir plus souvent aux travaux d’intérêt général ?', 1
  UNION ALL SELECT 'to jail sb / to imprison sb', 'He eventually confessed to the crime and was sentenced to ten years’ imprisonment.', 'Il a fini par passer aux aveux et a été condamné à dix ans de prison.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 39. Les systèmes politiques, la vie politique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les systèmes politiques, la vie politique', 'Vocabulaire thématique n° 39 · Les grands problèmes actuels', NULL, 139 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les systèmes politiques, la vie politique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les systèmes politiques, la vie politique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Les grands problèmes actuels', 'import' FROM (
  SELECT 'democracy / a democracy' AS terme, 'la démocratie / une démocratie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a democrat / democratic', 'un démocrate / démocratique', 'mot'
  UNION ALL SELECT 'a republic / (a) republican', 'une république / (un) républicain', 'mot'
  UNION ALL SELECT 'political propaganda', 'la propagande politique', 'mot'
  UNION ALL SELECT 'a dictatorship / a dictatorial regime', 'une dictature / un régime dictatorial', 'mot'
  UNION ALL SELECT 'a dictator', 'un dictateur', 'mot'
  UNION ALL SELECT 'a military junta', 'une junte militaire', 'mot'
  UNION ALL SELECT 'a tyrant / tyrannical', 'un tyran / tyrannique', 'mot'
  UNION ALL SELECT 'to oppress the people', 'opprimer le peuple', 'mot'
  UNION ALL SELECT 'a coup', 'un coup d’État', 'mot'
  UNION ALL SELECT 'to topple a (totalitarian) regime', 'renverser un régime (totalitaire)', 'mot'
  UNION ALL SELECT 'to oust / to overthrow an oppressor', 'évincer / renverser un oppresseur', 'mot'
  UNION ALL SELECT 'capitalism / (a) capitalist', 'le capitalisme / (un) capitaliste', 'mot'
  UNION ALL SELECT 'socialism / (a) socialist', 'le socialisme / (un) socialiste', 'mot'
  UNION ALL SELECT 'communism / (a) communist', 'le communisme / (un) communiste', 'mot'
  UNION ALL SELECT 'liberalism / (a) liberal', 'le libéralisme / (un) libéral', 'mot'
  UNION ALL SELECT 'conservatism / (a) conservative', 'le conservatisme / (un) conservateur', 'mot'
  UNION ALL SELECT 'to be in power / to come to power', 'être au pouvoir / arriver au pouvoir', 'mot'
  UNION ALL SELECT 'to run a country / a head of state', 'diriger un pays / un chef d’État', 'mot'
  UNION ALL SELECT 'a cabinet meeting', 'une réunion du Conseil des ministres', 'mot'
  UNION ALL SELECT 'a political leader / a politician', 'un leader / un homme politique', 'mot'
  UNION ALL SELECT 'politics / to be in politics', 'la politique / faire de la politique', 'mot'
  UNION ALL SELECT '(to join) a political party', '(adhérer à) un parti politique', 'mot'
  UNION ALL SELECT 'the right / a right-winger / right-wing', 'la droite / qn de droite / de droite', 'mot'
  UNION ALL SELECT 'the left / a left-winger / left-wing', 'la gauche / qn de gauche / de gauche', 'mot'
  UNION ALL SELECT 'a party member / a militant', 'un membre du parti / un militant', 'mot'
  UNION ALL SELECT 'a political opponent', 'un opposant politique', 'mot'
  UNION ALL SELECT 'politicking', 'la politique politicienne', 'mot'
  UNION ALL SELECT 'to play politics', 'faire de la politique politicienne', 'mot'
  UNION ALL SELECT 'universal suffrage', 'le suffrage universel', 'mot'
  UNION ALL SELECT 'the right to vote / to vote / a voter', 'le droit de vote / voter / un électeur', 'mot'
  UNION ALL SELECT 'an election campaign', 'une campagne électorale', 'mot'
  UNION ALL SELECT 'to go to the polls', 'se rendre aux urnes', 'mot'
  UNION ALL SELECT 'a constituency', 'une circonscription électorale', 'mot'
  UNION ALL SELECT 'floating voters / undecided voters', 'les indécis', 'mot'
  UNION ALL SELECT 'to count the votes', 'dépouiller', 'mot'
  UNION ALL SELECT 'sleaze / corruption', 'la corruption', 'mot'
  UNION ALL SELECT 'a bribe / to bribe', 'un pot-de-vin / soudoyer', 'mot'
  UNION ALL SELECT 'electoral fraud', 'la fraude électorale', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a dictatorship / a dictatorial regime' AS terme, 'They want the end of the military dictatorship and power to the people.' AS phrase, 'Ils veulent la fin de la dictature militaire et que l’on donne le pouvoir au peuple.' AS traduction, 0 AS position
  UNION ALL SELECT 'a political leader / a politician', 'In France quite a number of voters abstain because they believe that all politicians are corrupt.', 'En France, un nombre significatif d’électeurs s’abstiennent parce qu’ils croient que tous les hommes politiques sont pourris.', 0
  UNION ALL SELECT 'a political leader / a politician', 'It is very unsual for a politician to have support from across the whole political spectrum.', 'Il est rare qu’un homme politique ait le soutien de l’ensemble de l’échiquier politique.', 1
  UNION ALL SELECT 'politics / to be in politics', 'Do you know what his politics are?', 'Savez-vous de quel bord politique il est ?', 0
  UNION ALL SELECT 'politics / to be in politics', 'She has decided to go into politics to try and turn things around.', 'Elle a décidé d’entrer en politique pour essayer de faire bouger les choses.', 1
  UNION ALL SELECT 'the right / a right-winger / right-wing', 'His regime is based on the idea that might is right.', 'Son régime est fondé sur l’idée que la raison du plus fort est toujours la meilleure.', 0
  UNION ALL SELECT 'the right / a right-winger / right-wing', 'It is time to do away with the split between the left and the right.', 'Il est temps d’en finir avec le clivage gauche-droite.', 1
  UNION ALL SELECT 'the right to vote / to vote / a voter', 'Let’s always bear in mind that the right to vote was a hard-won right.', 'N’oublions jamais que le droit de vote a été un droit conquis de haute lutte.', 0
  UNION ALL SELECT 'to go to the polls', 'They believe the election was rigged and they want to go to the polls again.', 'Ils croient que l’élection a été truquée et ils veulent revoter.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 40. L’état de la planète
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’état de la planète', 'Vocabulaire thématique n° 40 · L’environnement', NULL, 140 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’état de la planète' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’état de la planète' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'an ailing planet' AS terme, 'une planète malade / mal en point' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be in a sorry state', 'être dans un piètre état', 'mot'
  UNION ALL SELECT 'to be a sorry sight', 'faire peine à voir', 'mot'
  UNION ALL SELECT 'to show signs of deterioration', 'montrer des signes de détérioration', 'mot'
  UNION ALL SELECT 'to be in jeopardy / in danger / at risk', 'être en danger', 'mot'
  UNION ALL SELECT 'the statistics are staggering', 'les chiffres sont préoccupants', 'mot'
  UNION ALL SELECT 'the decline of Earth’s ecosystems', 'la dégradation des écosystèmes de la Terre', 'mot'
  UNION ALL SELECT 'the loss of biodiversity', 'la perte de biodiversité', 'mot'
  UNION ALL SELECT 'to jeopardize ecosystems', 'menacer les écosystèmes', 'mot'
  UNION ALL SELECT 'to pose a serious risk to / a serious threat to', 'présenter un risque sérieux / une menace sérieuse pour', 'mot'
  UNION ALL SELECT 'to reach breaking point', 'atteindre le point de rupture', 'mot'
  UNION ALL SELECT 'to be imperilled by human activity', 'être menacé par l’activité humaine', 'mot'
  UNION ALL SELECT 'human greed', 'la cupidité humaine', 'mot'
  UNION ALL SELECT 'to use up the Earth’s resources', 'épuiser les ressources de la Terre', 'mot'
  UNION ALL SELECT 'the destruction of the biosphere', 'la destruction de la biosphère', 'mot'
  UNION ALL SELECT 'to overburden nature', 'accabler la nature', 'mot'
  UNION ALL SELECT 'global warming', 'le réchauffement de la planète', 'mot'
  UNION ALL SELECT 'the melting of ice caps', 'la fonte des calottes glaciaires', 'mot'
  UNION ALL SELECT 'sea pollution', 'la pollution marine', 'mot'
  UNION ALL SELECT 'the destruction of coral reefs', 'la destruction des récifs coralliens', 'mot'
  UNION ALL SELECT 'overfishing', 'la surpêche', 'mot'
  UNION ALL SELECT 'to be on the brink of extinction', 'être en voie d’extinction', 'mot'
  UNION ALL SELECT 'available freshwater is scarce', 'l’eau douce disponible se fait rare', 'mot'
  UNION ALL SELECT 'deforestation', 'la déforestation', 'mot'
  UNION ALL SELECT 'forests are fast disappearing', 'les forêts disparaissent rapidement', 'mot'
  UNION ALL SELECT 'car pollution', 'la pollution automobile', 'mot'
  UNION ALL SELECT 'to halt destructive practices', 'mettre un terme aux pratiques destructrices', 'mot'
  UNION ALL SELECT 'to restore an ecosystem', 'rétablir un écosystème', 'mot'
  UNION ALL SELECT 'Earth Day', 'la Journée de la Terre', 'mot'
  UNION ALL SELECT 'the Earth Summit', 'le Sommet de la Terre', 'mot'
  UNION ALL SELECT 'to save the Earth', 'sauver la Terre', 'mot'
  UNION ALL SELECT 'to reach a new balance with nature', 'trouver un nouvel équilibre avec la nature', 'mot'
  UNION ALL SELECT 'to use less-polluting technology', 'utiliser une technologie moins polluante', 'mot'
  UNION ALL SELECT 'to heal the planet', 'guérir la planète', 'mot'
  UNION ALL SELECT 'a daunting task', 'une tâche redoutable', 'mot'
) x WHERE @vide;

-- 41. La prise de conscience écologique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La prise de conscience écologique', 'Vocabulaire thématique n° 41 · L’environnement', NULL, 141 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La prise de conscience écologique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La prise de conscience écologique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'the Department of the Environment' AS terme, 'le ministère de l’Environnement' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the environment minister', 'le ministre de l’environnement', 'mot'
  UNION ALL SELECT 'an environmental policy', 'une politique de l’environnement', 'mot'
  UNION ALL SELECT 'environmental management', 'la gestion de l’environnement', 'mot'
  UNION ALL SELECT 'the protection / the preservation / the conservation of the environment', 'la protection de l’environnement', 'mot'
  UNION ALL SELECT 'to protect / to preserve the environment', 'protéger / préserver l’environnement', 'mot'
  UNION ALL SELECT 'Overshoot Day', 'le Jour du dépassement', 'mot'
  UNION ALL SELECT 'nature conservation', 'la préservation de la nature', 'mot'
  UNION ALL SELECT 'to be environmentally aware', 'être conscient des problèmes d’environnement', 'mot'
  UNION ALL SELECT 'to be concerned about', 'se sentir concerné par', 'mot'
  UNION ALL SELECT 'to advocate sustainable development', 'prôner le développement durable', 'mot'
  UNION ALL SELECT 'to make people aware of a problem', 'sensibiliser les gens à un problème', 'mot'
  UNION ALL SELECT 'to mobilize public opinion', 'mobiliser l’opinion publique', 'mot'
  UNION ALL SELECT 'an awareness campaign', 'une campagne de sensibilisation', 'mot'
  UNION ALL SELECT 'environmental issues / green issues', 'les questions environnementales', 'mot'
  UNION ALL SELECT 'ecology / an ecologist / ecological', 'l’écologie / un écologiste / écologique', 'mot'
  UNION ALL SELECT 'an environmentalist / a conservationist', 'un défenseur de l’environnement', 'mot'
  UNION ALL SELECT 'a tree-hugger', 'un écolo', 'mot'
  UNION ALL SELECT 'an eco-warrior / a green activist / a green campaigner', 'un défenseur acharné de l’environnement', 'mot'
  UNION ALL SELECT 'an environmental group', 'une association de défense de l’environnement', 'mot'
  UNION ALL SELECT 'the Greens', 'les Verts', 'mot'
  UNION ALL SELECT 'to go green', 'se convertir à l’écologie', 'mot'
  UNION ALL SELECT 'to harm the environment / to cause environmental damage', 'nuire à l’environnement', 'mot'
  UNION ALL SELECT 'to be harmful to the environment', 'être nuisible à l’environnement', 'mot'
  UNION ALL SELECT 'to draw on the Earth’s resources', 'puiser dans les ressources de la Terre', 'mot'
  UNION ALL SELECT 'to be heading for disaster', 'courir au désastre', 'mot'
  UNION ALL SELECT 'the environmental impact', 'l’impact sur l’environnement', 'mot'
  UNION ALL SELECT 'environment(ally) friendly / eco-friendly', 'respectueux de l’environnement', 'mot'
  UNION ALL SELECT 'the ‘polluter pays’ principle', 'le principe du pollueur-payeur', 'mot'
  UNION ALL SELECT 'a carbon tax / a green tax', 'une taxe carbone / une taxe verte', 'mot'
  UNION ALL SELECT 'to reduce one’s carbon footprint', 'réduire son empreinte carbone', 'mot'
  UNION ALL SELECT 'the WWF / Friends of the Earth', 'le WWF / les Amis de la Terre', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the protection / the preservation / the conservation of the environment' AS terme, 'To the large majority of the world’s population, environmental protection matters less than food, accommodation and employment.' AS phrase, 'Pour la grande majorité de la population mondiale, protéger l’environnement est moins important que de se nourrir, se loger et avoir un travail.' AS traduction, 0 AS position
  UNION ALL SELECT 'to protect / to preserve the environment', 'Protecting the environment on a global scale means saving ourselves.', 'Protéger l’environnement à l’échelle mondiale, c’est sauver l’espèce humaine.', 0
  UNION ALL SELECT 'Overshoot Day', 'Overshoot Day marks the date when humanity has used up all the natural resources that our planet can regenerate in one year.', 'Le Jour du dépassement marque la date où l’humanité a consommé toutes les ressources naturelles que la planète est capable de régénérer en un an.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 42. Le réchauffement de la planète
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le réchauffement de la planète', 'Vocabulaire thématique n° 42 · L’environnement', NULL, 142 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le réchauffement de la planète' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le réchauffement de la planète' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'climate change' AS terme, 'le changement climatique' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a climate scientist / a climatologist', 'un climatologue', 'mot'
  UNION ALL SELECT 'the world is heating up', 'le monde se réchauffe', 'mot'
  UNION ALL SELECT 'the planet is choking', 'la planète suffoque', 'mot'
  UNION ALL SELECT 'disruptions in the climate', 'des dérèglements climatiques', 'mot'
  UNION ALL SELECT 'a major shift in the climate', 'un bouleversement climatique', 'mot'
  UNION ALL SELECT 'to alter weather patterns', 'modifier les tendances climatiques', 'mot'
  UNION ALL SELECT 'weather-related disasters', 'les catastrophes liées à la météo', 'mot'
  UNION ALL SELECT 'extreme weather', 'des conditions météo extrêmes', 'mot'
  UNION ALL SELECT 'a nightmare scenario', 'un scénario catastrophe', 'mot'
  UNION ALL SELECT 'to be caused by human activity', 'être causé par l’activité humaine', 'mot'
  UNION ALL SELECT 'to exacerbate the situation', 'aggraver la situation', 'mot'
  UNION ALL SELECT 'ozone depletion', 'la diminution de la couche d’ozone', 'mot'
  UNION ALL SELECT 'the hole in the ozone layer', 'le trou dans la couche d’ozone', 'mot'
  UNION ALL SELECT 'greenhouse gases', 'des gaz à effet de serre', 'mot'
  UNION ALL SELECT 'greenhouse gas emissions', 'des émissions de gaz à effet de serre', 'mot'
  UNION ALL SELECT 'heat-trapping gases', 'des gaz qui retiennent la chaleur', 'mot'
  UNION ALL SELECT 'to emit carbon dioxide', 'rejeter du gaz carbonique', 'mot'
  UNION ALL SELECT 'to absorb / to soak up CO', 'absorber le gaz carbonique', 'mot'
  UNION ALL SELECT 'drought', 'la sécheresse', 'mot'
  UNION ALL SELECT 'ice caps / permafrost', 'les calottes glaciaires / le permafrost', 'mot'
  UNION ALL SELECT 'the melting of glaciers', 'la fonte des glaciers', 'mot'
  UNION ALL SELECT 'polar ice is thinning', 'la glace polaire s’amenuise', 'mot'
  UNION ALL SELECT 'snow cover is shrinking', 'la couche de neige diminue', 'mot'
  UNION ALL SELECT 'glacier retreat', 'le recul des glaciers', 'mot'
  UNION ALL SELECT 'coastal flooding', 'des inondations côtières', 'mot'
  UNION ALL SELECT 'a rise in sea level', 'une élévation du niveau de la mer', 'mot'
  UNION ALL SELECT 'a heat wave', 'une vague de chaleur / une canicule', 'mot'
  UNION ALL SELECT 'a climate summit / conference', 'un(e) sommet / conférence sur le climat', 'mot'
  UNION ALL SELECT 'the Paris (Climate) Agreement', 'l’accord de Paris (sur le climat)', 'mot'
  UNION ALL SELECT 'to make polluters pay', 'faire payer les pollueurs', 'mot'
  UNION ALL SELECT 'to cut one’s CO emissions', 'réduire ses émissions de CO', 'mot'
  UNION ALL SELECT 'carbon trading', 'l’échange des droits d’émission de carbone', 'mot'
  UNION ALL SELECT 'fossil fuels', 'des énergies non renouvelables', 'mot'
  UNION ALL SELECT 'alternative energy sources', 'des énergies de substitution', 'mot'
  UNION ALL SELECT 'to trap CO in the subsoil', 'séquestrer le CO dans le sous-sol', 'mot'
  UNION ALL SELECT 'to store CO in the seas', 'stocker le CO dans les océans', 'mot'
  UNION ALL SELECT 'to stop the rot', 'empêcher les choses de se dégrader', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'climate change' AS terme, 'Whatever climate change deniers / climate change sceptics say, global warming is irreversible.' AS phrase, 'N’en déplaise aux climatosceptiques, le réchauffement de la planète est irréversible.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 43. Les océans en danger
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les océans en danger', 'Vocabulaire thématique n° 43 · L’environnement', NULL, 143 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les océans en danger' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les océans en danger' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'the Atlantic Ocean / the Atlantic' AS terme, 'l’océan Atlantique' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the Pacific Ocean / the Pacific', 'l’océan Pacifique', 'mot'
  UNION ALL SELECT 'the North Sea / the English Channel', 'la mer du Nord / la Manche', 'mot'
  UNION ALL SELECT 'the Red Sea / the Indian Ocean', 'la mer Rouge / l’océan Indien', 'mot'
  UNION ALL SELECT 'the Mediterranean Sea', 'la Méditerranée', 'mot'
  UNION ALL SELECT 'the Antarctic Ocean', 'l’océan Antarctique / austral', 'mot'
  UNION ALL SELECT 'the Arctic Ocean', 'l’océan Arctique', 'mot'
  UNION ALL SELECT 'coastal areas', 'des zones côtières', 'mot'
  UNION ALL SELECT 'sea pollution / marine pollution', 'la pollution marine', 'mot'
  UNION ALL SELECT 'plastic pollution', 'la pollution due au plastique', 'mot'
  UNION ALL SELECT 'to pollute the seas', 'polluer les mers', 'mot'
  UNION ALL SELECT 'to be polluted by hydrocarbons', 'être souillé par les hydrocarbures', 'mot'
  UNION ALL SELECT 'to empty one’s tanks', 'dégazer', 'mot'
  UNION ALL SELECT 'an oil spill / an oil slick', 'une marée noire / une nappe de pétrole', 'mot'
  UNION ALL SELECT 'an oil tanker', 'un pétrolier', 'mot'
  UNION ALL SELECT 'a supertanker', 'un pétrolier géant', 'mot'
  UNION ALL SELECT 'a shipwreck', 'un naufrage', 'mot'
  UNION ALL SELECT 'to sink (sank, sunk)', 'couler / sombrer', 'mot'
  UNION ALL SELECT 'coral reefs', 'des récifs coralliens', 'mot'
  UNION ALL SELECT 'coral bleaching', 'le blanchissement du corail', 'mot'
  UNION ALL SELECT 'shellfish / seaweed', 'les coquillages / les algues', 'mot'
  UNION ALL SELECT 'the fishing industry', 'l’industrie de la pêche', 'mot'
  UNION ALL SELECT 'worldwide fish stocks', 'les réserves mondiales de poisson', 'mot'
  UNION ALL SELECT 'to recover', 'se reconstituer (les réserves)', 'mot'
  UNION ALL SELECT 'to replenish fish stocks', 'reconstituer le cheptel piscicole', 'mot'
  UNION ALL SELECT 'the depletion of fish stocks', 'la diminution du cheptel piscicole', 'mot'
  UNION ALL SELECT 'to spawn', 'se reproduire / frayer', 'mot'
  UNION ALL SELECT 'cod / tuna / hake', 'la morue / le thon / le colin', 'mot'
  UNION ALL SELECT 'salmon / sturgeon', 'le saumon / l’esturgeon', 'mot'
  UNION ALL SELECT 'a fishing boat', 'un bateau de pêche', 'mot'
  UNION ALL SELECT 'a (super) trawler', 'un chalutier (géant)', 'mot'
  UNION ALL SELECT 'to fish the seas out', 'vider les mers à force de pêcher', 'mot'
  UNION ALL SELECT 'to drag huge nets', 'traîner d’immenses filets', 'mot'
  UNION ALL SELECT 'to scrape the ocean’s bottom', 'racler le fond des mers', 'mot'
  UNION ALL SELECT 'state-of-the-art equipment', 'un équipement sophistiqué', 'mot'
  UNION ALL SELECT 'a fishery', 'une zone de pêche', 'mot'
  UNION ALL SELECT 'a no-take marine park', 'une aire marine où la pêche est interdite', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'sea pollution / marine pollution' AS terme, 'The Great Pacific Garbage Patch is an immense floating rubbish bin which has formed gradually as a result of marine pollution.' AS phrase, 'Le vortex de déchets du Pacifique nord est une immense poubelle flottante qui s’est formée petit à petit avec le temps et qui est le résultat de la pollution marine.' AS traduction, 0 AS position
  UNION ALL SELECT 'coral reefs', 'Coral reefs are threatened by water pollution, soil erosion, fertilizers, fishing with explosives and careless scuba diving.', 'Les récifs coralliens sont menacés par la pollution de l’eau, l’érosion du sol, les engrais, la pêche à l’explosif et la plongée sous-marine irréfléchie.', 0
  UNION ALL SELECT 'a fishery', 'The seas of the world used to teem with fish. Today the fishermen’s drift nets wreak havoc on fish stocks.', 'Autrefois, les mers du monde entier regorgeaient de poisson. Aujourd’hui les filets dérivants des pêcheurs amenuisent considérablement le cheptel piscicole.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 44. La crise de l’eau
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La crise de l’eau', 'Vocabulaire thématique n° 44 · L’environnement', NULL, 144 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La crise de l’eau' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La crise de l’eau' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'blue gold' AS terme, 'l’or bleu' AS traduction, 'mot' AS type
  UNION ALL SELECT 'water needs', 'les besoins en eau', 'mot'
  UNION ALL SELECT 'the water shortage / water scarcity', 'la pénurie d’eau', 'mot'
  UNION ALL SELECT 'a water-scarce area', 'une région qui manque d’eau', 'mot'
  UNION ALL SELECT 'the lack of drinking water', 'le manque d’eau potable', 'mot'
  UNION ALL SELECT 'to be thirsty', 'avoir soif', 'mot'
  UNION ALL SELECT 'to die of thirst', 'mourir de soif', 'mot'
  UNION ALL SELECT 'water is in short supply / is scarce', 'on manque d’eau', 'mot'
  UNION ALL SELECT 'the water table', 'le niveau hydrostatique', 'mot'
  UNION ALL SELECT 'underground aquifers', 'les nappes aquifères', 'mot'
  UNION ALL SELECT 'ground water', 'la nappe phréatique', 'mot'
  UNION ALL SELECT 'fresh water / seawater', 'l’eau douce / l’eau de mer', 'mot'
  UNION ALL SELECT 'a (man-made) lake', 'un lac (artificiel)', 'mot'
  UNION ALL SELECT 'a river', 'un fleuve / une rivière', 'mot'
  UNION ALL SELECT 'a stream / a brook', 'un cours d’eau / un ruisseau', 'mot'
  UNION ALL SELECT 'wetlands', 'les zones humides / les marécages', 'mot'
  UNION ALL SELECT 'a marsh', 'un marécage', 'mot'
  UNION ALL SELECT 'to shrink (shrank, shrunk)', 'diminuer / rétrécir', 'mot'
  UNION ALL SELECT 'wells / rivers are drying up', 'les puits / les rivières s’assèchent', 'mot'
  UNION ALL SELECT 'the rainy season', 'la saison des pluies', 'mot'
  UNION ALL SELECT 'drought-stricken countries', 'des pays frappés par la sécheresse', 'mot'
  UNION ALL SELECT 'a flood', 'une inondation', 'mot'
  UNION ALL SELECT 'irrigation', 'l’irrigation', 'mot'
  UNION ALL SELECT 'a dam / a reservoir', 'un barrage / un réservoir', 'mot'
  UNION ALL SELECT 'to dam a river', 'construire un barrage sur un fleuve', 'mot'
  UNION ALL SELECT 'to store water', 'stocker de l’eau', 'mot'
  UNION ALL SELECT 'a desalination plant', 'une usine de dessalement', 'mot'
  UNION ALL SELECT 'to desalinate', 'dessaler', 'mot'
  UNION ALL SELECT 'to reduce waste', 'réduire le gaspillage', 'mot'
  UNION ALL SELECT 'overconsumption / overuse of water', 'la surconsommation d’eau', 'mot'
  UNION ALL SELECT 'to recycle waste water', 'recycler les eaux usées', 'mot'
  UNION ALL SELECT 'to harvest rainwater', 'récupérer l’eau de pluie', 'mot'
  UNION ALL SELECT 'to cut one’s water use by…', 'réduire sa consommation d’eau de…', 'mot'
  UNION ALL SELECT 'to reduce one’s meat consumption', 'réduire sa consommation de viande', 'mot'
  UNION ALL SELECT 'to use water profligately', 'utiliser l’eau à tort et à travers', 'mot'
  UNION ALL SELECT 'water sharing', 'le partage de l’eau', 'mot'
  UNION ALL SELECT 'wars over water / water wars', 'des guerres de l’eau', 'mot'
  UNION ALL SELECT 'to address the problem', 's’attaquer au problème', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the water shortage / water scarcity' AS terme, 'Climate change heralds thirsty times ahead for many people. 5bn people could suffer from water shortages by 2050.' AS phrase, 'Le changement climatique sera synonyme de soif pour beaucoup dans les années à venir. 5 milliards de personnes pourraient souffrir du manque d’eau d’ici 2050.' AS traduction, 0 AS position
  UNION ALL SELECT 'fresh water / seawater', 'The surface of the planet is two-thirds water, but 97% of it is undrinkable seawater.', 'Les deux-tiers de la planète sont recouverts d’eau, mais 97 % de celle-ci est de l’eau de mer non potable.', 0
  UNION ALL SELECT 'to desalinate', 'Desalination is gaining popularity in countries with shrinking rivers and dwindling water reserves.', 'Le dessalement est de plus en plus en vogue dans les pays où le niveau des rivières baisse et où les réserves en eau s’amenuisent.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 45. Les espèces en danger
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les espèces en danger', 'Vocabulaire thématique n° 45 · L’environnement', NULL, 145 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les espèces en danger' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les espèces en danger' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'a species' AS terme, 'une espèce' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be (particularly) at risk', 'être (particulièrement) menacé', 'mot'
  UNION ALL SELECT 'to become extinct', 'disparaître', 'mot'
  UNION ALL SELECT 'to be threatened with extinction', 'être menacé de disparition', 'mot'
  UNION ALL SELECT 'to exterminate', 'exterminer', 'mot'
  UNION ALL SELECT 'the wildlife trade', 'le commerce des animaux sauvages', 'mot'
  UNION ALL SELECT 'a tiger / a tiger skin', 'un tigre / une peau de tigre', 'mot'
  UNION ALL SELECT 'a Bengal tiger / a Siberian tiger', 'un tigre du Bengale / de Sibérie', 'mot'
  UNION ALL SELECT 'the tiger’s habitat is shrinking', 'l’habitat du tigre diminue', 'mot'
  UNION ALL SELECT 'a tiger reserve', 'une réserve de tigres', 'mot'
  UNION ALL SELECT 'a wildlife park / a wildlife sanctuary', 'une réserve naturelle', 'mot'
  UNION ALL SELECT 'an elephant / an elephant tusk', 'un éléphant / une défense d’éléphant', 'mot'
  UNION ALL SELECT 'ivory', 'l’ivoire', 'mot'
  UNION ALL SELECT 'the ivory trade', 'le commerce de l’ivoire', 'mot'
  UNION ALL SELECT 'the ivory trade ban', 'l’interdiction du commerce de l’ivoire', 'mot'
  UNION ALL SELECT 'a (polar) bear', 'un ours (polaire)', 'mot'
  UNION ALL SELECT 'a mink', 'un vison', 'mot'
  UNION ALL SELECT 'the fur trade', 'le commerce de la fourrure', 'mot'
  UNION ALL SELECT 'a sea turtle', 'une tortue de mer', 'mot'
  UNION ALL SELECT 'tortoise shell', 'de la carapace de tortue', 'mot'
  UNION ALL SELECT 'a rhino', 'un rhinocéros', 'mot'
  UNION ALL SELECT 'rhino horn', 'de la corne de rhinocéros', 'mot'
  UNION ALL SELECT 'a hippo', 'un hippopotame', 'mot'
  UNION ALL SELECT 'a shark', 'un requin', 'mot'
  UNION ALL SELECT 'a whale', 'une baleine', 'mot'
  UNION ALL SELECT 'a dolphin', 'un dauphin', 'mot'
  UNION ALL SELECT 'bluefin tuna', 'le thon rouge', 'mot'
  UNION ALL SELECT 'a seal / the seal cull', 'un phoque / le massacre des phoques', 'mot'
  UNION ALL SELECT 'a sea bird', 'un oiseau de mer', 'mot'
  UNION ALL SELECT 'a giant panda / a koala', 'un panda géant / un koala', 'mot'
  UNION ALL SELECT 'a gorilla', 'un gorille', 'mot'
  UNION ALL SELECT 'animal trafficking', 'le trafic d’animaux', 'mot'
  UNION ALL SELECT 'poaching / to poach', 'le braconnage / braconner', 'mot'
  UNION ALL SELECT 'a poacher', 'un braconnier', 'mot'
  UNION ALL SELECT 'to hunt / a hunter', 'chasser / un chasseur', 'mot'
  UNION ALL SELECT 'to smuggle', 'faire de la contrebande', 'mot'
  UNION ALL SELECT 'to crack down on illegal trading', 'réprimer le commerce illégal', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a species' AS terme, 'Human greed is threatening the existence of many species.' AS phrase, 'La cupidité humaine menace l’existence de nombreuses espèces.' AS traduction, 0 AS position
  UNION ALL SELECT 'a species', 'Allowing sustainable trade in endangered species would wipe out Africa’s wildlife.', 'Permettre un commerce durable des espèces menacées anéantirait la faune africaine.', 1
  UNION ALL SELECT 'a tiger / a tiger skin', 'The world lost more than 90% of its tiger population in the 20th century.', 'Le monde a perdu plus de 90 % de sa population de tigres au cours du XXe siècle.', 0
  UNION ALL SELECT 'the ivory trade', 'Nigeria, Senegal and Ivory Coast have been named and shamed for allegedly fuelling the illegal ivory trade.', 'Le Nigeria, le Sénégal et la Côte d’Ivoire ont été montrés du doigt car ils alimenteraient le commerce illégal de l’ivoire.', 0
  UNION ALL SELECT 'a whale', 'Despite a moratorium on commercial whaling, each year over 1,000 whales are killed for the commercial market.', 'Malgré un moratoire sur la pêche commerciale de la baleine, plus de 1 000 baleines sont tuées chaque année à des fins commerciales.', 0
  UNION ALL SELECT 'a dolphin', 'Collision with ships and entanglement in fishing nets threaten the North Atlantic whale and the dolphin with extinction.', 'Les baleines et dauphins de l’Atlantique nord sont menacés de disparition car ils heurtent les navires et se prennent dans les filets de pêche.', 0
  UNION ALL SELECT 'to smuggle', 'Animal smuggling is a $15bn-a-year industry worldwide.', 'Le trafic d’animaux est une industrie mondiale de 15 milliards de dollars par an.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 46. Les forêts en danger
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les forêts en danger', 'Vocabulaire thématique n° 46 · L’environnement', NULL, 146 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les forêts en danger' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les forêts en danger' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'to save / to preserve the forest' AS terme, 'sauver / sauvegarder la forêt' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the Amazon rainforest', 'la forêt pluviale amazonienne', 'mot'
  UNION ALL SELECT 'the tropical forest', 'la forêt tropicale', 'mot'
  UNION ALL SELECT 'a cloud forest', 'une forêt nuageuse', 'mot'
  UNION ALL SELECT 'a habitat', 'un habitat / un biotope', 'mot'
  UNION ALL SELECT 'biodiversity', 'la biodiversité', 'mot'
  UNION ALL SELECT 'an ecosystem', 'un écosystème', 'mot'
  UNION ALL SELECT 'photosynthesis', 'la photosynthèse', 'mot'
  UNION ALL SELECT 'a cedar / a pine tree', 'un cèdre / un pin', 'mot'
  UNION ALL SELECT 'a sequoia / a redwood', 'un séquoia', 'mot'
  UNION ALL SELECT 'an oak / a plane tree', 'un chêne / un platane', 'mot'
  UNION ALL SELECT 'a sycamore', 'un sycomore', 'mot'
  UNION ALL SELECT 'mahogany', 'de l’acajou', 'mot'
  UNION ALL SELECT 'rosewood', 'du palissandre / du bois de rose', 'mot'
  UNION ALL SELECT 'deforestation / to deforest', 'la déforestation / déboiser', 'mot'
  UNION ALL SELECT 'to be under threat', 'être menacé', 'mot'
  UNION ALL SELECT 'to encroach upon the forest', 'empiéter sur la forêt', 'mot'
  UNION ALL SELECT 'a forest fire / a wildfire', 'un incendie de forêt', 'mot'
  UNION ALL SELECT 'to clear a forest', 'défricher une forêt', 'mot'
  UNION ALL SELECT 'to cut down / to fell trees', 'abattre des arbres', 'mot'
  UNION ALL SELECT 'a treetrunk', 'un tronc d’arbre', 'mot'
  UNION ALL SELECT 'logging / a log', 'l’abattage des arbres / un rondin', 'mot'
  UNION ALL SELECT 'a logger / a woodcutter', 'un bûcheron', 'mot'
  UNION ALL SELECT 'timber / lumber', 'le bois de charpente', 'mot'
  UNION ALL SELECT 'firewood', 'le bois de chauffage', 'mot'
  UNION ALL SELECT 'a timber supplier', 'un fournisseur de bois de charpente', 'mot'
  UNION ALL SELECT 'to saw', 'scier', 'mot'
  UNION ALL SELECT 'a sawmill / (US) a lumbermill', 'une scierie', 'mot'
  UNION ALL SELECT 'a chain saw', 'une tronçonneuse', 'mot'
  UNION ALL SELECT 'reforestation / to reforest', 'la reforestation / reboiser', 'mot'
  UNION ALL SELECT 'a tree-planting programme', 'un programme de plantation d’arbres', 'mot'
  UNION ALL SELECT 'a forester', 'un forestier', 'mot'
  UNION ALL SELECT 'the management of the forest', 'la gestion de la forêt', 'mot'
  UNION ALL SELECT 'sustainable forestry', 'la sylviculture durable', 'mot'
  UNION ALL SELECT 'to prevent soil erosion', 'empêcher l’érosion du sol', 'mot'
  UNION ALL SELECT 'to reduce the risk of landslide and of floods', 'réduire le risque de glissement de terrain et d’inondations', 'mot'
  UNION ALL SELECT 'to soak up carbon dioxide', 'absorber du gaz carbonique', 'mot'
  UNION ALL SELECT 'a carbon sink', 'un puits de carbone', 'mot'
  UNION ALL SELECT 'the lungs of the planet', 'les poumons de la planète', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a habitat' AS terme, 'The forests, savannahs and other habitats that recycle air, water and nutrients for living creatures are being irretrievably damaged.' AS phrase, 'Les forêts, savanes et autres habitats qui recyclent l’air, l’eau et les substances nutritives pour les êtres vivants sont irrémédiablement endommagés.' AS traduction, 0 AS position
  UNION ALL SELECT 'rosewood', 'Illegal trade in rosewood —prized for its colour— is destroying vast forests.', 'Le trafic du palissandre, recherché pour sa couleur, détruit de vastes forêts.', 0
  UNION ALL SELECT 'deforestation / to deforest', 'If deforestation continues at the present rate, rainforest in Brazil could be wiped out entirely within 30 years.', 'Si la déforestation continue au rythme actuel, la forêt pluviale brésilienne pourrait avoir disparu complètement dans moins de 30 ans.', 0
  UNION ALL SELECT 'deforestation / to deforest', 'Deforestation is a disaster for biodiversity. According to scientists, it causes 27,000 animal and vegetable species to become extinct every year.', 'La déforestation est un désastre pour la biodiversité. Selon les scientifiques, elle entraîne la disparition de 27 000 espèces animales et végétales chaque année.', 1
  UNION ALL SELECT 'logging / a log', 'The greatest threats to forests are overpopulation, agricultural expansion, logging, road construction and global warming.', 'Les plus grandes menaces pour les forêts sont la surpopulation, l’expansion agricole, l’abattage, la construction de routes et le réchauffement de la planète.', 0
  UNION ALL SELECT 'a carbon sink', 'Forests are essential to life on earth. They are carbon sinks that keep us alive by sucking up pollution and soaking up water.', 'Les forêts sont indispensables à la vie sur terre. Ce sont des puits de carbone qui nous permettent de vivre en absorbant la pollution et en retenant l’eau.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 47. Les catastrophes climatiques
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les catastrophes climatiques', 'Vocabulaire thématique n° 47 · L’environnement', NULL, 147 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les catastrophes climatiques' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les catastrophes climatiques' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'a natural disaster' AS terme, 'une catastrophe naturelle' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a man-made disaster', 'une catastrophe causée par l’homme', 'mot'
  UNION ALL SELECT 'a calamity waiting to happen', 'une catastrophe inévitable', 'mot'
  UNION ALL SELECT 'a tragedy foretold', 'une tragédie annoncée', 'mot'
  UNION ALL SELECT 'to take a very heavy toll', 'faire de très nombreuses victimes', 'mot'
  UNION ALL SELECT 'to be declared a disaster area', 'être déclaré(e) zone sinistrée', 'mot'
  UNION ALL SELECT 'the relief effort', 'les secours / l’aide', 'mot'
  UNION ALL SELECT 'below sea level', 'en dessous du niveau de la mer', 'mot'
  UNION ALL SELECT 'a flood / to flood the streets', 'une inondation / inonder les rues', 'mot'
  UNION ALL SELECT 'to be in spate', 'être en crue', 'mot'
  UNION ALL SELECT 'to overflow / to break one’s banks', 'sortir de son lit', 'mot'
  UNION ALL SELECT 'a storm', 'un orage / une tempête', 'mot'
  UNION ALL SELECT 'a hurricane / a tornado', 'un ouragan / une tornade', 'mot'
  UNION ALL SELECT 'strong winds', 'des vents violents', 'mot'
  UNION ALL SELECT 'to blow at 100 miles per hour', 'souffler à 160 km à l’heure', 'mot'
  UNION ALL SELECT 'to be blown away', 'être emporté par le vent', 'mot'
  UNION ALL SELECT 'to tear the roofs', 'arracher les toits', 'mot'
  UNION ALL SELECT 'to ruin the power grid', 'dévaster le réseau électrique', 'mot'
  UNION ALL SELECT 'a cyclone / a typhoon', 'un cyclone / un typhon', 'mot'
  UNION ALL SELECT 'monsoon', 'la mousson', 'mot'
  UNION ALL SELECT 'a cold spell', 'une vague de froid', 'mot'
  UNION ALL SELECT 'a volcanic eruption', 'une éruption volcanique', 'mot'
  UNION ALL SELECT 'a landslide', 'un glissement de terrain', 'mot'
  UNION ALL SELECT 'an earthquake', 'un tremblement de terre', 'mot'
  UNION ALL SELECT 'an earthquake measuring 7.8 on the Richter scale', 'un tremblement de terre de 7,8 sur l’échelle de Richter', 'mot'
  UNION ALL SELECT 'an aftershock', 'une réplique', 'mot'
  UNION ALL SELECT 'a tidal wave / a tsunami', 'un raz-de-marée / un tsunami', 'mot'
  UNION ALL SELECT 'an avalanche', 'une avalanche', 'mot'
  UNION ALL SELECT 'to devastate', 'dévaster', 'mot'
  UNION ALL SELECT 'to cause huge damage to property', 'causer d’énormes dégâts matériels', 'mot'
  UNION ALL SELECT 'to be trapped in one’s home', 'être prisonnier dans sa maison', 'mot'
  UNION ALL SELECT 'to be stranded without food and water', 'être sans nourriture et sans eau', 'mot'
  UNION ALL SELECT 'to anticipate hazards', 'prévenir les risques', 'mot'
  UNION ALL SELECT 'to dredge rivers', 'draguer les rivières', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a natural disaster' AS terme, 'Every year natural disasters kill on average 60,000 people globally.' AS phrase, 'Chaque année, les catastrophes naturelles tuent en moyenne 60 000 personnes dans le monde.' AS traduction, 0 AS position
  UNION ALL SELECT 'a flood / to flood the streets', 'Around 10 million people are at constant risk of coastal flooding now.', 'Une dizaine de millions de personnes sont maintenant sous la menace permanente d’inondations côtières.', 0
  UNION ALL SELECT 'a flood / to flood the streets', 'Concretisation is as much to blame for the floods as climate change.', 'La bétonisation est au moins autant responsable des inondations que le changement climatique.', 1
  UNION ALL SELECT 'a hurricane / a tornado', 'Some scientists think we may have entered a new cycle of hurricane activity after relative calm over the previous 30 years.', 'Certains scientifiques pensent que nous sommes peut-être entrés dans un nouveau cycle d’activité cyclonique après une accalmie relative ces 30 dernières années.', 0
  UNION ALL SELECT 'an earthquake', 'Whole villages were wiped out by the earthquake.', 'Des villages entiers ont été rayés de la carte par le tremblement de terre.', 0
  UNION ALL SELECT 'an earthquake', 'Japan is in a disaster-prone area and has built earthquake-proof buildings accordingly.', 'Le Japon est dans une zone à risque et a construit en conséquence des immeubles capables de résister aux tremblements de terre.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 48. L’invasion du plastique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’invasion du plastique', 'Vocabulaire thématique n° 48 · L’environnement', NULL, 148 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’invasion du plastique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’invasion du plastique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'a plastic bag / bottle' AS terme, 'un sac / une bouteille en plastique' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a plastic pellet', 'une boulette de plastique', 'mot'
  UNION ALL SELECT 'the plastic-bag industry', 'l’industrie du sac plastique', 'mot'
  UNION ALL SELECT 'the polythene industry', 'l’industrie du polyéthylène', 'mot'
  UNION ALL SELECT 'polystyrene / PVC', 'du polystyrène / du PVC', 'mot'
  UNION ALL SELECT 'plastic foam', 'de la mousse (de) plastique', 'mot'
  UNION ALL SELECT 'clingfilm', 'du film plastique / du Scellofrais', 'mot'
  UNION ALL SELECT 'to block / to clog drains', 'boucher les égouts', 'mot'
  UNION ALL SELECT 'to worsen the effects of floods', 'aggraver les effets des inondations', 'mot'
  UNION ALL SELECT 'to be a threat to the environment', 'être une menace pour l’environnement', 'mot'
  UNION ALL SELECT 'environmental irresponsibility', 'l’irresponsabilité environnementale', 'mot'
  UNION ALL SELECT 'to drift on the surface of the water', 'dériver à la surface de l’eau', 'mot'
  UNION ALL SELECT 'to hang around in the environment', 'traîner dans la nature', 'mot'
  UNION ALL SELECT 'to be strewn around the streets / to litter the streets', 'joncher les rues', 'mot'
  UNION ALL SELECT 'to bluster around the streets', 'voltiger dans les rues', 'mot'
  UNION ALL SELECT 'to be stuck in the branches of trees', 'être collé dans les branches des arbres', 'mot'
  UNION ALL SELECT 'to flap in trees', 'claquer au vent dans les arbres', 'mot'
  UNION ALL SELECT 'to ravage the environment', 'ruiner l’environnement', 'mot'
  UNION ALL SELECT 'to scar the landscape', 'défigurer le paysage', 'mot'
  UNION ALL SELECT 'to spoil the view', 'gâcher la vue', 'mot'
  UNION ALL SELECT 'visual pollution', 'la pollution visuelle', 'mot'
  UNION ALL SELECT 'to dispose of / to throw away a bag', 'jeter un sac', 'mot'
  UNION ALL SELECT 'to bin a bag', 'mettre un sac à la poubelle', 'mot'
  UNION ALL SELECT 'the durability / the life expectancy', 'la durée de vie (d’un sac)', 'mot'
  UNION ALL SELECT 'non-biodegradable', 'qui n’est pas biodégradable', 'mot'
  UNION ALL SELECT 'to break down / to decompose', 'se désagréger', 'mot'
  UNION ALL SELECT 'to biodegrade', 'être biodégradable', 'mot'
  UNION ALL SELECT 'a 100% degradable bag', 'un sac 100 % biodégradable', 'mot'
  UNION ALL SELECT 'to declare war on plastic', 'déclarer la guerre au plastique', 'mot'
  UNION ALL SELECT 'to fight against overpackaging', 'lutter contre le suremballage', 'mot'
  UNION ALL SELECT 'to charge a customer for a bag', 'faire payer un sac à un client', 'mot'
  UNION ALL SELECT 'a reusable bag', 'un sac réutilisable', 'mot'
  UNION ALL SELECT 'to encourage people to reuse a bag', 'inciter les gens à réutiliser un sac', 'mot'
  UNION ALL SELECT 'to recycle a bag', 'recycler un sac', 'mot'
  UNION ALL SELECT 'to slash plastic bag usage by 60%', 'réduire l’utilisation des sacs plastique de 60 %', 'mot'
  UNION ALL SELECT 'to take drastic action', 'prendre des mesures draconiennes', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a plastic bag / bottle' AS terme, 'It is not known exactly how long a plastic bag lasts, maybe a million years.' AS phrase, 'On ne connaît pas la durée de vie exacte d’un sac, peut-être un million d’années.' AS traduction, 0 AS position
  UNION ALL SELECT 'a plastic bag / bottle', 'People in the United States chuck away 3m plastic bottles every hour.', 'Les Américains jettent 3 millions de bouteilles en plastique toutes les heures.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 49. La société de gaspillage
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La société de gaspillage', 'Vocabulaire thématique n° 49 · L’environnement', NULL, 149 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La société de gaspillage' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La société de gaspillage' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'the consumer society' AS terme, 'la société de consommation' AS traduction, 'mot' AS type
  UNION ALL SELECT 'throwaway culture', 'la culture du jetable', 'mot'
  UNION ALL SELECT 'built-in obsolescence', 'l’obsolescence programmée', 'mot'
  UNION ALL SELECT 'wastage', 'le gaspillage', 'mot'
  UNION ALL SELECT 'waste', 'le gaspillage / les déchets', 'mot'
  UNION ALL SELECT 'to throw away / to trash / to bin', 'jeter', 'mot'
  UNION ALL SELECT 'to dispose of', 'se débarrasser de', 'mot'
  UNION ALL SELECT 'disposable / throwaway (adj.)', 'jetable', 'mot'
  UNION ALL SELECT 'a throwaway cigarette lighter', 'un briquet jetable', 'mot'
  UNION ALL SELECT 'disposable / throwaway plates', 'des assiettes jetables', 'mot'
  UNION ALL SELECT 'a tissue', 'un mouchoir en papier', 'mot'
  UNION ALL SELECT 'a paper serviette', 'une serviette en papier', 'mot'
  UNION ALL SELECT 'to be wasteful (of sth)', 'être gaspilleur', 'mot'
  UNION ALL SELECT 'to have wasteful habits', 'avoir l’habitude de gaspiller', 'mot'
  UNION ALL SELECT 'to use energy wastefully', 'gaspiller l’énergie', 'mot'
  UNION ALL SELECT '(UK) rubbish / refuse / litter', 'les déchets / les ordures / les détritus', 'mot'
  UNION ALL SELECT '(US) trash / garbage', 'les déchets / les ordures / les détritus', 'mot'
  UNION ALL SELECT 'household waste', 'les ordures ménagères', 'mot'
  UNION ALL SELECT 'industrial waste', 'les déchets industriels', 'mot'
  UNION ALL SELECT 'chemical / toxic waste', 'les déchets chimiques / toxiques', 'mot'
  UNION ALL SELECT 'food waste', 'les déchets alimentaires', 'mot'
  UNION ALL SELECT 'food wastage', 'le gaspillage alimentaire', 'mot'
  UNION ALL SELECT 'the rubbish collection', 'le ramassage / la collecte des ordures', 'mot'
  UNION ALL SELECT 'a dustbin / (US) a garbage can / a trash can', 'une poubelle', 'mot'
  UNION ALL SELECT 'a dustman / (US) a garbage man', 'un éboueur', 'mot'
  UNION ALL SELECT 'a dustcart / (US) a garbage truck', 'un camion poubelle', 'mot'
  UNION ALL SELECT 'to take out the rubbish', 'sortir les poubelles', 'mot'
  UNION ALL SELECT 'the waste is collected at 6', 'ils ramassent les poubelles à 6 heures', 'mot'
  UNION ALL SELECT 'a (rubbish) dump / a (rubbish) tip', 'une déchetterie / une décharge', 'mot'
  UNION ALL SELECT 'to take sth to the tip', 'emmener qch à la décharge', 'mot'
  UNION ALL SELECT 'an illicit rubbish dump', 'une décharge sauvage', 'mot'
  UNION ALL SELECT 'a landfill site', 'un site d’enfouissement', 'mot'
  UNION ALL SELECT 'a heap of rubbish', 'un tas d’ordures', 'mot'
  UNION ALL SELECT 'a waste(paper) basket', 'une corbeille à papier', 'mot'
  UNION ALL SELECT 'a kitchen bin', 'une poubelle de cuisine', 'mot'
  UNION ALL SELECT 'a dustbin bag / a dustbin liner', 'un sac poubelle', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'built-in obsolescence' AS terme, 'The built-in obsolescence of many consumer durables contributes to waste.' AS phrase, 'L’obsolescence programmée de nombreux biens durables contribue au gaspillage.' AS traduction, 0 AS position
  UNION ALL SELECT 'waste', 'In western countries we tend to waste food, water, and energy among others because we know there’s always plenty more where that came from.', 'Dans les pays occidentaux, nous avons tendance à gaspiller la nourriture, l’eau et l’énergie entre autres, car nous savons que nous n’en manquerons jamais.', 0
  UNION ALL SELECT 'waste', 'The more we consume, the more we waste and the more we jeopardize our natural resources and our environment.', 'Plus nous consommons, plus nous gaspillons et plus nous mettons nos ressources naturelles et notre environnement en danger.', 1
  UNION ALL SELECT 'to throw away / to trash / to bin', 'The constant demand for better lifestyles and standards of living pushes us to throw away things that have hardly been used.', 'L’exigence constante de meilleurs modes et niveaux de vie nous pousse à jeter des choses que nous n’avons pratiquement pas utilisées.', 0
  UNION ALL SELECT 'to be wasteful (of sth)', 'Companies are almost inconceivably wasteful.', 'Le gaspillage dans les entreprises est presque inconcevable.', 0
  UNION ALL SELECT 'chemical / toxic waste', 'Millions of mobile phones are discarded every year with the risk of spilling toxic chemicals into the environment.', 'Des millions de téléphones portables sont jetés chaque année au risque de déverser des déchets toxiques dans la nature.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 50. Le gaspillage alimentaire
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le gaspillage alimentaire', 'Vocabulaire thématique n° 50 · L’environnement', NULL, 150 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le gaspillage alimentaire' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le gaspillage alimentaire' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'food loss' AS terme, 'les denrées perdues' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to toss food into the bin', 'jeter de la nourriture à la poubelle', 'mot'
  UNION ALL SELECT 'to respect food', 'respecter la nourriture', 'mot'
  UNION ALL SELECT 'to cut food waste', 'réduire le gaspillage alimentaire', 'mot'
  UNION ALL SELECT 'to halve global food waste', 'diviser par deux le gaspillage alimentaire mondial', 'mot'
  UNION ALL SELECT 'to take action to reduce waste', 'agir pour réduire le gaspillage', 'mot'
  UNION ALL SELECT 'to educate people about the problem / to raise awareness about the problem', 'sensibiliser les gens au problème', 'mot'
  UNION ALL SELECT 'a waster of food', 'un gaspilleur de nourriture', 'mot'
  UNION ALL SELECT 'a food-wasting country', 'un pays qui gaspille la nourriture', 'mot'
  UNION ALL SELECT 'foods', 'des produits alimentaires', 'mot'
  UNION ALL SELECT 'a food bank', 'une banque alimentaire', 'mot'
  UNION ALL SELECT 'World Food Day', 'la Journée mondiale contre la faim', 'mot'
  UNION ALL SELECT 'the FAO (the Food and Agricultural Organisation)', 'l’Organisation (de l’ONU) pour l’alimentation et l’agriculture', 'mot'
  UNION ALL SELECT 'the world’s food supply', 'les ressources alimentaires mondiales', 'mot'
  UNION ALL SELECT 'a zero-wastage policy', 'une politique de gaspillage zéro', 'mot'
  UNION ALL SELECT 'sustainable food systems', 'des systèmes alimentaires durables', 'mot'
  UNION ALL SELECT 'to donate unsold food', 'donner la nourriture invendue', 'mot'
  UNION ALL SELECT 'to sell their surplus food at reduced prices', 'vendre leur surplus de nourriture à prix réduit', 'mot'
  UNION ALL SELECT 'not to over-order (in a restaurant)', 'ne pas trop commander', 'mot'
  UNION ALL SELECT 'not to over-buy (in shops)', 'ne pas trop acheter', 'mot'
  UNION ALL SELECT 'to stick to one’s shopping list', 's’en tenir à sa liste de courses', 'mot'
  UNION ALL SELECT 'to store food wisely', 'stocker la nourriture intelligemment', 'mot'
  UNION ALL SELECT 'to use leftovers', 'utiliser les restes', 'mot'
  UNION ALL SELECT 'to pay attention to expiry dates', 'faire attention aux dates de péremption', 'mot'
  UNION ALL SELECT 'to sell ugly fruit(s) and vegetables', 'vendre les fruits et légumes abîmés', 'mot'
  UNION ALL SELECT 'to support local producers', 'soutenir les producteurs locaux', 'mot'
  UNION ALL SELECT 'to fight against post-harvest food loss', 'lutter contre les pertes alimentaires après récolte', 'mot'
  UNION ALL SELECT 'to reduce loss during transport', 'limiter les pertes pendant le transport', 'mot'
  UNION ALL SELECT 'to use wooden crates (for transport)', 'utiliser des caisses en bois', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'food loss' AS terme, '2020 was the year we celebrated the first International Day of Awareness of food loss and waste but there’s a very long way to go.' AS phrase, '2020 a été l’année où nous avons célébré la première Journée de sensibilisation aux pertes et gaspillage de nourriture, mais la route à parcourir est immense.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 51. Le recyclage
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le recyclage', 'Vocabulaire thématique n° 51 · L’environnement', NULL, 151 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le recyclage' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le recyclage' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'to raise awareness about recycling' AS terme, 'sensibiliser au recyclage' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to reduce, reuse and recycle', 'réduire / réutiliser et recycler', 'mot'
  UNION ALL SELECT 'the recycling industry', 'l’industrie du recyclage', 'mot'
  UNION ALL SELECT 'a (waste) recycling plant', 'une usine de recyclage (des déchets)', 'mot'
  UNION ALL SELECT 'a recycling scheme', 'un programme de recyclage', 'mot'
  UNION ALL SELECT 'the recyclability of a product', 'la recyclabilité d’un produit', 'mot'
  UNION ALL SELECT 'a high recycling rate', 'un taux de recyclage élevé', 'mot'
  UNION ALL SELECT 'a (non-) recyclable material', 'un produit (non-) recyclable', 'mot'
  UNION ALL SELECT 'to recycle glass / tyres / plastic / cardboard', 'recycler le verre / les pneus / le plastique / le carton', 'mot'
  UNION ALL SELECT 'to recycle green waste', 'recycler les déchets verts', 'mot'
  UNION ALL SELECT 'to reprocess green waste into compost', 'transformer les déchets verts en compost', 'mot'
  UNION ALL SELECT 'the bottle bank', 'le conteneur pour la collecte du verre usagé', 'mot'
  UNION ALL SELECT 'a (non-) returnable bottle', 'une bouteille (non-) consignée', 'mot'
  UNION ALL SELECT 'a refundable deposit', 'une consigne remboursée', 'mot'
  UNION ALL SELECT 'recycled paper', 'le papier recyclé', 'mot'
  UNION ALL SELECT 'to label a recycled product', 'étiqueter un produit recyclé', 'mot'
  UNION ALL SELECT 'waste management', 'la gestion des déchets', 'mot'
  UNION ALL SELECT 'waste disposal / (US) garbage disposal', 'le traitement des déchets', 'mot'
  UNION ALL SELECT 'a waste disposal (unit)', 'un broyeur à ordures', 'mot'
  UNION ALL SELECT 'an incinerator', 'un incinérateur', 'mot'
  UNION ALL SELECT 'a scrap heap', 'un dépôt de ferraille', 'mot'
  UNION ALL SELECT 'to turn sth into a product of higher quality = to upcycle', 'transformer qch en un produit de meilleure qualité = upcycler', 'mot'
  UNION ALL SELECT 'to (re)process / to convert waste', 'traiter / transformer les déchets', 'mot'
  UNION ALL SELECT 'to sort waste', 'trier les déchets', 'mot'
  UNION ALL SELECT 'a sorting facility', 'un centre de tri', 'mot'
  UNION ALL SELECT 'waste sorting / selective sorting / waste separation', 'le tri sélectif', 'mot'
  UNION ALL SELECT 'to be sorted by hand', 'être trié à la main', 'mot'
  UNION ALL SELECT 'a recycling bin', 'une poubelle de tri sélectif', 'mot'
  UNION ALL SELECT 'to reclaim lead from a car battery', 'récupérer le plomb sur une batterie de voiture', 'mot'
  UNION ALL SELECT 'to reclaim mercury from old TVs', 'récupérer le mercure sur les vieilles télés', 'mot'
  UNION ALL SELECT 'to reclaim gold from e-waste', 'récupérer l’or sur les déchets électroniques', 'mot'
  UNION ALL SELECT 'to recycle the concrete of old buildings', 'recycler le béton des vieux immeubles', 'mot'
) x WHERE @vide;

-- 52. Les énergies fossiles
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les énergies fossiles', 'Vocabulaire thématique n° 52 · L’environnement', NULL, 152 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les énergies fossiles' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les énergies fossiles' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'a non-renewable energy source' AS terme, 'une énergie non-renouvelable' AS traduction, 'mot' AS type
  UNION ALL SELECT 'black gold', 'l’or noir', 'mot'
  UNION ALL SELECT 'the oil industry', 'l’industrie pétrolière', 'mot'
  UNION ALL SELECT 'crude / crude oil', 'le brut / le pétrole brut', 'mot'
  UNION ALL SELECT 'unleaded petrol / LPG', 'de l’essence sans plomb / du GPL', 'mot'
  UNION ALL SELECT 'fuel oil / heating oil', 'le fioul domestique', 'mot'
  UNION ALL SELECT 'diesel (oil)', 'le gazole', 'mot'
  UNION ALL SELECT 'a barrel of oil', 'un baril de pétrole', 'mot'
  UNION ALL SELECT 'an oil-producing country', 'un pays producteur de pétrole', 'mot'
  UNION ALL SELECT 'an oil-consuming country', 'un pays consommateur de pétrole', 'mot'
  UNION ALL SELECT 'an oil producer / an oil consumer', 'un pays producteur / consommateur', 'mot'
  UNION ALL SELECT 'an oil exporter / an oil importer', 'un pays exportateur / importateur', 'mot'
  UNION ALL SELECT 'OPEC countries', 'les pays de l’OPEP', 'mot'
  UNION ALL SELECT 'to export / to import', 'exporter / importer', 'mot'
  UNION ALL SELECT 'an oil company', 'une compagnie pétrolière', 'mot'
  UNION ALL SELECT 'an oil well', 'un puits de pétrole', 'mot'
  UNION ALL SELECT 'an oil rig', 'une plate-forme pétrolière', 'mot'
  UNION ALL SELECT 'oil drilling', 'l’exploration pétrolière', 'mot'
  UNION ALL SELECT 'oil reserves / resources / supplies', 'les réserves / ressources pétrolières', 'mot'
  UNION ALL SELECT '(not) to be inexhaustible', '(ne pas) être inépuisable', 'mot'
  UNION ALL SELECT 'to be exhausted (oil supplies)', 'être épuisées (les réserves)', 'mot'
  UNION ALL SELECT 'to strike oil', 'découvrir du pétrole', 'mot'
  UNION ALL SELECT 'an oil pipeline', 'un oléoduc', 'mot'
  UNION ALL SELECT 'an oil by-product', 'un dérivé du pétrole', 'mot'
  UNION ALL SELECT 'the oil crisis / an oil shock', 'la crise pétrolière / un choc pétrolier', 'mot'
  UNION ALL SELECT 'the oil shortage / the oil scarcity', 'la pénurie de pétrole', 'mot'
  UNION ALL SELECT 'to run out of oil', 'manquer de pétrole', 'mot'
  UNION ALL SELECT 'peak oil', 'le pic de production du pétrole', 'mot'
  UNION ALL SELECT 'an oil price rise / increase / hike', 'une augmentation du prix du pétrole', 'mot'
  UNION ALL SELECT 'to be dependent / reliant on oil', 'être dépendant du pétrole', 'mot'
  UNION ALL SELECT 'reliance / dependence on oil', 'la dépendance du pétrole', 'mot'
  UNION ALL SELECT 'to cut oil consumption', 'réduire la consommation de pétrole', 'mot'
  UNION ALL SELECT '(to mine) coal', '(extraire) le charbon', 'mot'
  UNION ALL SELECT 'a coal mine / a miner', 'une mine de charbon / un mineur', 'mot'
  UNION ALL SELECT 'a coal-fired plant / a coal plant', 'une centrale au charbon', 'mot'
  UNION ALL SELECT 'natural gas', 'le gaz naturel', 'mot'
  UNION ALL SELECT 'shale gas', 'le gaz de schiste', 'mot'
  UNION ALL SELECT 'fracking', 'la fracturation hydraulique', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'oil reserves / resources / supplies' AS terme, 'Oil is a finite supply and supplies will eventually run dry.' AS phrase, 'Les ressources pétrolières sont limitées et finiront par être épuisées.' AS traduction, 0 AS position
  UNION ALL SELECT 'oil reserves / resources / supplies', 'The exhaustion of oil supplies could prove a blessing in disguise for humanity.', 'L’épuisement des ressources pétrolières pourrait s’avérer un mal pour un bien pour l’humanité.', 1
  UNION ALL SELECT 'fracking', 'Fracking currently poses serious risks to health and to the environment', 'À l’heure actuelle, la fracturation hydraulique pose de sérieux problèmes pour la santé et pour l’environnement.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 53. La pollution de l’air
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La pollution de l’air', 'Vocabulaire thématique n° 53 · L’environnement', NULL, 153 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La pollution de l’air' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La pollution de l’air' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'a public health emergency' AS terme, 'une urgence de santé publique' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to pollute', 'polluer', 'mot'
  UNION ALL SELECT 'industrial / chemical pollution', 'la pollution industrielle / chimique', 'mot'
  UNION ALL SELECT 'workplace pollution', 'la pollution sur le lieu de travail', 'mot'
  UNION ALL SELECT 'airplane pollution / aviation pollution', 'la pollution due aux avions', 'mot'
  UNION ALL SELECT 'to use sustainable aviation fuel', 'utiliser du carburant d’aviation durable', 'mot'
  UNION ALL SELECT 'car exhausts / car exhaust fumes / car emissions', 'les gaz d’échappement', 'mot'
  UNION ALL SELECT 'a toxic cloud', 'un nuage toxique', 'mot'
  UNION ALL SELECT 'a pollutant', 'un polluant', 'mot'
  UNION ALL SELECT 'ozone', 'l’ozone', 'mot'
  UNION ALL SELECT 'nitrogen dioxide / nitrogen oxide', 'le dioxyde / le monoxyde d’azote', 'mot'
  UNION ALL SELECT 'sulphur dioxide', 'le dioxyde de soufre', 'mot'
  UNION ALL SELECT 'carbon dioxide / CO', 'le gaz carbonique', 'mot'
  UNION ALL SELECT 'particulates / particulate matter', 'les particules fines', 'mot'
  UNION ALL SELECT 'fine-particle pollution', 'la pollution aux particules fines', 'mot'
  UNION ALL SELECT 'diesel-related air pollution', 'la pollution due au gazole', 'mot'
  UNION ALL SELECT 'fuel consumption', 'la consommation de carburant', 'mot'
  UNION ALL SELECT 'a pollution warning system', 'un système d’alerte anti-pollution', 'mot'
  UNION ALL SELECT 'to monitor air quality', 'mesurer la qualité de l’air', 'mot'
  UNION ALL SELECT 'an emergency anti-pollution plan', 'un plan anti-pollution d’urgence', 'mot'
  UNION ALL SELECT 'to drive in cities on alternate days', 'conduire en ville un jour sur deux', 'mot'
  UNION ALL SELECT 'to ban cars on odd-even days', 'instaurer la circulation alternée', 'mot'
  UNION ALL SELECT 'to display a Crit’ Air sticker on one’s windscreen', 'apposer une vignette Crit’ Air sur son pare-brise', 'mot'
  UNION ALL SELECT 'to risk a fine', 'risquer une amende', 'mot'
  UNION ALL SELECT 'to ban traffic from cities', 'interdire la circulation en ville', 'mot'
  UNION ALL SELECT 'the grade-three alert', 'le niveau 3 de pollution', 'mot'
  UNION ALL SELECT 'a pollution peak', 'un pic de pollution', 'mot'
  UNION ALL SELECT 'record pollution levels', 'des niveaux records de pollution', 'mot'
  UNION ALL SELECT 'a car-free day', 'une journée sans voitures', 'mot'
  UNION ALL SELECT 'to irritate the respiratory tract', 'irriter les voies respiratoires', 'mot'
  UNION ALL SELECT 'respiratory problems', 'des problèmes respiratoires', 'mot'
  UNION ALL SELECT 'smog-related problems', 'des problèmes liés au smog', 'mot'
  UNION ALL SELECT 'asthma', 'l’asthme', 'mot'
  UNION ALL SELECT 'to breathe', 'respirer', 'mot'
  UNION ALL SELECT 'unbreathable air', 'de l’air irrespirable', 'mot'
  UNION ALL SELECT 'to fight for breath', 'essayer de respirer', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to pollute' AS terme, 'Pollution kills at least 7 million people worldwide every year.' AS phrase, 'La pollution tue au moins 7 millions de personnes dans le monde tous les ans.' AS traduction, 0 AS position
  UNION ALL SELECT 'to pollute', 'Pollution-related deaths are three times as high as those from Aids, malaria and TB combined.', 'Le nombre de décès liés à la pollution est trois fois plus élevé que celui de l’addition des morts du sida, du paludisme et de la tuberculose.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 54. Les énergies renouvelables
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les énergies renouvelables', 'Vocabulaire thématique n° 54 · L’environnement', NULL, 154 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les énergies renouvelables' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les énergies renouvelables' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'alternative energy (sources)' AS terme, 'les énergies de substitution' AS traduction, 'mot' AS type
  UNION ALL SELECT 'renewables', 'des énergies renouvelables', 'mot'
  UNION ALL SELECT 'non-polluting / pollution-free energy', 'de l’énergie non polluante', 'mot'
  UNION ALL SELECT 'to meet the energy challenge', 'relever le défi énergétique', 'mot'
  UNION ALL SELECT 'rising energy needs', 'des besoins énergétiques croissants', 'mot'
  UNION ALL SELECT 'a more sustainable energy system', 'un système énergétique plus durable', 'mot'
  UNION ALL SELECT 'to initiate energy transition', 'entamer la transition énergétique', 'mot'
  UNION ALL SELECT 'the energy mix', 'le mix énergétique', 'mot'
  UNION ALL SELECT 'energy consumption', 'la consommation d’énergie', 'mot'
  UNION ALL SELECT 'energy supplies', 'l’approvisionnement énergétique', 'mot'
  UNION ALL SELECT 'the demand for energy', 'la demande d’énergie', 'mot'
  UNION ALL SELECT 'to produce / to consume energy', 'produire / consommer de l’énergie', 'mot'
  UNION ALL SELECT 'to generate electricity', 'produire de l’électricité', 'mot'
  UNION ALL SELECT 'to provide / to supply energy', 'fournir de l’énergie', 'mot'
  UNION ALL SELECT 'to harness / to tap energy', 'exploiter l’énergie', 'mot'
  UNION ALL SELECT 'to store / to convert energy', 'stocker / transformer l’énergie', 'mot'
  UNION ALL SELECT 'the energy crisis', 'la crise de l’énergie', 'mot'
  UNION ALL SELECT 'energy savings', 'des économies d’énergie', 'mot'
  UNION ALL SELECT 'to make savings on energy use', 'faire des économies d’énergie', 'mot'
  UNION ALL SELECT 'energy-efficient', 'qui consomme peu d’énergie', 'mot'
  UNION ALL SELECT 'the post-oil era', 'l’après-pétrole', 'mot'
  UNION ALL SELECT 'wind power', 'l’énergie éolienne', 'mot'
  UNION ALL SELECT 'a windmill / a wind turbine', 'une éolienne', 'mot'
  UNION ALL SELECT 'a floating wind farm', 'une (ferme) éolienne flottante', 'mot'
  UNION ALL SELECT 'hydroelectricity / hydropower', 'l’hydroélectricité', 'mot'
  UNION ALL SELECT 'a dam', 'un barrage', 'mot'
  UNION ALL SELECT 'hydrogen', 'l’hydrogène', 'mot'
  UNION ALL SELECT 'solar energy / solar power', 'l’énergie solaire', 'mot'
  UNION ALL SELECT 'a solar panel', 'un panneau solaire / capteur solaire', 'mot'
  UNION ALL SELECT 'bioenergy', 'la bioénergie', 'mot'
  UNION ALL SELECT 'biogas / biomethane', 'le biogaz / le biométhane', 'mot'
  UNION ALL SELECT 'to burn biomass', 'brûler la biomasse', 'mot'
  UNION ALL SELECT 'geothermal energy', 'la géothermie', 'mot'
  UNION ALL SELECT 'heat derived from the earth', 'la chaleur provenant de la terre', 'mot'
  UNION ALL SELECT 'a hot spring', 'une source chaude', 'mot'
  UNION ALL SELECT 'tidal power / tidal energy', 'l’énergie maréemotrice', 'mot'
  UNION ALL SELECT 'wave power', 'l’énergie houlomotrice', 'mot'
  UNION ALL SELECT 'to decarbonize energy', 'décarboner l’énergie', 'mot'
  UNION ALL SELECT 'a zero-carbon economy', 'une économie zéro carbone', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'alternative energy (sources)' AS terme, 'Clean and efficient hydrogen is a much-vaunted alternative energy source.' AS phrase, 'L’hydrogène propre et performant est une énergie de substitution dont on vante beaucoup les mérites.' AS traduction, 0 AS position
  UNION ALL SELECT 'the demand for energy', 'We are faced with the daunting task of meeting the growing demand for energy without damaging the environment.', 'La tâche redoutable qui nous attend est de satisfaire la demande croissante d’énergie sans détériorer l’environnement.', 0
  UNION ALL SELECT 'to harness / to tap energy', 'Men have always dreamed of harnessing the restless tides and currents of the ocean to serve the planet’s energy needs.', 'L’homme a toujours rêvé d’exploiter les marées et courants incessants de l’océan pour fournir de l’énergie à la planète.', 0
  UNION ALL SELECT 'wind power', 'Wind speed is variable and unreliable and questions remain about the cost-effectiveness and sustainability of wind power.', 'La vitesse du vent est variable et n’est pas fiable, et on s’interroge encore sur la rentabilité et la durabilité de l’énergie éolienne.', 0
  UNION ALL SELECT 'a windmill / a wind turbine', 'Some complain that windmills are an eyesore.', 'Certains se plaignent de la laideur des éoliennes.', 0
  UNION ALL SELECT 'geothermal energy', 'Geothermal energy comes from the heat in the Earth’s core. In Iceland most buildings are heated in this way.', 'La géothermie provient de la chaleur du noyau terrestre. En Islande, la plupart des bâtiments sont chauffés par cette énergie.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 55. L’énergie nucléaire
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’énergie nucléaire', 'Vocabulaire thématique n° 55 · L’environnement', NULL, 155 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’énergie nucléaire' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’énergie nucléaire' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’environnement', 'import' FROM (
  SELECT 'nuclear physics' AS terme, 'la physique nucléaire' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a nuclear scientist', 'un physicien nucléaire', 'mot'
  UNION ALL SELECT 'nuclear fusion / fission', 'la fusion / la fission nucléaire', 'mot'
  UNION ALL SELECT 'a nuclear test', 'un essai nucléaire', 'mot'
  UNION ALL SELECT 'a nuclear-testing area', 'une zone d’essais nucléaires', 'mot'
  UNION ALL SELECT 'a fallout shelter', 'un abri atomique', 'mot'
  UNION ALL SELECT 'a nuclear bomb', 'une bombe atomique', 'mot'
  UNION ALL SELECT 'nuclear / radioactive waste', 'les déchets nucléaires / radioactifs', 'mot'
  UNION ALL SELECT 'to release a radioactive cloud', 'libérer un nuage radioactif', 'mot'
  UNION ALL SELECT 'radioactive fallout', 'les retombées radioactives', 'mot'
  UNION ALL SELECT 'to be irradiated', 'être irradié', 'mot'
  UNION ALL SELECT 'an atom', 'un atome', 'mot'
  UNION ALL SELECT 'a particle accelerator', 'un accélérateur de particules', 'mot'
  UNION ALL SELECT 'a fast breeder reactor', 'un surgénérateur', 'mot'
  UNION ALL SELECT 'a crack in a nuclear reactor', 'une fissure dans un réacteur nucléaire', 'mot'
  UNION ALL SELECT 'a nuclear power station / power plant', 'une centrale nucléaire', 'mot'
  UNION ALL SELECT 'nuclear facilities', 'des installations nucléaires', 'mot'
  UNION ALL SELECT 'to operate a plant', 'faire fonctionner une centrale', 'mot'
  UNION ALL SELECT 'a nuclear weapon / a nuke', 'une arme nucléaire', 'mot'
  UNION ALL SELECT 'a nuclear-free zone', 'une zone dénucléarisée', 'mot'
  UNION ALL SELECT '(enriched) uranium / plutonium', 'l’uranium (enrichi) / le plutonium', 'mot'
  UNION ALL SELECT 'a nuclear reprocessing plant', 'une usine de retraitement des déchets nucléaires', 'mot'
  UNION ALL SELECT 'to bury nuclear waste', 'enfouir des déchets nucléaires', 'mot'
  UNION ALL SELECT 'nuclear fuel', 'le combustible nucléaire', 'mot'
  UNION ALL SELECT 'the nuclear capability of a country', 'la capacité nucléaire d’un pays', 'mot'
  UNION ALL SELECT 'the generation of electricity', 'la production d’électricité', 'mot'
  UNION ALL SELECT 'to reduce the cost of energy', 'réduire le coût de l’énergie', 'mot'
  UNION ALL SELECT 'to meet power demand', 'satisfaire les besoins énergétiques', 'mot'
  UNION ALL SELECT 'nuclear disarmament', 'le désarmement nucléaire', 'mot'
  UNION ALL SELECT 'to go nuclear', 'se convertir au nucléaire', 'mot'
  UNION ALL SELECT 'nuclear deterrence', 'la dissuasion nucléaire', 'mot'
  UNION ALL SELECT 'to write off the nuclear option', 'renoncer au nucléaire', 'mot'
  UNION ALL SELECT 'to phase out nuclear power / energy', 'sortir du nucléaire', 'mot'
  UNION ALL SELECT 'radioactive waste disposal', 'l’élimination des déchets radioactifs', 'mot'
  UNION ALL SELECT 'an antinuclear activist / campaigner', 'un militant antinucléaire', 'mot'
  UNION ALL SELECT 'an antinuclear protest march', 'une manifestation antinucléaire', 'mot'
  UNION ALL SELECT 'to demonstrate (against)', 'manifester (contre)', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'nuclear fusion / fission' AS terme, 'Could the dream of limitless energy come true? Nuclear fusion would mean clear, safe, limitless energy for millions of years.' AS phrase, 'Le rêve d’une énergie illimitée pourrait-il devenir réalité ? La fusion nucléaire voudrait dire une énergie propre, inoffensive et illimitée pendant des millions d’années.' AS traduction, 0 AS position
  UNION ALL SELECT 'nuclear / radioactive waste', 'The age of nuclear power is not yet over.', 'L’ère du nucléaire n’est pas encore terminée.', 0
  UNION ALL SELECT 'nuclear / radioactive waste', 'Nuclear power was reviled for 25 years as man’s most dangerous fuel source but is now back on the march.', 'Considéré comme la source d’énergie la plus dangereuse pour l’homme, le nucléaire a été vilipendé pendant 25 ans mais il regagne à présent du terrain.', 1
  UNION ALL SELECT 'a nuclear power station / power plant', 'Nuclear power plants provide about 11% of the world’s electricity.', 'Les centrales nucléaires fournissent environ 11 % de l’électricité mondiale.', 0
  UNION ALL SELECT 'a nuclear power station / power plant', 'Spent fuel from nuclear power plants remains toxic for centuries and there is no safe permanent storage facility for it.', 'Le combustible nucléaire utilisé dans les centrales reste toxique pendant des siècles et il n’y a pas de site de stockage permanent qui soit sans risque.', 1
  UNION ALL SELECT '(enriched) uranium / plutonium', 'It takes millions of tons of oil or coal to duplicate the energy production of one ton of uranium.', 'Il faut des millions de tonnes de pétrole ou de charbon pour avoir une production d’énergie semblable à ce que produit une tonne d’uranium.', 0
  UNION ALL SELECT 'to phase out nuclear power / energy', 'Some would like France’s reliance on nuclear energy to be heavier.', 'Certains voudraient que la France soit plus dépendante de l’énergie nucléaire.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 56. La situation économique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La situation économique', 'Vocabulaire thématique n° 56 · L’économie', NULL, 156 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La situation économique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La situation économique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'the world economy / the global economy' AS terme, 'l’économie mondiale' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a state-controlled economy', 'une économie étatisée', 'mot'
  UNION ALL SELECT 'a free-market economy', 'une économie de marché', 'mot'
  UNION ALL SELECT 'a mixed economy', 'une économie mixte', 'mot'
  UNION ALL SELECT 'the law of supply and demand', 'la loi de l’offre et de la demande', 'mot'
  UNION ALL SELECT 'economic activity', 'l’activité économique', 'mot'
  UNION ALL SELECT 'to sustain (economic) growth', 'soutenir la croissance (économique)', 'mot'
  UNION ALL SELECT 'economic reform', 'la réforme économique', 'mot'
  UNION ALL SELECT 'an economic policy', 'une politique économique', 'mot'
  UNION ALL SELECT 'to be in crisis', 'être en crise', 'mot'
  UNION ALL SELECT 'an ailing economy', 'une économie mal en point', 'mot'
  UNION ALL SELECT 'economic troubles', 'des difficultés économiques', 'mot'
  UNION ALL SELECT 'economic stagnation / to stagnate', 'la stagnation économique / stagner', 'mot'
  UNION ALL SELECT 'stagflation / slumpflation', 'la stagflation (inflation + récession)', 'mot'
  UNION ALL SELECT 'deflation', 'la déflation', 'mot'
  UNION ALL SELECT '(double-dip) recession', 'la récession (à double creux)', 'mot'
  UNION ALL SELECT 'the inflation rate', 'le taux d’inflation', 'mot'
  UNION ALL SELECT 'the buying power / purchasing power', 'le pouvoir d’achat', 'mot'
  UNION ALL SELECT 'the living standard', 'le niveau de vie', 'mot'
  UNION ALL SELECT 'to weather a crisis', 'surmonter une crise', 'mot'
  UNION ALL SELECT '(the) economic recovery', 'la reprise économique', 'mot'
  UNION ALL SELECT 'an economic upturn', 'un redressement économique', 'mot'
  UNION ALL SELECT 'to revive / to restart / to kick-start / to stimulate / to reflate the economy', 'relancer l’économie', 'mot'
  UNION ALL SELECT 'reflationary measures', 'des mesures de relance', 'mot'
  UNION ALL SELECT 'a recovery plan / a stimulus package', 'un plan de relance', 'mot'
  UNION ALL SELECT 'to get the economy going again', 'faire redémarrer l’économie', 'mot'
  UNION ALL SELECT 'to boost the economy', 'donner du tonus à l’économie', 'mot'
  UNION ALL SELECT 'an upswing in economic growth', 'une embellie économique', 'mot'
  UNION ALL SELECT 'a turnaround in the market', 'un redressement du marché', 'mot'
  UNION ALL SELECT 'the budget deficit', 'le déficit budgétaire', 'mot'
  UNION ALL SELECT 'budget cuts', 'des restrictions budgétaires', 'mot'
  UNION ALL SELECT 'public spending cuts', 'la réduction des dépenses publiques', 'mot'
  UNION ALL SELECT 'consumer demand', 'la demande de consommation', 'mot'
  UNION ALL SELECT 'consumer confidence', 'la confiance des consommateurs', 'mot'
  UNION ALL SELECT 'to cut / to raise interest rates', 'baisser / augmenter les taux d’intérêt', 'mot'
  UNION ALL SELECT 'the GDP (the gross domestic product)', 'le PIB (le produit intérieur brut)', 'mot'
  UNION ALL SELECT 'austerity measures', 'des mesures d’austérité / la rigueur', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the world economy / the global economy' AS terme, 'The global economy has been going from boom to bust for several years.' AS phrase, 'L’économie mondiale a une évolution en dents de scie depuis plusieurs années.' AS traduction, 0 AS position
  UNION ALL SELECT '(double-dip) recession', 'A world recession cannot be ruled out but it’s not all doom and gloom.', 'On ne peut écarter la possibilité d’une récession mondiale, mais tout n’est pas noir.', 0
  UNION ALL SELECT '(double-dip) recession', 'The economy is entering a period of recession.', 'L’économie entre dans une période de récession.', 1
  UNION ALL SELECT '(the) economic recovery', 'Economic recovery has been sluggish so far.', 'La reprise économique a été timide jusqu’à maintenant.', 0
  UNION ALL SELECT '(the) economic recovery', 'He warned that economic recovery was neither balanced nor sustainable.', 'Il a prévenu que la reprise économique n’était ni équilibrée ni durable.', 1
  UNION ALL SELECT 'a recovery plan / a stimulus package', 'Thanks to the government’s recovery plan the economy is back on its feet again.', 'Grâce au plan de relance du gouvernement, l’économie s’est rétablie.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 57. La crise économique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La crise économique', 'Vocabulaire thématique n° 57 · L’économie', NULL, 157 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La crise économique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La crise économique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'a slowdown in the economy' AS terme, 'un ralentissement de l’économie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the economic downturn', 'le marasme économique', 'mot'
  UNION ALL SELECT 'an economic slump', 'une dépression', 'mot'
  UNION ALL SELECT 'a financial meltdown', 'un effondrement financier', 'mot'
  UNION ALL SELECT 'the credit crunch', 'la crise du crédit', 'mot'
  UNION ALL SELECT 'to squeeze credit', 'encadrer / resserrer le crédit', 'mot'
  UNION ALL SELECT 'the credit bubble', 'la bulle du crédit', 'mot'
  UNION ALL SELECT 'the housing bubble', 'la bulle immobilière', 'mot'
  UNION ALL SELECT 'to be in debt / to reduce one’s debt', 'être endetté / réduire sa dette', 'mot'
  UNION ALL SELECT 'to be heavily indebted', 'être surendetté', 'mot'
  UNION ALL SELECT 'to plummet / to plunge / to slump', 'plonger / s’effondrer (prix, ventes…)', 'mot'
  UNION ALL SELECT 'share prices collapsed / tumbled', 'le cours des actions a dégringolé', 'mot'
  UNION ALL SELECT 'car sales fell / dropped', 'les ventes de voitures ont baissé', 'mot'
  UNION ALL SELECT 'to furlough sb', 'mettre qn au chômage partiel', 'mot'
  UNION ALL SELECT 'the stock exchange / the stock market', 'la bourse', 'mot'
  UNION ALL SELECT 'the stock exchange is going up / down', 'la Bourse monte / baisse', 'mot'
  UNION ALL SELECT 'to fluctuate', 'fluctuer', 'mot'
  UNION ALL SELECT 'a stock market crash', 'un krach boursier', 'mot'
  UNION ALL SELECT 'a bull market / a bear market', 'un marché haussier / baissier', 'mot'
  UNION ALL SELECT 'investment / an investor', 'l’investissement / un investisseur', 'mot'
  UNION ALL SELECT 'speculation / a speculator', 'la spéculation / un spéculateur', 'mot'
  UNION ALL SELECT 'to speculate / to invest', 'spéculer / investir', 'mot'
  UNION ALL SELECT 'banking secrecy', 'le secret bancaire', 'mot'
  UNION ALL SELECT 'a tax haven', 'un paradis fiscal', 'mot'
  UNION ALL SELECT 'hedge funds', 'les fonds spéculatifs', 'mot'
  UNION ALL SELECT 'a shareholder / (US) a stockholder', 'un actionnaire', 'mot'
  UNION ALL SELECT 'a share / a bond', 'une action / une obligation', 'mot'
  UNION ALL SELECT 'an investment bank', 'une banque d’investissement', 'mot'
  UNION ALL SELECT 'small savers', 'les petits épargnants', 'mot'
  UNION ALL SELECT '(to take out) a mortgage', '(contracter) un prêt immobilier', 'mot'
  UNION ALL SELECT '(to repay) a loan', '(rembourser) un emprunt', 'mot'
  UNION ALL SELECT 'credit terms / credit facilities', 'des facilités de crédit', 'mot'
  UNION ALL SELECT 'collaborative consumption', 'la consommation collaborative', 'mot'
  UNION ALL SELECT 'insolvency / insolvent', 'l’insolvabilité / insolvable', 'mot'
  UNION ALL SELECT 'a (housing) foreclosure', 'une saisie (immobilière)', 'mot'
  UNION ALL SELECT 'to foreclose on a mortgage', 'saisir un bien hypothéqué', 'mot'
  UNION ALL SELECT 'to tighten one’s belt', 'se serrer la ceinture', 'mot'
  UNION ALL SELECT 'to be ruined overnight', 'être ruiné du jour au lendemain', 'mot'
  UNION ALL SELECT 'to be at the mercy of a credit-rating(s) agency', 'être à la merci d’une agence de notation', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a share / a bond' AS terme, 'The sharing economy —or the collaborative economy or the peer-to-peer economy as it is also called— really got going during the 2008 crisis.' AS phrase, 'L’économie de partage, aussi appelée économie collaborative ou économie de pair à pair, a vraiment décollé avec la crise de 2008.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 58. Le chômage
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le chômage', 'Vocabulaire thématique n° 58 · L’économie', NULL, 158 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le chômage' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le chômage' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'unemployment / joblessness' AS terme, 'le chômage' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the unemployment rate', 'le taux de chômage', 'mot'
  UNION ALL SELECT 'cyclical / structural unemployment', 'le chômage conjoncturel / structurel', 'mot'
  UNION ALL SELECT 'to reverse the unemployment trend', 'inverser la courbe du chômage', 'mot'
  UNION ALL SELECT 'unemployment figures / statistics', 'les chiffres du chômage', 'mot'
  UNION ALL SELECT 'unemployment rose / increased by…', 'le chômage a augmenté de…', 'mot'
  UNION ALL SELECT 'unemployment fell / dropped by…', 'le chômage a baissé de…', 'mot'
  UNION ALL SELECT 'a rise in / fall in unemployment', 'une hausse / une baisse du chômage', 'mot'
  UNION ALL SELECT 'to be unemployed / jobless / out of work / out of a job', 'être au chômage', 'mot'
  UNION ALL SELECT 'the unemployed / the jobless', 'les chômeurs', 'mot'
  UNION ALL SELECT 'an unemployed man / woman', 'un chômeur / une chômeuse', 'mot'
  UNION ALL SELECT 'the long-term unemployed', 'les chômeurs de longue durée', 'mot'
  UNION ALL SELECT 'youth unemployment', 'le chômage des jeunes', 'mot'
  UNION ALL SELECT 'the job market / the labour market', 'le marché de l’emploi / du travail', 'mot'
  UNION ALL SELECT 'a job seeker / a job hunter', 'un demandeur d’emploi', 'mot'
  UNION ALL SELECT 'to look for work / to look for a job', 'chercher du travail', 'mot'
  UNION ALL SELECT 'to apply for a job', 'postuler pour un emploi', 'mot'
  UNION ALL SELECT 'a job application', 'une demande d’emploi', 'mot'
  UNION ALL SELECT 'a job applicant', 'un postulant à un emploi', 'mot'
  UNION ALL SELECT 'a CV / (US) a résumé', 'un CV', 'mot'
  UNION ALL SELECT 'a redundancy / a layoff', 'un licenciement pour raison économique', 'mot'
  UNION ALL SELECT 'to be made redundant / to be laid off', 'être licencié pour raison économique', 'mot'
  UNION ALL SELECT 'to be fired / to be sacked', 'être mis à la porte / être viré', 'mot'
  UNION ALL SELECT 'job cuts', 'des suppressions d’emplois', 'mot'
  UNION ALL SELECT 'to cut jobs / to axe jobs / to shed jobs', 'supprimer des emplois', 'mot'
  UNION ALL SELECT 'cutback in staff / staff cutback', 'une compression de personnel', 'mot'
  UNION ALL SELECT 'to create jobs', 'créer des emplois', 'mot'
  UNION ALL SELECT 'a job creation scheme', 'un plan de création d’emplois', 'mot'
  UNION ALL SELECT 'to be in training / to do training', 'être en formation', 'mot'
  UNION ALL SELECT 'a placement', 'un stage (pour un étudiant)', 'mot'
  UNION ALL SELECT 'to be on probation', 'être à l’essai', 'mot'
  UNION ALL SELECT 'a trainee', 'un stagiaire', 'mot'
  UNION ALL SELECT 'the job centre', 'Pôle emploi', 'mot'
  UNION ALL SELECT 'a job interview', 'un entretien d’embauche', 'mot'
  UNION ALL SELECT 'work experience', 'l’expérience professionnelle', 'mot'
  UNION ALL SELECT 'to be on the dole / (US) on welfare', 'toucher les allocations-chômage', 'mot'
  UNION ALL SELECT 'severance pay / redundancy payment', 'les indemnités de licenciement', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'unemployment / joblessness' AS terme, 'Unemployment is one of the scourges of modern times and hits young and old people alike.' AS phrase, 'Le chômage est l’un des fléaux des temps modernes et touche aussi bien les jeunes que les personnes âgées.' AS traduction, 0 AS position
  UNION ALL SELECT 'unemployment / joblessness', 'The worst hit by unemployment are those who have no qualifications.', 'Les plus durement touchés par le chômage sont ceux qui n’ont pas de qualifications.', 1
  UNION ALL SELECT 'to be unemployed / jobless / out of work / out of a job', 'In some countries unemployed people have to take any job offered to them or they lose the benefit they are entitled to.', 'Dans certains pays, les chômeurs doivent accepter tout emploi qui leur est proposé, sinon ils perdent l’allocation à laquelle ils ont droit.', 0
  UNION ALL SELECT 'to be unemployed / jobless / out of work / out of a job', 'The longer the over-fifties remain unemployed, the more difficult they find it to re-enter the labour force.', 'Plus les seniors restent au chômage longtemps, plus ils ont du mal à se réinsérer dans la vie active.', 1
  UNION ALL SELECT 'to look for work / to look for a job', 'Some say that the lavish social benefits French unemployed people enjoy do not always encourage them to look for work.', 'Certains disent que les avantages sociaux considérables dont bénéficient les chômeurs français ne les incitent pas toujours à chercher du travail.', 0
  UNION ALL SELECT 'a placement', 'He has been sent out on placement for training.', 'Il a été envoyé en stage de formation.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 59. Le monde du travail
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le monde du travail', 'Vocabulaire thématique n° 59 · L’économie', NULL, 159 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le monde du travail' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le monde du travail' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'work / to be at work' AS terme, 'le travail / être au travail' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the workplace', 'le lieu de travail', 'mot'
  UNION ALL SELECT 'labour legislation / labour law(s)', 'le Code du travail', 'mot'
  UNION ALL SELECT 'employment / full employment', 'l’emploi / le plein-emploi', 'mot'
  UNION ALL SELECT 'the workforce / the labour force', 'la main-d’œuvre', 'mot'
  UNION ALL SELECT 'to work in shifts', 'faire les trois-huit', 'mot'
  UNION ALL SELECT 'a blue-collar worker', 'un travailleur manuel', 'mot'
  UNION ALL SELECT 'an unskilled worker', 'un ouvrier non qualifié / un OS', 'mot'
  UNION ALL SELECT 'a white-collar worker', 'un employé de bureau', 'mot'
  UNION ALL SELECT 'a temp', 'un intérimaire', 'mot'
  UNION ALL SELECT 'to be self-employed', 'travailler à son compte', 'mot'
  UNION ALL SELECT 'working conditions', 'les conditions de travail', 'mot'
  UNION ALL SELECT 'working hours', 'les horaires de travail', 'mot'
  UNION ALL SELECT 'a working day / (US) a work day', 'une journée de travail', 'mot'
  UNION ALL SELECT 'the 35-hour working week / (US) work week', 'la semaine de 35 heures', 'mot'
  UNION ALL SELECT 'the reduction in the working week', 'la réduction du temps de travail', 'mot'
  UNION ALL SELECT 'to work overtime / to do overtime', 'faire des heures supplémentaires', 'mot'
  UNION ALL SELECT 'absenteeism', 'l’absentéisme', 'mot'
  UNION ALL SELECT 'stress-related work', 'le stress (lié) au travail', 'mot'
  UNION ALL SELECT 'to take a career break', 'prendre une année sabbatique', 'mot'
  UNION ALL SELECT 'a part-time worker / a part timer', 'un travailleur à mi-temps', 'mot'
  UNION ALL SELECT 'the staff turnover', 'le renouvellement du personnel', 'mot'
  UNION ALL SELECT 'job security', 'la sécurité de l’emploi', 'mot'
  UNION ALL SELECT 'job insecurity', 'la précarité de l’emploi', 'mot'
  UNION ALL SELECT 'a stable job / an insecure job', 'un emploi stable / un emploi précaire', 'mot'
  UNION ALL SELECT 'job prospects', 'des perspectives d’emploi', 'mot'
  UNION ALL SELECT 'a career track', 'un plan de carrière', 'mot'
  UNION ALL SELECT 'job satisfaction', 'la satisfaction au travail', 'mot'
  UNION ALL SELECT 'a fixed-term contract', 'un CDD', 'mot'
  UNION ALL SELECT 'a(n) permanent / open-ended contract', 'un CDI', 'mot'
  UNION ALL SELECT 'on-the-job training', 'la formation sur le tas', 'mot'
  UNION ALL SELECT 'a civil servant / a state employee', 'un fonctionnaire', 'mot'
  UNION ALL SELECT 'a senior civil servant', 'un haut fonctionnaire', 'mot'
  UNION ALL SELECT 'the civil service', 'la fonction publique', 'mot'
  UNION ALL SELECT 'the public sector / the private sector', 'le secteur public / le secteur privé', 'mot'
  UNION ALL SELECT 'a low-paid job', 'un emploi peu rémunéré', 'mot'
  UNION ALL SELECT 'a highly-paid job', 'un emploi bien rémunéré', 'mot'
  UNION ALL SELECT 'a responsible job / a top job', 'un poste à responsabilités', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'employment / full employment' AS terme, 'Lifetime employment is now a thing of the past. Today the main priorities are adaptability, flexibility and creativity.' AS phrase, 'L’emploi à vie est à présent révolu. Aujourd’hui, les principales priorités sont l’adaptabilité, la flexibilité et la créativité.' AS traduction, 0 AS position
  UNION ALL SELECT 'an unskilled worker', 'Unskilled workers have more and more difficulty finding a job in a technologically-oriented society.', 'Les ouvriers non qualifiés ont de plus en plus de mal à trouver du travail dans une société où la technologie prime.', 0
  UNION ALL SELECT 'job security', 'Some young people seem to be much more willing than their parents to trade job security for promotion.', 'Certains jeunes semblent bien plus disposés que leurs parents à renoncer à la sécurité de l’emploi pour avoir de l’avancement.', 0
  UNION ALL SELECT 'a civil servant / a state employee', 'Asked what kind of job they would like to have later, a vast majority of young French people answered they wanted to be civil servants.', 'Quand on leur a demandé ce qu’ils aimeraient faire plus tard, une large majorité de jeunes Français a répondu qu’ils voulaient devenir fonctionnaires.', 0
  UNION ALL SELECT 'the public sector / the private sector', 'The clash of cultures between public and private sectors has preoccupied politicians and industrialists for a long time.', 'La différence de culture entre secteur public et secteur privé préoccupe les hommes politiques et les industriels depuis longtemps.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 60. La révolution du travail
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La révolution du travail', 'Vocabulaire thématique n° 60 · L’économie', NULL, 160 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La révolution du travail' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La révolution du travail' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'a growing trend' AS terme, 'une tendance croissante' AS traduction, 'mot' AS type
  UNION ALL SELECT 'teleworking / telecommuting', 'le télétravail', 'mot'
  UNION ALL SELECT 'remote working', 'le travail à distance', 'mot'
  UNION ALL SELECT 'to telework / to telecommute', 'télétravailler', 'mot'
  UNION ALL SELECT 'a teleworker / a telecommuter', 'un télétravailleur', 'mot'
  UNION ALL SELECT 'a remote worker', 'un travailleur à distance', 'mot'
  UNION ALL SELECT 'to work from home / from a coworking space', 'travailler depuis chez soi / depuis un espace de travail partagé', 'mot'
  UNION ALL SELECT 'a digital nomad', 'un nomade numérique (ou digital)', 'mot'
  UNION ALL SELECT 'to use digital tools', 'utiliser les outils numériques', 'mot'
  UNION ALL SELECT 'new ways of working (NWOW)', 'les nouveaux modes de travail', 'mot'
  UNION ALL SELECT 'agile working / smart working', 'le travail agile / le smart working', 'mot'
  UNION ALL SELECT 'well-being at work', 'le bien-être au travail', 'mot'
  UNION ALL SELECT 'an open plan office', 'un open space', 'mot'
  UNION ALL SELECT 'to jobshare', 'partager un poste avec qn d’autre', 'mot'
  UNION ALL SELECT 'desk sharing', 'le partage de bureaux', 'mot'
  UNION ALL SELECT 'not to be assigned a permanent desk', 'ne pas avoir de bureau attitré', 'mot'
  UNION ALL SELECT 'to work in a collective environment', 'travailler dans un environnement collectif', 'mot'
  UNION ALL SELECT 'not to work in a specific place', 'ne pas travailler dans un endroit spécifique', 'mot'
  UNION ALL SELECT 'to be fully remote', 'travailler toujours à distance', 'mot'
  UNION ALL SELECT 'to hold a meeting by videoconference', 'faire une réunion en visioconférence', 'mot'
  UNION ALL SELECT 'to replace face-to-face contact', 'remplacer le contact direct', 'mot'
  UNION ALL SELECT 'enterprise culture', 'la culture d’entreprise', 'mot'
  UNION ALL SELECT 'enterprise / entrepreneurship', 'l’esprit d’entreprise / l’entreprenariat', 'mot'
  UNION ALL SELECT 'entrepreneurial innovation', 'l’innovation entrepreneuriale', 'mot'
  UNION ALL SELECT 'an entrepreneur / to be enterprising', 'un entrepreneur / être entreprenant', 'mot'
  UNION ALL SELECT 'to do collaborative work', 'pratiquer le travail collaboratif', 'mot'
  UNION ALL SELECT 'to resort to crowdsourcing', 'avoir recours à la production participative', 'mot'
  UNION ALL SELECT 'gigging / gig work', 'le travail à la tâche / les petits boulots', 'mot'
  UNION ALL SELECT 'a gig worker', 'un travailleur de la ‘gig economy’', 'mot'
  UNION ALL SELECT 'to be paid piece-rate', 'être payé à la tâche', 'mot'
  UNION ALL SELECT 'to use apps', 'utiliser des applis', 'mot'
  UNION ALL SELECT 'to work on a zero-hour contract', 'travailler avec un contrat zéro heure', 'mot'
  UNION ALL SELECT 'to work freelance / a free lancer', 'travailler en free-lance / un freelance', 'mot'
  UNION ALL SELECT 'to have autonomy over one’s working pattern', 'gérer son activité en toute autonomie', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'teleworking / telecommuting' AS terme, 'According to a study, teleworking improves productivity, lowers stress and the risk of burn-out but you run the risk of feeling isolated.' AS phrase, 'Selon une étude, le télétravail améliore la productivité, diminue le stress et le risque de burn-out, mais vous courez le risque de vous sentir isolé.' AS traduction, 0 AS position
  UNION ALL SELECT 'a digital nomad', 'The world is the workplace of a digital nomad. There could be one billion of them travelling the world by 2035.', 'Le monde est le lieu de travail d’un nomade numérique. Ils pourraient être un milliard à parcourir le monde d’ici 2035.', 0
  UNION ALL SELECT 'a digital nomad', 'The lives of digital nomads are not all roses but they have to take the consequences of their choices.', 'La vie d’un nomade numérique n’est pas toujours rose, mais il faut qu’il assume ses choix.', 1
  UNION ALL SELECT 'new ways of working (NWOW)', 'Companies that adopt new ways of working are five times more likely to make higher profits than those that don’t.', 'Les entreprises qui adoptent de nouveaux modes de travail ont cinq fois plus de chances de faire plus de bénéfices que celles qui ne le font pas.', 0
  UNION ALL SELECT 'new ways of working (NWOW)', 'New ways of working conflict with the prevailing culture in many businesses and a serious shift in employers’ habits is needed.', 'Les nouveaux modes de travail se heurtent à la culture qui prévaut dans bien des entreprises et nécessitent une profonde évolution des habitudes du patronat.', 1
  UNION ALL SELECT 'a gig worker', 'More and more gig workers are prepared to exchange the security of a regular job for the flexibility of choosing when they want to work.', 'De plus en plus de travailleurs de la ‘gig economy’ sont prêts à troquer la sécurité d’un emploi régulier pour la souplesse de choisir quand ils veulent travailler.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 61. Le monde de l’entreprise
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le monde de l’entreprise', 'Vocabulaire thématique n° 61 · L’économie', NULL, 161 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le monde de l’entreprise' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le monde de l’entreprise' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'a company / a firm' AS terme, 'une entreprise / une société' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a multinational (company)', 'une (société) multinationale', 'mot'
  UNION ALL SELECT 'a state-owned company', 'une entreprise publique', 'mot'
  UNION ALL SELECT 'to privatize / to nationalize', 'privatiser / nationaliser', 'mot'
  UNION ALL SELECT 'a medium-sized business', 'une PME', 'mot'
  UNION ALL SELECT 'a small business', 'une petite entreprise', 'mot'
  UNION ALL SELECT 'to run a company', 'diriger une entreprise', 'mot'
  UNION ALL SELECT 'the chief executive officer / the CEO', 'le président-directeur général / le PDG', 'mot'
  UNION ALL SELECT 'to be on the payroll', 'être salarié d’une entreprise', 'mot'
  UNION ALL SELECT 'the staff', 'le personnel', 'mot'
  UNION ALL SELECT 'management and unions', 'la direction et les syndicats', 'mot'
  UNION ALL SELECT 'a senior executive / a top executive', 'un cadre supérieur', 'mot'
  UNION ALL SELECT 'a junior executive', 'un cadre moyen', 'mot'
  UNION ALL SELECT 'an employee / an employer', 'un employé / un patron', 'mot'
  UNION ALL SELECT 'a company director', 'un chef d’entreprise', 'mot'
  UNION ALL SELECT 'free enterprise', 'la libre entreprise', 'mot'
  UNION ALL SELECT 'to set up a company', 'créer une entreprise', 'mot'
  UNION ALL SELECT 'crowdfunding', 'le financement participatif', 'mot'
  UNION ALL SELECT 'the business world', 'le monde des affaires', 'mot'
  UNION ALL SELECT '(to make) an acquisition / to acquire', '(faire) une acquisition / acquérir', 'mot'
  UNION ALL SELECT 'a merger / to merge with', 'une fusion / fusionner avec', 'mot'
  UNION ALL SELECT 'to buy out a firm', 'racheter une entreprise', 'mot'
  UNION ALL SELECT 'to gobble up / to swallow up a firm', 'absorber une entreprise', 'mot'
  UNION ALL SELECT 'a takeover bid', 'une offre publique d’achat / une OPA', 'mot'
  UNION ALL SELECT 'a cost-effective / profitable company', 'une entreprise rentable', 'mot'
  UNION ALL SELECT 'to make a profit', 'faire des bénéfices', 'mot'
  UNION ALL SELECT 'to make a loss', 'enregistrer / subir une perte', 'mot'
  UNION ALL SELECT 'profit sharing', 'l’intéressement (aux résultats)', 'mot'
  UNION ALL SELECT 'competitiveness / competitive', 'la compétitivité / compétitif', 'mot'
  UNION ALL SELECT 'bankruptcy', 'la faillite', 'mot'
  UNION ALL SELECT 'to go bankrupt / to go broke / to go bust', 'faire faillite', 'mot'
  UNION ALL SELECT 'to be in the red / to be in the black', 'être en déficit / être créditeur', 'mot'
  UNION ALL SELECT 'to bail out a company', 'renflouer une entreprise', 'mot'
  UNION ALL SELECT 'to rescue a company', 'sauver une entreprise', 'mot'
  UNION ALL SELECT 'the restructuring of a company', 'la restructuration d’une entreprise', 'mot'
  UNION ALL SELECT 'to restructure / to revamp / to streamline a company', 'restructurer / réorganiser une entreprise', 'mot'
  UNION ALL SELECT 'to downsize (one’s workforce)', 'dégraisser ses effectifs', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a company / a firm' AS terme, 'Hundreds of small companies have been put into receivership since the beginning of the year.' AS phrase, 'Des centaines de petites entreprises ont été placées en redressement judiciaire depuis le début de l’année.' AS traduction, 0 AS position
  UNION ALL SELECT 'a merger / to merge with', 'Fuelled by fierce competition, merger mania appears unstoppable.', 'Alimentée par une concurrence féroce, la folie des fusions ne semble pas pouvoir être arrêtée.', 0
  UNION ALL SELECT 'competitiveness / competitive', 'State-of-the art technology has increased the company’s productivity and competitiveness.', 'La technologie de pointe a augmenté la productivité et la compétitivité de l’entreprise.', 0
  UNION ALL SELECT 'to restructure / to revamp / to streamline a company', 'The company was in the red and they had no alternative but to radically restructure it by trimming costs and downsizing staff.', 'L’entreprise était en déficit et ils n’ont pas eu d’autre choix que de la restructurer radicalement en réduisant les coûts et en dégraissant ses effectifs.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 62. Salaires et agitation sociale
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Salaires et agitation sociale', 'Vocabulaire thématique n° 62 · L’économie', NULL, 162 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Salaires et agitation sociale' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Salaires et agitation sociale' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'a wage earner' AS terme, 'un salarié' AS traduction, 'mot' AS type
  UNION ALL SELECT 'his wage packet / his pay packet', 'sa paie', 'mot'
  UNION ALL SELECT 'his wages / his salary', 'son salaire', 'mot'
  UNION ALL SELECT 'an hourly wage / a daily wage', 'un salaire horaire / journalier', 'mot'
  UNION ALL SELECT 'the minimum wage', 'le salaire minimum / le SMIC', 'mot'
  UNION ALL SELECT 'low wages / high wages', 'les bas salaires / les salaires élevés', 'mot'
  UNION ALL SELECT 'to earn a good wage / good wages', 'avoir un bon salaire', 'mot'
  UNION ALL SELECT 'to be / to get paid £400 a week', 'toucher 400 livres par semaine', 'mot'
  UNION ALL SELECT 'to be well paid / to be badly paid', 'être bien / être mal payé', 'mot'
  UNION ALL SELECT 'to be promoted / to get promotion', 'être promu', 'mot'
  UNION ALL SELECT 'his annual income', 'son revenu annuel', 'mot'
  UNION ALL SELECT 'income tax', 'l’impôt sur le revenu', 'mot'
  UNION ALL SELECT 'to be on a high income', 'avoir des revenus élevés', 'mot'
  UNION ALL SELECT 'low-income families', 'des familles à revenus modestes', 'mot'
  UNION ALL SELECT 'take-home pay', 'le salaire net', 'mot'
  UNION ALL SELECT 'net income', 'le revenu net (après impôts)', 'mot'
  UNION ALL SELECT 'gross income', 'le revenu brut', 'mot'
  UNION ALL SELECT 'fees', 'des honoraires', 'mot'
  UNION ALL SELECT 'a source of income / of livelihood', 'une source de revenu', 'mot'
  UNION ALL SELECT 'a wage policy', 'une politique des salaires', 'mot'
  UNION ALL SELECT 'a wage claim', 'une revendication salariale', 'mot'
  UNION ALL SELECT 'a wage rise / a pay rise / (US) a pay hike', 'une augmentation de salaire', 'mot'
  UNION ALL SELECT 'wages increased by / rose by…', 'les salaires ont augmenté de…', 'mot'
  UNION ALL SELECT 'they increased / raised wages by…', 'ils ont augmenté les salaires de…', 'mot'
  UNION ALL SELECT 'a wage freeze', 'un blocage des salaires', 'mot'
  UNION ALL SELECT 'to freeze wages', 'geler les salaires', 'mot'
  UNION ALL SELECT 'pay negotiations', 'des négociations salariales', 'mot'
  UNION ALL SELECT 'a wage agreement', 'un accord salarial', 'mot'
  UNION ALL SELECT 'to settle / to resolve a pay dispute', 'résoudre un conflit salarial', 'mot'
  UNION ALL SELECT 'a social conflict / an industrial dispute', 'un conflit social', 'mot'
  UNION ALL SELECT 'a trade union / a workers’ union', 'un syndicat', 'mot'
  UNION ALL SELECT 'a union member', 'un syndiqué', 'mot'
  UNION ALL SELECT 'to join a union', 'se syndiquer', 'mot'
  UNION ALL SELECT 'a union / staff representative', 'un délégué syndical / du personnel', 'mot'
  UNION ALL SELECT 'a work stoppage / a strike', 'un arrêt de travail / une grève', 'mot'
  UNION ALL SELECT 'a protest movement', 'un mouvement de protestation', 'mot'
  UNION ALL SELECT 'to be / to go on strike', 'être / se mettre en grève', 'mot'
  UNION ALL SELECT 'a demonstration / a demo', 'une manifestation / une manif', 'mot'
  UNION ALL SELECT 'to demonstrate / a demonstrator', 'manifester / un manifestant', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'his wages / his salary' AS terme, 'When it comes to choosing a job, salaries rank first in order of importance. What matters most is to bring home the bacon.' AS phrase, 'Quand il s’agit de choisir un emploi, le premier critère est le salaire. Ce qui importe le plus, c’est de faire bouillir la marmite.' AS traduction, 0 AS position
  UNION ALL SELECT 'his wages / his salary', 'Unions argue that salaries are not keeping pace with the rise in the cost of living and they have decided to stage a protest march.', 'Les syndicats soutiennent que les salaires ne suivent pas l’augmentation du coût de la vie et ils ont décidé d’organiser une marche de protestation.', 1
  UNION ALL SELECT 'the minimum wage', 'Many countries set minimum wages with the intention of protecting the living standards of workers in low-paid jobs.', 'De nombreux pays ont instauré des salaires minimums afin de protéger le niveau de vie des travailleurs qui ont des emplois peu rémunérés.', 0
  UNION ALL SELECT 'low wages / high wages', 'He used to put in 12-hour days and to have very high wages. He is now his own boss and is much happier although he doesn’t earn as much.', 'Il travaillait 12 heures par jour et avait un salaire très élevé. Il est maintenant à son compte et est beaucoup plus heureux bien qu’il ne gagne pas autant.', 0
  UNION ALL SELECT 'a wage rise / a pay rise / (US) a pay hike', 'It is better to offer a pay rise than be in for a long strike.', 'Mieux vaut proposer une augmentation de salaire que de risquer une grève dure.', 0
  UNION ALL SELECT 'a wage rise / a pay rise / (US) a pay hike', 'Workers find it more and more difficult to accept the huge salaries paid to CEOs, especially when they are denied a wage rise.', 'Les travailleurs ont de plus en plus de mal à accepter les salaires astronomiques des PDG, surtout quand on leur refuse une augmentation de salaire.', 1
  UNION ALL SELECT 'a union / staff representative', 'The EU cannot hope to compete with low-wage countries as long as its unions continue to hold such sway in companies.', 'L’Union européenne ne peut pas espérer rivaliser avec les pays où les salaires sont bas tant que ses syndicats continueront à avoir un tel pouvoir dans les entreprises.', 0
  UNION ALL SELECT 'a union / staff representative', 'French unions may have lost influence but they can still bring the country to a standstill in the name of social justice.', 'Même si les syndicats français ont perdu de leur influence, ils restent néanmoins capables de paralyser le pays au nom de la justice sociale.', 1
  UNION ALL SELECT 'a work stoppage / a strike', 'They are opposed to merit pay and have called a strike.', 'Ils sont opposés au salaire au mérite et ils ont lancé un mot d’ordre de grève.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 63. La protection sociale
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La protection sociale', 'Vocabulaire thématique n° 63 · L’économie', NULL, 163 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La protection sociale' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La protection sociale' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'the welfare state / the nanny state' AS terme, 'l’État providence / l’État nounou' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a safety net', 'un filet de protection (sociale)', 'mot'
  UNION ALL SELECT 'National Insurance', 'la Sécurité sociale (RU))', 'mot'
  UNION ALL SELECT 'the National Health Service / the NHS', 'la Sécurité sociale (au RU : branche assurance maladie)', 'mot'
  UNION ALL SELECT 'the “Sécurité Sociale”', 'la Sécurité sociale (France)', 'mot'
  UNION ALL SELECT 'Social Security', 'la Sécurité sociale (US)', 'mot'
  UNION ALL SELECT 'social security / (US) welfare', 'les prestations sociales', 'mot'
  UNION ALL SELECT 'sb on social security / (US) on welfare', 'qn qui bénéficie de l’aide sociale', 'mot'
  UNION ALL SELECT 'minimum social benefits', 'les minima sociaux (en France)', 'mot'
  UNION ALL SELECT 'income support', 'le RSA (en France)', 'mot'
  UNION ALL SELECT 'Universal Credit', 'l’aide aux personnes à revenu modeste (RU)', 'mot'
  UNION ALL SELECT 'employee benefits / fringe benefits', 'les avantages sociaux', 'mot'
  UNION ALL SELECT 'the minimum old-age pension', 'le minimum vieillesse', 'mot'
  UNION ALL SELECT 'the entitlement to benefit', 'le droit à l’aide sociale', 'mot'
  UNION ALL SELECT 'a claimant / a recipient', 'un ayant droit / un bénéficiaire', 'mot'
  UNION ALL SELECT 'the social services', 'les services d’aide sociale', 'mot'
  UNION ALL SELECT 'social work', 'l’assistance sociale', 'mot'
  UNION ALL SELECT 'a social worker', 'un(e) assistant(e) social(e)', 'mot'
  UNION ALL SELECT 'health care', 'la santé publique', 'mot'
  UNION ALL SELECT 'the public health system', 'le système de santé publique', 'mot'
  UNION ALL SELECT 'universal health coverage', 'la CMU', 'mot'
  UNION ALL SELECT 'universal basic income / UBI', 'le revenu universel', 'mot'
  UNION ALL SELECT 'to be entitled to a health insurance', 'avoir droit à une couverture maladie', 'mot'
  UNION ALL SELECT 'to get free medical care', 'être soigné gratuitement', 'mot'
  UNION ALL SELECT 'sickness benefit', 'les prestations maladie', 'mot'
  UNION ALL SELECT 'to take out a private health insurance', 'prendre une mutuelle', 'mot'
  UNION ALL SELECT 'to take out an insurance', 's’assurer / prendre une assurance', 'mot'
  UNION ALL SELECT 'an old age insurance', 'une assurance vieillesse', 'mot'
  UNION ALL SELECT 'an unemployment insurance', 'une assurance chômage', 'mot'
  UNION ALL SELECT 'compensation for injuries at work', 'une indemnité d’accident du travail', 'mot'
  UNION ALL SELECT 'child benefit / family allowances', 'les allocations familiales', 'mot'
  UNION ALL SELECT 'means-tested benefits', 'des prestations modulées en fonction des revenus', 'mot'
  UNION ALL SELECT 'a single parent’s allowance', 'une allocation de parent isolé', 'mot'
  UNION ALL SELECT 'housing benefit', 'l’allocation logement / les APL', 'mot'
  UNION ALL SELECT 'Jobseeker’s Allowance (JSA)', 'l’allocation d’aide au retour à l’emploi (l’ARE)', 'mot'
  UNION ALL SELECT 'to be on furlough', 'être en chômage partiel', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a safety net' AS terme, 'Europe has an extensive, expensive social safety net designed to feed and protect the most vulnerable sections of the population.' AS phrase, 'L’Europe a un filet de protection sociale étendu mais coûteux, qui est conçu pour nourrir et protéger les couches les plus vulnérables de la population.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 64. La retraite
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La retraite', 'Vocabulaire thématique n° 64 · L’économie', NULL, 164 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La retraite' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La retraite' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'to retire' AS terme, 'partir en retraite' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be retired', 'être en retraite', 'mot'
  UNION ALL SELECT 'a retired teacher', 'un professeur en retraite', 'mot'
  UNION ALL SELECT 'a retiree / a pensioner / an old age pensioner / an OAP', 'un retraité', 'mot'
  UNION ALL SELECT '(to approach) retirement age', '(approcher de) l’âge de la retraite', 'mot'
  UNION ALL SELECT 'to be of pensionable age', 'avoir l’âge de la retraite', 'mot'
  UNION ALL SELECT 'to be pensioned off / to be put out to grass', 'être mis à la retraite', 'mot'
  UNION ALL SELECT 'early retirement', 'la préretraite / la retraite anticipée', 'mot'
  UNION ALL SELECT 'to take early retirement', 'partir en préretraite', 'mot'
  UNION ALL SELECT 'to be semi-retired', 'être en semi-retraite', 'mot'
  UNION ALL SELECT 'a (retirement) pension', 'une pension / une retraite', 'mot'
  UNION ALL SELECT 'to draw / to get / to receive one’s pension', 'toucher sa retraite', 'mot'
  UNION ALL SELECT 'to pay money into a pension', 'cotiser pour sa retraite', 'mot'
  UNION ALL SELECT 'to take out a pension', 'souscrire un plan de retraite', 'mot'
  UNION ALL SELECT 'to take out an extra pension', 'prendre une retraite complémentaire', 'mot'
  UNION ALL SELECT 'to qualify for a full pension', 'bénéficier d’une retraite à taux plein', 'mot'
  UNION ALL SELECT 'a pension plan / scheme / system', 'un système de retraite', 'mot'
  UNION ALL SELECT 'a state pension / (US) a public pension', 'une retraite versée par l’État', 'mot'
  UNION ALL SELECT 'the pay-as-you-go pension system', 'la retraite par répartition', 'mot'
  UNION ALL SELECT 'pension funds', 'la retraite par capitalisation / les fonds de pension', 'mot'
  UNION ALL SELECT 'the cost of retirement', 'le coût de la retraite', 'mot'
  UNION ALL SELECT 'the population is ageing', 'la population vieillit', 'mot'
  UNION ALL SELECT 'the ratio of active workers to retirees', 'le ratio cotisants-retraités', 'mot'
  UNION ALL SELECT 'to redress the imbalance', 'rétablir l’équilibre', 'mot'
  UNION ALL SELECT 'to take unpopular measures', 'prendre des mesures impopulaires', 'mot'
  UNION ALL SELECT 'to postpone retirement age', 'reculer l’âge de la retraite', 'mot'
  UNION ALL SELECT 'to increase contributions', 'augmenter les cotisations', 'mot'
  UNION ALL SELECT 'to reduce pensions', 'diminuer les pensions', 'mot'
  UNION ALL SELECT 'to work up to 65', 'travailler jusqu’à 65 ans', 'mot'
  UNION ALL SELECT 'to save for one’s retirement', 'se constituer une épargne-retraite', 'mot'
  UNION ALL SELECT 'a generational contract', 'un contrat intergénérationnel', 'mot'
  UNION ALL SELECT 'generational solidarity', 'la solidarité entre générations', 'mot'
  UNION ALL SELECT 'to finance / to fund the retirement of their elders', 'financer la retraite de leurs aînés', 'mot'
  UNION ALL SELECT 'to ignite an age war', 'déclencher une guerre des générations', 'mot'
  UNION ALL SELECT 'to be a burden on', 'être un fardeau pour', 'mot'
  UNION ALL SELECT 'to cost the nation a fortune', 'coûter une fortune à la nation', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to retire' AS terme, 'In the coming years people will have to work longer and to dig deeper into their pockets to fund retirees’ pensions.' AS phrase, 'Dans les années à venir, les gens devront travailler plus longtemps et mettre davantage la main à la poche pour financer les retraites.' AS traduction, 0 AS position
  UNION ALL SELECT 'to be retired', 'He retired as soon as he could so as to enjoy life to the full while he was still physically fit.', 'Il est parti en retraite dès qu’il a pu afin de profiter pleinement de la vie tant qu’il était encore en bonne forme physique.', 0
  UNION ALL SELECT 'to be retired', 'Being retired is marvellous as long as you have the means to enjoy it.', 'Être en retraite, c’est merveilleux du moment que vous avez les moyens pour en profiter.', 1
  UNION ALL SELECT 'a retiree / a pensioner / an old age pensioner / an OAP', 'Many people dream of retirement and are completely at a loss as soon as they stop work.', 'Beaucoup de gens rêvent de la retraite et sont complètement perdus dès qu’ils arrêtent de travailler.', 0
  UNION ALL SELECT 'a retiree / a pensioner / an old age pensioner / an OAP', 'Europe’s pensioners never had it so good for decades but due to ageing populations, the time has come to face reality.', 'Les retraités européens ne l’ont jamais eu aussi belle pendant des décennies, mais il faut maintenant voir la réalité en face en raison du vieillissement des populations.', 1
  UNION ALL SELECT '(to approach) retirement age', 'Some governments propose the mandatory retirement age be raised from 60 to 65, even 67. The issue is political dynamite.', 'Certains gouvernements proposent de faire passer l’âge obligatoire de la retraite de 60 à 65 ans, voire 67. Ce sujet est de la dynamite politique.', 0
  UNION ALL SELECT 'a (retirement) pension', 'The pension time bomb is ticking away.', 'La bombe à retardement des retraites ne va pas tarder à exploser.', 0
  UNION ALL SELECT 'a (retirement) pension', 'Pension systems are in danger of collapsing because of a sharp increase in life expectancy and a falling birth rate.', 'Les systèmes de retraite menacent de s’écrouler en raison d’une nette augmentation de l’espérance de vie et d’une baisse de la natalité.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 65. L’économie souterraine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’économie souterraine', 'Vocabulaire thématique n° 65 · L’économie', NULL, 165 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’économie souterraine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’économie souterraine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'the black economy' AS terme, 'l’économie parallèle' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the black market', 'le marché noir', 'mot'
  UNION ALL SELECT 'black market cigarettes / contraband cigarettes', 'des cigarettes de contrebande', 'mot'
  UNION ALL SELECT 'fake drugs', 'des faux médicaments', 'mot'
  UNION ALL SELECT 'smuggling / a smuggler', 'la contrebande / un contrebandier', 'mot'
  UNION ALL SELECT 'counterfeiting / a counterfeit', 'la contrefaçon / une contrefaçon', 'mot'
  UNION ALL SELECT 'a black marketeer', 'un vendeur au marché noir', 'mot'
  UNION ALL SELECT 'black money', 'l’argent du marché noir', 'mot'
  UNION ALL SELECT 'barter', 'le troc', 'mot'
  UNION ALL SELECT 'illegal work / moonlighting', 'le travail au noir', 'mot'
  UNION ALL SELECT 'to work illegally / to do illegal work / to moonlight', 'travailler au noir', 'mot'
  UNION ALL SELECT 'an illegal worker / a moonlighter', 'un travailleur au noir', 'mot'
  UNION ALL SELECT 'to make a bit of money on the side', 'se faire un peu d’argent à côté', 'mot'
  UNION ALL SELECT 'to do extra odd jobs', 'faire des petits boulots en plus', 'mot'
  UNION ALL SELECT 'to hold two jobs', 'avoir deux emplois', 'mot'
  UNION ALL SELECT 'to do private home repairs', 'faire des réparations chez les particuliers', 'mot'
  UNION ALL SELECT 'to do car repair', 'faire des réparations automobiles', 'mot'
  UNION ALL SELECT 'to do private hairdressing', 'coiffer à domicile', 'mot'
  UNION ALL SELECT 'to do private housecleaning', 'faire du ménage chez les particuliers', 'mot'
  UNION ALL SELECT 'to earn extra money', 'avoir des à-côtés', 'mot'
  UNION ALL SELECT 'to supplement one’s income', 'arrondir ses fins de mois', 'mot'
  UNION ALL SELECT 'taxable income', 'le revenu imposable', 'mot'
  UNION ALL SELECT 'untaxed income', 'des revenus exemptés d’impôts', 'mot'
  UNION ALL SELECT 'not to declare what you earn', 'ne pas déclarer ses gains', 'mot'
  UNION ALL SELECT 'not to pay tax', 'ne pas payer d’impôts', 'mot'
  UNION ALL SELECT 'to evade tax / to beat the taxman', 'frauder le fisc', 'mot'
  UNION ALL SELECT 'tax evasion / tax fraud', 'l’évasion fiscale / la fraude fiscale', 'mot'
  UNION ALL SELECT 'to cheat', 'tricher', 'mot'
  UNION ALL SELECT 'a tax evader / a tax dodger', 'un fraudeur du fisc', 'mot'
  UNION ALL SELECT 'not to pay VAT', 'ne pas payer la TVA', 'mot'
  UNION ALL SELECT 'to curb the black economy', 'réduire l’économie parallèle', 'mot'
  UNION ALL SELECT 'to crack down on the underground economy', 'sévir contre l’économie souterraine', 'mot'
  UNION ALL SELECT 'a loss of tax revenues', 'une perte de recettes fiscales', 'mot'
  UNION ALL SELECT 'to be convicted on fraud charges', 'être condamné pour fraude fiscale', 'mot'
  UNION ALL SELECT 'to rat on a moonlighter', 'dénoncer un travailleur au noir', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the black economy' AS terme, 'In Italy, the black economy accounts for perhaps 25 per cent of the country’s GNP.' AS phrase, 'En Italie, l’économie parallèle représente peut-être 25 % du PNB du pays.' AS traduction, 0 AS position
  UNION ALL SELECT 'the black economy', 'Without the black economy there would be many more unemployed people.', 'Sans l’économie parallèle, il y aurait beaucoup plus de chômeurs.', 1
  UNION ALL SELECT 'the black market', 'There is a thriving black market in most countries.', 'Le marché noir est florissant dans la plupart des pays.', 0
  UNION ALL SELECT 'illegal work / moonlighting', 'Moonlighting has become something of a national pastime in many countries.', 'Le travail au noir est devenu une sorte de passe-temps national dans beaucoup de pays.', 0
  UNION ALL SELECT 'illegal work / moonlighting', 'French tax inspectors have decided to crack down on illegal work in the building and public works sector and in the catering trade.', 'En France, les inspecteurs des impôts ont décidé d’effectuer des opérations coup de poing contre le travail au noir dans les secteurs du BTP et de la restauration.', 1
  UNION ALL SELECT 'to work illegally / to do illegal work / to moonlight', 'The rich try to evade taxation and the poor turn to moonlighting. That’s the way of the world.', 'Les riches essaient d’échapper au fisc et les pauvres se tournent vers le travail au noir. Ainsi va le monde.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 66. Une société fondée sur l’argent
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Une société fondée sur l’argent', 'Vocabulaire thématique n° 66 · L’économie', NULL, 166 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Une société fondée sur l’argent' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Une société fondée sur l’argent' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'Mammon' AS terme, 'le dieu Argent' AS traduction, 'mot' AS type
  UNION ALL SELECT 'money talks', 'l’argent est roi', 'mot'
  UNION ALL SELECT 'to only think in terms of money', 'ne penser qu’à l’argent', 'mot'
  UNION ALL SELECT 'money makes money', 'l’argent appelle l’argent', 'mot'
  UNION ALL SELECT 'money / cash', 'l’argent', 'mot'
  UNION ALL SELECT 'dough / dosh / wonga / the readies', 'le fric / le pognon / le flouze / la thune', 'mot'
  UNION ALL SELECT 'wealth / wealth tax', 'la richesse / l’impôt sur la fortune', 'mot'
  UNION ALL SELECT 'rich / wealthy / well off / well-to-do', 'riche / aisé / nanti / fortuné', 'mot'
  UNION ALL SELECT 'the affluent society', 'la société d’abondance', 'mot'
  UNION ALL SELECT 'to earn / to make money', 'gagner / faire de l’argent', 'mot'
  UNION ALL SELECT 'to earn good money', 'bien gagner sa vie', 'mot'
  UNION ALL SELECT 'to make loads of / pots of money', 'gagner beaucoup d’argent', 'mot'
  UNION ALL SELECT 'a millionaire / a billionaire', 'un millionnaire / un milliardaire', 'mot'
  UNION ALL SELECT 'the fat cats', 'les gros richards', 'mot'
  UNION ALL SELECT 'to be rolling in money / rolling in it', 'rouler sur l’or / être plein aux as', 'mot'
  UNION ALL SELECT 'to spend money', 'dépenser de l’argent', 'mot'
  UNION ALL SELECT 'to waste / to squander money', 'gaspiller de l’argent', 'mot'
  UNION ALL SELECT 'to throw one’s money away', 'dilapider son argent', 'mot'
  UNION ALL SELECT 'to throw one’s money down the drain', 'jeter son argent par les fenêtres', 'mot'
  UNION ALL SELECT 'to have money to burn', 'avoir de l’argent à gaspiller', 'mot'
  UNION ALL SELECT 'to throw good money after bad', 'gaspiller inutilement de l’argent', 'mot'
  UNION ALL SELECT 'a spendthrift', 'un panier percé', 'mot'
  UNION ALL SELECT 'to be extravagant', 'être dépensier', 'mot'
  UNION ALL SELECT 'he spends money like water', 'il n’arrête pas de dépenser de l’argent', 'mot'
  UNION ALL SELECT 'he’s not made of money', 'il n’est pas riche comme Crésus', 'mot'
  UNION ALL SELECT 'a thrifty / an economical person', 'une personne économe', 'mot'
  UNION ALL SELECT 'to save money / to put money by', 'économiser de l’argent', 'mot'
  UNION ALL SELECT 'to pay (in) cash', 'payer en liquide', 'mot'
  UNION ALL SELECT 'to pay by cheque / (US) by check', 'payer par chèque', 'mot'
  UNION ALL SELECT 'to buy on credit / on HP', 'acheter à crédit', 'mot'
  UNION ALL SELECT 'to pay by monthly instalments', 'payer par mensualités', 'mot'
  UNION ALL SELECT 'a credit card', 'une carte de crédit', 'mot'
  UNION ALL SELECT 'a cheque book / (US) a check book', 'un carnet de chèques', 'mot'
  UNION ALL SELECT 'contactless payment', 'le paiement sans contact', 'mot'
  UNION ALL SELECT 'to borrow money (from)', 'emprunter de l’argent (à)', 'mot'
  UNION ALL SELECT 'to lend sb money', 'prêter de l’argent à qn', 'mot'
  UNION ALL SELECT 'to owe sb money', 'devoir de l’argent à qn', 'mot'
  UNION ALL SELECT 'to be (heavily) in debt', 'être (très) endetté', 'mot'
  UNION ALL SELECT 'to run up huge debts', 'être surendetté', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'money / cash' AS terme, 'Money is the sinews of war.' AS phrase, 'L’argent est le nerf de la guerre.' AS traduction, 0 AS position
  UNION ALL SELECT 'money / cash', 'The only thing people are interested in is making more money.', 'La seule chose qui intéresse les gens, c’est de gagner plus d’argent.', 1
  UNION ALL SELECT 'a spendthrift', 'Credit cards help to create a spendthrift attitude in many people and some never manage to escape the credit trap.', 'Les cartes de crédit contribuent à rendre de nombreuses personnes dépensières et certains ne parviennent jamais à éviter le piège du crédit.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 67. La publicité
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La publicité', 'Vocabulaire thématique n° 67 · L’économie', NULL, 167 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La publicité' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La publicité' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'an advertisement / an advert' AS terme, 'une publicité / une annonce' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an ad', 'une pub', 'mot'
  UNION ALL SELECT 'a newspaper / television / radio advertisement', 'une publicité dans un journal / à la télévision / à la radio', 'mot'
  UNION ALL SELECT 'a commercial', 'un spot publicitaire (TV ou radio)', 'mot'
  UNION ALL SELECT 'a commercial break', 'une page de pub (TV ou radio)', 'mot'
  UNION ALL SELECT 'to be bombarded with commercials', 'être bombardé de spots publicitaires', 'mot'
  UNION ALL SELECT 'a poster', 'une affiche', 'mot'
  UNION ALL SELECT 'a hoarding / (US) a billboard', 'un panneau publicitaire', 'mot'
  UNION ALL SELECT 'a flyer / a flier', 'un prospectus', 'mot'
  UNION ALL SELECT 'junk mail', 'le courrier publicitaire', 'mot'
  UNION ALL SELECT 'to put / to place an advertisement in a newspaper', 'mettre une annonce dans un journal', 'mot'
  UNION ALL SELECT 'an insert', 'un encart publicitaire', 'mot'
  UNION ALL SELECT 'a job ad(vertisement)', 'une offre d’emploi', 'mot'
  UNION ALL SELECT 'situations vacant', '« offres d’emploi » (la rubrique)', 'mot'
  UNION ALL SELECT 'situations wanted', '« demandes d’emploi » (la rubrique)', 'mot'
  UNION ALL SELECT 'the small ads / the classified ads', 'les petites annonces', 'mot'
  UNION ALL SELECT 'the lonely hearts ads', 'la rubrique rencontres', 'mot'
  UNION ALL SELECT 'the agony column', 'le courrier du cœur (la rubrique)', 'mot'
  UNION ALL SELECT 'an advertising campaign', 'une campagne publicitaire', 'mot'
  UNION ALL SELECT 'an advertising blitz', 'un matraquage publicitaire', 'mot'
  UNION ALL SELECT 'an advertising strategy', 'une stratégie publicitaire', 'mot'
  UNION ALL SELECT 'an advertising slogan', 'un slogan publicitaire', 'mot'
  UNION ALL SELECT 'a catchphrase', 'un slogan', 'mot'
  UNION ALL SELECT 'a catchy slogan', 'un slogan accrocheur', 'mot'
  UNION ALL SELECT 'misleading / deceptive advertising', 'la publicité mensongère', 'mot'
  UNION ALL SELECT 'consumer protection', 'la protection du consommateur', 'mot'
  UNION ALL SELECT 'an advertiser / an adman', 'un annonceur / un publicitaire', 'mot'
  UNION ALL SELECT 'to advertise a product', 'faire de la publicité pour un produit', 'mot'
  UNION ALL SELECT 'to inform people about a product', 'informer les gens sur un produit', 'mot'
  UNION ALL SELECT 'to influence the consumer', 'influencer le consommateur', 'mot'
  UNION ALL SELECT 'to encourage consumers to buy', 'inciter les consommateurs à acheter', 'mot'
  UNION ALL SELECT 'to brainwash people into buying', 'convaincre les gens d’acheter à force de leur bourrer le crâne', 'mot'
  UNION ALL SELECT 'to foster waste', 'favoriser le gaspillage', 'mot'
  UNION ALL SELECT 'the content of a message', 'le contenu d’un message', 'mot'
  UNION ALL SELECT 'to convey a message', 'transmettre un message', 'mot'
  UNION ALL SELECT 'a sponsor / sponsorship', 'un sponsor / le parrainage', 'mot'
  UNION ALL SELECT 'to sponsor a sporting event', 'parrainer un événement sportif', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'an advertisement / an advert' AS terme, 'It’s absolutely unbearable when they cut the film on TV to advertise a brand of toothpaste for the umpteenth time.' AS phrase, 'C’est absolument insupportable quand ils interrompent le film à la télévision pour faire la publicité d’une marque de dentifrice pour la énième fois.' AS traduction, 0 AS position
  UNION ALL SELECT 'an advertisement / an advert', 'Many adverts are designed to target young people.', 'De nombreuses publicités sont conçues pour cibler les jeunes.', 1
  UNION ALL SELECT 'a commercial', 'Each US child watches 30,000 TV commercials a year. No wonder companies invest millions of dollars to win them over.', 'Chaque jeune Américain regarde 30 000 publicités par an à la télévision. Pas étonnant que les entreprises investissent des millions de dollars pour les convaincre.', 0
  UNION ALL SELECT 'an advertiser / an adman', 'The advertiser looks for things such as sea, sex and sun that move people and uses them to move goods.', 'L’annonceur cherche des choses telles que la mer, le sexe et le soleil qui touchent les gens et il s’en sert pour faire passer des produits.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 68. Le commerce mondial
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le commerce mondial', 'Vocabulaire thématique n° 68 · L’économie', NULL, 168 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le commerce mondial' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le commerce mondial' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'trade' AS terme, 'les échanges commerciaux' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to trade with (a country)', 'commercer avec (un pays)', 'mot'
  UNION ALL SELECT 'to trade in coffee, etc.', 'faire le commerce du café / etc.', 'mot'
  UNION ALL SELECT 'the arms trade / the coffee trade', 'le commerce des armes / du café', 'mot'
  UNION ALL SELECT 'a trader', 'un négociant', 'mot'
  UNION ALL SELECT 'a trading partner', 'un partenaire commercial', 'mot'
  UNION ALL SELECT 'the WTO / the OECD / the IMF', 'l’OMC / l’OCDE / le FMI', 'mot'
  UNION ALL SELECT 'international trade agreements', 'les accords commerciaux internationaux', 'mot'
  UNION ALL SELECT 'home trade / foreign trade', 'le commerce intérieur / extérieur', 'mot'
  UNION ALL SELECT 'wholesale trade / retail trade', 'le commerce de gros / de détail', 'mot'
  UNION ALL SELECT 'the trade balance', 'la balance commerciale', 'mot'
  UNION ALL SELECT 'the balance of payments', 'la balance des paiements', 'mot'
  UNION ALL SELECT 'the trade deficit', 'le déficit commercial', 'mot'
  UNION ALL SELECT 'a trade surplus', 'un excédent commercial', 'mot'
  UNION ALL SELECT 'to export (to France)', 'exporter (en France)', 'mot'
  UNION ALL SELECT 'a wine-exporting country', 'un pays exportateur de vin', 'mot'
  UNION ALL SELECT 'an exporter / an importer', 'un exportateur / un importateur', 'mot'
  UNION ALL SELECT 'to import (from France)', 'importer (de France)', 'mot'
  UNION ALL SELECT 'a meat-importing country', 'un pays importateur de viande', 'mot'
  UNION ALL SELECT 'an export / an import', 'une exportation / une importation', 'mot'
  UNION ALL SELECT 'raw materials', 'les matières premières', 'mot'
  UNION ALL SELECT 'trade relations', 'les relations commerciales', 'mot'
  UNION ALL SELECT 'a niche in the market', 'un créneau sur le marché', 'mot'
  UNION ALL SELECT 'to target new markets', 'cibler de nouveaux marchés', 'mot'
  UNION ALL SELECT 'protectionism / liberalism', 'le protectionnisme / le libéralisme', 'mot'
  UNION ALL SELECT 'a protectionist policy', 'une politique protectionniste', 'mot'
  UNION ALL SELECT 'a protectionist backlash', 'une réaction protectionniste', 'mot'
  UNION ALL SELECT 'free trade', 'le libre-échange', 'mot'
  UNION ALL SELECT 'a free-trade zone / agreement', 'un(e) zone / accord de libre-échange', 'mot'
  UNION ALL SELECT 'customs duties', 'les droits de douane', 'mot'
  UNION ALL SELECT 'a customs officer', 'un douanier', 'mot'
  UNION ALL SELECT 'the trade war', 'la guerre commerciale', 'mot'
  UNION ALL SELECT '(to erect) tariff walls', '(ériger) des barrières douanières', 'mot'
  UNION ALL SELECT 'to remove trade barriers', 'supprimer les barrières douanières', 'mot'
  UNION ALL SELECT 'export quotas', 'des quotas d’exportations', 'mot'
  UNION ALL SELECT '(to impose) import quotas', '(imposer) des quotas d’importations', 'mot'
  UNION ALL SELECT 'trade sanctions', 'des sanctions commerciales', 'mot'
  UNION ALL SELECT 'to impose / to lift an embargo', 'imposer / lever un embargo', 'mot'
  UNION ALL SELECT 'a boycott on / to boycott a', 'un boycott sur / boycotter', 'mot'
  UNION ALL SELECT 'product', 'un produit', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'trade' AS terme, 'World trade is estimated to be worth $10m a minute.' AS phrase, 'On évalue à 10 millions de dollars par minute la valeur des échanges commerciaux dans le monde.' AS traduction, 0 AS position
  UNION ALL SELECT 'trade', 'International trade is the key to a country’s prosperity.', 'Le commerce international est essentiel pour la prospérité d’un pays.', 1
  UNION ALL SELECT 'to export (to France)', 'If Africa, Southeast Asia, and Latin America could increase their share of world exports by 1%, it would lift 128 million people out of poverty.', 'Si l’Afrique, l’Asie du Sud-Est et l’Amérique latine pouvaient augmenter d’1 % la part de leurs exportations mondiales, il y aurait 128 millions de pauvres en moins.', 0
  UNION ALL SELECT 'protectionism / liberalism', 'Some countries may be tempted to use the global economic crisis as a pretext for protectionism with the aim of closing markets.', 'Des pays peuvent être tentés de se servir de la crise économique mondiale comme prétexte pour faire du protectionnisme avec pour objectif de fermer des marchés.', 0
  UNION ALL SELECT '(to impose) import quotas', 'If the Europeans impose import quotas on Chinese textiles, China is likely to retaliate by limiting Airbus imports.', 'Si les Européens imposent des quotas d’importations pour les textiles chinois, il est probable que la Chine usera de représailles en limitant les importations d’Airbus.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 69. Le commerce : la distribution
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le commerce : la distribution', 'Vocabulaire thématique n° 69 · L’économie', NULL, 169 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le commerce : la distribution' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le commerce : la distribution' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'to shop / to go shopping / to do the shopping' AS terme, 'faire les courses / ses courses' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a shopper', 'un acheteur', 'mot'
  UNION ALL SELECT 'a customer', 'un client', 'mot'
  UNION ALL SELECT 'a consumer', 'un consommateur', 'mot'
  UNION ALL SELECT 'a consumer group', 'une association de consommateurs', 'mot'
  UNION ALL SELECT 'impulse buying / impulse shopping', 'les achats d’impulsion', 'mot'
  UNION ALL SELECT 'to go window shopping', 'faire du lèche-vitrine', 'mot'
  UNION ALL SELECT 'to go on a spending spree', 'faire des folies', 'mot'
  UNION ALL SELECT 'a shopping bag / a shopping list', 'un cabas / une liste de courses', 'mot'
  UNION ALL SELECT 'a shopping centre / a shopping precinct / a (shopping) mall', 'un centre commercial', 'mot'
  UNION ALL SELECT 'an arcade / a shopping arcade', 'une galerie marchande', 'mot'
  UNION ALL SELECT 'a self-checkout', 'une caisse en libre-service', 'mot'
  UNION ALL SELECT 'a distribution network', 'un réseau de distribution', 'mot'
  UNION ALL SELECT 'mass distribution', 'la grande distribution', 'mot'
  UNION ALL SELECT 'a retailer', 'un détaillant', 'mot'
  UNION ALL SELECT 'a wholesaler', 'un grossiste', 'mot'
  UNION ALL SELECT 'a shop / (US) a store', 'un magasin', 'mot'
  UNION ALL SELECT 'a boutique', 'une boutique de mode', 'mot'
  UNION ALL SELECT 'the corner shop', 'le magasin du coin', 'mot'
  UNION ALL SELECT 'a convenience store', 'un magasin de proximité', 'mot'
  UNION ALL SELECT 'small shops / small businesses', 'les petits commerces', 'mot'
  UNION ALL SELECT 'department stores', 'les grandes surfaces', 'mot'
  UNION ALL SELECT 'a chain store', 'un magasin à succursales multiples', 'mot'
  UNION ALL SELECT 'a supermarket', 'un supermarché', 'mot'
  UNION ALL SELECT 'a superstore / a hypermarket', 'un hypermarché', 'mot'
  UNION ALL SELECT 'a discount shop / store', 'un (magasin) discount', 'mot'
  UNION ALL SELECT 'a trolley / (US) a cart', 'un caddie', 'mot'
  UNION ALL SELECT 'mail order', 'la vente par correspondance', 'mot'
  UNION ALL SELECT 'a catalogue / (US) a catalog', 'un catalogue', 'mot'
  UNION ALL SELECT 'vending / the vending industry', 'la distribution automatique', 'mot'
  UNION ALL SELECT 'a vending machine', 'un distributeur automatique', 'mot'
  UNION ALL SELECT 'door-to-door selling', 'la vente à domicile', 'mot'
  UNION ALL SELECT 'teleshopping / telesales', 'le télé-achat / la vente par téléphone', 'mot'
  UNION ALL SELECT 'a shopping channel', 'une chaîne de télé-achat', 'mot'
  UNION ALL SELECT 'to shop around', 'comparer les prix', 'verbe_particule'
  UNION ALL SELECT 'to buy products sold loose', 'acheter des produits vendus en vrac', 'mot'
  UNION ALL SELECT 'online selling / e-commerce / e-', 'le commerce en ligne /', 'mot'
  UNION ALL SELECT 'tailing', 'électronique', 'mot'
  UNION ALL SELECT 'online shopping / to shop online', 'les achats en ligne / acheter en ligne', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a customer' AS terme, 'Few customers are opposed to Sunday trading.' AS phrase, 'Peu de clients sont opposés à l’ouverture des magasins le dimanche.' AS traduction, 0 AS position
  UNION ALL SELECT 'a customer', 'The Internet increases consumer power because it is much easier for customers to switch from one supplier to another.', 'Internet renforce le pouvoir du consommateur, car les clients peuvent beaucoup plus facilement passer d’un fournisseur à l’autre.', 1
  UNION ALL SELECT 'a shop / (US) a store', 'Today shopping does not need to involve shops and pure players like Amazon are causing a lot of trouble to brick-and-mortar stores.', 'Aujourd’hui on n’a pas besoin de magasins pour faire ses courses et des pure players comme Amazon font beaucoup de tort aux magasins en dur.', 0
  UNION ALL SELECT 'small shops / small businesses', 'To compete with supermarkets, megamalls and e-commerce, small shops will have to adapt if they want to survive.', 'Pour faire face à la concurrence des supermarchés, des centres commerciaux géants et des achats sur Internet, les petits commerces devront s’adapter pour survivre.', 0
  UNION ALL SELECT 'online selling / e-commerce / e-', 'E-commerce is changing the way the world shops.', 'Le commerce électronique change la façon dont le monde fait ses achats.', 0
  UNION ALL SELECT 'online selling / e-commerce / e-', 'Online selling may enable you to shop round the clock but it will never replace human relations.', 'Le commerce en ligne vous permet peut-être de faire des achats 24 heures sur 24 mais il ne remplacera jamais les relations humaines.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 70. Le transport aérien
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le transport aérien', 'Vocabulaire thématique n° 70 · L’économie', NULL, 170 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le transport aérien' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le transport aérien' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'flying / aviation' AS terme, 'l’aviation' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an aircraft / (plu. aircraft)', 'un avion / des avions', 'mot'
  UNION ALL SELECT 'a plane', 'un avion', 'mot'
  UNION ALL SELECT 'a jet', 'un avion à réaction', 'mot'
  UNION ALL SELECT 'a supersonic aircraft', 'un avion supersonique', 'mot'
  UNION ALL SELECT 'a jumbo (jet)', 'un gros porteur / un jumbo-jet', 'mot'
  UNION ALL SELECT 'a superjumbo / a behemoth', 'un avion géant / un mastodonte', 'mot'
  UNION ALL SELECT 'an airliner', 'un avion de ligne', 'mot'
  UNION ALL SELECT 'a long-haul carrier / flight', 'un avion / vol long-courrier', 'mot'
  UNION ALL SELECT 'a charter(ed) plane', 'un (avion) charter', 'mot'
  UNION ALL SELECT 'aviation fuel', 'le kérosène', 'mot'
  UNION ALL SELECT 'an airport / a hub airport', 'un aéroport / une plaque tournante', 'mot'
  UNION ALL SELECT 'air traffic', 'le trafic aérien', 'mot'
  UNION ALL SELECT 'sky gridlock / congested skies', 'l’encombrement du ciel', 'mot'
  UNION ALL SELECT 'an air traffic controller', 'un aiguilleur du ciel', 'mot'
  UNION ALL SELECT 'a passenger', 'un passager', 'mot'
  UNION ALL SELECT 'to check in', 'se présenter à l’enregistrement', 'verbe_particule'
  UNION ALL SELECT 'the departure / the arrival', 'le départ / l’arrivée', 'mot'
  UNION ALL SELECT 'to be on time / on schedule', 'être à l’heure', 'mot'
  UNION ALL SELECT 'to be delayed / to be cancelled', 'être en retard / être annulé', 'mot'
  UNION ALL SELECT 'to get on / to get off the plane', 'monter dans / descendre de l’avion', 'mot'
  UNION ALL SELECT 'to fly to London', 'aller à Londres en avion', 'mot'
  UNION ALL SELECT 'to jet off to Australia', 's’envoler pour l’Australie', 'mot'
  UNION ALL SELECT 'to be airsick', 'avoir le mal de l’air', 'mot'
  UNION ALL SELECT 'to be jet-lagged / to suffer from jet lag', 'souffrir du décalage horaire', 'mot'
  UNION ALL SELECT 'air rage', 'le comportement agressif en avion', 'mot'
  UNION ALL SELECT 'an airline / a carrier', 'une compagnie aérienne', 'mot'
  UNION ALL SELECT 'air fares', 'les tarifs aériens', 'mot'
  UNION ALL SELECT 'a low-cost company', 'une compagnie low cost / à bas prix', 'mot'
  UNION ALL SELECT 'a no-frills airline', 'une compagnie qui offre des prestations réduites au minimum', 'mot'
  UNION ALL SELECT 'cut-throat competition', 'la concurrence acharnée', 'mot'
  UNION ALL SELECT 'the aerospace industry', 'l’industrie aérospatiale', 'mot'
  UNION ALL SELECT 'the aircraft industry', 'l’industrie aéronautique', 'mot'
  UNION ALL SELECT 'a plane manufacturer', 'un avionneur', 'mot'
  UNION ALL SELECT 'safety on aircraft', 'la sécurité aérienne', 'mot'
  UNION ALL SELECT 'the maintenance of planes', 'la maintenance des avions', 'mot'
  UNION ALL SELECT 'a plane crash', 'un accident d’avion', 'mot'
  UNION ALL SELECT 'an air disaster', 'une catastrophe aérienne', 'mot'
  UNION ALL SELECT 'the flight recorder / the black box', 'l’enregistreur de vol / la boîte noire', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'flying / aviation' AS terme, 'No one knows how long it will take aviation to get over the Covid-19 crisis.' AS phrase, 'Personne ne sait combien il faudra de temps à l’aviation pour se remettre de la crise de la Covid-19.' AS traduction, 0 AS position
  UNION ALL SELECT 'a plane', 'Travelling by plane is 15 times safer than travelling by car and 300 times safer than riding a motorbike.', 'Voyager par avion est 15 fois plus sûr que de se déplacer en voiture et 300 fois plus sûr que de se déplacer à moto.', 0
  UNION ALL SELECT 'a plane', 'Since Solar Impulse 2 flew around the world in 2016, the dream of a zero-emission electric commercial plane has become a possibility.', 'Depuis que Solar Impulse 2 a fait le tour du monde en 2016, il est permis de rêver à un avion commercial électrique zéro émission.', 1
  UNION ALL SELECT 'an airport / a hub airport', 'Rather than extend the existing airports, why not build new airports off-shore, linked to city centres by high-speed trains?', 'Plutôt que d’agrandir les aéroports existants, pourquoi ne pas construire de nouveaux aéroports excentrés qui soient reliés aux centres des villes par des TGV ?', 0
  UNION ALL SELECT 'air traffic', 'Anti-noise protesters would like to restrict air traffic but it seems to be impossible with more and more people wanting to travel by air.', 'Les militants anti-bruit voudraient limiter le trafic aérien, mais cela semble impossible vu le nombre grandissant de gens qui veulent voyager par avion.', 0
  UNION ALL SELECT 'a passenger', 'The massive expansion of flying is unlikely to stop: the number of passengers is likely to almost double by 2036 and reach 8bn.', 'Il y a peu de chances que le développement considérable de l’aviation s’arrête : le nombre de passagers devrait prseque doubler d’ici 2036 et atteindre 8 milliards.', 0
  UNION ALL SELECT 'air fares', 'Binge flying can be explained by the fact that air fares are much cheaper than they used to be.', 'L’engouement pour l’avion s’explique par le fait que l’avion est bien meilleur marché que par le passé.', 0
  UNION ALL SELECT 'a plane crash', 'Statistically, the chances of your plane crashing is little more than three in a million but the headlines do not always convey the same impression.', 'Statistiquement, il y a à peine plus de trois chances sur un million que votre avion s’écrase, mais les titres des journaux ne donnent pas toujours la même impression.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 71. Le transport des marchandises
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le transport des marchandises', 'Vocabulaire thématique n° 71 · L’économie', NULL, 171 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le transport des marchandises' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le transport des marchandises' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'transport / (US) transportation' AS terme, 'le(s) transport(s)' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the transport secretary', 'le ministre des Transports (au RU)', 'mot'
  UNION ALL SELECT 'to transport / to carry goods', 'transporter des marchandises', 'mot'
  UNION ALL SELECT 'to deliver goods', 'livrer des marchandises', 'mot'
  UNION ALL SELECT 'a delivery', 'une livraison', 'mot'
  UNION ALL SELECT 'a delivery man', 'un livreur', 'mot'
  UNION ALL SELECT 'to (un)load goods', '(dé)charger des marchandises', 'mot'
  UNION ALL SELECT 'a parcel / a package', 'un colis / un paquet', 'mot'
  UNION ALL SELECT 'freight', 'le fret', 'mot'
  UNION ALL SELECT 'to charter', 'affréter (un avion, etc.)', 'mot'
  UNION ALL SELECT 'a cargo / a shipment', 'une cargaison', 'mot'
  UNION ALL SELECT 'to ship goods', 'expédier des marchandises (par bateau, avion, train, etc.)', 'mot'
  UNION ALL SELECT 'the shipment of goods', 'l’expédition de marchandises', 'mot'
  UNION ALL SELECT 'a container / a crate', 'un conteneur / une caisse', 'mot'
  UNION ALL SELECT 'a means / a mode of transport', 'un moyen de transport', 'mot'
  UNION ALL SELECT 'air transport', 'le transport aérien', 'mot'
  UNION ALL SELECT 'a cargo plane', 'un avion cargo', 'mot'
  UNION ALL SELECT 'sea transport / maritime transport', 'le transport maritime', 'mot'
  UNION ALL SELECT 'a roll-on roll-off ferry / a ro-ro (ferry)', 'un roulier', 'mot'
  UNION ALL SELECT 'inland waterway transport', 'le transport fluvial', 'mot'
  UNION ALL SELECT 'rail transport', 'le transport ferroviaire', 'mot'
  UNION ALL SELECT 'to derail / a derailment', 'dérailler / un déraillement', 'mot'
  UNION ALL SELECT 'a goods train / a freight train', 'un train de marchandises', 'mot'
  UNION ALL SELECT 'piggy-back transport / road-rail transport', 'le ferroutage', 'mot'
  UNION ALL SELECT 'road transport / road haulage', 'le transport routier', 'mot'
  UNION ALL SELECT 'a haulier / (US) a hauler', 'un transporteur', 'mot'
  UNION ALL SELECT 'a road haul(i)er', 'un transporteur routier', 'mot'
  UNION ALL SELECT 'a lorry / a truck', 'un camion', 'mot'
  UNION ALL SELECT 'an articulated lorry / (US) a semi', 'un semi-remorque', 'mot'
  UNION ALL SELECT 'a heavy goods vehicle / an HGV', 'un poids lourd', 'mot'
  UNION ALL SELECT 'a juggernaut', 'un mastodonte', 'mot'
  UNION ALL SELECT 'a van', 'une camionnette', 'mot'
  UNION ALL SELECT 'a trailer', 'une remorque', 'mot'
  UNION ALL SELECT 'a lorry driver / a truck driver / (US) a trucker / a teamster', 'un (chauffeur) routier', 'mot'
  UNION ALL SELECT 'a transport café', 'un relais routier', 'mot'
  UNION ALL SELECT 'a route', 'un itinéraire', 'mot'
  UNION ALL SELECT 'transport costs', 'les frais de transport', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'transport / (US) transportation' AS terme, 'When it comes to transporting perishable goods to the other end of the world, speed is crucial.' AS phrase, 'Lorsqu’il s’agit de transporter des denrées périssables à l’autre bout du monde, la vitesse est cruciale.' AS traduction, 0 AS position
  UNION ALL SELECT 'transport / (US) transportation', 'Choosing the right means of transport is the key to business success.', 'Choisir le moyen de transport approprié est la clé du succès commercial.', 1
  UNION ALL SELECT 'a delivery', 'The main factors to be taken into account are the nature of the goods, their destination, their size and weight and the urgency of their delivery.', 'Les principaux facteurs à prendre en compte sont la nature des marchandises, leur destination, leur taille et poids et l’urgence de leur livraison.', 0
  UNION ALL SELECT 'a means / a mode of transport', 'Efficient modes of transport which carry goods to their destination as fast as possible are of paramount importance today.', 'Des moyens de transport efficaces qui acheminent les marchandises à leur destination aussi vite que possible ont aujourd’hui une importance capitale.', 0
  UNION ALL SELECT 'sea transport / maritime transport', 'Sea transport is a very economical way of shipping bulky products.', 'Le transport maritime est un moyen très économique d’acheminer des produits volumineux.', 0
  UNION ALL SELECT 'piggy-back transport / road-rail transport', 'Traffic congestion should encourage governments to develop piggy-back transport much more than they do at present.', 'Les encombrements sur les routes devraient inciter les gouvernements à développer le ferroutage beaucoup plus qu’ils ne le font actuellement.', 0
  UNION ALL SELECT 'road transport / road haulage', 'Although it is slower than rail or road transport, barge transport is more environmentally friendly and cheaper.', 'Bien qu’il soit moins rapide que le chemin de fer ou la route, le transport par barges est plus écologique et meilleur marché.', 0
  UNION ALL SELECT 'road transport / road haulage', 'Road transport provides irreplaceable door-to-door service and is fast over short distances.', 'Le transport routier offre un service porte à porte irremplaçable et est rapide sur les courtes distances.', 1
  UNION ALL SELECT 'a juggernaut', 'It is urgent to restore the balance between road and rail as there are more and more juggernauts on the roads year after year.', 'Il est urgent de rétablir l’équilibre entre la route et le rail car il y a de plus en plus de mastodontes sur les routes d’année en année.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 72. L’agriculture
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’agriculture', 'Vocabulaire thématique n° 72 · L’économie', NULL, 172 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’agriculture' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’agriculture' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'agriculture / farming' AS terme, 'l’agriculture' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a farmer', 'un agriculteur', 'mot'
  UNION ALL SELECT 'a farm', 'une ferme / une exploitation agricole', 'mot'
  UNION ALL SELECT 'an agricultural scientist', 'un ingénieur agronome', 'mot'
  UNION ALL SELECT 'to work on a farm', 'travailler dans une ferme', 'mot'
  UNION ALL SELECT 'to farm 500 hectares', 'exploiter 500 hectares', 'mot'
  UNION ALL SELECT 'farm products / farm produce', 'des produits agricoles', 'mot'
  UNION ALL SELECT 'a dairy farm', 'une exploitation laitière', 'mot'
  UNION ALL SELECT 'milk products / dairy products', 'des produits laitiers', 'mot'
  UNION ALL SELECT 'a poultry farm', 'une exploitation avicole', 'mot'
  UNION ALL SELECT 'to farm / to till / to cultivate the land', 'exploiter / cultiver la terre', 'mot'
  UNION ALL SELECT 'a crop', '1) un produit agricole 2) une récolte', 'mot'
  UNION ALL SELECT 'to increase crop yields', 'accroître le rendement des cultures', 'mot'
  UNION ALL SELECT 'to harvest', 'récolter', 'mot'
  UNION ALL SELECT 'a crop failure', 'une très mauvaise récolte', 'mot'
  UNION ALL SELECT 'to grow food', 'produire de la nourriture', 'mot'
  UNION ALL SELECT 'corn', 'du blé (UK) / du maïs (US)', 'mot'
  UNION ALL SELECT 'maize', 'du maïs (UK)', 'mot'
  UNION ALL SELECT 'wheat', 'du blé / du froment', 'mot'
  UNION ALL SELECT 'rice', 'du riz', 'mot'
  UNION ALL SELECT 'a fruit and vegetable grower', 'un producteur de fruits et légumes', 'mot'
  UNION ALL SELECT 'a wine grower', 'un viticulteur', 'mot'
  UNION ALL SELECT 'the livestock / the cattle', 'le bétail', 'mot'
  UNION ALL SELECT 'to raise / to rear cattle', 'élever du bétail', 'mot'
  UNION ALL SELECT 'a chicken / a hen', 'un poulet / une poule', 'mot'
  UNION ALL SELECT 'an ox (plu. oxen), beef', 'un bœuf / du bœuf (la viande)', 'mot'
  UNION ALL SELECT 'a pig, pork', 'un porc / du porc (la viande)', 'mot'
  UNION ALL SELECT 'a calf (plu. calves), veal', 'un veau / du veau (la viande)', 'mot'
  UNION ALL SELECT 'a lamb, lamb', 'un agneau / de l’agneau (la viande)', 'mot'
  UNION ALL SELECT 'mad cow disease', 'la maladie de la vache folle', 'mot'
  UNION ALL SELECT 'bird flu / avian flu', 'la grippe aviaire', 'mot'
  UNION ALL SELECT 'fertilizers', 'des engrais', 'mot'
  UNION ALL SELECT 'sustainable agriculture', 'l’agriculture durable', 'mot'
  UNION ALL SELECT 'organic farming', 'l’agriculture bio', 'mot'
  UNION ALL SELECT 'intensive farming', 'l’agriculture intensive', 'mot'
  UNION ALL SELECT 'the food processing industry', 'l’industrie agroalimentaire', 'mot'
  UNION ALL SELECT 'the Common Agricultural Policy', 'la Politique agricole commune', 'mot'
  UNION ALL SELECT 'a subsidy / to subsidize', 'une subvention / subventionner', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'agriculture / farming' AS terme, 'Every year some farmers decide to leave farming because they are confronted with financial difficulties.' AS phrase, 'Tous les ans, des agriculteurs décident d’abandonner l’agriculture parce qu’ils sont confrontés à des difficultés financières.' AS traduction, 0 AS position
  UNION ALL SELECT 'agriculture / farming', 'Agriculture also contributes to climate change. Producing artificial meat and alt-milks might help save the planet.', 'L’agriculture contribue aussi au changement climatique. Produire de la viande artificielle et des laits alternatifs pourrait peut-être aider à sauver la planète.', 1
  UNION ALL SELECT 'a farmer', 'The farm crisis has been going on for more than ten years now and things are not looking up. In France one farmer commits suicide every two days.', 'La crise agricole dure maintenant depuis plus de dix ans et les choses ne vont pas en s’améliorant. En France, un agriculteur se suicide tous les deux jours.', 0
  UNION ALL SELECT 'a farmer', 'Many farmers who bought modern machinery cannot get a return on their investment and hardly manage to get by.', 'Beaucoup d’agriculteurs qui ont acheté des machines modernes ne parviennent pas à rentabiliser leur investissement et peinent à s’en sortir.', 1
  UNION ALL SELECT 'a chicken / a hen', 'Who is prepared to eat hormone-treated beef or chlorinated chicken ?', 'Qui est prêt à manger du bœuf aux hormones ou du poulet chloré ?', 0
  UNION ALL SELECT 'fertilizers', 'Consumers are more and more concerned about the heavy use of fertilizers, pesticides and herbicides such as glyphosate.', 'Les consommateurs sont de plus en plus préoccupés par l’utilisation massive d’engrais, de pesticides et d’herbicides tels que le glyphosate.', 0
  UNION ALL SELECT 'organic farming', 'The rise in organic farming could accelerate in the next few years.', 'Le développement de l’agriculture bio pourrait s’accélérer dans les prochaines années.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 73. Le commerce équitable
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le commerce équitable', 'Vocabulaire thématique n° 73 · L’économie', NULL, 173 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le commerce équitable' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le commerce équitable' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'fair trade products' AS terme, 'les produits issus du commerce équitable' AS traduction, 'mot' AS type
  UNION ALL SELECT 'fair trade food', 'les denrées alimentaires issues du commerce équitable', 'mot'
  UNION ALL SELECT 'fair trade fruit', 'des fruits équitables', 'mot'
  UNION ALL SELECT 'oranges / bananas / pineapples', 'des oranges / bananes / ananas', 'mot'
  UNION ALL SELECT 'fair trade fruit juices', 'des jus de fruits équitables', 'mot'
  UNION ALL SELECT 'coffee / tea', 'du café / du thé', 'mot'
  UNION ALL SELECT 'chocolate / cocoa', 'du chocolat / du cacao', 'mot'
  UNION ALL SELECT 'sugar', 'du sucre', 'mot'
  UNION ALL SELECT 'honey', 'du miel', 'mot'
  UNION ALL SELECT 'olive oil', 'de l’huile d’olive', 'mot'
  UNION ALL SELECT 'fair trade clothes', 'des vêtements issus du commerce équitable', 'mot'
  UNION ALL SELECT 'handicrafts', 'des produits artisanaux', 'mot'
  UNION ALL SELECT 'labelled products', 'des produits labellisés', 'mot'
  UNION ALL SELECT 'to promote fair trade', 'promouvoir le commerce équitable', 'mot'
  UNION ALL SELECT 'fair competition', 'la concurrence loyale', 'mot'
  UNION ALL SELECT 'to appeal to sb’s sense of economic justice', 'faire appel au sens de la justice économique de qn', 'mot'
  UNION ALL SELECT 'to combat unfair trade rules', 'combattre des règles commerciales inéquitables', 'mot'
  UNION ALL SELECT 'to challenge the dominant system', 'défier le système dominant', 'mot'
  UNION ALL SELECT 'to create a fairer world', 'créer un monde plus équitable', 'mot'
  UNION ALL SELECT 'to share the benefits of trade more equally', 'répartir les bénéfices du commerce plus équitablement', 'mot'
  UNION ALL SELECT 'to support small producers', 'soutenir les petits producteurs', 'mot'
  UNION ALL SELECT 'to save a farmer from bankruptcy', 'sauver un paysan de la ruine', 'mot'
  UNION ALL SELECT 'to stop exploiting farmers', 'arrêter d’exploiter les paysans', 'mot'
  UNION ALL SELECT 'to give farmers decent working conditions', 'donner aux paysans des conditions de travail décentes', 'mot'
  UNION ALL SELECT 'to pay a guaranteed price', 'payer un prix minimum garanti', 'mot'
  UNION ALL SELECT 'to mitigate losses', 'atténuer les pertes', 'mot'
  UNION ALL SELECT 'to pay a premium above market rates', 'payer un peu plus que les cours du marché', 'mot'
  UNION ALL SELECT 'to bypass multinationals', 'court-circuiter les multinationales', 'mot'
  UNION ALL SELECT 'to cut out the middleman', 'éliminer les intermédiaires', 'mot'
  UNION ALL SELECT 'to benefit from fair trade', 'bénéficier du commerce équitable', 'mot'
  UNION ALL SELECT 'to reap the benefits of one’s labour', 'récolter les fruits de son travail', 'mot'
  UNION ALL SELECT 'to earn a decent wage', 'gagner assez d’argent pour vivre', 'mot'
  UNION ALL SELECT 'to go mainstream', 'se populariser', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'fair trade products' AS terme, 'Fair trade products vastly improve the working and living conditions of families in developing countries.' AS phrase, 'Les produits issus du commerce équitable améliorent énormément les conditions de travail et de vie des familles dans les pays en développement.' AS traduction, 0 AS position
  UNION ALL SELECT 'fair trade food', 'The money from fair trade food passes through very few hands on its way from your pocket to the pocket of a poor farmer.', 'L’argent des produits alimentaires issus du commerce équitable passe par très peu de mains lorsqu’il va de votre poche à celle d’un paysan pauvre.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 74. Consumérisme et décroissance
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Consumérisme et décroissance', 'Vocabulaire thématique n° 74 · L’économie', NULL, 174 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Consumérisme et décroissance' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Consumérisme et décroissance' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'to consume / a consumer' AS terme, 'consommer / un consommateur' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to consume for the sake of consuming', 'consommer pour consommer', 'mot'
  UNION ALL SELECT 'consumer goods', 'des biens de consommation', 'mot'
  UNION ALL SELECT 'consumer durables', 'des biens de consommation durables', 'mot'
  UNION ALL SELECT 'materialism', 'le matérialisme', 'mot'
  UNION ALL SELECT 'a materialistic society', 'une société matérialiste', 'mot'
  UNION ALL SELECT 'to acquire goods', 'acquérir des biens', 'mot'
  UNION ALL SELECT 'the acquisition of goods', 'l’acquisition de biens', 'mot'
  UNION ALL SELECT 'to accumulate material goods', 'accumuler des biens matériels', 'mot'
  UNION ALL SELECT 'the consumer frenzy', 'la frénésie consumériste', 'mot'
  UNION ALL SELECT 'to buy on e-commerce sites', 'acheter sur des sites de e-commerce', 'mot'
  UNION ALL SELECT '(over)consumption', 'la (sur)consommation', 'mot'
  UNION ALL SELECT 'anti-consumerism / degrowth', 'la décroissance / l’anticonsommation', 'mot'
  UNION ALL SELECT 'anti-consumers / anti-consumerists', 'les décroissants / les objecteurs de croissance', 'mot'
  UNION ALL SELECT 'an anti-consumer message', 'un message anticonsommation', 'mot'
  UNION ALL SELECT 'to reject infinite growth', 'rejeter la croissance illimitée', 'mot'
  UNION ALL SELECT 'to reconsider one’s lifestyle', 'repenser son mode de vie', 'mot'
  UNION ALL SELECT 'an alternative way of life', 'un autre mode de vie', 'mot'
  UNION ALL SELECT 'to live a meaningful life', 'mener une vie qui ait un sens', 'mot'
  UNION ALL SELECT 'to embrace a minimalist lifestyle', 'adopter un mode de vie minimaliste', 'mot'
  UNION ALL SELECT 'minimalism / a minimalist', 'le minimalisme / un minimaliste', 'mot'
  UNION ALL SELECT 'frugality', 'la frugalité', 'mot'
  UNION ALL SELECT 'to live frugally', 'vivre frugalement', 'mot'
  UNION ALL SELECT 'freeganism', 'le freeganisme', 'mot'
  UNION ALL SELECT 'a freegan', 'un freegan / un déchetarien', 'mot'
  UNION ALL SELECT 'to own fewer possessions', 'posséder moins de biens', 'mot'
  UNION ALL SELECT 'to advocate thrift', 'préconiser les économies', 'mot'
  UNION ALL SELECT 'to be thrifty', 'éviter de gaspiller', 'mot'
  UNION ALL SELECT 'to do without sth', 'se passer de qch', 'mot'
  UNION ALL SELECT 'to make do with sth', 'faire avec ce qu’on a', 'mot'
  UNION ALL SELECT 'the anti-shopping movement', 'le mouvement anti-shopping', 'mot'
  UNION ALL SELECT 'Buy Nothing Day', 'la Journée sans achats', 'mot'
  UNION ALL SELECT 'to buy only the basics', 'n’acheter que l’essentiel', 'mot'
  UNION ALL SELECT 'to buy second hand', 'acheter d’occasion', 'mot'
  UNION ALL SELECT 'to trade / to barter (for sth)', 'échanger / troquer (contre qch)', 'mot'
  UNION ALL SELECT 'to borrow sth (from sb)', 'emprunter qch (à qn)', 'mot'
  UNION ALL SELECT 'to fight against the lure of money', 'lutter contre l’appât du gain', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to consume / a consumer' AS terme, 'People today consume three times as much as in the sixties.' AS phrase, 'Aujourd’hui, les gens consomment trois fois plus que dans les années 60.' AS traduction, 0 AS position
  UNION ALL SELECT 'to consume / a consumer', 'Consumerism fuels economic growth but it also encourages waste and contributes to the destruction of traditional values and of the environment.', 'Le consumérisme alimente la croissance économique, mais il contribue aussi au gaspillage et à la destruction des valeurs traditionnelles et de l’environnement.', 1
  UNION ALL SELECT 'to acquire goods', 'Some people believe that acquiring goods is the be-all and end-all of life.', 'Certains croient que d’acquérir des biens est le but suprême de la vie.', 0
  UNION ALL SELECT 'anti-consumers / anti-consumerists', 'Anti-consumerists are people who have decided to get out of the rat race and who don’t want to be possessed by what they possess.', 'Les décroissants sont des gens qui refusent la course à l’argent et au pouvoir et qui ne veulent pas être possédés par ce qu’ils possèdent.', 0
  UNION ALL SELECT 'minimalism / a minimalist', 'Minimalists favour communion with nature, meditation and the pleasure of living outside their time.', 'Les minimalistes privilégient la communion avec la nature, la méditation et le plaisir de vivre à contretemps.', 0
  UNION ALL SELECT 'minimalism / a minimalist', 'Although the number of minimalists is on the rise, they are still few and far between. Are you prepared to adopt their way of life?', 'Bien que le nombre de minimalistes soit en hausse, on n’en rencontre quand même pas à tous les coins de rue. Êtes-vous prêt à adopter leur mode de vie?', 1
  UNION ALL SELECT 'a freegan', 'Freegans are people who reject the consumer society which is based on waste. Their diet consists of food that they find in bins.', 'Les freegans sont des gens qui rejettent la société de consommation qui est fondée sur le gaspillage. Ils se nourrissent en faisant les poubelles.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 75. La mondialisation
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La mondialisation', 'Vocabulaire thématique n° 75 · L’économie', NULL, 175 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La mondialisation' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La mondialisation' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'a pro-globalizer' AS terme, 'un mondialiste' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to go global / to globalize', 'se mondialiser', 'mot'
  UNION ALL SELECT 'the global village', 'le village planétaire', 'mot'
  UNION ALL SELECT 'a borderless world', 'un monde sans frontières', 'mot'
  UNION ALL SELECT 'the Third World', 'le Tiers-Monde', 'mot'
  UNION ALL SELECT 'developed countries', 'les pays développés', 'mot'
  UNION ALL SELECT 'developing countries', 'les pays en développement', 'mot'
  UNION ALL SELECT 'emerging countries', 'les pays émergents', 'mot'
  UNION ALL SELECT 'the World Economic Forum', 'le Forum économique mondial', 'mot'
  UNION ALL SELECT 'the world market', 'le marché mondial', 'mot'
  UNION ALL SELECT 'cross-border trade', 'le commerce transfrontalier', 'mot'
  UNION ALL SELECT 'the free flow of goods / capital / services / technologies', 'la libre circulation des marchandises / capitaux / services / technologies', 'mot'
  UNION ALL SELECT 'to contribute to the relationships between the peoples of the world', 'contribuer aux relations entre les peuples du monde', 'mot'
  UNION ALL SELECT 'the interdependence of the world’s economies', 'l’interdépendance des économies mondiales', 'mot'
  UNION ALL SELECT 'competition', 'la concurrence', 'mot'
  UNION ALL SELECT 'the liberalisation / deregulation of trade', 'la libéralisation / déréglementation des échanges commerciaux', 'mot'
  UNION ALL SELECT 'to deregulate', 'déréglementer', 'mot'
  UNION ALL SELECT 'to deregulate prices', 'libérer les prix', 'mot'
  UNION ALL SELECT 'price fixing', 'des ententes illicites (sur les prix)', 'mot'
  UNION ALL SELECT 'decentralisation / to decentralise', 'la décentralisation / décentraliser', 'mot'
  UNION ALL SELECT 'the relocation of companies', 'la délocalisation des entreprises', 'mot'
  UNION ALL SELECT 'to relocate a company', 'délocaliser une entreprise', 'mot'
  UNION ALL SELECT 'to be relocated', 'être délocalisée (une entreprise)', 'mot'
  UNION ALL SELECT 'the outsourcing / offshoring (of a job)', 'l’externalisation (d’une activité)', 'mot'
  UNION ALL SELECT 'the inshoring / reshoring of a company', 'la relocalisation (d’une entreprise)', 'mot'
  UNION ALL SELECT 'to help global economic growth', 'contribuer à la croissance économique mondiale', 'mot'
  UNION ALL SELECT 'to allow developing countries to catch up with industrialized countries', 'permettre aux pays en développement de rattraper les pays industrilisés', 'mot'
  UNION ALL SELECT 'to make companies more competitive', 'rendre les entreprises plus compétitives', 'mot'
  UNION ALL SELECT 'to make prices more attractive', 'rendre les prix plus intéressants', 'mot'
  UNION ALL SELECT 'to enrich cultural diversity', 'enrichir la diversité culturelle', 'mot'
  UNION ALL SELECT 'to benefit from globalization', 'bénéficier de la mondialisation', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to go global / to globalize' AS terme, 'In a globalized world goods and people travel faster, but so do viruses.' AS phrase, 'Dans un monde globalisé, les biens et les personnes voyagent plus vite mais les virus aussi.' AS traduction, 0 AS position
  UNION ALL SELECT 'the global village', 'The world is a global village and we are all interdependent.', 'Le monde est un village planétaire et nous sommes tous interdépendants.', 0
  UNION ALL SELECT 'to deregulate', 'Workers in rich countries often bear the brunt of mass privatisation, deregulation and relocation.', 'Les travailleurs des pays riches paient souvent au prix fort les privatisations, les déréglementations et les délocalisations à outrance.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 76. L’altermondialisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’altermondialisme', 'Vocabulaire thématique n° 76 · L’économie', NULL, 176 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’altermondialisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’altermondialisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'L’économie', 'import' FROM (
  SELECT 'alternative globalization / alter-globalization' AS terme, 'l’altermondialisme' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an alter-globalist / an advocate of a different world', 'un altermondialiste', 'mot'
  UNION ALL SELECT 'the alter-globalization movement', 'le mouvement altermondialiste', 'mot'
  UNION ALL SELECT 'a sympathizer of the movement', 'un sympathisant du mouvement', 'mot'
  UNION ALL SELECT 'the World Social Forum', 'le Forum social mondial', 'mot'
  UNION ALL SELECT 'anti-globalization', 'l’antimondialisation', 'mot'
  UNION ALL SELECT 'an anti-globalist / an anti-globalizer', 'an antimondialiste', 'mot'
  UNION ALL SELECT 'ethical globalization', 'la mondialisation éthique', 'mot'
  UNION ALL SELECT 'an alternative to mass consumption', 'une alternative à la consommation de masse', 'mot'
  UNION ALL SELECT 'to oppose neoliberal globalization', 's’opposer à la mondialisation néolibérale', 'mot'
  UNION ALL SELECT 'to oppose the policies of the WTO / of the IMF / of the World Bank', 's’opposer aux politiques de l’OMC / du FMI / de la Banque mondiale', 'mot'
  UNION ALL SELECT 'to oppose labour exploitation', 's’opposer à l’exploitation de la main-d’œuvre', 'mot'
  UNION ALL SELECT 'to oppose the outsourcing of jobs', 's’opposer à l’externalisation des emplois', 'mot'
  UNION ALL SELECT 'to fight for equal human rights / for workers’ rights', 'se battre pour l’égalité des droits de l’homme / les droits des travailleurs', 'mot'
  UNION ALL SELECT 'to fight for a better treatment of developing countries', 'se battre pour que les pays en développement soient mieux traités', 'mot'
  UNION ALL SELECT 'to fight for economic justice / climate protection', 'se battre pour la justice économique / pour la protection du climat', 'mot'
  UNION ALL SELECT 'to advocate national sovereignty / cultural diversity', 'préconiser la souveraineté nationale / la diversité culturelle', 'mot'
  UNION ALL SELECT 'to favour a return to local markets', 'être partisan d’un retour aux marchés locaux', 'mot'
  UNION ALL SELECT 'to campaign for sustainable development', 'militer pour le développement durable', 'mot'
  UNION ALL SELECT 'to protect poor people’s livelihoods', 'protéger les revenus des pauvres', 'mot'
  UNION ALL SELECT 'to make sure no one trades at a loss', 'faire en sorte que personne ne vende à perte', 'mot'
  UNION ALL SELECT 'to want everybody to have a slice of the cake', 'vouloir que tout le monde ait sa part du gâteau', 'mot'
  UNION ALL SELECT 'to want everybody to get something out of it', 'vouloir que tout le monde y trouve son compte', 'mot'
  UNION ALL SELECT 'to want everybody to reap the benefits of their efforts', 'vouloir que tout le monde récolte le fruit de ses efforts', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'an alter-globalist / an advocate of a different world' AS terme, 'Alter-globalists don’t want to be called anti-globalizers because they support global cooperation.' AS phrase, 'Les altermondialistes ne veulent pas qu’on les appelle des antimondialistes parce qu’ils approuvent la coopération mondiale.' AS traduction, 0 AS position
  UNION ALL SELECT 'an alter-globalist / an advocate of a different world', 'Alter-globalists are not against the free market, but against policies and attitudes that violate human rights.', 'Les altermondialistes ne sont pas contre l’économie de marché, mais contre des politiques et des attitudes qui violent les droits de l’homme.', 1
  UNION ALL SELECT 'ethical globalization', 'They want ethical globalization, respectful of human rights and of the environment.', 'Ils souhaitent une mondialisation éthique respectueuse des droits de l’homme et de l’environnement.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 77. Les progrès de la médecine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les progrès de la médecine', 'Vocabulaire thématique n° 77 · Science et technologie', NULL, 177 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les progrès de la médecine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les progrès de la médecine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'modern medicine' AS terme, 'la médecine moderne' AS traduction, 'mot' AS type
  UNION ALL SELECT '(a milestone in) medical research', '(une étape importante dans) la recherche médicale', 'mot'
  UNION ALL SELECT 'cancer research', 'la recherche contre le cancer', 'mot'
  UNION ALL SELECT 'to do / to carry out research into / on', 'faire des recherches sur', 'mot'
  UNION ALL SELECT 'an advance / advances', 'un progrès / des progrès', 'mot'
  UNION ALL SELECT 'to be on the horizon', 'être en vue (découverte, vaccin, etc.)', 'mot'
  UNION ALL SELECT 'to make giant strides', 'avancer à pas de géant', 'mot'
  UNION ALL SELECT 'a research team', 'une équipe de chercheurs', 'mot'
  UNION ALL SELECT 'a researcher', 'un chercheur', 'mot'
  UNION ALL SELECT 'a pioneer in the field of', 'un pionnier dans le domaine de', 'mot'
  UNION ALL SELECT 'to pave the way for sth', 'ouvrir la voie à qch', 'mot'
  UNION ALL SELECT '(to make) a discovery / to discover', '(faire) une découverte / découvrir', 'mot'
  UNION ALL SELECT 'a discovery of paramount importance', 'une découverte d’une importance capitale', 'mot'
  UNION ALL SELECT 'a revolutionary technique', 'une technique révolutionnaire', 'mot'
  UNION ALL SELECT 'gene therapy', 'la thérapie génique', 'mot'
  UNION ALL SELECT 'genomic medicine', 'la médecine génomique', 'mot'
  UNION ALL SELECT 'state-of-the-art medicine', 'la médecine de pointe', 'mot'
  UNION ALL SELECT 'open-heart surgery', 'la chirurgie à cœur ouvert', 'mot'
  UNION ALL SELECT 'laser surgery', 'la chirurgie au laser', 'mot'
  UNION ALL SELECT 'microsurgery', 'la micro-chirurgie', 'mot'
  UNION ALL SELECT 'sophisticated surgical tools', 'des instruments chirurgicaux sophistiqués', 'mot'
  UNION ALL SELECT 'a scanner', 'un scanner (l’appareil)', 'mot'
  UNION ALL SELECT 'to have an ultrasound scan', 'passer une échographie', 'mot'
  UNION ALL SELECT 'to have a scan / an MRI', 'passer un scanner / une IRM', 'mot'
  UNION ALL SELECT 'to have an X-ray', 'passer une radio', 'mot'
  UNION ALL SELECT 'a screening test', 'un test de dépistage', 'mot'
  UNION ALL SELECT 'an effective drug', 'un médicament efficace', 'mot'
  UNION ALL SELECT 'a wonder drug', 'un remède miracle', 'mot'
  UNION ALL SELECT 'a heart transplant', 'une transplantation cardiaque', 'mot'
  UNION ALL SELECT 'a kidney transplant', 'une transplantation rénale', 'mot'
  UNION ALL SELECT 'to transplant an organ', 'transplanter / greffer un organe', 'mot'
  UNION ALL SELECT 'a skin graft', 'une greffe de peau', 'mot'
  UNION ALL SELECT 'to graft skin onto sb’s face', 'greffer de la peau sur le visage de qn', 'mot'
  UNION ALL SELECT 'plastic surgery', 'la chirurgie esthétique', 'mot'
  UNION ALL SELECT 'breast implants', 'les implants mammaires', 'mot'
  UNION ALL SELECT 'to implant an artificial heart into sb', 'implanter un cœur artificiel à qn', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to pave the way for sth' AS terme, 'Recent discoveries that probe, analyse and manipulate genes now pave the way for a second century of unprecedented medical progress.' AS phrase, 'De récentes découvertes qui examinent, analysent et manipulent les gènes ouvrent maintenant la voie à un deuxième siècle de progrès médical sans précédent.' AS traduction, 0 AS position
  UNION ALL SELECT '(to make) a discovery / to discover', 'Using high-speed robots and the secrets of the human genome, scientists are changing forever the way to discover new medicines.', 'Grâce à des robots ultrarapides et aux secrets du génome humain, les scientifiques sont en train de changer à jamais la façon de découvrir de nouveaux médicaments.', 0
  UNION ALL SELECT 'genomic medicine', 'Genomic medicine will soon make it possible to tailor treatments that will fit the genetic blueprint of each patient.', 'La médecine génomique va bientôt permettre d’adapter les traitements au patrimoine génétique de chaque patient.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 78. Les manipulations génétiques
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les manipulations génétiques', 'Vocabulaire thématique n° 78 · Science et technologie', NULL, 178 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les manipulations génétiques' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les manipulations génétiques' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'genetics' AS terme, 'la génétique' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a geneticist / a genetic engineer', 'un généticien', 'mot'
  UNION ALL SELECT '(to tinker with) a gene', '(modifier) un gène', 'mot'
  UNION ALL SELECT 'the genetic code', 'le code génétique', 'mot'
  UNION ALL SELECT '(the mapping of) the human genome', '(la cartographie du) génome humain', 'mot'
  UNION ALL SELECT 'the sequencing of the human genome', 'le séquençage du génome humain', 'mot'
  UNION ALL SELECT 'the genetic make-up / the gene pool / the genetic blueprint', 'le patrimoine génétique', 'mot'
  UNION ALL SELECT 'genetic information', 'les informations génétiques', 'mot'
  UNION ALL SELECT 'genetic screening', 'le dépistage génétique', 'mot'
  UNION ALL SELECT 'genetic fingerprinting', 'l’analyse de l’empreinte génétique', 'mot'
  UNION ALL SELECT 'an (embryonic) stem cell', 'une cellule souche (embryonnaire)', 'mot'
  UNION ALL SELECT '(to freeze) an embryo', '(congeler) un embryon', 'mot'
  UNION ALL SELECT 'human-embryo research', 'la recherche sur l’embryon humain', 'mot'
  UNION ALL SELECT 'to harvest cells from embryos', 'récolter des cellules à partir d’embryons', 'mot'
  UNION ALL SELECT 'a somatic / germinal cell', 'une cellule somatique / germinale', 'mot'
  UNION ALL SELECT 'cloning / a clone', 'le clonage / un clone', 'mot'
  UNION ALL SELECT 'human cloning / animal cloning', 'le clonage humain / animal', 'mot'
  UNION ALL SELECT 'therapeutic / reproductive cloning', 'le clonage thérapeutique / reproductif', 'mot'
  UNION ALL SELECT 'an egg / to donate an egg', 'un ovule / faire un don d’ovule', 'mot'
  UNION ALL SELECT 'sperm / a sperm donor', 'le sperme / un donneur de sperme', 'mot'
  UNION ALL SELECT 'artificial insemination', 'l’insémination artificielle', 'mot'
  UNION ALL SELECT 'in vitro fertilization / IVF', 'la fécondation in vitro / la FIV', 'mot'
  UNION ALL SELECT 'assisted reproductive technologies / ART', 'les technologies de procréation assistée', 'mot'
  UNION ALL SELECT 'medically assisted procreation', 'la PMA', 'mot'
  UNION ALL SELECT 'DNA', 'l’ADN', 'mot'
  UNION ALL SELECT 'to experiment on humans', 'faire des expériences sur l’homme', 'mot'
  UNION ALL SELECT 'to create designer babies', 'créer des bébés sur mesure', 'mot'
  UNION ALL SELECT 'to repair damaged heart muscle', 'restaurer des tissus cardiaques abîmés', 'mot'
  UNION ALL SELECT 'to speed up cures for genetic diseases', 'accélérer les traitements des maladies génétiques', 'mot'
  UNION ALL SELECT 'ethics / bioethics', 'l’éthique / la bioéthique', 'mot'
  UNION ALL SELECT 'to raise ethical issues', 'poser des problèmes d’éthique', 'mot'
  UNION ALL SELECT 'an ethicist', 'un éthicien', 'mot'
  UNION ALL SELECT 'unethical / immoral', 'contraire à l’éthique / immoral', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a geneticist / a genetic engineer' AS terme, 'Genetic engineering enables scientists to develop animals and plants to suit their needs.' AS phrase, 'Les manipulations génétiques permettent aux scientifiques de créer des animaux et des plantes en fonction de leurs besoins.' AS traduction, 0 AS position
  UNION ALL SELECT 'an (embryonic) stem cell', 'Stem cells are a treasure trove of information on the deepest mysteries of human development.', 'Les cellules souches sont une mine d’informations sur les plus profonds mystères du développement humain.', 0
  UNION ALL SELECT 'an (embryonic) stem cell', 'A South Korean team has cloned human embryos and successfully extracted stem cells from one of them.', 'Une équipe sud-coréenne a cloné des embryons humains et a réussi à extraire des cellules souches de l’un d’eux.', 1
  UNION ALL SELECT '(to freeze) an embryo', 'For some, tinkering with human embryos leaves the door wide open to all sorts of abuses, to designer babies or eugenics for example.', 'Modifier des embryons humains, c’est pour certains la porte ouverte à tous les abus, aux bébés sur mesure ou à l’eugénisme par exemple.', 0
  UNION ALL SELECT 'cloning / a clone', 'Me, myself and I. Some narcissist people would probably be interested in cloning themselves, but the very idea it could happen one day is horrifying.', 'Moi, moi et moi. Cela intéresserait sans doute certains narcissiques de se cloner, mais l’idée même que cela pourrait se produire un jour est horrifiante.', 0
  UNION ALL SELECT 'therapeutic / reproductive cloning', 'Many geneticists support therapeutic cloning which could allow them to produce replacement parts for damaged organs.', 'Beaucoup de généticiens sont favorables au clonage thérapeutique qui pourrait leur permettre de créer des pièces de rechange pour des organes endommagés.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 79. La biotechnologie
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La biotechnologie', 'Vocabulaire thématique n° 79 · Science et technologie', NULL, 179 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La biotechnologie' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La biotechnologie' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'GMOs' AS terme, 'les OGM' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the biotechnology business', 'l’industrie biotechnologique', 'mot'
  UNION ALL SELECT 'a biotechnology firm', 'une entreprise biotechnologique', 'mot'
  UNION ALL SELECT 'the pharmaceutical industry', 'l’industrie pharmaceutique', 'mot'
  UNION ALL SELECT 'a biotech drug', 'un médicament biotechnologique', 'mot'
  UNION ALL SELECT 'agricultural biotechnology', 'la biotechnologie agricole', 'mot'
  UNION ALL SELECT 'agribusiness', 'l’industrie agroalimentaire', 'mot'
  UNION ALL SELECT 'agronomy', 'l’agronomie', 'mot'
  UNION ALL SELECT 'an agronomist / an agricultural scientist', 'un agronome / un ingénieur agronome', 'mot'
  UNION ALL SELECT 'a biotech product', 'un produit transgénique', 'mot'
  UNION ALL SELECT 'biotechnology’s advocates', 'les partisans de la biotechnologie', 'mot'
  UNION ALL SELECT 'the (pro-)GM lobby', 'le lobby (des) OGM', 'mot'
  UNION ALL SELECT 'biotechnology’s opponents', 'les ennemis de la biotechnologie', 'mot'
  UNION ALL SELECT 'anti-GM activists', 'des militants anti-OGM', 'mot'
  UNION ALL SELECT 'to ban biotech products', 'interdire les produits transgéniques', 'mot'
  UNION ALL SELECT 'to be suspicious of', 'se méfier de', 'mot'
  UNION ALL SELECT 'consumer fears / consumers’ fears', 'les craintes des consommateurs', 'mot'
  UNION ALL SELECT 'to assuage consumer fears', 'apaiser les craintes des consommateurs', 'mot'
  UNION ALL SELECT 'consumer resistance', 'la résistance des consommateurs', 'mot'
  UNION ALL SELECT 'GM food / GM foods', 'l’alimentation transgénique', 'mot'
  UNION ALL SELECT 'the labelling of GM food', 'l’étiquetage de l’alimentation transgénique', 'mot'
  UNION ALL SELECT 'traceability', 'la traçabilité', 'mot'
  UNION ALL SELECT 'a risk assessment test', 'un test de dangerosité', 'mot'
  UNION ALL SELECT 'to enter the food chain', 'entrer dans la chaîne alimentaire', 'mot'
  UNION ALL SELECT 'GM crops', 'les cultures transgéniques', 'mot'
  UNION ALL SELECT 'the marketing of GM soya beans / of GM rapeseed', 'la commercialisation du soja / du colza transgénique', 'mot'
  UNION ALL SELECT 'GM maize / GM cotton / GM rice', 'le maïs / le coton / le riz transgénique', 'mot'
  UNION ALL SELECT 'conventional crops', 'les cultures traditionnelles', 'mot'
  UNION ALL SELECT 'to plant', 'planter', 'mot'
  UNION ALL SELECT 'a seed', 'une graine', 'mot'
  UNION ALL SELECT 'to be resistant to drought / to insects', 'résister à la sécheresse / aux insectes', 'mot'
  UNION ALL SELECT 'to increase yields', 'augmenter les rendements', 'mot'
  UNION ALL SELECT 'a tool to combat hunger', 'un outil pour combattre la faim', 'mot'
  UNION ALL SELECT 'to pull up crops', 'arracher des cultures', 'mot'
  UNION ALL SELECT 'cross-pollination', 'la pollinisation croisée', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a biotechnology firm' AS terme, 'It is difficult for poor countries not to cave in to pressure from large US biotechnology firms like Monsanto.' AS phrase, 'Il est difficile aux pays pauvres de ne pas céder à la pression de grandes entreprises biotechnologiques américaines telles que Monsanto.' AS traduction, 0 AS position
  UNION ALL SELECT 'GM food / GM foods', 'Who knows what the health effects of GM foods might be?', 'Qui sait ce que pourraient être les conséquences de l’alimentation transgénique sur la santé ?', 0
  UNION ALL SELECT 'GM food / GM foods', 'It may take years to convince European consumers that GM foods are not Frankenstein foods.', 'Il faudra peut-être des années pour convaincre les consommateurs européens que l’alimentation transgénique n’est pas synonyme d’alimentation diabolique.', 1
  UNION ALL SELECT 'GM crops', 'Some say that GM crops are more likely to benefit big companies than poor people.', 'Certains disent que les cultures transgéniques risquent fort de bénéficier plus aux grandes entreprises qu’aux pauvres.', 0
  UNION ALL SELECT 'GM crops', 'When GM crops crossbreed with local wild plants, they create herbicide-resistant “superweeds”.', 'Lorsque des plantes transgéniques se reproduisent avec des plantes sauvages locales, elles créent des « super-mauvaises herbes » qui résistent aux herbicides.', 1
  UNION ALL SELECT 'cross-pollination', 'Protecting organic crops from cross-pollination is highly unlikely.', 'Protéger les cultures bio contre la pollinisation croisée risque de s’avérer impossible.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 80. La révolution robotique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La révolution robotique', 'Vocabulaire thématique n° 80 · Science et technologie', NULL, 180 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La révolution robotique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La révolution robotique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'the automation (of a factory, etc.)' AS terme, 'l’automatisation / la robotisation (d’une usine, etc.)' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to automate', 'automatiser / robotiser', 'mot'
  UNION ALL SELECT 'an automaton', 'un automate', 'mot'
  UNION ALL SELECT 'automatons / automata', 'des automates', 'mot'
  UNION ALL SELECT 'a robot', 'un robot', 'mot'
  UNION ALL SELECT 'robotics', 'la robotique', 'mot'
  UNION ALL SELECT 'robotic equipment', 'de l’équipement robotisé', 'mot'
  UNION ALL SELECT 'office automation', 'la bureautique', 'mot'
  UNION ALL SELECT 'technological know-how', 'le savoir-faire technologique', 'mot'
  UNION ALL SELECT 'to take over the world', 'régner sur le monde', 'mot'
  UNION ALL SELECT 'to be an integral part of our lives', 'faire partie intégrante de notre vie', 'mot'
  UNION ALL SELECT 'to replace men', 'remplacer l’homme', 'mot'
  UNION ALL SELECT 'to do stultifying chores', 'faire des corvées abrutissantes', 'mot'
  UNION ALL SELECT 'to do heavy lifting', 'soulever des charges lourdes', 'mot'
  UNION ALL SELECT 'to be more reliable than humans', 'être plus fiables que les humains', 'mot'
  UNION ALL SELECT 'to be more accurate than humans', 'être plus précis que les humains', 'mot'
  UNION ALL SELECT 'to help out in surgery', 'être une aide pour la chirurgie', 'mot'
  UNION ALL SELECT 'a bedside robot', 'un robot au chevet des hospitalisés', 'mot'
  UNION ALL SELECT 'to create jobs / to destroy jobs', 'créer / détruire des emplois', 'mot'
  UNION ALL SELECT 'a collaborative robot / a cobot', 'un robot collaboratif / un cobot', 'mot'
  UNION ALL SELECT 'a drone', 'un drone', 'mot'
  UNION ALL SELECT 'to be used for mass surveillance', 'être utilisés pour la surveillance de masse', 'mot'
  UNION ALL SELECT 'killer robots', 'des robots tueurs', 'mot'
  UNION ALL SELECT 'to design ethical robots', 'concevoir des robots éthiques', 'mot'
  UNION ALL SELECT 'artificial Intelligence / AI', 'l’intelligence artificielle / IA', 'mot'
  UNION ALL SELECT 'an AI-driven robot', 'un robot à intelligence artificielle', 'mot'
  UNION ALL SELECT 'augmented reality / AR', 'la réalité augmentée', 'mot'
  UNION ALL SELECT 'virtual reality / VR', 'la réalité virtuelle', 'mot'
  UNION ALL SELECT 'a cyborg', 'un cyborg', 'mot'
  UNION ALL SELECT 'to dehumanize', 'déshumaniser', 'mot'
  UNION ALL SELECT 'to impact human relationships', 'impacter les relations humaines', 'mot'
  UNION ALL SELECT 'to be at risk from automation', 'être menacé par la robotisation', 'mot'
  UNION ALL SELECT 'to force humans into obsolescence', 'rendre les humains obsolescents', 'mot'
  UNION ALL SELECT 'to have a feeling of uselessness', 'avoir un sentiment d’inutilité', 'mot'
  UNION ALL SELECT 'to have outlived one’s usefulness', 'être devenu inutile', 'mot'
  UNION ALL SELECT 'to exacerbate social inequalities', 'aggraver les inégalités sociales', 'mot'
  UNION ALL SELECT 'to raise cybersecurity issues', 'poser des problèmes de cybersécurité', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the automation (of a factory, etc.)' AS terme, 'Most economists say that automation creates more jobs than it destroys but it’s cold comfort for those who lose their jobs.' AS phrase, 'La plupart des économistes disent que la robotisation crée plus d’emplois qu’elle n’en détruit, mais c’est une maigre consolation pour ceux qui perdent leur emploi.' AS traduction, 0 AS position
  UNION ALL SELECT 'the automation (of a factory, etc.)', 'The danger of excessive automation is the dehumanization of society.', 'Le risque de l’automatisation à outrance est la déshumanisation de la société.', 1
  UNION ALL SELECT 'to automate', '50% of current jobs could be automated by 2055 and those who lose their jobs will have to acquire new skills.', '50 % des emplois actuels pourraient être robotisés d’ici 2055 et ceux qui perdent leur emploi devront acquérir de nouvelles compétences.', 0
  UNION ALL SELECT 'a robot', 'Initially, robots were used almost exclusively for dirty, dangerous and dull jobs.', 'À l’origine, les robots étaient utilisés presque uniquement pour des tâches sales, dangereuses et ennuyeuses.', 0
  UNION ALL SELECT 'a robot', 'Robots take no coffee breaks, do not call in sick on Mondays, do not go on strike and do not take holidays.', 'Les robots ne font pas de pause-café, ne se font pas porter malades le lundi, ne se mettent pas en grève et ne prennent pas de vacances.', 1
  UNION ALL SELECT 'artificial Intelligence / AI', 'Artificial intelligence will transform the world economy and the way we live and work. Its limits seem to be boundless.', 'L’intelligence artificielle va transformer l’économie mondiale et la façon dont nous vivons et travaillons. Elle ne semble pas avoir de limites.', 0
  UNION ALL SELECT 'artificial Intelligence / AI', 'What will the meaning of human existence be in a world of artificial intelligence, algorithms, robots and self-driving cars?', 'Quelle sera la signification de l’existence humaine dans un monde d’intelligence artificielle, d’algorithmes, de robots et de voitures sans conducteur ?', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 81. Travailler à l’heure de la haute technologie
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Travailler à l’heure de la haute technologie', 'Vocabulaire thématique n° 81 · Science et technologie', NULL, 181 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Travailler à l’heure de la haute technologie' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Travailler à l’heure de la haute technologie' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'high technology' AS terme, 'la haute technologie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the hi(gh)-tech revolution', 'la révolution technologique', 'mot'
  UNION ALL SELECT 'state-of-the-art technology', 'la technologie de pointe', 'mot'
  UNION ALL SELECT 'user-friendly digital tools', 'des outils numériques conviviaux', 'mot'
  UNION ALL SELECT 'the virtual office', 'le bureau virtuel', 'mot'
  UNION ALL SELECT 'a digital native', 'un natif numérique', 'mot'
  UNION ALL SELECT 'to be computer literate / computerate', 'savoir se servir d’un ordinateur', 'mot'
  UNION ALL SELECT 'computer literacy / digital literacy', 'la maîtrise de l’ordinateur / des nouvelles technologies', 'mot'
  UNION ALL SELECT 'IT skills', 'des compétences en informatique', 'mot'
  UNION ALL SELECT 'digital illiteracy', 'l’illectronisme', 'mot'
  UNION ALL SELECT 'hi(gh) tech equipment', 'de l’équipement de haute technologie', 'mot'
  UNION ALL SELECT 'a desktop / a desktop computer', 'un ordinateur de bureau', 'mot'
  UNION ALL SELECT 'a computer screen', 'un écran d’ordinateur', 'mot'
  UNION ALL SELECT '(a piece of) software / a program', 'un logiciel / un programme', 'mot'
  UNION ALL SELECT 'a keyboard / a mouse', 'un clavier / une souris', 'mot'
  UNION ALL SELECT 'a toolbar', 'une barre d’outils', 'mot'
  UNION ALL SELECT 'a USB key', 'une clé USB', 'mot'
  UNION ALL SELECT 'a laptop', 'un (ordinateur) portable', 'mot'
  UNION ALL SELECT 'a palmtop', 'un ordinateur de poche', 'mot'
  UNION ALL SELECT 'a tablet (computer) / a tab', 'une tablette', 'mot'
  UNION ALL SELECT 'a smartphone', 'un smartphone', 'mot'
  UNION ALL SELECT 'a (laser) printer', 'une imprimante (laser)', 'mot'
  UNION ALL SELECT 'a 3-D printer', 'une imprimante 3 D', 'mot'
  UNION ALL SELECT 'to print an article', 'imprimer un article', 'mot'
  UNION ALL SELECT 'a photocopier / to photocopy', 'un photocopieur / photocopier', 'mot'
  UNION ALL SELECT 'a fax (machine) / a scanner', 'un fax (l’appareil)/un scanner', 'mot'
  UNION ALL SELECT 'a mobile (phone) / a cellphone', 'un portable / un téléphone portable', 'mot'
  UNION ALL SELECT 'an email address / to send an email', 'une adresse mail / envoyer un mail', 'mot'
  UNION ALL SELECT 'to send a fax / to text', 'envoyer un fax / envoyer un SMS', 'mot'
  UNION ALL SELECT 'to open an attachment', 'ouvrir une pièce jointe', 'mot'
  UNION ALL SELECT 'an intranet', 'un intranet', 'mot'
  UNION ALL SELECT 'instant messaging / IM / chat', 'la messagerie instantanée / le tchat', 'mot'
  UNION ALL SELECT 'voice recognition software / apps', 'des logiciels / des applis de reconnaissance vocale', 'mot'
  UNION ALL SELECT 'new ways of communicating', 'de nouvelles façons de communiquer', 'mot'
  UNION ALL SELECT 'teleconferencing / video conferencing', 'la téléconférence / la visioconférence', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'state-of-the-art technology' AS terme, 'How amazed our ancestors would be if they saw the state-of-the-art technology we have at our disposal to work!' AS phrase, 'Nos ancêtres seraient vraiment sidérés s’ils voyaient la technologie de pointe dont nous disposons pour travailler.' AS traduction, 0 AS position
  UNION ALL SELECT 'the virtual office', 'One can wonder if the virtual office is synonymous with freedom or isolation.', 'On peut se demander si le bureau virtuel est synonyme de liberté ou d’isolement.', 0
  UNION ALL SELECT 'a digital native', 'Digital natives find it very easy to adapt to the new technologies.', 'Les natifs numériques n’ont aucun mal à s’adapter aux nouvelles technologies.', 0
  UNION ALL SELECT 'computer literacy / digital literacy', 'It’s sheer hell today if you’re a technophobe. Computer literacy is an absolute necessity today, were it only to send an email.', 'Il ne fait pas bon du tout être technophobe aujourd’hui. Savoir se servir d’un ordinateur est indispensable aujourd’hui, ne serait-ce que pour envoyer un mail.', 0
  UNION ALL SELECT 'a keyboard / a mouse', 'With a click of your mouse e-mail enables you to communicate with other people much faster than snail mail.', 'D’un clic de souris, le courrier électronique vous permet de communiquer avec d’autres personnes beaucoup plus vite que le courrier postal.', 0
  UNION ALL SELECT 'a laptop', 'Today you can work from anywhere as long as you have a laptop and access to the Internet.', 'Aujourd’hui, on peut travailler depuis n’importe où du moment qu’on a un ordinateur portable et accès à internet.', 0
  UNION ALL SELECT 'teleconferencing / video conferencing', 'Video conferencing is a godsend for frequent travellers. They needn’t hop on a plane every day but it will never replace face-to-face communication.', 'Ceux qui voyagent souvent bénissent les visioconférences. Ils ne sont pas obligés de sauter dans un avion tous les jours mais cela ne remplacera jamais le contact direct.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 82. L’ère informatique, l’ère numérique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’ère informatique, l’ère numérique', 'Vocabulaire thématique n° 82 · Science et technologie', NULL, 182 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’ère informatique, l’ère numérique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’ère informatique, l’ère numérique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'a boon or a bane?' AS terme, 'un bienfait ou un fléau ?' AS traduction, 'mot' AS type
  UNION ALL SELECT 'information technology / IT', 'la technologie de l’information', 'mot'
  UNION ALL SELECT 'computer science / computing', 'l’informatique', 'mot'
  UNION ALL SELECT 'a computer engineer / scientist', 'un informaticien', 'mot'
  UNION ALL SELECT 'data processing / word processing', 'le traitement des données / de texte', 'mot'
  UNION ALL SELECT 'a computer buff', 'un fana d’informatique', 'mot'
  UNION ALL SELECT 'a computer geek / a computer nerd', 'un cinglé d’informatique', 'mot'
  UNION ALL SELECT 'digitization / to digitize', 'la numérisation / numériser', 'mot'
  UNION ALL SELECT 'digital technology', 'la technologie numérique', 'mot'
  UNION ALL SELECT 'to have access to the Net', 'avoir accès à Internet', 'mot'
  UNION ALL SELECT 'an Internet service provider = an ISP', 'un fournisseur d’accès à Internet', 'mot'
  UNION ALL SELECT 'wifi / broadband / ADSL', 'le wifi / le haut débit / l’ADSL', 'mot'
  UNION ALL SELECT 'fibre-optic broadband', 'le très haut débit', 'mot'
  UNION ALL SELECT 'an Internet user', 'un internaute', 'mot'
  UNION ALL SELECT 'an Internet junkie', 'un drogué d’Internet', 'mot'
  UNION ALL SELECT 'to surf / to browse the Net', 'naviguer / surfer sur Internet', 'mot'
  UNION ALL SELECT '(to visit) a website', 'consulter un site Internet', 'mot'
  UNION ALL SELECT 'to log on / to log off', 'se connecter / se déconnecter', 'verbe_particule'
  UNION ALL SELECT 'to Google', 'faire une recherche sur Google', 'mot'
  UNION ALL SELECT 'a newsgroup', 'un forum de discussion', 'mot'
  UNION ALL SELECT 'to download a file', 'télécharger un fichier', 'mot'
  UNION ALL SELECT 'a search engine', 'un moteur de recherche', 'mot'
  UNION ALL SELECT 'a (web) browser', 'un navigateur (internet)', 'mot'
  UNION ALL SELECT 'a server / a link', 'un serveur / un lien', 'mot'
  UNION ALL SELECT 'to tweet / to send a tweet', 'tweeter / envoyer un tweet', 'mot'
  UNION ALL SELECT 'a virus / a spam email', 'un virus / un spam', 'mot'
  UNION ALL SELECT 'antivirus software', 'un antivirus', 'mot'
  UNION ALL SELECT 'spyware and malaware', 'des logiciels espions ou malveillants', 'mot'
  UNION ALL SELECT 'a computer hacker / hacking', 'un pirate informatique / le piratage', 'mot'
  UNION ALL SELECT 'to hack into a system', 's’introduire dans un système', 'mot'
  UNION ALL SELECT 'to crack a code', 'trouver un code', 'mot'
  UNION ALL SELECT 'piracy', 'le téléchargement illégal', 'mot'
  UNION ALL SELECT 'a social network(ing site)', 'un réseau social', 'mot'
  UNION ALL SELECT 'the Internet of Things (IoT)', 'l’Internet des objets (IdO)', 'mot'
  UNION ALL SELECT 'connected objects', 'les objets connectés', 'mot'
  UNION ALL SELECT 'wearable computing', 'l’informatique intégrée aux vêtements', 'mot'
  UNION ALL SELECT 'wearable devices / wearables', 'des dispositifs portables intelligents', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'an Internet user' AS terme, 'The number of Internet users worldwide has exploded.' AS phrase, 'Le nombre d’internautes dans le monde a explosé.' AS traduction, 0 AS position
  UNION ALL SELECT 'a social network(ing site)', 'But for a law regulating anonymity on social networks, some users will go on bullying, harassing, stalking, threatening and insulting others.', 'Faute de loi réglementant l’anonymat sur les réseaux sociaux, certains utilisateurs continueront à en persécuter, harceler, traquer, menacer et insulter d’autres.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 83. Le téléphone
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le téléphone', 'Vocabulaire thématique n° 83 · Science et technologie', NULL, 183 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le téléphone' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le téléphone' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'to (tele)phone sb / to phone up sb / to ring up sb / to give sb a call' AS terme, 'téléphoner à qn / passer un coup de téléphone à qn' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to give sb a buzz', 'passer un coup de fil à qn', 'mot'
  UNION ALL SELECT 'to make a (phone) call', 'passer un coup de téléphone', 'mot'
  UNION ALL SELECT 'a local call', 'un appel local', 'mot'
  UNION ALL SELECT 'a long-distance call', 'un appel longue distance', 'mot'
  UNION ALL SELECT 'a subscriber', 'un abonné', 'mot'
  UNION ALL SELECT 'to dial a number', 'composer un numéro', 'mot'
  UNION ALL SELECT 'a phone number', 'un numéro de téléphone', 'mot'
  UNION ALL SELECT 'a phone box / a call box', 'une cabine téléphonique', 'mot'
  UNION ALL SELECT 'a phone book / a telephone directory', 'un annuaire téléphonique', 'mot'
  UNION ALL SELECT 'to be ex-directory / (US) unlisted', 'être sur la liste rouge', 'mot'
  UNION ALL SELECT 'to answer the phone', 'répondre au téléphone', 'mot'
  UNION ALL SELECT 'to pick up the phone', 'décrocher', 'mot'
  UNION ALL SELECT 'the line is engaged / (US) is busy', 'la ligne est occupée', 'mot'
  UNION ALL SELECT 'Hold on! / Hold the line / Hang on!', 'Ne quittez pas !', 'mot'
  UNION ALL SELECT 'a wrong number', 'un faux numéro', 'mot'
  UNION ALL SELECT 'a phone conversation', 'une conversation téléphonique', 'mot'
  UNION ALL SELECT 'to be on the phone', 'être au téléphone', 'mot'
  UNION ALL SELECT 'to be cut off', 'être coupé', 'mot'
  UNION ALL SELECT 'to ring off / to hang up', 'raccrocher', 'verbe_particule'
  UNION ALL SELECT 'to hang up on sb', 'raccrocher au nez de qn', 'mot'
  UNION ALL SELECT 'an answering machine / an answer phone', 'un répondeur téléphonique', 'mot'
  UNION ALL SELECT 'a receiver / a handset', 'un combiné', 'mot'
  UNION ALL SELECT 'a fixed-(line) phone / a landline phone', 'un téléphone fixe', 'mot'
  UNION ALL SELECT 'wireless telephony', 'la téléphonie sans fil', 'mot'
  UNION ALL SELECT 'to reach sb on their mobile', 'joindre qn sur son portable', 'mot'
  UNION ALL SELECT 'cellphone positioning', 'la géolocalisation', 'mot'
  UNION ALL SELECT 'a hands-free kit', 'un kit mains-libres', 'mot'
  UNION ALL SELECT 'a touchscreen', 'un écran tactile', 'mot'
  UNION ALL SELECT 'a network', 'un réseau', 'mot'
  UNION ALL SELECT 'an operator', 'un opérateur', 'mot'
  UNION ALL SELECT 'a text (message)', 'un SMS / un texto', 'mot'
  UNION ALL SELECT 'to text', 'envoyer un SMS / texter', 'mot'
  UNION ALL SELECT 'voice mail', 'la boîte vocale', 'mot'
  UNION ALL SELECT '5G (technology)', 'la (technologie) 5G', 'mot'
  UNION ALL SELECT 'an application / an app', 'une application / une appli', 'mot'
  UNION ALL SELECT 'a health hazard / a health threat', 'un risque / une menace pour la santé', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to (tele)phone sb / to phone up sb / to ring up sb / to give sb a call' AS terme, 'The mobile phone has changed the lives of those who use it beyond all imagination.' AS phrase, 'Le téléphone portable a changé la vie de ses utilisateurs au-delà de tout ce qu’on pouvait imaginer.' AS traduction, 0 AS position
  UNION ALL SELECT 'to (tele)phone sb / to phone up sb / to ring up sb / to give sb a call', 'Thanks to the mobile phone you can be in touch with the whole world any time no matter where you are, provided there’s a signal.', 'Grâce au téléphone portable, vous pouvez être en contact avec le monde entier n’importe quand où que vous soyez, du moment qu’il y a un relais.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 84. L’exploration spatiale
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’exploration spatiale', 'Vocabulaire thématique n° 84 · Science et technologie', NULL, 184 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’exploration spatiale' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’exploration spatiale' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'cosmos' AS terme, 'le cosmos' AS traduction, 'mot' AS type
  UNION ALL SELECT 'outer space', 'l’espace intersidéral', 'mot'
  UNION ALL SELECT 'a galaxy', 'une galaxie', 'mot'
  UNION ALL SELECT 'a comet', 'une comète', 'mot'
  UNION ALL SELECT 'a crater', 'un cratère', 'mot'
  UNION ALL SELECT 'an asteroid / a meteorite', 'un astéroïde / un météorite', 'mot'
  UNION ALL SELECT 'a flying saucer / a UFO', 'une soucoupe volante / un Ovni', 'mot'
  UNION ALL SELECT 'a black hole', 'un trou noir', 'mot'
  UNION ALL SELECT 'a light year', 'une année-lumière', 'mot'
  UNION ALL SELECT 'the solar system', 'le système solaire', 'mot'
  UNION ALL SELECT 'the space race', 'la course à l’espace', 'mot'
  UNION ALL SELECT 'a space programme', 'un programme spatial', 'mot'
  UNION ALL SELECT 'NASA', 'la NASA', 'mot'
  UNION ALL SELECT 'the European Space Agency', 'l’Agence spatiale européenne', 'mot'
  UNION ALL SELECT 'space science / astronautics', 'l’astronautique', 'mot'
  UNION ALL SELECT 'space projects', 'des projets spatiaux', 'mot'
  UNION ALL SELECT 'the spinoffs of space exploration', 'les retombées de l’exploration spatiale', 'mot'
  UNION ALL SELECT 'the conquest of space', 'la conquête spatiale', 'mot'
  UNION ALL SELECT 'a rocket', 'une fusée', 'mot'
  UNION ALL SELECT 'a spaceship / a spacecraft', 'un vaisseau spatial', 'mot'
  UNION ALL SELECT 'a space station', 'une station spatiale', 'mot'
  UNION ALL SELECT 'to go on a space walk', 'faire une sortie dans l’espace', 'mot'
  UNION ALL SELECT 'a space rendezvous', 'un rendez-vous dans l’espace', 'mot'
  UNION ALL SELECT 'zero gravity / weightlessness', 'l’apesanteur', 'mot'
  UNION ALL SELECT 'a space probe', 'une sonde spatiale', 'mot'
  UNION ALL SELECT 'a space shuttle', 'une navette spatiale', 'mot'
  UNION ALL SELECT 'a weather satellite', 'un satellite météorologique', 'mot'
  UNION ALL SELECT 'the launch of a satellite', 'le lancement d’un satellite', 'mot'
  UNION ALL SELECT 'a space flight', 'un vol spatial', 'mot'
  UNION ALL SELECT 'a manned / unmanned flight', 'un vol habité / inhabité', 'mot'
  UNION ALL SELECT 'an astronaut / a cosmonaut', 'un astronaute / un cosmonaute', 'mot'
  UNION ALL SELECT 'to go into orbit / to be in orbit', 'se mettre / être en orbite', 'mot'
  UNION ALL SELECT 'a reconnaissance orbiter', 'un orbiteur de reconnaissance', 'mot'
  UNION ALL SELECT 'to land on the moon', 'alunir / atterrir sur la Lune', 'mot'
  UNION ALL SELECT 'the lunar surface', 'la surface de la lune', 'mot'
  UNION ALL SELECT 'the far side of the moon', 'la face cachée de la lune', 'mot'
  UNION ALL SELECT 'an exploratory robot', 'un robot explorateur', 'mot'
  UNION ALL SELECT 'a rover', 'un astromobile', 'mot'
  UNION ALL SELECT 'space tourism', 'le tourisme spatial', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'outer space' AS terme, 'In the coming decade or two it will be possible to take a trip to outer space for the modest outlay of around $200,000.' AS phrase, 'Dans les 10 ou 20 ans à venir, vous pourrez faire un voyage dans le cosmos pour la modique somme d’environ 200 000 dollars.' AS traduction, 0 AS position
  UNION ALL SELECT 'the spinoffs of space exploration', 'Among the spinoffs of space exploration are satellite television, ear thermometer, scratch-resistant lenses, cordless power tools, smoke detectors, and scanners and MRI machines used by doctors.', 'Parmi les retombées de l’exploration spatiale, il y a la télévision satellite, le thermomètre auriculaire, les lentilles anti-rayures, les outils électriques sans fil, les détecteurs de fumée et les scanners et les appareils IRM utilisés par les docteurs.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 85. Destination Mars
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Destination Mars', 'Vocabulaire thématique n° 85 · Science et technologie', NULL, 185 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Destination Mars' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Destination Mars' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Science et technologie', 'import' FROM (
  SELECT 'the red planet' AS terme, 'la planète rouge' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a very hostile environment', 'un environnement très hostile', 'mot'
  UNION ALL SELECT 'to have a very thin atmosphere', 'avoir une atmosphère très fine', 'mot'
  UNION ALL SELECT 'to consist mainly of CO (95%)', 'être composé surtout de CO (95 %)', 'mot'
  UNION ALL SELECT 'to be hit by dust storms', 'subir des tempêtes de poussière', 'mot'
  UNION ALL SELECT 'to have a very cold temperature', 'avoir une température très basse', 'mot'
  UNION ALL SELECT 'to be supersaturated with water vapour', 'être sursaturé en vapeur d’eau', 'mot'
  UNION ALL SELECT 'a voyage to / a journey to Mars', 'un voyage vers Mars', 'mot'
  UNION ALL SELECT 'to orbit Mars', 'orbiter autour de Mars', 'mot'
  UNION ALL SELECT 'to put humans on Mars', 'envoyer des hommes sur Mars', 'mot'
  UNION ALL SELECT 'a marsonaut', 'un marsonaute', 'mot'
  UNION ALL SELECT 'the realization of an amazing dream', 'la réalisation d’un rêve formidable', 'mot'
  UNION ALL SELECT 'a fantastic adventure', 'une aventure fantastique', 'mot'
  UNION ALL SELECT 'the next giant leap for mankind', 'le prochain pas de géant pour l’humanité', 'mot'
  UNION ALL SELECT 'to find evidence of life', 'trouver des preuves de vie', 'mot'
  UNION ALL SELECT 'to meet aliens / extra-terrestrials', 'rencontrer des extra-terrestres', 'mot'
  UNION ALL SELECT 'to establish a new form of life', 'établir une nouvelle forme de vie', 'mot'
  UNION ALL SELECT 'to find other homes in space', 'trouver d’autres lieux habitables dans l’espace', 'mot'
  UNION ALL SELECT 'to build a moon village first', 'construire d’abord un village lunaire', 'mot'
  UNION ALL SELECT 'to make Mars habitable', 'rendre Mars habitable', 'mot'
  UNION ALL SELECT 'a challenge fraught with technical difficulties', 'un défi qui présente de multiples difficultés techniques', 'mot'
  UNION ALL SELECT 'never to return to Earth', 'ne jamais revenir sur la terre', 'mot'
  UNION ALL SELECT 'to live in a self-sustaining spaceship', 'vivre dans un vaisseau autonome', 'mot'
  UNION ALL SELECT 'to have very little living space', 'avoir très peu d’espace vital', 'mot'
  UNION ALL SELECT 'to adapt to Martian gravity', 's’adapter à la gravité martienne', 'mot'
  UNION ALL SELECT 'to be exposed to high levels of radiation', 'être exposé à des niveaux de radiation élevés', 'mot'
  UNION ALL SELECT 'to have no intimacy', 'ne pas avoir d’intimité', 'mot'
  UNION ALL SELECT 'to be socially isolated', 'être isolé socialement', 'mot'
  UNION ALL SELECT 'to fight boredom / depression', 'lutter contre l’ennui / la dépression', 'mot'
  UNION ALL SELECT 'to suffer from sleeping disorders', 'souffrir de troubles du sommeil', 'mot'
  UNION ALL SELECT 'to lose muscle', 'souffrir d’atrophie musculaire', 'mot'
  UNION ALL SELECT 'to lose bone', 'perdre de la masse osseuse', 'mot'
  UNION ALL SELECT 'to adapt to new foods', 's’adapter à une nourriture nouvelle', 'mot'
  UNION ALL SELECT 'to eat recycled excrements', 'manger des excréments recyclés', 'mot'
  UNION ALL SELECT 'to drink recycled urine', 'boire de l’urine recyclée', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a voyage to / a journey to Mars' AS terme, 'The 100 million-mile journey to Mars would take up to 9 months and would be a physical as well as psychological battle for survival.' AS phrase, 'Le voyage de 160 millions de km pour aller sur Mars prendrait jusqu’à 9 mois et il faudrait se battre physiquement autant que psychologiquement pour rester en vie.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 86. La santé : les soins médicaux
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La santé : les soins médicaux', 'Vocabulaire thématique n° 86 · La santé', NULL, 186 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La santé : les soins médicaux' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La santé : les soins médicaux' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'the World Health Organization / (the) WHO' AS terme, 'l’Organisation mondiale de la santé / l’OMS' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a health scare', 'un(e) alerte sanitaire / péril sanitaire', 'mot'
  UNION ALL SELECT 'to eradicate / to conquer a disease', 'éradiquer / vaincre une maladie', 'mot'
  UNION ALL SELECT 'to be ill / (US) to be sick', 'être malade', 'mot'
  UNION ALL SELECT '(UK) to be sick', '1) avoir des nausées 2) être malade', 'mot'
  UNION ALL SELECT 'to fall ill / to be taken ill', 'tomber malade', 'mot'
  UNION ALL SELECT 'to suffer from an illness', 'souffrir d’une maladie', 'mot'
  UNION ALL SELECT 'to develop symptoms of…', 'présenter des symptômes de…', 'mot'
  UNION ALL SELECT 'a diagnosis (plu. diagnoses)', 'un diagnostic', 'mot'
  UNION ALL SELECT 'to diagnose', 'diagnostiquer', 'mot'
  UNION ALL SELECT 'to treat / a treatment', 'traiter / un traitement', 'mot'
  UNION ALL SELECT 'to relapse / a relapse', 'rechuter / une rechute', 'mot'
  UNION ALL SELECT 'to recover from… / recovery', 'guérir de… / la guérison', 'mot'
  UNION ALL SELECT 'a doctor / a GP', 'un docteur / un généraliste', 'mot'
  UNION ALL SELECT 'a heart specialist / a cancer specialist', 'un cardiologue / un cancérologue', 'mot'
  UNION ALL SELECT 'an eye specialist / an ENT specialist', 'un ophtalmo / un ORL', 'mot'
  UNION ALL SELECT 'to be hospitalized / to be taken to hospital', 'être hospitalisé', 'mot'
  UNION ALL SELECT 'to be operated on by the surgeon', 'se faire opérer par le chirurgien', 'mot'
  UNION ALL SELECT 'to have an operation (on your knee)', 'se faire opérer (du genou, etc.)', 'mot'
  UNION ALL SELECT '(outpatient) surgery', 'la chirurgie (ambulatoire)', 'mot'
  UNION ALL SELECT 'to cure sb', 'guérir qn', 'mot'
  UNION ALL SELECT 'to prescribe / a prescription', 'prescrire / une ordonnance', 'mot'
  UNION ALL SELECT 'a medicine / a drug / a medication', 'un médicament', 'mot'
  UNION ALL SELECT 'a cure for / a remedy for', 'un remède contre', 'mot'
  UNION ALL SELECT 'chemotherapy', 'la chimiothérapie', 'mot'
  UNION ALL SELECT 'a blood transfusion', 'une transfusion sanguine', 'mot'
  UNION ALL SELECT 'a blood test', 'une analyse de sang', 'mot'
  UNION ALL SELECT 'to donate blood', 'donner du sang', 'mot'
  UNION ALL SELECT 'to be vaccinated / a vaccine', 'se faire vacciner / un vaccin', 'mot'
  UNION ALL SELECT 'a tablet / a pill', 'un comprimé / une pilule', 'mot'
  UNION ALL SELECT 'an antibiotic / an anti-depressant', 'un antibiotique / un antidépresseur', 'mot'
  UNION ALL SELECT 'experimental drugs', 'des médicaments expérimentaux', 'mot'
  UNION ALL SELECT 'the efficacy / effectiveness of a drug', 'l’efficacité d’un médicament', 'mot'
  UNION ALL SELECT 'a side effect', 'un effet secondaire', 'mot'
  UNION ALL SELECT 'a food scare', 'un(e) crise / scandale alimentaire', 'mot'
  UNION ALL SELECT 'endocrine disruptors', 'les perturbateurs endocriniens', 'mot'
  UNION ALL SELECT 'cancer screening', 'le dépistage du cancer', 'mot'
  UNION ALL SELECT 'preventive / alternative medicine', 'la médecine préventive / alternative', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to diagnose' AS terme, 'Screening tests and earlier diagnoses save many lives.' AS phrase, 'Des tests de dépistage et des diagnostics plus précoces sauvent de nombreuses vies.' AS traduction, 0 AS position
  UNION ALL SELECT 'to treat / a treatment', 'Previously incurable diseases such as TB can now be treated.', 'Des maladies telles que la tuberculose qui étaient autrefois incurables peuvent maintenant être traitées.', 0
  UNION ALL SELECT 'to treat / a treatment', 'A&E departments treat patients with serious injuries or illnesses but they are almost always unable to cope.', 'Les services d’urgence traitent les grands blessés ou les malades atteints de pathologies lourdes mais ils sont presque toujours débordés.', 1
  UNION ALL SELECT 'a doctor / a GP', 'An apple a day keeps the doctor away.', 'Une pomme le matin éloigne le médecin.', 0
  UNION ALL SELECT 'an antibiotic / an anti-depressant', 'Cure or curse? Giving babies antibiotics makes them more likely to suffer from asthma.', 'Le remède n’est-il pas pire que le mal ? Donner des antibiotiques aux bébés les rend plus sujets à l’asthme.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 87. Principaux problèmes de santé
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Principaux problèmes de santé', 'Vocabulaire thématique n° 87 · La santé', NULL, 187 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Principaux problèmes de santé' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Principaux problèmes de santé' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'an illness / a disease' AS terme, 'une maladie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a serious disease', 'une maladie grave', 'mot'
  UNION ALL SELECT 'to be physically / mentally disabled', 'être handicapé moteur / mental', 'mot'
  UNION ALL SELECT 'nosocomial infections / hospital-acquired infections', 'les maladies nosocomiales', 'mot'
  UNION ALL SELECT 'to break out', 'se déclarer', 'verbe_particule'
  UNION ALL SELECT 'a heart attack / a cardiac arrest', 'une crise cardiaque', 'mot'
  UNION ALL SELECT 'high blood pressure / hypertension', 'l’hypertension', 'mot'
  UNION ALL SELECT 'a stroke', 'une attaque cérébrale / un AVC', 'mot'
  UNION ALL SELECT 'breast / skin / colon / lung / liver cancer', 'le cancer du sein / de la peau / du colon / du poumon / du foie', 'mot'
  UNION ALL SELECT 'a brain tumour', 'une tumeur au cerveau', 'mot'
  UNION ALL SELECT 'multiple sclerosis / MS', 'la sclérose en plaques', 'mot'
  UNION ALL SELECT 'Down’s syndrome', 'le mongolisme', 'mot'
  UNION ALL SELECT 'a birth defect', 'une malformation congénitale', 'mot'
  UNION ALL SELECT 'Alzheimer’s (disease)', 'la maladie d’Alzheimer', 'mot'
  UNION ALL SELECT 'a mental illness', 'une maladie mentale', 'mot'
  UNION ALL SELECT 'psychic disorders', 'des troubles psychiques', 'mot'
  UNION ALL SELECT 'stress-related health problems', 'les problèmes de santé liés au stress', 'mot'
  UNION ALL SELECT 'kidney failure', 'l’insuffisance rénale', 'mot'
  UNION ALL SELECT 'hepatitis', 'l’hépatite', 'mot'
  UNION ALL SELECT 'diabetes / cholesterol', 'le diabète / le cholestérol', 'mot'
  UNION ALL SELECT 'a respiratory disease', 'une maladie respiratoire', 'mot'
  UNION ALL SELECT 'to cough', 'tousser', 'mot'
  UNION ALL SELECT 'to have a cold / a sore throat', 'avoir un rhume / mal à la gorge', 'mot'
  UNION ALL SELECT 'sleep apnea', 'l’apnée du sommeil', 'mot'
  UNION ALL SELECT 'sleeplessness / insomnia', 'l’insomnie', 'mot'
  UNION ALL SELECT 'sleep deprivation / lack of sleep', 'le manque de sommeil', 'mot'
  UNION ALL SELECT 'to have a headache / toothache', 'avoir mal à la tête / mal aux dents', 'mot'
  UNION ALL SELECT 'backache', 'le mal de dos', 'mot'
  UNION ALL SELECT 'to have all sorts of aches and pains', 'avoir mal partout', 'mot'
  UNION ALL SELECT 'rheumatism', 'des rhumatismes', 'mot'
  UNION ALL SELECT 'MSDs', 'les TMS', 'mot'
  UNION ALL SELECT 'sports injuries', 'les blessures dues au sport', 'mot'
  UNION ALL SELECT 'a fracture / to break one’s leg', 'une fracture / se casser la jambe', 'mot'
  UNION ALL SELECT 'to twist / to sprain one’s ankle', 'se fouler la cheville', 'mot'
  UNION ALL SELECT 'a sprain', 'une entorse', 'mot'
  UNION ALL SELECT 'to tear a ligament', 'se rompre un ligament', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'an illness / a disease' AS terme, 'Disease often starts long before symptoms occur, hence the importance of regular check-ups.' AS phrase, 'La maladie débute souvent longtemps avant l’apparition des symptômes, d’où l’importance de faire un bilan de santé régulièrement.' AS traduction, 0 AS position
  UNION ALL SELECT 'an illness / a disease', 'Cardiovascular disease ranks first among the causes of death in the world.', 'Les maladies cardiovasculaires sont la première cause de mortalité dans le monde.', 1
  UNION ALL SELECT 'breast / skin / colon / lung / liver cancer', 'Cervical cancer is declining but breast cancer has almost doubled.', 'Le cancer du col de l’utérus est en baisse, mais le cancer du sein a presque doublé.', 0
  UNION ALL SELECT 'Alzheimer’s (disease)', 'Alzheimer’s is often described as a disease which slowly switches off the lights in the brain.', 'La maladie d’Alzheimer est souvent décrite comme une maladie qui éteint progressivement les lumières du cerveau.', 0
  UNION ALL SELECT 'hepatitis', 'Hepatitis B and C cause severe liver inflammation.', 'L’hépatite B et C causent une grave inflammation du foie.', 0
  UNION ALL SELECT 'sleep apnea', 'Chronic inflammation and sleep apnea can lead to a host of diseases.', 'L’inflammation chronique et l’apnée du sommeil peuvent entraîner de nombreuses maladies.', 0
  UNION ALL SELECT 'sleep deprivation / lack of sleep', 'Sleep deprivation increases our risk of cancer and Alzheimer’s. The WHO recommends 8 hours of sleep a night and a quick catnap daily.', 'Le manque de sommeil accroît le risque de cancer et d’Alzheimer. L’OMS recommande 8 heures de sommeil par nuit et une micro-sièste quotidienne.', 0
  UNION ALL SELECT 'backache', 'Backache affects all age ranges and is the most common reason for people to miss work.', 'Le mal de dos peut survenir à tout âge et est la principale cause d’absentéisme au travail.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 88. Les maladies infectieuses
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les maladies infectieuses', 'Vocabulaire thématique n° 88 · La santé', NULL, 188 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les maladies infectieuses' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les maladies infectieuses' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'infectious / contagious / catching' AS terme, 'contagieux / se (malade, maladie)' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a preventable disease', 'une maladie évitable', 'mot'
  UNION ALL SELECT 'a curable disease', 'une maladie guérissable', 'mot'
  UNION ALL SELECT 'tuberculosis / TB', 'la tuberculose', 'mot'
  UNION ALL SELECT 'polio / tetanus / typhus', 'la polio / le tétanos / le typhus', 'mot'
  UNION ALL SELECT 'cholera', 'le cholera', 'mot'
  UNION ALL SELECT 'measles / German measles', 'la rougeole / la rubéole', 'mot'
  UNION ALL SELECT '(to have) flu', '(avoir) la grippe', 'mot'
  UNION ALL SELECT 'an outbtreak of flu', 'une épidémie de grippe', 'mot'
  UNION ALL SELECT 'avian flu / bird flu', 'la grippe aviaire', 'mot'
  UNION ALL SELECT 'rabies', 'la rage', 'mot'
  UNION ALL SELECT '(the) plague / the Black Death', 'la peste', 'mot'
  UNION ALL SELECT 'smallpox', 'la variole', 'mot'
  UNION ALL SELECT 'an epidemic / a pandemic', 'une épidémie / une pandémie', 'mot'
  UNION ALL SELECT 'the Ebola virus / the H5N1 virus', 'le virus Ébola / le virus H5N1', 'mot'
  UNION ALL SELECT 'SARS', 'le SRAS', 'mot'
  UNION ALL SELECT 'to mutate', 'muter (un virus)', 'mot'
  UNION ALL SELECT 'to nip an epidemic in the bud', 'tuer une épidémie dans l’œuf', 'mot'
  UNION ALL SELECT 'to stem the spread of a virus', 'endiguer la propagation d’un virus', 'mot'
  UNION ALL SELECT 'to keep a virus at bay', 'maîtriser un virus', 'mot'
  UNION ALL SELECT 'to bring an epidemic under control', 'juguler une épidémie', 'mot'
  UNION ALL SELECT 'to test positive / negative for a virus', 'être / ne pas être porteur d’un virus', 'mot'
  UNION ALL SELECT 'the incubation period', 'la durée d’incubation', 'mot'
  UNION ALL SELECT 'to treat infected people', 'traiter les gens contaminés', 'mot'
  UNION ALL SELECT 'to quarantine people', 'mettre les gens en quarantaine', 'mot'
  UNION ALL SELECT 'to be in contact with someone infected', 'être en contact avec quelqu’un qui est contaminé', 'mot'
  UNION ALL SELECT 'malaria', 'le paludisme / la malaria', 'mot'
  UNION ALL SELECT 'a tropical disease', 'une maladie tropicale', 'mot'
  UNION ALL SELECT 'a life-threatening disease', 'une maladie extrêmement grave', 'mot'
  UNION ALL SELECT 'a killer disease / a fatal disease', 'une maladie mortelle', 'mot'
  UNION ALL SELECT 'a mosquito-borne disease', 'une maladie transmise par les moustiques', 'mot'
  UNION ALL SELECT 'to reduce malaria transmission', 'réduire la transmission du paludisme', 'mot'
  UNION ALL SELECT 'to sleep under an insecticide-treated mosquito net', 'dormir sous une moustiquaire imprégnée d’insecticide', 'mot'
  UNION ALL SELECT 'to spray the houses with insecticides', 'pulvériser des insecticides dans les habitations', 'mot'
  UNION ALL SELECT 'a water-borne disease', 'une maladie véhiculée par l’eau', 'mot'
  UNION ALL SELECT 'river blindness = onchocerciasis', 'la cécité des rivières / l’onchocercose', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'infectious / contagious / catching' AS terme, 'An infectious disease is a disease caused by the transmission of viruses, bacteria, parasites or fungi.' AS phrase, 'Une maladie infectieuse est une maladie provoquée par la transmission de virus, de bactéries, de parasites ou de champignons.' AS traduction, 0 AS position
  UNION ALL SELECT 'infectious / contagious / catching', 'Smallpox, the only infectious disease eradicated by man, is believed to have existed for at least 3,000 years and caused hundreds of millions of deaths.', 'La variole, seule maladie infectieuse à avoir été éradiquée par l’homme, a sans doute existé pendant au moins 3 000 ans et a fait des centaines de millions de morts.', 1
  UNION ALL SELECT '(the) plague / the Black Death', 'Plague, which resulted in the deaths of 75 to 200 million people in the late Middle Ages in Eurasia, is one of the deadliest diseases in human history.', 'La peste, qui a fait 75 à 200 millions de morts à la fin du Moyen Âge en Eurasie, est l’une des maladies les plus meurtrières dans l’histoire de l’humanité.', 0
  UNION ALL SELECT 'the Ebola virus / the H5N1 virus', 'The Ebola virus which hit West Africa badly is transmitted through contact with body fluids (blood, saliva, breastmilk, semen).', 'Le virus Ebola qui a durement frappé l’Afrique occidentale se transmet par contact avec des fluides corporels (sang, salive, lait maternel, sperme).', 0
  UNION ALL SELECT 'malaria', 'Malaria causes about 500,000 deaths a year but things are looking up.', 'Le paludisme fait environ 500 000 morts par an mais la situation s’améliore.', 0
  UNION ALL SELECT 'a tropical disease', 'Malaria is a serious tropical disease caused by parasites that are transmitted to people through the bites of infected female mosquitoes.', 'Le paludisme est une maladie tropicale grave causée par des parasites qui sont transmis à l’homme par des piqûres de moustiques femelles contaminées.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 89. La covid-19
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La covid-19', 'Vocabulaire thématique n° 89 · La santé', NULL, 189 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La covid-19' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La covid-19' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'the Covid-19 pandemic' AS terme, 'la pandémie de Covid-19' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to combat the pandemic', 'lutter contre la pandémie', 'mot'
  UNION ALL SELECT 'the first wave / peak / spike', 'la première vague', 'mot'
  UNION ALL SELECT 'a Covid-19 case', 'un cas de Covid-19', 'mot'
  UNION ALL SELECT 'Covid fatalities', 'les morts de la Covid', 'mot'
  UNION ALL SELECT 'to increase exponentially', 'augmenter de façon exponentielle', 'mot'
  UNION ALL SELECT 'a variant / the Omicron variant', 'un variant / le variant Omicron', 'mot'
  UNION ALL SELECT 'a swab', '1) un test PCR. 2) un écouvillon', 'mot'
  UNION ALL SELECT 'to be non-immune', 'ne pas être immunisé', 'mot'
  UNION ALL SELECT 'to be asymptomatic', 'être asymptomatique', 'mot'
  UNION ALL SELECT 'stringent / draconian measures', 'des mesures strictes / draconiennes', 'mot'
  UNION ALL SELECT 'social distancing measures', 'des mesures de distanciation sociale', 'mot'
  UNION ALL SELECT 'social distance', 'la distanciation physique', 'mot'
  UNION ALL SELECT 'to stop kissing / to stop shaking hands', 'ne plus s’embrasser / se serrer la main', 'mot'
  UNION ALL SELECT 'protective gestures', 'les gestes barrières', 'mot'
  UNION ALL SELECT 'to wear a (surgical) mask', 'porter un masque (chirurgical)', 'mot'
  UNION ALL SELECT 'hand sanitizer', 'du gel hydroalcoolique', 'mot'
  UNION ALL SELECT 'to wash one’s hands with soap', 'se laver les mains avec du savon', 'mot'
  UNION ALL SELECT 'to cough / to sneeze into your elbow', 'tousser / éternuer dans votre coude', 'mot'
  UNION ALL SELECT 'to use a single-use tissue', 'utiliser un mouchoir à usage unique', 'mot'
  UNION ALL SELECT 'to be transmitted through droplets', 'se transmettre par des gouttelettes', 'mot'
  UNION ALL SELECT 'to lose the sense of taste / smell', 'perdre le goût / l’odorat', 'mot'
  UNION ALL SELECT 'to self-isolate / to isolate oneself', 's’isoler', 'mot'
  UNION ALL SELECT 'to be in intensive care', 'être en réanimation', 'mot'
  UNION ALL SELECT 'intensive care beds', 'les lits de réanimation', 'mot'
  UNION ALL SELECT 'a ventilator', 'un ventilateur', 'mot'
  UNION ALL SELECT 'to be intubated / on a ventilator', 'être intubé / ventilé', 'mot'
  UNION ALL SELECT 'a care home', 'un Ehpad', 'mot'
  UNION ALL SELECT 'at-risk people', 'les personnes vulnérables', 'mot'
  UNION ALL SELECT 'those with underlying health conditions', 'ceux qui présentent des facteurs de comorbidité', 'mot'
  UNION ALL SELECT 'to be in lockdown', 'être confiné', 'mot'
  UNION ALL SELECT 'to lift the lockdown', 'déconfiner', 'mot'
  UNION ALL SELECT 'a vaccine for the disease', 'un vaccin contre la maladie', 'mot'
  UNION ALL SELECT 'to be vaccinated / to have a jab', 'être vacciné / se faire vacciner', 'mot'
  UNION ALL SELECT 'anti-vaxxers', 'les antivax', 'mot'
  UNION ALL SELECT 'a health pass / a vaccine pass', 'un passeport sanitaire / vaccinal', 'mot'
  UNION ALL SELECT 'to achieve herd immunity', 'parvenir à l’immunité collective', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to combat the pandemic' AS terme, 'Lockdowns, curfews, school and restaurant closures are among the measures that had to be taken to combat the pandemic.' AS phrase, 'Des confinements, des couvre-feux et des fermetures d’écoles et de restaurants font partie des mesures qui durent être prises pour lutter contre la pandémie.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 90. Le sida
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le sida', 'Vocabulaire thématique n° 90 · La santé', NULL, 190 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le sida' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le sida' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'a global scourge' AS terme, 'un fléau mondial' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the HIV virus', 'le virus HIV / le virus VIH', 'mot'
  UNION ALL SELECT 'to be living with the (HIV) virus', 'être porteur du virus (du sida)', 'mot'
  UNION ALL SELECT 'to be HIV positive', 'être séropositif', 'mot'
  UNION ALL SELECT 'to develop AIDS', 'contracter le sida', 'mot'
  UNION ALL SELECT 'to pick up the AIDS virus', 'contracter le virus du sida', 'mot'
  UNION ALL SELECT 'to be infected with HIV', 'être contaminé par le virus HIV', 'mot'
  UNION ALL SELECT 'an AIDS patient / an AIDS sufferer', 'un malade du sida', 'mot'
  UNION ALL SELECT 'an AIDS case', 'un cas de sida', 'mot'
  UNION ALL SELECT 'to spread', 'se propager (le virus, la maladie)', 'mot'
  UNION ALL SELECT 'the spread of the disease', 'la propagation de la maladie', 'mot'
  UNION ALL SELECT 'a killer disease', 'une maladie mortelle', 'mot'
  UNION ALL SELECT 'to die of AIDS / to die from AIDS', 'mourir du sida', 'mot'
  UNION ALL SELECT 'to transmit the virus in childbirth', 'transmettre le virus à la naissance', 'mot'
  UNION ALL SELECT 'tainted / infected / contaminated blood', 'du sang contaminé', 'mot'
  UNION ALL SELECT 'AIDS orphans', 'les orphelins du sida', 'mot'
  UNION ALL SELECT 'a sexually transmitted disease / an STD', 'une maladie sexuellement transmissible / une MST', 'mot'
  UNION ALL SELECT 'semen / sperm', 'le sperme', 'mot'
  UNION ALL SELECT 'to catch AIDS through unprotected sex', 'contracter le sida lors de rapports sexuels non protégés', 'mot'
  UNION ALL SELECT 'high-risk behaviour', 'un comportement à haut risque', 'mot'
  UNION ALL SELECT 'multiple partners', 'des partenaires multiples', 'mot'
  UNION ALL SELECT 'a high-risk group', 'un groupe à haut risque', 'mot'
  UNION ALL SELECT 'oral sex', 'les rapports bucco-génitaux', 'mot'
  UNION ALL SELECT 'a condom', 'un préservatif', 'mot'
  UNION ALL SELECT 'safe sex', 'le sexe sans risque', 'mot'
  UNION ALL SELECT 'a condom vending machine', 'un distributeur de préservatifs', 'mot'
  UNION ALL SELECT 'to protect oneself', 'se protéger', 'mot'
  UNION ALL SELECT 'abstinence', 'l’abstinence', 'mot'
  UNION ALL SELECT 'chastity', 'la chasteté', 'mot'
  UNION ALL SELECT 'faithfulness', 'la fidélité', 'mot'
  UNION ALL SELECT 'AIDS drugs', 'des médicaments contre le sida', 'mot'
  UNION ALL SELECT 'anti-retrovirals / anti-retroviral drugs', 'des (médicaments) anti-rétroviraux', 'mot'
  UNION ALL SELECT 'triple therapy', 'la trithérapie', 'mot'
  UNION ALL SELECT 'to be screened for AIDS', 'passer un test de dépistage du sida', 'mot'
  UNION ALL SELECT 'to be AIDS-free', 'ne pas être porteur du virus du sida', 'mot'
  UNION ALL SELECT 'to dream of an AIDS-free generation', 'rêver d’une génération sans sida', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the HIV virus' AS terme, 'Needle sharing among drug users is the main driver of the HIV virus in Asia and Eastern Europe.' AS phrase, 'Les seringues, que les toxicomanes s’échangent, sont le principal vecteur du virus HIV en Asie et en Europe de l’Est.' AS traduction, 0 AS position
  UNION ALL SELECT 'AIDS orphans', 'In India there is a very large number of Aids orphans. About 2 million children have lost one or both parents to Aids.', 'En Inde, il y a énormément d’orphelins du sida. Environ 2 millions d’enfants ont perdu soit leur mère, soit leur père, soit les deux à cause du sida.', 0
  UNION ALL SELECT 'faithfulness', 'Condoms, faithfulness and abstinence can only do so much.', 'Les préservatifs, la fidélité et l’abstinence ont leurs limites.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 91. L’obésité
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’obésité', 'Vocabulaire thématique n° 91 · La santé', NULL, 191 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’obésité' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’obésité' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'weight' AS terme, 'le poids' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to weigh every day / to weigh 90 kg', 'se peser tous les jours / peser 90 kilos', 'mot'
  UNION ALL SELECT 'to be obese', 'être obèse', 'mot'
  UNION ALL SELECT 'adult / childhood obesity', 'l’obésité chez les adultes / les enfants', 'mot'
  UNION ALL SELECT 'to be overweight', 'être trop gros / être en surpoids', 'mot'
  UNION ALL SELECT 'to be 30 kilos overweight', 'avoir 30 kilos de trop', 'mot'
  UNION ALL SELECT 'to get fatter / to grow fatter', 'grossir', 'mot'
  UNION ALL SELECT 'weight-related problems', 'les problèmes liés au poids', 'mot'
  UNION ALL SELECT 'eating disorders', 'les troubles de l’alimentation', 'mot'
  UNION ALL SELECT 'to put on / to lose weight', 'prendre / perdre du poids', 'mot'
  UNION ALL SELECT 'bulimia', 'la boulimie', 'mot'
  UNION ALL SELECT 'to be a big eater', 'être un gros mangeur', 'mot'
  UNION ALL SELECT 'to be a compulsive eater', 'être boulimique', 'mot'
  UNION ALL SELECT 'binge eating', 'l’hyperphagie', 'mot'
  UNION ALL SELECT 'overeating / to be overfed', 'la suralimentation / être suralimenté', 'mot'
  UNION ALL SELECT 'to eat oneself sick', 'manger à se rendre malade', 'mot'
  UNION ALL SELECT 'to stuff oneself with / to binge on', 's’empiffrer de', 'mot'
  UNION ALL SELECT 'to help oneself to some more food', 'reprendre de la nourriture', 'mot'
  UNION ALL SELECT 'to have a second helping of meat', 'se resservir de la viande', 'mot'
  UNION ALL SELECT 'junk food / unhealthy foods', 'la malbouffe', 'mot'
  UNION ALL SELECT 'fattening food', 'de la nourriture qui fait grossir', 'mot'
  UNION ALL SELECT 'snack foods / nibbles', 'les produits de grignotage', 'mot'
  UNION ALL SELECT 'snacking', 'le grignotage', 'mot'
  UNION ALL SELECT 'fizzy drinks / sugary drinks', 'les boissons gazeuses / sucrées', 'mot'
  UNION ALL SELECT 'convenience foods', 'les plats cuisinés', 'mot'
  UNION ALL SELECT 'to be / to go on a diet', 'être / se mettre au régime', 'mot'
  UNION ALL SELECT 'a balanced diet', 'une alimentation équilibrée', 'mot'
  UNION ALL SELECT 'a low-fat diet / a high-fat diet', 'une alimentation pauvre en graisse / riche en graisse', 'mot'
  UNION ALL SELECT 'to be high in / low in calories', 'être riche / pauvre en calories', 'mot'
  UNION ALL SELECT 'to change one’s eating habits', 'changer ses habitudes alimentaires', 'mot'
  UNION ALL SELECT 'to keep slim', 'garder la ligne', 'mot'
  UNION ALL SELECT 'the daily calorie intake', 'l’apport calorique quotidien', 'mot'
  UNION ALL SELECT 'to eliminate excess calories', 'éliminer les calories superflues', 'mot'
  UNION ALL SELECT 'a sedentary lifestyle', 'un mode de vie sédentaire', 'mot'
  UNION ALL SELECT 'a couch potato', 'qn qui passe son temps devant la télé', 'mot'
  UNION ALL SELECT 'weight bias / fat shaming', 'la grossophobie', 'mot'
  UNION ALL SELECT 'to be ostracized by society', 'être rejeté par la société', 'mot'
  UNION ALL SELECT 'to be the whipping boy of others', 'être le souffre-douleur des autres', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to be obese' AS terme, 'Obesity is going global and will send medical costs soaring.' AS phrase, 'L’obésité devient un problème mondial et provoquera l’explosion des dépenses de santé.' AS traduction, 0 AS position
  UNION ALL SELECT 'to be obese', 'There are strong links between obesity and heart disease, diabetes and cancer.', 'L’obésité est étroitement liée aux maladies cardiaques, au diabète et au cancer.', 1
  UNION ALL SELECT 'adult / childhood obesity', 'Vending machines selling sodas and sweets have been banned from French schools in order to fight against childhood obesity.', 'Les distributeurs automatiques qui vendent des sodas et des sucreries ont été interdits dans les écoles françaises afin de lutter contre l’obésité chez les enfants.', 0
  UNION ALL SELECT 'to be overweight', '2bn adults worldwide are overweight. WHO says it is a health time bomb.', 'Il y a 2 milliards d’adultes dans le monde qui sont en surpoids. L’OMS dit que c’est une bombe à retardement en matière de santé.', 0
  UNION ALL SELECT 'to be overweight', 'The fundamental cause of obesity and overweight is the imbalance between calories consumed and calories burned.', 'La cause fondamentale de l’obésité et du surpoids est le déséquilibre entre les calories consommées et les calories dépensées.', 1
  UNION ALL SELECT 'to be high in / low in calories', 'Teenagers’ diet is high in fats and sugars and low in fruit and vegetables.', 'L’alimentation des adolescents est riche en graisse et en sucre et pauvre en fruits et légumes.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 92. La drogue
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La drogue', 'Vocabulaire thématique n° 92 · La santé', NULL, 192 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La drogue' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La drogue' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'drug addiction / drug dependence' AS terme, 'la toxicomanie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to take drugs / to be on drugs', 'se droguer', 'mot'
  UNION ALL SELECT 'to be dependent on drugs', 'être dépendant de la drogue', 'mot'
  UNION ALL SELECT 'to experiment with drugs', 'toucher à la drogue', 'mot'
  UNION ALL SELECT 'to be high on drugs', 'planer / être défoncé', 'mot'
  UNION ALL SELECT 'to be hooked on cocaine', 'se camer à / se shooter à la cocaïne', 'mot'
  UNION ALL SELECT 'a shooting gallery / to shoot up', 'une salle de shoot / se shooter', 'mot'
  UNION ALL SELECT 'a drug addict', 'un drogué / un toxicomane', 'mot'
  UNION ALL SELECT 'a junky / a junkie / a druggie', 'un toxico / un camé', 'mot'
  UNION ALL SELECT 'soft drugs / hard drugs', 'des drogues douces / dures', 'mot'
  UNION ALL SELECT '(to decriminalize) cannabis', '(dépénaliser) le cannabis', 'mot'
  UNION ALL SELECT 'recreational drugs', 'les drogues récréatives', 'mot'
  UNION ALL SELECT 'marijuana / dope / pot / grass', 'de la marijuana / de l’herbe', 'mot'
  UNION ALL SELECT 'cocaine / snow / crack', 'de la cocaïne / de la blanche / du crack', 'mot'
  UNION ALL SELECT 'heroin', 'de l’héroïne', 'mot'
  UNION ALL SELECT 'designer drugs', 'des drogues de synthèse', 'mot'
  UNION ALL SELECT 'the date rape drug, GHB', 'la drogue du violeur / le GHB', 'mot'
  UNION ALL SELECT 'laughing gas', 'du gaz hilarant / du proto(xyde) d’azote', 'mot'
  UNION ALL SELECT 'a syringe / a needle', 'une seringue / une aiguille', 'mot'
  UNION ALL SELECT 'a fix / a joint', 'une piquouse / un joint', 'mot'
  UNION ALL SELECT 'to go cold turkey / to have withdrawal symptoms', 'être en état de manque', 'mot'
  UNION ALL SELECT 'to die of an overdose', 'mourir d’une overdose', 'mot'
  UNION ALL SELECT 'drug trafficking / drug smuggling', 'le trafic de drogue', 'mot'
  UNION ALL SELECT 'a drug baron', 'un baron de la drogue', 'mot'
  UNION ALL SELECT 'a drug trafficker / a drug runner', 'un trafiquant de drogue', 'mot'
  UNION ALL SELECT 'to smuggle drugs into a country / out of a country', 'introduire / faire sortir de la drogue en contrebande', 'mot'
  UNION ALL SELECT 'a drug dealer / a drug pusher', 'un revendeur de drogue', 'mot'
  UNION ALL SELECT 'drug money', 'l’argent de la drogue', 'mot'
  UNION ALL SELECT 'corruption / bribery', 'la corruption', 'mot'
  UNION ALL SELECT 'to bribe sb', 'corrompre / soudoyer qn', 'mot'
  UNION ALL SELECT 'a health hazard', 'un risque pour la santé', 'mot'
  UNION ALL SELECT 'harmful side effects', 'des effets secondaires nocifs', 'mot'
  UNION ALL SELECT 'a (drug) rehabilitation centre', 'un centre de désintoxication', 'mot'
  UNION ALL SELECT 'a drug rehab programme', 'une cure de désintoxication', 'mot'
  UNION ALL SELECT 'to be in detox', 'être dans un centre de désintoxication', 'mot'
  UNION ALL SELECT 'a plague / a scourge / a bane / a blight', 'un fléau / une calamité', 'mot'
  UNION ALL SELECT 'a society problem', 'un problème de société', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'drug addiction / drug dependence' AS terme, 'Drug addiction is one of the main scourges of the western world.' AS phrase, 'La toxicomanie est l’un des principaux fléaux du monde occidental.' AS traduction, 0 AS position
  UNION ALL SELECT 'to take drugs / to be on drugs', 'More than 30% of America’s thirteen-year-olds take drugs.', 'Plus de 30 % des jeunes Américains de treize ans se droguent.', 0
  UNION ALL SELECT 'to take drugs / to be on drugs', 'Some say that taking drugs enables them to lose their inhibitions.', 'Certains disent que de se droguer leur permet de se sentir désinhibés.', 1
  UNION ALL SELECT '(to decriminalize) cannabis', 'Chronic cannabis smoking can increase the likelihood of heart disease, lung cancer, bronchitis and emphysema.', 'Fumer du cannabis régulièrement peut augmenter le risque de maladie cardiaque, de cancer du poumon, de bronchite et d’emphysème.', 0
  UNION ALL SELECT 'cocaine / snow / crack', 'Even recreational cocaine users should not underestimate the health risks.', 'Même ceux qui font de la cocaïne un usage récréatif ne doivent pas sous-estimer les risques pour la santé.', 0
  UNION ALL SELECT 'drug trafficking / drug smuggling', 'For some young people drug trafficking is the only means to escape their condition; for others it is easy money.', 'Pour certains jeunes, le trafic de drogue est le seul moyen d’échapper à leur condition; pour d’autres, c’est de l’argent facile.', 0
  UNION ALL SELECT 'a drug trafficker / a drug runner', 'As long as some Swiss banks go on laundering dirty money, there will be good times ahead for drug runners.', 'Tant que certaines banques suisses continueront à blanchir l’argent sale, les trafiquants auront de beaux jours devant eux.', 0
  UNION ALL SELECT 'a drug trafficker / a drug runner', 'Eradicating coca crops would be a heavy blow dealt to drug traffickers.', 'Détruire les cultures de coca serait un coup sévère porté aux trafiquants de drogue.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 93. L’alcoolisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’alcoolisme', 'Vocabulaire thématique n° 93 · La santé', NULL, 193 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’alcoolisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’alcoolisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'alcohol consumption' AS terme, 'la consommation d’alcool' AS traduction, 'mot' AS type
  UNION ALL SELECT 'alcohol abuse', 'l’abus d’alcool / l’alcoolisme', 'mot'
  UNION ALL SELECT 'an alcoholic / a problem drinker', 'un alcoolique', 'mot'
  UNION ALL SELECT 'to be alcohol-dependent / to be alcoholic', 'être alcoolo-dépendant / être alcoolique', 'mot'
  UNION ALL SELECT 'a heavy drinker', 'un gros buveur', 'mot'
  UNION ALL SELECT 'to hit the bottle', 'lever le coude / picoler', 'mot'
  UNION ALL SELECT 'to drink to excess', 'trop boire', 'mot'
  UNION ALL SELECT 'to drink in moderation', 'boire avec modération', 'mot'
  UNION ALL SELECT 'a pint of beer', 'une pinte de bière', 'mot'
  UNION ALL SELECT 'booze', 'des boissons alcoolisées', 'mot'
  UNION ALL SELECT 'teenage drinking', 'l’alcoolisme des jeunes', 'mot'
  UNION ALL SELECT 'binge drinking', 'l’alcool défonce / la biture express', 'mot'
  UNION ALL SELECT 'a binge drinker', 'qn qui pratique l’alcool défonce', 'mot'
  UNION ALL SELECT 'to booze / to be on the booze', 'prendre une cuite', 'mot'
  UNION ALL SELECT 'to get drunk / to get tanked up', 'se soûler', 'mot'
  UNION ALL SELECT 'to get sloshed / to go on a bender', 'se pinter / prendre une biture', 'mot'
  UNION ALL SELECT 'to drink like a fish', 'boire comme un trou', 'mot'
  UNION ALL SELECT 'to be drunk as a lord', 'être complètement ivre', 'mot'
  UNION ALL SELECT 'to go on a pub crawl', 'faire la tournée des pubs', 'mot'
  UNION ALL SELECT 'he has had too much to drink', 'il a trop bu', 'mot'
  UNION ALL SELECT 'he’s had one too many', 'il a bu un coup de trop', 'mot'
  UNION ALL SELECT 'to drink oneself under the table', 'rouler sous la table', 'mot'
  UNION ALL SELECT 'to sober up', 'dessoûler', 'verbe_particule'
  UNION ALL SELECT 'to have a hangover', 'avoir la gueule de bois', 'mot'
  UNION ALL SELECT 'to have a drink(ing) problem', 'avoir un problème d’alcool', 'mot'
  UNION ALL SELECT 'alcohol-related problems', 'les problèmes liés à l’alcool', 'mot'
  UNION ALL SELECT 'a drunk / a drunkard', 'un ivrogne', 'mot'
  UNION ALL SELECT 'to be under the influence of alcohol', 'être sous l’emprise de l’alcool', 'mot'
  UNION ALL SELECT 'to be addicted to alcohol', 's’adonner à la boisson', 'mot'
  UNION ALL SELECT 'to drive under the influence', 'conduire en état d’ivresse', 'mot'
  UNION ALL SELECT 'cirrhosis (of the liver)', 'la cirrhose (du foie)', 'mot'
  UNION ALL SELECT 'a teetotaller', 'quelqu’un qui ne boit jamais d’alcool', 'mot'
  UNION ALL SELECT 'to go on the wagon', 'arrêter l’alcool', 'mot'
  UNION ALL SELECT 'an anti-drinking campaign', 'une campagne antialcoolique', 'mot'
  UNION ALL SELECT 'to ban the advertising of alcohol', 'interdire la publicité pour l’alcool', 'mot'
  UNION ALL SELECT 'to raise the minimum drinking age', 'relever l’âge légal pour consommer de l’alcool', 'mot'
  UNION ALL SELECT 'to raise alcohol taxes', 'augmenter les taxes sur l’alcool', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'alcohol consumption' AS terme, 'Excessive alcohol consumption costs billions of dollars each year.' AS phrase, 'La consommation excessive d’alcool coûte des milliards de dollars tous les ans.' AS traduction, 0 AS position
  UNION ALL SELECT 'an alcoholic / a problem drinker', 'Do you have anything non-alcoholic, please?', 'Est-ce que je pourrais avoir une boisson sans alcool, s’il vous plaît ?', 0
  UNION ALL SELECT 'to drink to excess', 'It is difficult to understand what drives people to drink to excess: the loss of a loved one or of their jobs, group dynamics and stress all play a part.', 'Il est difficile de comprendre ce qui pousse les gens à boire trop : la perte d’un être cher ou de leur emploi, l’effet de groupe et le stress jouent tous un rôle.', 0
  UNION ALL SELECT 'binge drinking', 'US colleges are a hotbed of binge drinking.', 'Les universités américaines sont connues pour être des endroits où on se soûle.', 0
  UNION ALL SELECT 'alcohol-related problems', 'Every year 400,000 people are hospitalized because of serious alcohol-related problems.', 'Chaque année 400 000 personnes sont hospitalisées à cause de graves problèmes liés à l’alcool.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 94. Le tabac
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le tabac', 'Vocabulaire thématique n° 94 · La santé', NULL, 194 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le tabac' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le tabac' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'tobacco / mild tobacco' AS terme, 'du tabac / du tabac blond' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the tobacco industry', 'l’industrie du tabac', 'mot'
  UNION ALL SELECT 'a tobacco company / a cigarette maker', 'un cigarettier', 'mot'
  UNION ALL SELECT 'to smoke a cigarette / a fag', 'fumer une cigarette / une clope', 'mot'
  UNION ALL SELECT 'a cigar / a pipe', 'un cigare / une pipe', 'mot'
  UNION ALL SELECT 'a hookah', 'un narguilé / une chicha', 'mot'
  UNION ALL SELECT 'to have a smoke', 'en griller une', 'mot'
  UNION ALL SELECT 'a cigarette brand', 'une marque de cigarettes', 'mot'
  UNION ALL SELECT 'a pack / a packet of cigarettes', 'un paquet de cigarettes', 'mot'
  UNION ALL SELECT 'a tobacconist', 'un buraliste', 'mot'
  UNION ALL SELECT 'nicotine / tar', 'la nicotine / le goudron', 'mot'
  UNION ALL SELECT 'to puff at one’s cigarette', 'tirer sur sa cigarette', 'mot'
  UNION ALL SELECT 'a cigarette butt / a cigarette end', 'un mégot', 'mot'
  UNION ALL SELECT 'to light up / to butt out', 'allumer / éteindre sa cigarette', 'verbe_particule'
  UNION ALL SELECT 'a filter-tipped cigarette / a filter tip', 'une cigarette avec filtre', 'mot'
  UNION ALL SELECT 'an untipped cigarette', 'une cigarette sans filtre', 'mot'
  UNION ALL SELECT 'a lighter / a matchbox', 'un briquet / une boîte d’allumettes', 'mot'
  UNION ALL SELECT 'to strike a match', 'craquer une allumette', 'mot'
  UNION ALL SELECT 'to give sb a light', 'donner du feu à qn', 'mot'
  UNION ALL SELECT 'a heavy smoker / a chain-smoker', 'un fumeur invétéré / un gros fumeur', 'mot'
  UNION ALL SELECT 'to chain-smoke', 'fumer cigarette sur cigarette', 'mot'
  UNION ALL SELECT 'to inhale the smoke', 'avaler la fumée', 'mot'
  UNION ALL SELECT 'tobacco addiction / nicotine addiction', 'la dépendance tabagique / le tabagisme', 'mot'
  UNION ALL SELECT 'passive smoking', 'le tabagisme passif', 'mot'
  UNION ALL SELECT 'a non-smoker', 'un non-fumeur', 'mot'
  UNION ALL SELECT 'a specialist in tobacco addiction', 'un tabacologue', 'mot'
  UNION ALL SELECT 'lung cancer / throat cancer', 'le cancer du poumon / de la gorge', 'mot'
  UNION ALL SELECT 'to stop / to give up / to quit smoking', 'arrêter de fumer', 'mot'
  UNION ALL SELECT 'a vaper / vaping / e-smoking', 'un vapoteur / le vapotage', 'mot'
  UNION ALL SELECT 'to vape / to smoke e-cigarettes', 'vapoter', 'mot'
  UNION ALL SELECT 'a nicotine patch', 'un patch antitabac', 'mot'
  UNION ALL SELECT 'an anti-smoking campaign', 'une campagne antitabac', 'mot'
  UNION ALL SELECT 'a tobacco ad', 'une publicité pour le tabac', 'mot'
  UNION ALL SELECT 'to ban cigarette advertising', 'interdire la publicité pour le tabac', 'mot'
  UNION ALL SELECT 'to introduce plain cigarette packaging', 'instaurer le paquet neutre', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'tobacco / mild tobacco' AS terme, 'Unlike Covid-19 or Aids, tobacco-related diseases don’t come from a virus but from an industry.' AS phrase, 'Contrairement à la Covid-19 ou au sida, les maladies imputables au tabac ne viennent pas d’un virus mais d’une industrie.' AS traduction, 0 AS position
  UNION ALL SELECT 'a cigar / a pipe', 'They have decided to launch a new crusade against cigarette smoking.', 'Ils ont décidé de repartir en guerre contre le tabagisme.', 0
  UNION ALL SELECT 'a cigar / a pipe', 'Sharp rises in cigarette prices seem to have a major deterrent effect.', 'De fortes hausses du prix des cigarettes semblent avoir un effet dissuasif important.', 1
  UNION ALL SELECT 'tobacco addiction / nicotine addiction', 'America is fighting tobacco addiction at home but is the biggest exporter of lung cancer.', 'L’Amérique lutte contre le tabagisme chez elle, mais c’est elle qui est le plus grand exportateur de cancer du poumon.', 0
  UNION ALL SELECT 'lung cancer / throat cancer', 'Not only can cigarette smoking cause lung cancer but it can also cause heart disease and emphysema.', 'Le tabac peut non seulement causer le cancer du poumon, mais il peut aussi causer des maladies cardiaques ou de l’emphysème.', 0
  UNION ALL SELECT 'a vaper / vaping / e-smoking', 'He smokes like a chimney but he is determined to try vaping.', 'Il fume comme un pompier mais il est décidé à essayer le vapotage.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 95. La sexualité
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La sexualité', 'Vocabulaire thématique n° 95 · La santé', NULL, 195 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La sexualité' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La sexualité' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'heterosexuality / a heterosexual' AS terme, 'l’hétérosexualité / un hétérosexuel' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be heterosexual / to be straight', 'être hétérosexuel', 'mot'
  UNION ALL SELECT 'to be bisexual', 'être bi', 'mot'
  UNION ALL SELECT 'homosexuality / gayness', 'l’homosexualité (masculine)', 'mot'
  UNION ALL SELECT 'a gay / a homosexual', 'un homosexuel (un homme)', 'mot'
  UNION ALL SELECT 'to be gay / to be homosexual', 'être homosexuel (pour un homme)', 'mot'
  UNION ALL SELECT 'the gay community', 'la communauté homosexuelle', 'mot'
  UNION ALL SELECT 'gay rights', 'les droits des homosexuels', 'mot'
  UNION ALL SELECT 'gay activists', 'les défenseurs de l’homosexualité', 'mot'
  UNION ALL SELECT 'a lesbian', 'une homosexuelle / une lesbienne', 'mot'
  UNION ALL SELECT 'the LGBT community', 'la communauté LGBT', 'mot'
  UNION ALL SELECT 'same-sex marriage', 'le mariage homosexuel / pour tous', 'mot'
  UNION ALL SELECT 'to come out (of the closet)', 'révéler son homosexualité', 'mot'
  UNION ALL SELECT 'homophobia', 'l’homophobie', 'mot'
  UNION ALL SELECT 'tolerance / intolerance', 'la tolérance / l’intolérance', 'mot'
  UNION ALL SELECT 'sexual orientation / preference', 'l’orientation sexuelle', 'mot'
  UNION ALL SELECT 'sexual intercourse / relationships', 'les rapports / relations sexuel(le)s', 'mot'
  UNION ALL SELECT 'a sexual partner', 'un partenaire sexuel', 'mot'
  UNION ALL SELECT 'a sexual experience', 'une expérience sexuelle', 'mot'
  UNION ALL SELECT 'sex education', 'l’éducation sexuelle', 'mot'
  UNION ALL SELECT 'to be sexually active', 'avoir une activité sexuelle', 'mot'
  UNION ALL SELECT '(sexual) desire', 'le désir', 'mot'
  UNION ALL SELECT 'to sleep with sb', 'coucher avec qn', 'mot'
  UNION ALL SELECT 'to make love (with sb)', 'faire l’amour (avec qn)', 'mot'
  UNION ALL SELECT 'to have sex (with sb)', 'avoir des rapports sexuels (avec qn)', 'mot'
  UNION ALL SELECT 'to fuck / to have it off', 'baiser / s’envoyer en l’air', 'mot'
  UNION ALL SELECT 'to have an orgasm / to come', 'avoir un orgasme / jouir', 'mot'
  UNION ALL SELECT 'impotence / infertility', 'l’impuissance / la stérilité', 'mot'
  UNION ALL SELECT 'casual sex', 'les rapports sexuels occasionnels', 'mot'
  UNION ALL SELECT 'safe sex / unprotected sex', 'les rapports protégés / non protégés', 'mot'
  UNION ALL SELECT 'contraception', 'la contraception', 'mot'
  UNION ALL SELECT 'a contraceptive device', 'un moyen de contraception', 'mot'
  UNION ALL SELECT 'an IUD / a coil / a loop', 'un dispositif intra-utérin / un stérilet', 'mot'
  UNION ALL SELECT 'to be on the pill', 'prendre la pilule', 'mot'
  UNION ALL SELECT 'virginity / to be a virgin', 'la virginité / être vierge', 'mot'
  UNION ALL SELECT 'teenage sex', 'le sexe chez les ados', 'mot'
  UNION ALL SELECT 'premarital sex / extramarital sex', 'le sexe avant le mariage / hors mariage', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'same-sex marriage' AS terme, 'France has become the 14th country to legalize same-sex marriage.' AS phrase, 'La France est devenue le quatorzième pays à légaliser le mariage homosexuel.' AS traduction, 0 AS position
  UNION ALL SELECT 'to have sex (with sb)', 'Today people have sex for recreation rather than for procreation.', 'Aujourd’hui, les gens font plus l’amour par plaisir que pour avoir des enfants.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 96. La vieillesse
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La vieillesse', 'Vocabulaire thématique n° 96 · La santé', NULL, 196 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La vieillesse' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La vieillesse' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'the old / old people / the elderly' AS terme, 'les personnes âgées' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an old man / an old lady', 'un vieil homme / une vieille dame', 'mot'
  UNION ALL SELECT 'a senior citizen / a third-ager / a senior (US)', 'une personne du troisième âge', 'mot'
  UNION ALL SELECT 'to grow old / to get old', 'vieillir', 'mot'
  UNION ALL SELECT 'to be getting on in years', 'prendre de l’âge', 'mot'
  UNION ALL SELECT 'the over-70s', 'les plus de 70 ans', 'mot'
  UNION ALL SELECT 'a seventy-year-old man', 'un septuagénaire', 'mot'
  UNION ALL SELECT 'an eighty-year-old man', 'un octogénaire', 'mot'
  UNION ALL SELECT 'a centenarian', 'un centenaire', 'mot'
  UNION ALL SELECT 'to go grey', 'grisonner', 'mot'
  UNION ALL SELECT 'a white-haired man', 'un homme aux cheveux blancs', 'mot'
  UNION ALL SELECT 'to have white hair', 'avoir les cheveux blancs', 'mot'
  UNION ALL SELECT 'to be bald / baldness', 'être chauve / la calvitie', 'mot'
  UNION ALL SELECT 'a wrinkle / a line', 'une ride', 'mot'
  UNION ALL SELECT 'the infirmities of old age', 'les infirmités de la vieillesse', 'mot'
  UNION ALL SELECT 'vulnerable', 'vulnérable', 'mot'
  UNION ALL SELECT 'disabled', 'handicapé', 'mot'
  UNION ALL SELECT 'a Zimmer frame / a walking frame', 'un déambulateur', 'mot'
  UNION ALL SELECT 'a wheelchair', 'une chaise roulante', 'mot'
  UNION ALL SELECT 'weakness / weak / to weaken', 'la faiblesse / faible / s’affaiblir', 'mot'
  UNION ALL SELECT 'illness / sickness', 'la maladie', 'mot'
  UNION ALL SELECT 'to be in good health / in poor health', 'être en bonne / mauvaise santé', 'mot'
  UNION ALL SELECT 'to die of / to die from', 'mourir de', 'mot'
  UNION ALL SELECT 'senility / senile', 'la sénilité / sénile', 'mot'
  UNION ALL SELECT 'to lose one’s memory', 'perdre la mémoire', 'mot'
  UNION ALL SELECT 'memory loss', 'la perte de mémoire', 'mot'
  UNION ALL SELECT 'to require special care', 'nécessiter des soins particuliers', 'mot'
  UNION ALL SELECT 'to be bed-ridden', 'être grabataire', 'mot'
  UNION ALL SELECT 'a home for the aged', 'une maison de retraite', 'mot'
  UNION ALL SELECT 'a nursing home / an old people’s home', 'une maison médicalisée', 'mot'
  UNION ALL SELECT 'home health care', 'l’hospitalisation à domicile', 'mot'
  UNION ALL SELECT 'geriatrics', 'la gériatrie', 'mot'
  UNION ALL SELECT 'a gerontologist / a geriatrician', 'un gérontologue', 'mot'
  UNION ALL SELECT 'agism / ageism / age discrimination', 'l’âgisme / le racisme anti-vieux', 'mot'
  UNION ALL SELECT 'to be rejected by society', 'être rejeté par la société', 'mot'
  UNION ALL SELECT 'grey power', 'le pouvoir économique des personnes âgées', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the old / old people / the elderly' AS terme, 'The life expectancy and the quality of life of old people depend in large part on how much money they have.' AS phrase, 'L’espérance de vie et la qualité de vie des personnes âgées dépendent essentiellement de l’argent qu’elles ont.' AS traduction, 0 AS position
  UNION ALL SELECT 'the old / old people / the elderly', 'The elderly are regularly accused of being privileged and of costing the nation a lot of money.', 'Les personnes âgées sont régulièrement accusées d’être des privilégiées et de coûter très cher à la nation.', 1
  UNION ALL SELECT 'a senior citizen / a third-ager / a senior (US)', 'Senior citizens are a force to be reckoned with.', 'Le troisième âge représente une force avec laquelle il faut compter.', 0
  UNION ALL SELECT 'a senior citizen / a third-ager / a senior (US)', 'The market is getting round to realising that third-agers have more money than any other age group.', 'Le marché commence à se rendre compte que les seniors ont plus d’argent que toutes les autres tranches d’âge.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 97. Comment vivre jusqu’à cent ans
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Comment vivre jusqu’à cent ans', 'Vocabulaire thématique n° 97 · La santé', NULL, 197 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Comment vivre jusqu’à cent ans' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Comment vivre jusqu’à cent ans' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'La santé', 'import' FROM (
  SELECT 'a centenerian' AS terme, 'un centenaire' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be in good health / to be healthy', 'être en bonne santé', 'mot'
  UNION ALL SELECT 'healthy living', 'un mode de vie sain', 'mot'
  UNION ALL SELECT 'to stay healthy', 'rester en bonne santé', 'mot'
  UNION ALL SELECT 'to be fit for life', 'être en forme toute sa vie', 'mot'
  UNION ALL SELECT 'to live longer', 'vivre plus longtemps', 'mot'
  UNION ALL SELECT 'to slow down the ageing process', 'ralentir le processus de vieillissement', 'mot'
  UNION ALL SELECT 'antiageing medicine', 'la médecine anti-âge', 'mot'
  UNION ALL SELECT 'vitamins / minerals', 'des vitamines / des minéraux', 'mot'
  UNION ALL SELECT '(dietary) fibre', 'des fibres (alimentaires)', 'mot'
  UNION ALL SELECT 'calcium', 'du calcium', 'mot'
  UNION ALL SELECT 'health food(s)', 'des aliments diététiques', 'mot'
  UNION ALL SELECT 'a calorie / calorific', 'une calorie / calorique', 'mot'
  UNION ALL SELECT 'the food value / the nutritional value', 'la valeur nutritive', 'mot'
  UNION ALL SELECT 'to eat / to drink in moderation', 'manger / boire avec modération', 'mot'
  UNION ALL SELECT 'to eat right', 'se nourrir convenablement', 'mot'
  UNION ALL SELECT 'to eat smart', 'manger malin', 'mot'
  UNION ALL SELECT 'to adopt a flexitarian diet', 'adopter un régime flexitarien', 'mot'
  UNION ALL SELECT 'to avoid fattening food', 'éviter la nourriture qui fait grossir', 'mot'
  UNION ALL SELECT 'antioxidants', 'les antioxydants', 'mot'
  UNION ALL SELECT 'a low cholesterol level', 'un taux de cholestérol peu élevé', 'mot'
  UNION ALL SELECT 'to eat tomatoes', 'manger des tomates', 'mot'
  UNION ALL SELECT 'spinach', 'des épinards', 'mot'
  UNION ALL SELECT 'broccoli', 'du brocoli', 'mot'
  UNION ALL SELECT 'salmon', 'du saumon', 'mot'
  UNION ALL SELECT 'herring / mackerel', 'du hareng / du maquereau', 'mot'
  UNION ALL SELECT 'garlic', 'de l’ail', 'mot'
  UNION ALL SELECT 'vegetables', 'des légumes', 'mot'
  UNION ALL SELECT 'fruit(s)', 'des fruits', 'mot'
  UNION ALL SELECT 'lean meat', 'de la viande maigre', 'mot'
  UNION ALL SELECT 'cereals', 'des céréales', 'mot'
  UNION ALL SELECT 'to be rich in Omega 3 / in proteins', 'être riche en Oméga 3 / en protéines', 'mot'
  UNION ALL SELECT 'to quit smoking / to give up smoking', 'arrêter de fumer', 'mot'
  UNION ALL SELECT 'to watch one’s weight', 'surveiller son poids', 'mot'
  UNION ALL SELECT 'to take it easy', 'ne pas s’énerver', 'mot'
  UNION ALL SELECT 'to train one’s brain', 'entraîner son cerveau', 'mot'
  UNION ALL SELECT 'to control one’s anger', 'contrôler sa colère', 'mot'
  UNION ALL SELECT 'to exercise / to do exercise', 'faire de l’exercice', 'mot'
  UNION ALL SELECT 'to burn off calories', 'brûler des calories', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to be in good health / to be healthy' AS terme, 'The most immediate benefit from adopting a healthy diet is that it can lower blood pressure.' AS phrase, 'Adopter une alimentation saine peut avoir comme bienfait le plus immédiat une baisse de la tension artérielle.' AS traduction, 0 AS position
  UNION ALL SELECT 'broccoli', 'A number of studies have linked regular consumption of broccoli to a reduced risk of breast, colon and stomach cancers.', 'Un certain nombre d’études ont établi un lien entre une consommation régulière de brocoli et une diminution du risque de cancer du sein, du colon et de l’estomac.', 0
  UNION ALL SELECT 'garlic', 'Scientists are fairly confident that garlic protects the heart and has antibacterial and antifungal powers.', 'Les scientifiques sont presque sûrs que l’ail protège le cœur et a des vertus antibactériennes et antifongiques.', 0
  UNION ALL SELECT 'vegetables', 'Can eating 5 portions of fruit and vegetables a day prevent disease?', 'Manger 5 fruits et légumes par jour peut-il empêcher les maladies ?', 0
  UNION ALL SELECT 'to exercise / to do exercise', 'Studies show that walking may be the best exercise for reducing the risk of heart disease, stroke and diabetes.', 'Des études montrent que la marche est peut-être le meilleur exercice pour réduire le risque de maladie cardiaque, d’attaque cérébrale et de diabète.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 98. Le sport
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le sport', 'Vocabulaire thématique n° 98 · Sport et loisirs', NULL, 198 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le sport' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le sport' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'to do sport / to play sport' AS terme, 'faire du sport' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to be keen on sport', 'aimer le sport', 'mot'
  UNION ALL SELECT 'to exercise', 'faire de l’exercice', 'mot'
  UNION ALL SELECT 'to be sporty', 'être sportif', 'mot'
  UNION ALL SELECT 'a sportsman', 'un sportif', 'mot'
  UNION ALL SELECT 'a sportswoman', 'une sportive', 'mot'
  UNION ALL SELECT 'a sports buff', 'un(e) mordu(e) de sport', 'mot'
  UNION ALL SELECT 'to be obsessed with sport', 'être obsédé(e) par le sport', 'mot'
  UNION ALL SELECT 'recreational sports', 'le sport loisir', 'mot'
  UNION ALL SELECT 'competitive sports', 'le sport de compétition', 'mot'
  UNION ALL SELECT 'professional sports', 'le sport professionnel', 'mot'
  UNION ALL SELECT 'individual sports', 'les sports individuels', 'mot'
  UNION ALL SELECT 'team sports', 'les sports d’équipe', 'mot'
  UNION ALL SELECT 'indoor / outdoor sports', 'les sports d’intérieur / d’extérieur', 'mot'
  UNION ALL SELECT 'winter sports', 'les sports d’hiver', 'mot'
  UNION ALL SELECT 'water sports', 'les sports nautiques', 'mot'
  UNION ALL SELECT 'racket sports', 'les sports de raquettes', 'mot'
  UNION ALL SELECT 'skiing', 'le ski', 'mot'
  UNION ALL SELECT 'horseriding', 'l’équitation', 'mot'
  UNION ALL SELECT 'walking', 'la marche', 'mot'
  UNION ALL SELECT 'swimming', 'la natation', 'mot'
  UNION ALL SELECT 'cycling', 'le cyclisme / le vélo', 'mot'
  UNION ALL SELECT 'hiking', 'la randonnée', 'mot'
  UNION ALL SELECT 'a sports centre', 'une salle omnisports', 'mot'
  UNION ALL SELECT 'sports facilities', 'des installations sportives', 'mot'
  UNION ALL SELECT 'a fitness centre', 'un centre de remise en forme', 'mot'
  UNION ALL SELECT 'to keep fit', 'rester en forme', 'mot'
  UNION ALL SELECT 'to improve one’s fitness', 'améliorer sa condition physique', 'mot'
  UNION ALL SELECT 'to age well', 'bien vieillir', 'mot'
  UNION ALL SELECT 'to convey values', 'véhiculer des valeurs', 'mot'
  UNION ALL SELECT 'courage / respect', 'le courage / le respect', 'mot'
  UNION ALL SELECT 'solidarity', 'la solidarité', 'mot'
  UNION ALL SELECT 'sacrifice', 'le sacrifice', 'mot'
  UNION ALL SELECT 'team spirit', 'l’esprit d’équipe', 'mot'
  UNION ALL SELECT 'fair play', 'le fair play', 'mot'
  UNION ALL SELECT 'to play by the rules', 'jouer en respectant les règles', 'mot'
  UNION ALL SELECT 'to show sportsmanship', 'faire preuve d’esprit sportif', 'mot'
  UNION ALL SELECT 'not to cheat', 'ne pas tricher', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to do sport / to play sport' AS terme, 'Most people do sport for the fun of it, for the love of the game and for the friendly atmosphere between the participants.' AS phrase, 'La plupart des gens font du sport pour s’amuser, pour l’amour du jeu et pour l’ambiance conviviale entre les participants.' AS traduction, 0 AS position
  UNION ALL SELECT 'to exercise', 'Doctors recommend people to exercise several times a week and to walk 30 minutes a day, no matter how old they are.', 'Les docteurs recommandent aux gens de faire de l’exercice plusieurs fois par semaine et de marcher 30 minutes par jour, quel que soit leur âge.', 0
  UNION ALL SELECT 'to be sporty', 'The virtues of sport are immense. It does you good physically and mentally.', 'Les vertus du sport sont immenses. Il vous fait du bien physiquement et mentalement.', 0
  UNION ALL SELECT 'to be sporty', 'Sport often enables people to unwind, to forget their daily worries and to break with the daily routine of life for a few hours.', 'Le sport permet souvent aux gens de décompresser, d’oublier leurs soucis quotidiens et de sortir de la routine quotidienne pendant quelques heures.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 99. Les jeux olympiques
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les jeux olympiques', 'Vocabulaire thématique n° 99 · Sport et loisirs', NULL, 199 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les jeux olympiques' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les jeux olympiques' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'the Olympics / the Games' AS terme, 'les Jeux olympiques' AS traduction, 'mot' AS type
  UNION ALL SELECT '“Citius, Altius, Fortius”', '« plus vite / plus haut / plus fort »', 'mot'
  UNION ALL SELECT 'the Winter / Summer Games', 'les Jeux d’hiver / d’été', 'mot'
  UNION ALL SELECT 'the Paralympics', 'les Jeux paralympiques', 'mot'
  UNION ALL SELECT 'the greatest show on earth', 'le plus grand spectacle au monde', 'mot'
  UNION ALL SELECT 'to host the Games', 'accueillir les Jeux', 'mot'
  UNION ALL SELECT 'the host city', 'la ville organisatrice', 'mot'
  UNION ALL SELECT 'to stage the Games', 'organiser les Jeux', 'mot'
  UNION ALL SELECT 'the International Olympic Committee', 'le Comité international olympique', 'mot'
  UNION ALL SELECT 'to bribe an IOC member', 'corrompre un membre du CIO', 'mot'
  UNION ALL SELECT 'the opening ceremony', 'la cérémonie d’ouverture', 'mot'
  UNION ALL SELECT 'the Olympic torch / spirit', 'la flamme / l’esprit olympique', 'mot'
  UNION ALL SELECT 'the Olympic stadium', 'le stade olympique', 'mot'
  UNION ALL SELECT 'the Olympic rings', 'les anneaux olympiques', 'mot'
  UNION ALL SELECT 'the closing ceremony', 'la cérémonie de clôture', 'mot'
  UNION ALL SELECT 'to participate in / to take part in', 'participer à', 'mot'
  UNION ALL SELECT 'to compete', 'concourir', 'mot'
  UNION ALL SELECT 'clean games', 'des jeux sans dopage', 'mot'
  UNION ALL SELECT 'on your marks, get set, go', 'à vos marques / prêts / partez', 'mot'
  UNION ALL SELECT 'an event', 'une compétition', 'mot'
  UNION ALL SELECT 'an athlete', 'un athlète', 'mot'
  UNION ALL SELECT 'a DSD athlete (a female athlete with Differences of Sexual Development)', 'une athlète intersexe / une athlète DSD', 'mot'
  UNION ALL SELECT 'track and field events', 'l’athlétisme', 'mot'
  UNION ALL SELECT 'the Olympic gold rush', 'la ruée vers l’or olympique', 'mot'
  UNION ALL SELECT 'a strong contender for a medal', 'un sérieux prétendant à une médaille', 'mot'
  UNION ALL SELECT 'to be the one to beat', 'être l’homme / la femme à battre', 'mot'
  UNION ALL SELECT 'a gold / silver / bronze medal', 'une médaille d’or / d’argent / de bronze', 'mot'
  UNION ALL SELECT 'a gold medallist', 'un médaillé d’or', 'mot'
  UNION ALL SELECT 'the Olympic podium', 'le podium olympique', 'mot'
  UNION ALL SELECT 'to play the national anthem', 'jouer l’hymne national', 'mot'
  UNION ALL SELECT 'to produce heroes', 'produire des héros', 'mot'
  UNION ALL SELECT 'to generate millions of dollars', 'rapporter des millions de dollars', 'mot'
  UNION ALL SELECT 'to get too commercial', 'devenir trop commercial', 'mot'
  UNION ALL SELECT 'TV rights', 'les droits de télévision', 'mot'
  UNION ALL SELECT 'to be covered by the media', 'être couvert par les médias', 'mot'
  UNION ALL SELECT 'new facilities', 'de nouvelles installations', 'mot'
  UNION ALL SELECT 'an amazing cash bonanza', 'une manne financière incroyable', 'mot'
  UNION ALL SELECT 'a financial disaster', 'une catastrophe financière', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the Olympics / the Games' AS terme, 'The Games receive widespread media coverage all over the world.' AS phrase, 'Les Jeux ont une couverture médiatique énorme dans le monde entier.' AS traduction, 0 AS position
  UNION ALL SELECT 'the Olympics / the Games', 'Some say that the Games are no purer than the world from which they are supposed to be a respite.', 'Certains disent que les Jeux ne sont guère plus purs que le monde dont ils sont censés nous éloigner temporairement.', 1
  UNION ALL SELECT 'to compete', 'Few athletes expect to win a medal, yet they go for the honour of competing for their country.', 'Peu d’athlètes espèrent gagner une médaille, pourtant ils vont aux Jeux pour l’honneur de concourir pour leur pays.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 100. Le football
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le football', 'Vocabulaire thématique n° 100 · Sport et loisirs', NULL, 200 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le football' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le football' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'football / soccer' AS terme, 'le football' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to play football', 'jouer au football', 'mot'
  UNION ALL SELECT 'a football player / a footballer', 'un footballeur', 'mot'
  UNION ALL SELECT 'a football star', 'une star du ballon rond', 'mot'
  UNION ALL SELECT 'a football', 'un ballon de football', 'mot'
  UNION ALL SELECT 'a (football) club', 'un club (de football)', 'mot'
  UNION ALL SELECT 'a (football) team', 'une équipe (de football)', 'mot'
  UNION ALL SELECT 'a (football) pitch / field / ground', 'un terrain (de football)', 'mot'
  UNION ALL SELECT 'the stadium', 'le stade', 'mot'
  UNION ALL SELECT 'a (football) match', 'un match (de football)', 'mot'
  UNION ALL SELECT 'football boots', 'des chaussures de football', 'mot'
  UNION ALL SELECT 'a shirt', 'un maillot', 'mot'
  UNION ALL SELECT '(a pair of) shorts', 'un short', 'mot'
  UNION ALL SELECT 'to kick the ball', 'frapper le ballon', 'mot'
  UNION ALL SELECT 'to score a goal', 'marquer un but', 'mot'
  UNION ALL SELECT 'a goalkeeper', 'un gardien de but', 'mot'
  UNION ALL SELECT 'the referee / the ref / to referee', 'l’arbitre / arbitrer', 'mot'
  UNION ALL SELECT 'a line judge', 'un juge de touche', 'mot'
  UNION ALL SELECT 'to disallow a goal', 'refuser un but', 'mot'
  UNION ALL SELECT '(video) refereeing / VAR', 'l’arbitrage (vidéo) / la VAR', 'mot'
  UNION ALL SELECT 'to give a penalty / a free kick', 'accorder un penalty / un coup franc', 'mot'
  UNION ALL SELECT 'to be offside', 'être hors jeu', 'mot'
  UNION ALL SELECT 'a foul', 'une faute', 'mot'
  UNION ALL SELECT 'to be booked', 'recevoir un avertissement', 'mot'
  UNION ALL SELECT 'a yellow card / a red card', 'un carton jaune / un carton rouge', 'mot'
  UNION ALL SELECT 'to be sent off', 'être expulsé', 'mot'
  UNION ALL SELECT 'the World Cup (final)', '(la finale de) la Coupe du monde', 'mot'
  UNION ALL SELECT 'the World Cup frenzy', 'l’engouement pour la Coupe du monde', 'mot'
  UNION ALL SELECT 'the F.A. Cup final', 'la finale de la Coupe d’Angleterre', 'mot'
  UNION ALL SELECT 'to be broadcast live', 'être retransmis en direct', 'mot'
  UNION ALL SELECT 'a football fan / a football supporter', 'un supporter', 'mot'
  UNION ALL SELECT 'to do the pools', 'faire le concours de pronostics', 'mot'
  UNION ALL SELECT 'hooliganism / a hooligan', 'le hooliganisme / un hooligan', 'mot'
  UNION ALL SELECT 'a trouble maker / a rioter', 'un fauteur de troubles / un vandale', 'mot'
  UNION ALL SELECT 'vandalism', 'le vandalisme', 'mot'
  UNION ALL SELECT 'to ransack shops', 'saccager des boutiques', 'mot'
  UNION ALL SELECT 'disturbances', 'des bagarres', 'mot'
  UNION ALL SELECT 'to be a disgrace to the nation', 'être une honte pour le pays', 'mot'
  UNION ALL SELECT 'to crack down on football', 'réprimer la violence dans', 'mot'
  UNION ALL SELECT 'violence', 'le football', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'football / soccer' AS terme, 'Football receives more and more media coverage.' AS phrase, 'Le football a une couverture médiatique de plus en plus importante.' AS traduction, 0 AS position
  UNION ALL SELECT 'football / soccer', 'There is so much money at stake that football cannot be just a game.', 'Il y a tant d’argent à gagner que le football ne peut pas être seulement un jeu.', 1
  UNION ALL SELECT 'a football', 'Football used to have educational values but is now ruled by money.', 'Le football avait naguère des valeurs éducatives mais il est aujourd’hui régi par l’argent.', 0
  UNION ALL SELECT 'a football', 'It may be just a game, but pride and prejudice sometimes turn a mere football match into a matter of international machismo.', 'Ce n’est peut-être qu’un jeu, mais l’orgueil et les préjugés transforment parfois un simple match de football en une affaire de machisme international.', 1
  UNION ALL SELECT 'a (football) pitch / field / ground', 'Ancient rivalries resurface and long-ago wars are refought, making the field of play a metaphor for a field of battle.', 'Les vieilles rivalités resurgissent et les guerres d’antan sont refaites, le terrain de jeu faisant office métaphoriquement de champ de bataille.', 0
  UNION ALL SELECT 'a (football) match', 'The violent situation at some football matches is only a reflection of what can be witnessed in the playgrounds of some schools.', 'La violence lors de certains matchs de football ne fait que refléter ce qu’on peut voir dans certaines cours de récréation à l’école.', 0
  UNION ALL SELECT 'a (football) match', 'Big matches enable people to forget their daily worries.', 'Les grands matchs permettent aux gens d’oublier leurs soucis quotidiens.', 1
  UNION ALL SELECT '(video) refereeing / VAR', 'Some matches get out of hand because of a refereeing mistake. That can be avoided thanks to instant video replay.', 'Certains matchs dégénèrent à cause d’une erreur d’arbitrage. Cela peut être évité par le recours immédiat à la vidéo.', 0
  UNION ALL SELECT 'the World Cup (final)', 'One of the miracles performed by football is to provide collective emotions. Who will ever forget France’s triumph in the 1998 World Cup?', 'L’un des miracles du football est de procurer des émotions collectives. Qui oubliera jamais le triomphe de la France à la Coupe du monde de 1998 ?', 0
  UNION ALL SELECT 'a trouble maker / a rioter', 'Why not make the rioters break rocks and build roads?', 'Pourquoi ne pas obliger les vandales à casser des cailloux et à construire des routes ?', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 101. Les sports extrêmes
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les sports extrêmes', 'Vocabulaire thématique n° 101 · Sport et loisirs', NULL, 201 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les sports extrêmes' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les sports extrêmes' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'to like taking risks' AS terme, 'avoir le goût du risque' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to have a taste for adventure', 'avoir le goût de l’aventure', 'mot'
  UNION ALL SELECT 'to be adventurous', 'aimer l’aventure', 'mot'
  UNION ALL SELECT 'risk taking', 'la prise de risque(s)', 'mot'
  UNION ALL SELECT 'a risk taker', 'un preneur de risques', 'mot'
  UNION ALL SELECT 'a daredevil', 'un casse-cou', 'mot'
  UNION ALL SELECT 'to risk one’s life / to risk one’s neck', 'risquer sa vie / risquer sa peau', 'mot'
  UNION ALL SELECT 'to put one’s life at risk', 'mettre sa vie en danger', 'mot'
  UNION ALL SELECT 'to do sth at the risk of one’s life', 'faire qch au péril de sa vie', 'mot'
  UNION ALL SELECT 'to get the adrenalin going', 'avoir une montée d’adrénaline', 'mot'
  UNION ALL SELECT 'a thrill seeker', 'un amateur de sensations fortes', 'mot'
  UNION ALL SELECT 'to get a thrill / a kick out of sth', 'se donner des sensations fortes', 'mot'
  UNION ALL SELECT 'to like thrills and spills / thrills and chills', 'aimer se faire peur', 'mot'
  UNION ALL SELECT 'to push the danger button', 'rechercher le danger', 'mot'
  UNION ALL SELECT 'to court danger / death', 'braver le danger / la mort', 'mot'
  UNION ALL SELECT 'to flirt with death', 'courtiser la mort', 'mot'
  UNION ALL SELECT 'to play with danger / with fire', 'jouer avec le feu', 'mot'
  UNION ALL SELECT 'risk-taking behaviour', 'un comportement à risques', 'mot'
  UNION ALL SELECT 'to take extreme chances', 'prendre des risques extrêmes', 'mot'
  UNION ALL SELECT 'to live dangerously', 'vivre dangereusement', 'mot'
  UNION ALL SELECT 'to live life on the edge', 'jouer sa vie à quitte ou double', 'mot'
  UNION ALL SELECT 'BASE jumping', 'le base jump', 'mot'
  UNION ALL SELECT 'bungee jumping', 'le saut à l’élastique', 'mot'
  UNION ALL SELECT 'snowboarding', 'le snowboard', 'mot'
  UNION ALL SELECT 'ice climbing', 'l’escalade des murs de glace', 'mot'
  UNION ALL SELECT 'rock climbing', 'l’escalade', 'mot'
  UNION ALL SELECT 'mountaineering', 'l’alpinisme', 'mot'
  UNION ALL SELECT 'paragliding', 'le parapente', 'mot'
  UNION ALL SELECT 'hang-gliding', 'le deltaplane', 'mot'
  UNION ALL SELECT 'scuba diving', 'la plongée sous-marine', 'mot'
  UNION ALL SELECT 'apnoea diving', 'la plongée en apnée', 'mot'
  UNION ALL SELECT 'to dive without a breathing apparatus', 'plonger en apnée', 'mot'
  UNION ALL SELECT '(whitewater) rafting', 'le rafting', 'mot'
  UNION ALL SELECT 'abseiling / (US) rappelling', 'la descente en rappel', 'mot'
  UNION ALL SELECT 'skydiving', 'le parachutisme en chute libre', 'mot'
  UNION ALL SELECT 'caving / potholing', 'la spéléologie', 'mot'
  UNION ALL SELECT 'canyoning', 'le canyoning', 'mot'
  UNION ALL SELECT 'off-piste skiing', 'le ski hors piste', 'mot'
  UNION ALL SELECT 'extreme biking', 'le VTT extrême', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to court danger / death' AS terme, 'In October 2012 Felix Baumgartner became the first man to break the sound barrier with a death-defying 24-mile skydive.' AS phrase, 'En octobre 2012, Felix Baumgartner est devenu le premier homme à franchir le mur du son, bravant la mort en effectuant un saut en chute libre de 39 km.' AS traduction, 0 AS position
  UNION ALL SELECT 'extreme biking', 'Extreme biking is an activity without margin for error. There are no second chances.', 'Le VTT extrême est une activité où on n’a pas droit à l’erreur. On n’a pas de deuxième chance.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 102. Sport, technologie et argent
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Sport, technologie et argent', 'Vocabulaire thématique n° 102 · Sport et loisirs', NULL, 202 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Sport, technologie et argent' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Sport, technologie et argent' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'to be reliant on technology' AS terme, 'dépendre de la technologie' AS traduction, 'mot' AS type
  UNION ALL SELECT 'technological improvements', 'des améliorations technologiques', 'mot'
  UNION ALL SELECT 'the triumph of the machines', 'le triomphe des machines', 'mot'
  UNION ALL SELECT 'a bamboo pole', 'une perche en bambou', 'mot'
  UNION ALL SELECT 'a glass-fibre pole', 'une perche en fibre de verre', 'mot'
  UNION ALL SELECT 'a neoprene swimsuit', 'une combinaison en néoprène', 'mot'
  UNION ALL SELECT 'a carbon-fibre racket', 'une raquette en fibre de carbone', 'mot'
  UNION ALL SELECT 'a titanium racket', 'une raquette en titanium', 'mot'
  UNION ALL SELECT 'the extra power of the new rackets', 'la puissance supplémentaire des nouvelles raquettes', 'mot'
  UNION ALL SELECT 'to hit the ball harder', 'frapper plus fort dans la balle', 'mot'
  UNION ALL SELECT 'an improved bike', 'une bicyclette perfectionnée', 'mot'
  UNION ALL SELECT 'an ultra-light bike', 'une bicyclette ultra-légère', 'mot'
  UNION ALL SELECT 'state-of-the-art skates', 'des patins haut de gamme', 'mot'
  UNION ALL SELECT 'improved equipment', 'des équipements perfectionnés', 'mot'
  UNION ALL SELECT 'to improve sb’s aerodynamic profile', 'améliorer le profil aérodynamique de qn', 'mot'
  UNION ALL SELECT 'to play for the love of sport', 'jouer pour l’amour du sport', 'mot'
  UNION ALL SELECT 'money is ruining sport', 'l’argent ruine le sport', 'mot'
  UNION ALL SELECT 'to make big money', 'gagner beaucoup d’argent', 'mot'
  UNION ALL SELECT 'a professional, a pro', 'un professionnel / un pro', 'mot'
  UNION ALL SELECT 'professionalism', 'le professionnalisme', 'mot'
  UNION ALL SELECT 'to turn pro', 'passer professionnel', 'mot'
  UNION ALL SELECT 'to sign a contract', 'signer un contrat', 'mot'
  UNION ALL SELECT 'prize money', 'l’argent (donné au vainqueur)', 'mot'
  UNION ALL SELECT 'an amateur', 'un amateur', 'mot'
  UNION ALL SELECT 'amateurism', 'l’amateurisme', 'mot'
  UNION ALL SELECT 'players’ salaries', 'les salaires des joueurs', 'mot'
  UNION ALL SELECT 'transfer fees', 'le montant d’un transfert', 'mot'
  UNION ALL SELECT 'unscrupulous agents', 'des agents peu scrupuleux', 'mot'
  UNION ALL SELECT 'a player’s career is short', 'la carrière d’un joueur est courte', 'mot'
  UNION ALL SELECT 'broadcasting rights', 'les droits de retransmission', 'mot'
  UNION ALL SELECT 'advertising', 'la publicité', 'mot'
  UNION ALL SELECT 'a billboard / a hoarding', 'un panneau publicitaire', 'mot'
  UNION ALL SELECT 'a sponsor', 'un sponsor / un parrain', 'mot'
  UNION ALL SELECT 'to sponsor a competition', 'sponsoriser une compétition', 'mot'
  UNION ALL SELECT 'the sponsorship of a sporting event', 'la sponsorisation d’un événement sportif', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'advertising' AS terme, 'Some football stars and tennis stars pocket huge sums of money thanks to advertising.' AS phrase, 'Certaines stars du ballon rond et de la petite balle jaune empochent des sommes considérables grâce à la publicité.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 103. Le dopage
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le dopage', 'Vocabulaire thématique n° 103 · Sport et loisirs', NULL, 203 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le dopage' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le dopage' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'to take drugs / to dope' AS terme, 'se doper' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a performance-enhancing drug', 'un (produit) dopant', 'mot'
  UNION ALL SELECT 'a banned substance', 'un produit interdit', 'mot'
  UNION ALL SELECT 'steroids', 'les anabolisants', 'mot'
  UNION ALL SELECT 'to take / to use creatine', 'se doper à la créatine', 'mot'
  UNION ALL SELECT 'blood doping', 'l’autotransfusion', 'mot'
  UNION ALL SELECT 'growth hormones', 'des hormones de croissance', 'mot'
  UNION ALL SELECT 'an energy builder / an energy drink', 'un tonique / une boisson énergisante', 'mot'
  UNION ALL SELECT 'testosterone', 'la testostérone', 'mot'
  UNION ALL SELECT 'to increase muscle bulk', 'augmenter la masse musculaire', 'mot'
  UNION ALL SELECT 'to increase stamina', 'accroître l’endurance', 'mot'
  UNION ALL SELECT 'a dietary / nutritional supplement', 'un complément alimentaire', 'mot'
  UNION ALL SELECT 'to cheat / a cheat', 'tricher / un tricheur', 'mot'
  UNION ALL SELECT 'a doping test / a drug(s) test', 'un contrôle antidopage', 'mot'
  UNION ALL SELECT 'to test positive for nandrolone', 'être contrôlé positif à la nandrolone', 'mot'
  UNION ALL SELECT 'to fail a doping test / a drug(s) test', 'être contrôlé positif', 'mot'
  UNION ALL SELECT 'to be stripped of one’s gold medal', 'être privé de sa médaille d’or', 'mot'
  UNION ALL SELECT 'to be banned for life', 'être suspendu à vie', 'mot'
  UNION ALL SELECT 'a repeat offender', 'un récidiviste', 'mot'
  UNION ALL SELECT 'to be disqualified', 'être disqualifié', 'mot'
  UNION ALL SELECT 'a clean / a dirty event', 'une compétition où les participants ne se dopent pas / se dopent', 'mot'
  UNION ALL SELECT 'a drug(s) scandal / a doping scandal', 'un scandale lié au dopage', 'mot'
  UNION ALL SELECT 'doping allegations / doping charges', 'des accusations de dopage', 'mot'
  UNION ALL SELECT 'an injection', 'une piqûre', 'mot'
  UNION ALL SELECT 'a foolproof test', 'un test infaillible', 'mot'
  UNION ALL SELECT 'undetectable drugs', 'des produits indétectables', 'mot'
  UNION ALL SELECT 'random testing', 'des contrôles inopinés', 'mot'
  UNION ALL SELECT 'to take a random test', 'se soumettre à un contrôle inopiné', 'mot'
  UNION ALL SELECT 'an out-of-competition test', 'un contrôle pendant les périodes d’entraînement', 'mot'
  UNION ALL SELECT 'an anti-doping official', 'un responsable de la lutte anti-dopage', 'mot'
  UNION ALL SELECT 'to be nailed / to be caught out', 'se faire prendre', 'mot'
  UNION ALL SELECT 'to have one’s name cleared', 'être blanchi', 'mot'
  UNION ALL SELECT 'to be a target of suspicion', 'être l’objet de soupçons', 'mot'
  UNION ALL SELECT 'to get away with it', 'passer à travers les mailles du filet', 'mot'
  UNION ALL SELECT 'a urine sample', 'un échantillon d’urine', 'mot'
  UNION ALL SELECT 'to eradicate the use of drugs', 'éradiquer le dopage', 'mot'
  UNION ALL SELECT 'to declare war on doping', 'déclarer la guerre au dopage', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to take drugs / to dope' AS terme, 'There is so much money at stake in some sports that some players may be tempted to take drugs designed to maximise performance.' AS phrase, 'L’argent à gagner dans certains sports est tel que certains joueurs peuvent être tentés de prendre des produits conçus pour optimiser les performances.' AS traduction, 0 AS position
  UNION ALL SELECT 'a performance-enhancing drug', 'The use of performance-enhancing drugs has long been one of the darkest aspects of sports.', 'L’utilisation de produits dopants est depuis longtemps l’un des aspects les plus sombres du sport.', 0
  UNION ALL SELECT 'a banned substance', 'He says he has never knowingly taken any banned substance.', 'Il dit qu’il n’a jamais pris sciemment de produits interdits.', 0
  UNION ALL SELECT 'growth hormones', 'Growth hormones help build muscle.', 'Les hormones de croissance contribuent à accroître la masse musculaire.', 0
  UNION ALL SELECT 'to cheat / a cheat', 'Some drugs are hard to detect and drug cheats often seem to be one step ahead of sports officials.', 'Certains produits sont difficiles à déceler et les tricheurs semblent souvent avoir un coup d’avance sur les instances du sport.', 0
  UNION ALL SELECT 'a clean / a dirty event', 'The vast majority of sportsmen and women want to play cleanly and fairly.', 'L’immense majorité des sportifs et des sportives veulent s’affronter loyalement sans se doper.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 104. Voyages et tourisme
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Voyages et tourisme', 'Vocabulaire thématique n° 104 · Sport et loisirs', NULL, 204 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Voyages et tourisme' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Voyages et tourisme' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'to travel (light)' AS terme, 'voyager (avec peu de bagages)' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a traveller', 'un voyageur', 'mot'
  UNION ALL SELECT 'a journey / a trip', 'un voyage', 'mot'
  UNION ALL SELECT 'to go on / to make a journey (to)', 'partir en voyage (pour)', 'mot'
  UNION ALL SELECT 'to go on / to take a trip (to)', 'partir en voyage (pour)', 'mot'
  UNION ALL SELECT 'a day trip', 'une excursion d’une journée', 'mot'
  UNION ALL SELECT 'a business / school trip', 'un voyage d’affaires / scolaire', 'mot'
  UNION ALL SELECT 'the outward journey', 'le voyage aller', 'mot'
  UNION ALL SELECT 'the return journey / the return trip', 'le voyage aller et retour', 'mot'
  UNION ALL SELECT 'a crossing', 'une traversée (maritime)', 'mot'
  UNION ALL SELECT 'a flight', 'un voyage (en avion)', 'mot'
  UNION ALL SELECT 'a tour', 'un voyage / un périple', 'mot'
  UNION ALL SELECT 'a world tour / a round-the-world trip', 'un tour du monde', 'mot'
  UNION ALL SELECT 'eco-tourism', 'le tourisme écologique', 'mot'
  UNION ALL SELECT 'to tour a country', 'visiter un pays', 'mot'
  UNION ALL SELECT 'a package tour', 'un voyage organisé', 'mot'
  UNION ALL SELECT 'to go on holiday / (US) on vacation', 'partir en vacances', 'mot'
  UNION ALL SELECT 'to go abroad for the holidays', 'partir en vacances à l’étranger', 'mot'
  UNION ALL SELECT 'to go on a cruise / a cruise passenger', 'faire une croisière / un croisiériste', 'mot'
  UNION ALL SELECT 'a travel agency / a travel bureau', 'une agence de voyages', 'mot'
  UNION ALL SELECT 'a tour operator', 'un voyagiste', 'mot'
  UNION ALL SELECT 'a brochure / a guidebook', 'une brochure / un guide (le livre)', 'mot'
  UNION ALL SELECT 'to book a seat', 'réserver une place', 'mot'
  UNION ALL SELECT 'to hire / to rent a car', 'louer une voiture', 'mot'
  UNION ALL SELECT 'to be travel-sick', 'avoir le mal des transports', 'mot'
  UNION ALL SELECT 'to be seasick', 'avoir le mal de mer', 'mot'
  UNION ALL SELECT 'to hitchhike', 'faire de l’auto-stop', 'mot'
  UNION ALL SELECT 'a passport / an identity card', 'un passeport / une carte d’identité', 'mot'
  UNION ALL SELECT 'luggage / (US) baggage', 'des bagages', 'mot'
  UNION ALL SELECT 'a case / a suitcase', 'une valise', 'mot'
  UNION ALL SELECT 'to pack (up) / to do one’s packing', 'faire ses valises', 'mot'
  UNION ALL SELECT 'a tourist centre / destination', 'un(e) centre / destination touristique', 'mot'
  UNION ALL SELECT 'a tourist attraction', 'un site touristique', 'mot'
  UNION ALL SELECT 'the tourist industry', 'l’industrie du tourisme', 'mot'
  UNION ALL SELECT 'the tourist office', 'l’office de tourisme', 'mot'
  UNION ALL SELECT 'a packed lunch', 'un panier repas', 'mot'
  UNION ALL SELECT 'to stay at / in a hotel', 'séjourner dans un hôtel', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to travel (light)' AS terme, 'Travel and tourism provide a source of income for many people.' AS phrase, 'Les voyages et le tourisme sont une source de revenus pour de nombreuses personnes.' AS traduction, 0 AS position
  UNION ALL SELECT 'to travel (light)', 'Travel broadens the mind. Travel the world before you are too old.', 'Les voyages forment la jeunesse. Parcourez le monde avant d’être trop vieux.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 105. La télévision
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La télévision', 'Vocabulaire thématique n° 105 · Sport et loisirs', NULL, 205 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La télévision' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La télévision' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Sport et loisirs', 'import' FROM (
  SELECT 'the telly / the box / (US) the (boob) tube' AS terme, 'la télé' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the small screen', 'le petit écran', 'mot'
  UNION ALL SELECT 'a television (set) / a TV set', 'un téléviseur', 'mot'
  UNION ALL SELECT 'satellite TV / cable TV', 'la télé satellite / le câble', 'mot'
  UNION ALL SELECT 'a dish', 'une antenne parabolique', 'mot'
  UNION ALL SELECT 'digital terrestrial television / DTT', 'la télévision numérique terrestre / la TNT', 'mot'
  UNION ALL SELECT 'high-definition television / HDTV', 'la télévision haute définition', 'mot'
  UNION ALL SELECT 'to switch on / to switch off TV', 'allumer / éteindre la télé', 'mot'
  UNION ALL SELECT 'to watch TV', 'regarder la télévision', 'mot'
  UNION ALL SELECT 'a channel / a news channel', 'une chaîne / une chaîne d’infos', 'mot'
  UNION ALL SELECT 'pay-per-view TV', 'la télévision à la carte', 'mot'
  UNION ALL SELECT 'pay TV / a pay-TV channel', 'une chaîne payante', 'mot'
  UNION ALL SELECT 'a scrambled programme', 'un programme crypté', 'mot'
  UNION ALL SELECT 'a programme that is not scrambled', 'un programme en clair', 'mot'
  UNION ALL SELECT 'a decoder', 'un décodeur', 'mot'
  UNION ALL SELECT 'to channel hop / to zap channels / (US) to channel surf', 'zapper', 'mot'
  UNION ALL SELECT 'a remote control', 'une télécommande', 'mot'
  UNION ALL SELECT 'a viewer', 'un téléspectateur', 'mot'
  UNION ALL SELECT 'a live broadcast', 'une retransmission en direct', 'mot'
  UNION ALL SELECT 'a prerecorded programme', 'une émission en différé', 'mot'
  UNION ALL SELECT 'a rerun / a repeat', 'une rediffusion', 'mot'
  UNION ALL SELECT 'a slot', 'un créneau horaire', 'mot'
  UNION ALL SELECT 'prime time television', 'les heures de grande écoute', 'mot'
  UNION ALL SELECT 'the 8 o’clock news', 'le journal de 20 heures', 'mot'
  UNION ALL SELECT 'breaking news', 'les infos de dernière minute', 'mot'
  UNION ALL SELECT 'infotainment', 'l’infospectacle', 'mot'
  UNION ALL SELECT 'an anchorman / an anchorwoman', 'un présentateur / une présentatrice', 'mot'
  UNION ALL SELECT 'a face-to-face TV debate', 'un débat télévisé', 'mot'
  UNION ALL SELECT 'a TV series / a TV serial', 'une série / un feuilleton télévisé(e)', 'mot'
  UNION ALL SELECT 'a soap opera', 'un soap opéra / un feuilleton', 'mot'
  UNION ALL SELECT 'a documentary', 'un documentaire', 'mot'
  UNION ALL SELECT 'reality TV', 'la téléréalité', 'mot'
  UNION ALL SELECT 'to be on the air', 'être à l’antenne', 'mot'
  UNION ALL SELECT 'the ratings', 'l’Audimat', 'mot'
  UNION ALL SELECT 'to be addicted to TV', 'ne pas pouvoir se passer de la télé', 'mot'
  UNION ALL SELECT 'a TV addict', 'un accro de la télé', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a television (set) / a TV set' AS terme, 'The role of television is to inform, educate and entertain.' AS phrase, 'Le rôle de la télévision est d’informer, d’instruire et de distraire.' AS traduction, 0 AS position
  UNION ALL SELECT 'a television (set) / a TV set', 'Television keeps you informed about what is going on in the world.', 'La télévision vous tient au courant de ce qui se passe dans le monde.', 1
  UNION ALL SELECT 'to watch TV', 'American kids watch TV an average of four hours a day.', 'Les jeunes Américains regardent la télévision en moyenne quatre heures par jour.', 0
  UNION ALL SELECT 'a channel / a news channel', 'The only thing that matters for most channels is to rise in the ratings.', 'La seule chose qui compte pour la plupart des chaînes est de faire plus d’audimat.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 106. Les États-Unis d’Amérique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les États-Unis d’Amérique', 'Vocabulaire thématique n° 106 · Continents et pays', NULL, 206 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les États-Unis d’Amérique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les États-Unis d’Amérique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'the USA / the US / the States' AS terme, 'les États-Unis' AS traduction, 'mot' AS type
  UNION ALL SELECT 'Uncle Sam', 'l’Oncle Sam', 'mot'
  UNION ALL SELECT 'the Stars and Stripes', 'la Bannière étoilée (le drapeau US)', 'mot'
  UNION ALL SELECT 'the Star-Spangled Banner', 'la Bannière étoilée (le drapeau et l’hymne)', 'mot'
  UNION ALL SELECT 'the Statue of Liberty', 'la statue de la Liberté', 'mot'
  UNION ALL SELECT 'an American / the Americans', 'un Américain / les Américains', 'mot'
  UNION ALL SELECT 'a native American', 'un Amérindien', 'mot'
  UNION ALL SELECT 'an African American', 'un Afro-Américain', 'mot'
  UNION ALL SELECT 'a Chicano', 'un Chicano', 'mot'
  UNION ALL SELECT 'a Hispanic / a Latino', 'un Hispano-Américain / un Latino', 'mot'
  UNION ALL SELECT 'a settler', 'un colon', 'mot'
  UNION ALL SELECT 'a WASP', 'un wasp', 'mot'
  UNION ALL SELECT 'the melting pot', 'le creuset', 'mot'
  UNION ALL SELECT 'a multicultural society', 'une société multiculturelle', 'mot'
  UNION ALL SELECT 'the American Dream', 'le rêve américain', 'mot'
  UNION ALL SELECT 'Manifest Destiny', 'la destinée manifeste', 'mot'
  UNION ALL SELECT 'the Gold Rush', 'la ruée vers l’or', 'mot'
  UNION ALL SELECT 'a land of plenty / an El Dorado', 'un pays d’abondance / un eldorado', 'mot'
  UNION ALL SELECT 'a land of opportunity', 'un pays où tout est possible', 'mot'
  UNION ALL SELECT 'equality of opportunity', 'l’égalité des chances', 'mot'
  UNION ALL SELECT 'the land of free enterprise', 'le pays de la libre entreprise', 'mot'
  UNION ALL SELECT 'entrepreneurship', 'l’esprit d’entreprise', 'mot'
  UNION ALL SELECT 'a self-made man', 'un self-made-man', 'mot'
  UNION ALL SELECT 'a can-do attitude', 'une attitude de battant / de gagneur', 'mot'
  UNION ALL SELECT 'to think big', 'voir grand', 'mot'
  UNION ALL SELECT 'self-reliance', 'l’indépendance', 'mot'
  UNION ALL SELECT 'to be self-reliant', 'ne pas avoir besoin des autres', 'mot'
  UNION ALL SELECT 'rugged individualism', 'l’individualisme forcené', 'mot'
  UNION ALL SELECT 'to be individualistic', 'être individualiste', 'mot'
  UNION ALL SELECT 'pragmatism / to be pragmatic', 'le pragmatisme / être pragmatique', 'mot'
  UNION ALL SELECT 'to be upwardly mobile', 'pouvoir s’élever dans la société', 'mot'
  UNION ALL SELECT 'to climb up the ladder of success', 'gravir les échelons du succès', 'mot'
  UNION ALL SELECT 'affirmative action', 'la discrimination positive', 'mot'
  UNION ALL SELECT 'the American way of life', 'le mode de vie américain', 'mot'
  UNION ALL SELECT 'the global policeman', 'le gendarme du monde', 'mot'
  UNION ALL SELECT 'to feel superior / invulnerable', 'se sentir supérieur / invulnérable', 'mot'
  UNION ALL SELECT 'to be full of arrogance', 'être plein d’arrogance', 'mot'
  UNION ALL SELECT 'America’s frailty', 'la fragilité de l’Amérique', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the USA / the US / the States' AS terme, 'There are countless rags-to-riches stories in the States.' AS phrase, 'Les histoires de gens qui sont passés de la misère à la richesse ne se comptent plus aux États-Unis.' AS traduction, 0 AS position
  UNION ALL SELECT 'the USA / the US / the States', 'The United States has the highest rate of car ownership in the world.', 'Ce sont les Américains qui possèdent le plus de voitures dans le monde.', 1
  UNION ALL SELECT 'an American / the Americans', 'As an American woman said to Barack Obama, “we are strong. We are resilient. We are American.”', 'Comme l’a dit une Américaine à Barack Obama, « Nous sommes forts. Nous sommes capables de rebondir. Nous sommes américains. »', 0
  UNION ALL SELECT 'an American / the Americans', 'America is a nation of winners, not of losers. Americans have an unshakeable faith in themselves. They never give up.', 'L’Amérique est une nation de gagneurs, pas de losers. Les Américains ont une confiance inébranlable en eux. Ils ne renoncent jamais.', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 107. Les institutions et la vie politique américaines
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les institutions et la vie politique américaines', 'Vocabulaire thématique n° 107 · Continents et pays', NULL, 207 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les institutions et la vie politique américaines' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les institutions et la vie politique américaines' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'the Declaration of Independence' AS terme, 'la Déclaration d’indépendance' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the American Constitution', 'la Constitution américaine', 'mot'
  UNION ALL SELECT 'the founding fathers', 'les pères fondateurs', 'mot'
  UNION ALL SELECT 'the Supreme Court / SCOTUS', 'la Cour suprême des États-Unis', 'mot'
  UNION ALL SELECT 'the White House / the Capitol', 'la Maison-Blanche / le Capitole', 'mot'
  UNION ALL SELECT 'Congress / a congressman', 'le Congrès / un membre du Congrès', 'mot'
  UNION ALL SELECT 'the House of Representatives / a representative', 'la Chambre des représentants / un membre de la Chambre', 'mot'
  UNION ALL SELECT 'the Speaker', 'le Président de la Chambre', 'mot'
  UNION ALL SELECT 'the Senate / a senator', 'le Sénat / un sénateur', 'mot'
  UNION ALL SELECT 'filibustering', 'l’obstruction parlementaire', 'mot'
  UNION ALL SELECT 'the shutdown', 'le blocage budgétaire', 'mot'
  UNION ALL SELECT 'the President / the Vice-President', 'le Président / le Vice-président', 'mot'
  UNION ALL SELECT 'checks and balances', 'l’équilibre des pouvoirs', 'mot'
  UNION ALL SELECT 'the incumbent / outgoing president', 'le président en exercice / sortant', 'mot'
  UNION ALL SELECT 'to run for the presidency', 'être candidat à la présidence', 'mot'
  UNION ALL SELECT 'to be elected for a four-year term', 'être élu pour un mandat de 4 ans', 'mot'
  UNION ALL SELECT 'a delegate to the national convention', 'un délégué à la convention nationale', 'mot'
  UNION ALL SELECT 'a Republican / a Democrat', 'un Républicain / un Démocrate', 'mot'
  UNION ALL SELECT 'the GOP (the Grand Old Party)', 'le parti républicain', 'mot'
  UNION ALL SELECT 'the primaries', 'les primaires', 'mot'
  UNION ALL SELECT 'to gain the party nomination', 'obtenir l’investiture du parti', 'mot'
  UNION ALL SELECT 'the presidential ticket / a running mate', 'le ticket présidentiel / un colistier', 'mot'
  UNION ALL SELECT 'to go on the stump', 'faire campagne', 'mot'
  UNION ALL SELECT 'a whistle-stop tour', 'une tournée électorale éclair', 'mot'
  UNION ALL SELECT 'pork barrel', 'de l’électoralisme', 'mot'
  UNION ALL SELECT 'gerrymandering', 'le charcutage électoral', 'mot'
  UNION ALL SELECT 'a presidential elector', 'un grand électeur', 'mot'
  UNION ALL SELECT 'a blue state / a red state', 'un État démocrate / républicain', 'mot'
  UNION ALL SELECT 'a swing state', 'un État clé / un État pivot', 'mot'
  UNION ALL SELECT 'absentee ballot', 'le vote par correspondance', 'mot'
  UNION ALL SELECT 'to vote absentee', 'voter par correspondance', 'mot'
  UNION ALL SELECT 'the “winner takes all” rule', 'la règle du tout ou rien', 'mot'
  UNION ALL SELECT 'to be sworn into office', 'prêter serment', 'mot'
  UNION ALL SELECT 'the President’s Inaugural Address', 'le discours d’investiture du Président', 'mot'
  UNION ALL SELECT 'The State of the Union Address', 'le discours sur l’état de l’Union', 'mot'
  UNION ALL SELECT 'midterm elections', 'les élections de mi-mandat', 'mot'
  UNION ALL SELECT 'a lame duck', 'un président non réélu', 'mot'
  UNION ALL SELECT 'impeachment', 'l’impeachment (procédure de mise en accusation du président)', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the Declaration of Independence' AS terme, '“We hold these truths to be self-evident, that all men are created equal… with certain unalienable rights; that among these are life, liberty and the pursuit of happiness.” (Declaration of Independence, July 4, 1776)' AS phrase, '« Nous tenons ces vérités comme allant de soi, que tous les hommes naissent égaux… dotés de certains droits inaliénables parmi lesquels la vie, la liberté et la poursuite du bonheur. » (Déclaration d’indépendance, 4 juillet 1776)' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 108. La violence et les armes aux États-Unis
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La violence et les armes aux États-Unis', 'Vocabulaire thématique n° 108 · Continents et pays', NULL, 208 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La violence et les armes aux États-Unis' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La violence et les armes aux États-Unis' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'to be violent' AS terme, 'être violent' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an act of violence', 'un acte de violence', 'mot'
  UNION ALL SELECT 'to use violence / to resort to violence', 'avoir recours à la violence', 'mot'
  UNION ALL SELECT 'gun culture', 'la culture des armes', 'mot'
  UNION ALL SELECT 'to kill sb cold-bloodedly / to kill sb in cold blood', 'tuer qn de sang-froid', 'mot'
  UNION ALL SELECT 'to slaughter sb / to massacre sb', 'massacrer qn', 'mot'
  UNION ALL SELECT 'a slaughter / a massacre', 'un carnage / un massacre', 'mot'
  UNION ALL SELECT 'to open fire on sb', 'ouvrir le feu sur qn', 'mot'
  UNION ALL SELECT 'to shoot sb', 'tuer qn (avec une arme à feu)', 'mot'
  UNION ALL SELECT 'to be gunned down', 'se faire descendre', 'mot'
  UNION ALL SELECT 'to wound sb', 'blesser qn', 'mot'
  UNION ALL SELECT 'a gun / a firearm', 'une arme à feu', 'mot'
  UNION ALL SELECT 'a handgun', 'un revolver', 'mot'
  UNION ALL SELECT 'a rifle', 'un fusil', 'mot'
  UNION ALL SELECT 'an automatic weapon / an automatic', 'une arme automatique', 'mot'
  UNION ALL SELECT 'a bullet', 'une balle', 'mot'
  UNION ALL SELECT 'a gunfight', 'une fusillade', 'mot'
  UNION ALL SELECT 'a school shooting / a school killing', 'une tuerie dans une école', 'mot'
  UNION ALL SELECT 'to go on a killing spree', 'être pris d’une folie meurtrière', 'mot'
  UNION ALL SELECT 'a gunman', 'un homme armé', 'mot'
  UNION ALL SELECT 'a serial killer', 'un tueur en série', 'mot'
  UNION ALL SELECT 'a gun manufacturer / a gun maker', 'un fabricant d’armes', 'mot'
  UNION ALL SELECT 'to own a gun', 'posséder une arme', 'mot'
  UNION ALL SELECT 'gun ownership', 'la détention / possession d’une arme', 'mot'
  UNION ALL SELECT 'a gun licence', 'un permis de port d’armes', 'mot'
  UNION ALL SELECT 'to carry a gun', 'porter une arme', 'mot'
  UNION ALL SELECT 'to pull the trigger', 'appuyer sur la détente', 'mot'
  UNION ALL SELECT 'to be trigger-happy', 'avoir la gâchette facile', 'mot'
  UNION ALL SELECT 'the National Rifle Association / the NRA', 'l’Association nationale des détenteurs d’armes à feu (USA)', 'mot'
  UNION ALL SELECT 'to take the law into one’s own hands', 'se faire justice soi-même', 'mot'
  UNION ALL SELECT 'vigilantism', 'l’autodéfense', 'mot'
  UNION ALL SELECT 'a vigilante', 'un justicier', 'mot'
  UNION ALL SELECT 'self-defence', 'la légitime défense', 'mot'
  UNION ALL SELECT 'to get even with sb', 'se venger de qn', 'mot'
  UNION ALL SELECT 'to avenge sb’s death', 'venger la mort de qn', 'mot'
  UNION ALL SELECT 'gun control', 'la limitation des armes', 'mot'
  UNION ALL SELECT 'to be easily available / accessible', 'être facilement disponible', 'mot'
  UNION ALL SELECT 'to outlaw / to ban guns', 'interdire les armes', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to shoot sb' AS terme, 'Lawmakers hear the public when shootings in schools are big news; then they vote with the gun lobby.' AS phrase, 'Les législateurs entendent le public quand des tueries dans des écoles font la une des médias ; puis ils votent pour ceux qui sont contre la limitation des armes à feu.' AS traduction, 0 AS position
  UNION ALL SELECT 'a gun / a firearm', 'There are about as many firearms in the U.S. as people.', 'Il y a à peu près autant d’armes à feu aux États-Unis qu’il y a d’habitants.', 0
  UNION ALL SELECT 'gun control', 'American politicians wanting to tighten gun control laws are skating on thin ice.', 'Les hommes politiques américains qui veulent renforcer la législation sur la limitation des armes sont sur un terrain glissant.', 0
  UNION ALL SELECT 'gun control', 'How many more mass shootings on college campuses will be needed before Congress agrees to vote tougher gun control laws?', 'Combien de tueries de masse sur des campus universitaires faudra-t-il encore avant que le Congrès accepte de réglementer le port d’armes plus strictement ?', 1
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 109. Le Royaume-Uni
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le Royaume-Uni', 'Vocabulaire thématique n° 109 · Continents et pays', NULL, 209 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le Royaume-Uni' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le Royaume-Uni' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'a parliamentary monarchy' AS terme, 'une monarchie parlementaire' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the British Isles', 'les îles Britanniques', 'mot'
  UNION ALL SELECT '(Great) Britain', 'la Grande-Bretagne', 'mot'
  UNION ALL SELECT 'England', 'l’Angleterre', 'mot'
  UNION ALL SELECT 'Scotland', 'l’Écosse', 'mot'
  UNION ALL SELECT 'Wales', 'le Pays de Galles', 'mot'
  UNION ALL SELECT 'Northern Ireland / Ulster', 'l’Irlande du nord', 'mot'
  UNION ALL SELECT '(the Republic of) Ireland / Eire', 'la République d’Irlande / l’Eire', 'mot'
  UNION ALL SELECT 'the British', 'les Britanniques', 'mot'
  UNION ALL SELECT 'a Briton', 'un Britannique', 'mot'
  UNION ALL SELECT 'a Brit', 'un rosbif', 'mot'
  UNION ALL SELECT 'the English', 'les Anglais', 'mot'
  UNION ALL SELECT 'an Englishman / an Englishwoman', 'un Anglais / une Anglaise', 'mot'
  UNION ALL SELECT 'the Scots', 'les Écossais', 'mot'
  UNION ALL SELECT 'a Scot / a Scotsman', 'un Écossais', 'mot'
  UNION ALL SELECT 'a Scottish accent / a Scots accent', 'un accent écossais', 'mot'
  UNION ALL SELECT 'the Welsh', 'les Gallois', 'mot'
  UNION ALL SELECT 'a Welshman', 'un Gallois', 'mot'
  UNION ALL SELECT 'to speak Welsh', 'parler gallois', 'mot'
  UNION ALL SELECT 'the Irish', 'les Irlandais', 'mot'
  UNION ALL SELECT 'an Irishman', 'un Irlandais', 'mot'
  UNION ALL SELECT 'a strong Irish accent', 'un fort accent irlandais', 'mot'
  UNION ALL SELECT 'cool Britannia', 'la Grande-Bretagne d’aujourd’hui', 'mot'
  UNION ALL SELECT 'the Union Jack', 'l’Union Jack (= drapeau du R.U.)', 'mot'
  UNION ALL SELECT 'to cross the (English) Channel', 'traverser la Manche', 'mot'
  UNION ALL SELECT 'the Channel Tunnel', 'le tunnel sous la Manche', 'mot'
  UNION ALL SELECT 'a London cab', 'un taxi londonien', 'mot'
  UNION ALL SELECT 'a double decker', 'un autobus à deux étages', 'mot'
  UNION ALL SELECT '(to take) the tube', '(prendre) le métro (à Londres)', 'mot'
  UNION ALL SELECT 'to drive on the left-hand side of the road', 'conduire à gauche', 'mot'
  UNION ALL SELECT 'the pound / the pound sterling', 'la livre / la livre sterling', 'mot'
  UNION ALL SELECT 'a sports-mad country', 'un pays fou de sport', 'mot'
  UNION ALL SELECT 'a dynamic country', 'un pays dynamique', 'mot'
  UNION ALL SELECT 'to know how to evolve', 'savoir évoluer', 'mot'
  UNION ALL SELECT 'to innovate', 'innover', 'mot'
  UNION ALL SELECT 'to be creative and innovative', 'être créatif et innovateur', 'mot'
  UNION ALL SELECT 'a two-tier society', 'une société à deux vitesses', 'mot'
  UNION ALL SELECT 'a broken society', 'une société fracturée', 'mot'
  UNION ALL SELECT 'a very unfair country', 'un pays très inégalitaire', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT '(Great) Britain' AS terme, 'For those who are driven by a spirit of adventure and who are prepared to take their talents abroad, Britain is where it’s at.' AS phrase, 'Pour ceux qui sont poussés par le goût de l’aventure et qui sont prêts à exporter leurs talents, c’est en Grande-Bretagne que tout se passe.' AS traduction, 0 AS position
  UNION ALL SELECT '(Great) Britain', 'According to a study, Britain is a country where millions of families face a daily struggle to afford a roof over their heads and food on their tables.', 'Selon une étude, la Grande-Bretagne est un pays où des millions de familles luttent quotidiennement pour pouvoir avoir un toit et de quoi manger.', 1
  UNION ALL SELECT 'England', 'University tuition fees in England are the highest in the world and English students pay 25 times more than their French peers.', 'Les droits d’inscription dans les universités anglaises sont les plus élevés du monde et les étudiants anglais paient 25 fois plus que leurs homologues français.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 110. Le Royaume-Uni : le Brexit
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Le Royaume-Uni : le Brexit', 'Vocabulaire thématique n° 110 · Continents et pays', NULL, 210 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Le Royaume-Uni : le Brexit' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Le Royaume-Uni : le Brexit' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'a Brexiter / a leaver' AS terme, 'un Brexiter / un partisan du Brexit' AS traduction, 'mot' AS type
  UNION ALL SELECT 'an anti-Brexiter / a remainer', 'un partisan de l’Union européenne', 'mot'
  UNION ALL SELECT 'to leave the EU', 'sortir de l’Union européenne', 'mot'
  UNION ALL SELECT 'to remain in the EU', 'rester dans l’Union européenne', 'mot'
  UNION ALL SELECT 'to lose the EU referendum', 'perdre le référendum sur l’Europe', 'mot'
  UNION ALL SELECT 'to get Brexit done', 'mener le Brexit à son terme', 'mot'
  UNION ALL SELECT 'to vote overwhelmingly for in / out', 'voter massivement pour rester / sortir', 'mot'
  UNION ALL SELECT 'to be out of the EU', 'ne plus être dans l’Union européenne', 'mot'
  UNION ALL SELECT 'a day of complete despair for 48% of British people', 'un jour de désespoir total pour 48 % des Britanniques', 'mot'
  UNION ALL SELECT 'a starkly divided nation', 'une nation fortement divisée', 'mot'
  UNION ALL SELECT 'a journey into the unknown', 'un voyage dans l’inconnu', 'mot'
  UNION ALL SELECT 'to face the consequences', 'assumer les conséquences', 'mot'
  UNION ALL SELECT 'Brexit is not going to be a cake walk', 'le Brexit ne va pas être un long fleuve tranquille', 'mot'
  UNION ALL SELECT 'the reality of Brexit is starting', 'la réalité du Brexit commence', 'mot'
  UNION ALL SELECT 'to bite', 'à se faire sentir', 'mot'
  UNION ALL SELECT 'to take back control', 'reprendre le contrôle', 'mot'
  UNION ALL SELECT 'to be better off than before', 's’en sortir mieux qu’avant', 'mot'
  UNION ALL SELECT 'the UK-EU post-Brexit trade deal', 'l’accord commercial post-Brexit entre le RU et l’UE', 'mot'
  UNION ALL SELECT 'to exit the single market', 'sortir du marché unique', 'mot'
  UNION ALL SELECT 'tariff-free and quota-free access for both sides', 'un accès sans droits de douane ni quotas pour les deux partis', 'mot'
  UNION ALL SELECT 'reciprocal arrangements', 'des arrangements réciproques', 'mot'
  UNION ALL SELECT 'border checks', 'des contrôles aux frontières', 'mot'
  UNION ALL SELECT 'new procedures at ports', 'de nouvelles procédures dans les ports', 'mot'
  UNION ALL SELECT 'to comply with new regulations', 'respecter de nouvelles réglementations', 'mot'
  UNION ALL SELECT 'to imply a lot of paperwork', 'impliquer beaucoup de paperasserie', 'mot'
  UNION ALL SELECT 'to reduce EU fishing quotas from 2026', 'réduire les quotas de pêche de l’UE à partir de 2026', 'mot'
  UNION ALL SELECT 'to put an end to the Erasmus programme', 'mettre un terme au programme Erasmus', 'mot'
  UNION ALL SELECT 'to need a visa for stays over 90 days', 'avoir besoin d’un visa pour des séjours de plus de 90 jours', 'mot'
  UNION ALL SELECT 'to need a work permit', 'avoir besoin d’un permis de travail', 'mot'
  UNION ALL SELECT 'to be independent of the European Court of Justice', 'ne plus dépendre de la Cour de justice européenne', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a Brexiter / a leaver' AS terme, 'Brexiters maintain they will be able to “build a stronger, fairer Britain”. Remainers say that Brexit is “an act of national self-destruction”.' AS phrase, 'Les Brexiters soutiennent qu’ils pourront « bâtir une Grande-Bretagne plus forte et plus juste ». Ceux qui voulaient rester dans l’UE disent que le Brexit est « un acte d’auto-destruction nationale ».' AS traduction, 0 AS position
  UNION ALL SELECT 'an anti-Brexiter / a remainer', 'Although remainers have immediately become “rejoiners”, Brexit is a historic moment from which there can be no turning back.', 'Bien que les partisans de l’UE soient immédiatement devenus partisans d’une réadhésion, le Brexit est un moment historique sans retour en arrière possible.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 111. Les institutions et la vie politique britanniques
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'Les institutions et la vie politique britanniques', 'Vocabulaire thématique n° 111 · Continents et pays', NULL, 211 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'Les institutions et la vie politique britanniques' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'Les institutions et la vie politique britanniques' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'the legislative / executive power' AS terme, 'le pouvoir législatif / exécutif' AS traduction, 'mot' AS type
  UNION ALL SELECT 'Downing Street / Number Ten / N° 10', 'la résidence du Premier ministre', 'mot'
  UNION ALL SELECT '(the Houses of) Parliament', 'le Parlement britannique', 'mot'
  UNION ALL SELECT 'Westminster', 'le Palais de Westminster', 'mot'
  UNION ALL SELECT 'the (House of) Commons', 'la Chambre des communes', 'mot'
  UNION ALL SELECT 'the House of Lords', 'la Chambre des Lords', 'mot'
  UNION ALL SELECT 'the Woolsack', 'le siège du lord Chancelier', 'mot'
  UNION ALL SELECT 'the Mace', 'la Masse (= le symbole du pouvoir)', 'mot'
  UNION ALL SELECT 'to sit in Parliament', 'siéger au Parlement', 'mot'
  UNION ALL SELECT 'an MP (a Member of Parliament)', 'un député', 'mot'
  UNION ALL SELECT 'the frontbenches', 'les bancs des ministres ou des membres du Cabinet fantôme', 'mot'
  UNION ALL SELECT 'a frontbencher', 'un député qui occupe un de ces bancs', 'mot'
  UNION ALL SELECT 'the backbenches', 'les bancs des députés de base', 'mot'
  UNION ALL SELECT 'a backbencher', 'un député de base', 'mot'
  UNION ALL SELECT 'the Lords Spiritual / Temporal', 'les lords spirituels / temporels', 'mot'
  UNION ALL SELECT 'a hereditary lord / a life peer', 'un lord héréditaire / un pair à vie', 'mot'
  UNION ALL SELECT 'the two-party system', 'le système bipartite', 'mot'
  UNION ALL SELECT 'the Labour Party / Labour', 'le parti travailliste / les travaillistes', 'mot'
  UNION ALL SELECT 'the Conservative Party / the Tories', 'le parti conservateur / les conservateurs', 'mot'
  UNION ALL SELECT 'the Lib-Dems (= Liberal-Democrats)', 'le parti démocrate-libéral', 'mot'
  UNION ALL SELECT 'Ukip', 'le parti indépendant du RU', 'mot'
  UNION ALL SELECT 'the SNP (the Scottish National Party)', 'le parti national écossais', 'mot'
  UNION ALL SELECT 'the hard-liners', 'la ligne dure du parti', 'mot'
  UNION ALL SELECT 'the Prime Minister / the PM', 'le Premier ministre', 'mot'
  UNION ALL SELECT 'the Cabinet', 'le Conseil des ministres', 'mot'
  UNION ALL SELECT 'a senior minister', 'un ministre de haut rang', 'mot'
  UNION ALL SELECT 'the Chancellor (of the Exchequer)', 'le ministre des Finances', 'mot'
  UNION ALL SELECT 'the Shadow Cabinet', 'le Cabinet fantôme', 'mot'
  UNION ALL SELECT 'devolution', 'la décentralisation / la dévolution', 'mot'
  UNION ALL SELECT 'the general election', 'les élections législatives', 'mot'
  UNION ALL SELECT 'a hung parliament', 'un parlement sans majorité', 'mot'
  UNION ALL SELECT 'the Speech from the Throne', 'le discours du trône', 'mot'
  UNION ALL SELECT 'a bill / an Act of Parliament', 'un projet de loi / une loi', 'mot'
  UNION ALL SELECT 'the ayes / the noes have it', 'les oui / les non l’emportent', 'mot'
  UNION ALL SELECT 'question time (in the Commons)', 'les questions au gouvernement', 'mot'
  UNION ALL SELECT 'a spin doctor', 'un conseiller en communication', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT '(the Houses of) Parliament' AS terme, 'Magna Carta is considered to be the beginning of the gradual passage from royal to parliamentary powers.' AS phrase, 'La Grande Charte est considérée comme le début du passage progressif des pouvoirs royaux aux pouvoirs parlementaires.' AS traduction, 0 AS position
  UNION ALL SELECT 'the (House of) Commons', 'Many people believe that the number of MPs in the Commons should be reduced.', 'Beaucoup de gens croient qu’il devrait y avoir moins de députés à la Chambre des communes.', 0
  UNION ALL SELECT 'the Prime Minister / the PM', 'In theory, the Prime Minister is “first among equals” but in practice he / she wields considerable power.', 'En théorie, le Premier ministre est « le premier parmi ses pairs » mais en pratique, il / elle a un pouvoir considérable.', 0
  UNION ALL SELECT 'the Prime Minister / the PM', 'The Prime Minister presides over the Cabinet and always has the final say.', 'Le Premier ministre préside le Conseil des ministres et a toujours le dernier mot.', 1
  UNION ALL SELECT 'the Chancellor (of the Exchequer)', 'The Lord Chancellor, the Chancellor of the Exchequer, the Home Secretary and the Foreign Secretary automatically sit in the Cabinet.', 'Le garde des Sceaux, le ministre des Finances, le ministre de l’Intérieur et le ministre des Affaires étrangères siègent automatiquement au Conseil des ministres.', 0
  UNION ALL SELECT 'the general election', 'The monarch appoints the Prime Minister after a general election but in practice he / she is always the leader of the party that won the election.', 'Le monarque nomme le Premier ministre après les élections législatives mais en pratique, c’est toujours le leader du parti qui a gagné les élections.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 112. La monarchie britannique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La monarchie britannique', 'Vocabulaire thématique n° 112 · Continents et pays', NULL, 212 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La monarchie britannique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La monarchie britannique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'Buckingham Palace' AS terme, 'le palais de Buckingham' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a monarch', 'un monarque', 'mot'
  UNION ALL SELECT 'a monarchist', 'un monarchiste', 'mot'
  UNION ALL SELECT 'a sovereign', 'un souverain / une souveraine', 'mot'
  UNION ALL SELECT 'sovereignty', 'la souveraineté', 'mot'
  UNION ALL SELECT 'a crown', 'une couronne', 'mot'
  UNION ALL SELECT 'a queen / a king', 'une reine / un roi', 'mot'
  UNION ALL SELECT 'a prince / a princess', 'un prince / une princesse', 'mot'
  UNION ALL SELECT 'a duke / a duchess', 'un duc / une duchesse', 'mot'
  UNION ALL SELECT 'a marquis / a marquess', 'un marquis', 'mot'
  UNION ALL SELECT 'a marchioness', 'une marquise', 'mot'
  UNION ALL SELECT 'an earl', 'un comte (anglais)', 'mot'
  UNION ALL SELECT 'a kingdom', 'un royaume', 'mot'
  UNION ALL SELECT 'royalty / the royals', 'les membres de la famille royale', 'mot'
  UNION ALL SELECT 'the royal family', 'la famille royale', 'mot'
  UNION ALL SELECT 'the crown jewels', 'les joyaux de la couronne', 'mot'
  UNION ALL SELECT 'Queen Elizabeth', 'la reine Élisabeth', 'mot'
  UNION ALL SELECT 'Her / His Majesty', 'Sa Majesté', 'mot'
  UNION ALL SELECT 'the changing of the Guards', 'la relève de la garde', 'mot'
  UNION ALL SELECT 'to succeed sb', 'succéder à qn', 'mot'
  UNION ALL SELECT 'a successor', 'un successeur', 'mot'
  UNION ALL SELECT 'the heir to the throne', 'l’héritier de la couronne', 'mot'
  UNION ALL SELECT 'to ascend the throne', 'monter sur le trône', 'mot'
  UNION ALL SELECT 'the accession to the throne', 'l’accession au trône', 'mot'
  UNION ALL SELECT 'the coronation', 'le couronnement', 'mot'
  UNION ALL SELECT 'to reign', 'régner', 'mot'
  UNION ALL SELECT 'to abdicate / abdication', 'abdiquer / l’abdication', 'mot'
  UNION ALL SELECT 'a peer / a peeress', 'un pair / une pairesse', 'mot'
  UNION ALL SELECT 'nobility', 'la noblesse', 'mot'
  UNION ALL SELECT 'aristocracy / an aristocrat', 'l’aristocratie / un aristocrate', 'mot'
  UNION ALL SELECT 'the Queen’s / King’s Speech', 'le discours du trône', 'mot'
  UNION ALL SELECT 'the royal prerogative', 'la prérogative royale', 'mot'
  UNION ALL SELECT 'to abolish / to restore the monarchy', 'abolir / restaurer la monarchie', 'mot'
  UNION ALL SELECT 'to restore one’s reputation', 'redorer son blason', 'mot'
  UNION ALL SELECT 'to symbolize', 'symboliser', 'mot'
  UNION ALL SELECT 'a purely symbolic role', 'un rôle purement symbolique', 'mot'
  UNION ALL SELECT 'a symbol of unity', 'un symbole d’unité', 'mot'
  UNION ALL SELECT 'to represent one’s country abroad', 'représenter son pays à l’étranger', 'mot'
  UNION ALL SELECT 'the national anthem', 'l’hymne national', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a monarch' AS terme, 'How long will the United Kingdom remain a parliamentary monarchy?' AS phrase, 'Combien de temps le Royaume-Uni restera-t-il une monarchie parlementaire ?' AS traduction, 0 AS position
  UNION ALL SELECT 'a monarch', 'Some say that the monarchy is out of kilter with a modern democracy.', 'Certains disent que la monarchie est déphasée par rapport à une démocratie moderne.', 1
  UNION ALL SELECT 'a sovereign', 'The sovereign “reigns but does not rule”. He / she is just a figurehead.', 'Le / La souverain(e) « règne mais ne gouverne pas ». Il / Elle n’a pas de réel pouvoir.', 0
  UNION ALL SELECT 'a queen / a king', 'Even when scandals tarnish the monarchy’s image, the Queen / King hardly ever comments. “Never complain, never explain” is her / his motto.', 'Même quand des scandales ternissent l’image de la monarchie, la Reine / le Roi commente rarement. Sa devise est « Ne jamais se plaindre, ne jamais se justifier ».', 0
  UNION ALL SELECT 'a kingdom', 'The difficulty for the United Kingdom is to adapt to a changing world while preserving the legacy of the past.', 'La difficulté pour le Royaume-Uni est de s’adapter à un monde qui change tout en préservant l’héritage du passé.', 0
  UNION ALL SELECT 'royalty / the royals', 'The royals are often criticized for their conspicuous consumption, their remoteness and the rigidity of their upbringing.', 'Les membres de la famille royale sont souvent critiqués pour leur consommation ostentatoire, leur attitude distante et la rigidité de leur éducation.', 0
  UNION ALL SELECT 'the royal family', 'The British taxpayer often has the feeling that the money spent supporting the royal family is squandered.', 'Le contribuable britannique a souvent l’impression que l’argent dépensé pour entretenir la famille royale est gaspillé.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 113. L’Europe
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’Europe', 'Vocabulaire thématique n° 113 · Continents et pays', NULL, 213 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’Europe' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’Europe' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'the European Union / the EU' AS terme, 'l’Union européenne / l’UE' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the European Parliament', 'le Parlement européen', 'mot'
  UNION ALL SELECT 'a Euro-MP / an MEP', 'un député européen', 'mot'
  UNION ALL SELECT 'a Eurocrat', 'un eurocrate', 'mot'
  UNION ALL SELECT 'a technocrat', 'un technocrate', 'mot'
  UNION ALL SELECT 'the European Commission', 'la Commission européenne', 'mot'
  UNION ALL SELECT 'Brussels / Strasbourg', 'Bruxelles / Strasbourg', 'mot'
  UNION ALL SELECT 'a European', 'un Européen', 'mot'
  UNION ALL SELECT 'to europeanize', 'européaniser', 'mot'
  UNION ALL SELECT 'to be pro-European', 'être pro-européen', 'mot'
  UNION ALL SELECT 'to be anti-European', 'être anti-européen', 'mot'
  UNION ALL SELECT 'a Eurosceptic', 'un eurosceptique', 'mot'
  UNION ALL SELECT 'Europhobia / a Europhobe', 'l’europhobie / un europhobe', 'mot'
  UNION ALL SELECT 'a Europhile', 'un europhile', 'mot'
  UNION ALL SELECT 'a single market', 'un marché unique', 'mot'
  UNION ALL SELECT 'the European currency', 'la monnaie européenne', 'mot'
  UNION ALL SELECT 'the single currency', 'la monnaie unique', 'mot'
  UNION ALL SELECT 'to adopt the euro', 'adopter l’euro', 'mot'
  UNION ALL SELECT 'to opt out of the euro', 'choisir de ne pas adopter l’euro', 'mot'
  UNION ALL SELECT 'the euro’s strength / weakness', 'la force / la faiblesse de l’euro', 'mot'
  UNION ALL SELECT 'a ten-euro note', 'un billet de dix euros', 'mot'
  UNION ALL SELECT 'a two-euro coin', 'une pièce de deux euros', 'mot'
  UNION ALL SELECT 'the Euro zone / Euroland', 'la zone euro / Euroland', 'mot'
  UNION ALL SELECT 'the European Central Bank / the ECB', 'la Banque centrale européenne / la BCE', 'mot'
  UNION ALL SELECT 'a member state', 'un État membre', 'mot'
  UNION ALL SELECT 'the Schengen area', 'l’espace Schengen', 'mot'
  UNION ALL SELECT 'the enlargement of the EU', 'l’élargissement de l’UE', 'mot'
  UNION ALL SELECT 'to enlarge the Union to East European countries', 'élargir l’Union aux pays de l’Europe de l’Est', 'mot'
  UNION ALL SELECT 'to apply for membership of the EU', 'demander à adhérer à l’UE', 'mot'
  UNION ALL SELECT 'to join the EU', 'entrer dans / adhérer à l’UE', 'mot'
  UNION ALL SELECT 'Turkey’s entry into the EU', 'l’entrée de la Turquie dans l’UE', 'mot'
  UNION ALL SELECT 'EU 27 / a Europe of 27 members', 'l’Europe des 27 / une Europe à 27', 'mot'
  UNION ALL SELECT 'a two-tier European Union', 'une Union européenne à 2 vitesses', 'mot'
  UNION ALL SELECT 'to lose one’s sovereignty', 'perdre sa souveraineté', 'mot'
  UNION ALL SELECT 'a European summit', 'un sommet européen', 'mot'
  UNION ALL SELECT 'the rejection of the constitution', 'le rejet de la constitution', 'mot'
  UNION ALL SELECT 'to reach deadlock / an impasse', 'être dans une impasse / être en panne', 'mot'
  UNION ALL SELECT 'to be in crisis / to weather a', 'être en crise / surmonter', 'mot'
  UNION ALL SELECT 'crisis', 'une crise', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'a technocrat' AS terme, 'Many people in Europe have the feeling that technocrats in Brussels dish out rules with total indifference to the millions of people they affect.' AS phrase, 'De nombreux Européens ont le sentiment que des technocrates à Bruxelles pondent des règles avec une indifférence totale pour les millions de personnes concernées.' AS traduction, 0 AS position
  UNION ALL SELECT 'a single market', 'Europe reunited means a stronger, democratic and more stable continent, with a single market providing economic benefits for all its citizens.', 'Une Europe réunie veut dire un continent plus fort, démocratique et plus stable avec un marché unique qui offre des avantages économiques à tous ses citoyens.', 0
  UNION ALL SELECT 'to join the EU', 'The biggest enlargement in Union history took place on May 1, 2004 when ten new countries joined the EU.', 'L’élargissement le plus important dans l’histoire de l’Union européenne a eu lieu le 1 er mai 2004 lorsque dix nouveaux pays sont entrés dans l’UE.', 0
  UNION ALL SELECT 'crisis', 'Europe’s fragility is exposed again with each new crisis, for each EU country is tempted to go it alone.', 'La fragilité de l’Europe réapparaît au grand jour avec chaque nouvelle crise, car chaque pays de l’UE est tenté d’agir en solo.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 114. L’Inde
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’Inde', 'Vocabulaire thématique n° 114 · Continents et pays', NULL, 214 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’Inde' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’Inde' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'a rising power in the 21st century' AS terme, 'une puissance montante du XXIe siècle' AS traduction, 'mot' AS type
  UNION ALL SELECT 'to rise / to be rising', 's’éveiller', 'mot'
  UNION ALL SELECT 'to be riding high', 'avoir le vent en poupe', 'mot'
  UNION ALL SELECT 'to have changed beyond recognition', 'être devenue méconnaissable', 'mot'
  UNION ALL SELECT 'an Indian', 'un Indien', 'mot'
  UNION ALL SELECT 'a caste / the caste system', 'une caste / le système des castes', 'mot'
  UNION ALL SELECT 'to discriminate on the basis of caste', 'discriminer en fonction de la caste', 'mot'
  UNION ALL SELECT 'an untouchable', 'un intouchable', 'mot'
  UNION ALL SELECT 'Kashmir', 'le Cachemire', 'mot'
  UNION ALL SELECT 'the Ganges', 'le Gange', 'mot'
  UNION ALL SELECT 'Hindi', 'l’hindi (langue officielle de l’Union indienne)', 'mot'
  UNION ALL SELECT 'the widespread use of English', 'l’usage répandu de l’anglais', 'mot'
  UNION ALL SELECT 'hinduism / a Hindu', 'l’hindouisme / un hindou', 'mot'
  UNION ALL SELECT 'reincarnation', 'la réincarnation', 'mot'
  UNION ALL SELECT 'a country of contrasts', 'un pays de contrastes', 'mot'
  UNION ALL SELECT 'a country of poor farmers', 'un pays où les paysans sont pauvres', 'mot'
  UNION ALL SELECT 'a place of slum dwellers', 'un endroit où les gens habitent dans des taudis', 'mot'
  UNION ALL SELECT 'a place bedevilled by drought and floods', 'un endroit régulièrement victime de sécheresse et d’inondations', 'mot'
  UNION ALL SELECT 'a large emitter of CO', 'un gros émetteur de CO', 'mot'
  UNION ALL SELECT 'to have a nuclear programme', 'avoir un programme nucléaire', 'mot'
  UNION ALL SELECT 'to open up its economy', 'ouvrir son économie', 'mot'
  UNION ALL SELECT 'to steal jobs from wealthy nations', 'prendre des emplois aux pays riches', 'mot'
  UNION ALL SELECT 'to have cheap labour', 'avoir une main-d’œuvre bon marché', 'mot'
  UNION ALL SELECT 'to outsource work to India', 'externaliser du travail en Inde', 'mot'
  UNION ALL SELECT 'to locate research labs in India', 'installer des laboratoires de recherche en Inde', 'mot'
  UNION ALL SELECT 'a magnet for programmers', 'un pôle d’attraction pour les programmeurs', 'mot'
  UNION ALL SELECT 'a thriving pharmaceutical industry', 'une industrie pharmaceutique prospère', 'mot'
  UNION ALL SELECT 'the back office of many banks', 'le back-office de bien des banques', 'mot'
  UNION ALL SELECT 'the next knowledge superpower', 'la prochaine superpuissance de la connaissance', 'mot'
  UNION ALL SELECT 'the place to be for cutting-edge research', 'l’endroit où aller pour la recherche de pointe', 'mot'
  UNION ALL SELECT 'a country with huge potential', 'un pays au potentiel énorme', 'mot'
  UNION ALL SELECT 'to chase China', 'être à la poursuite de la Chine', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'to rise / to be rising' AS terme, 'The first signs that India was rising came about 20 years back.' AS phrase, 'Les premiers signes de l’éveil de l’Inde datent d’environ vingt ans.' AS traduction, 0 AS position
  UNION ALL SELECT 'an Indian', 'India has some 400 universities, yet 25% of adult Indians are illiterate.', 'L’Inde a quelque 400 universités et pourtant, 25 % des Indiens d’âge adulte ne savent ni lire ni écrire.', 0
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 115. L’Afrique
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'L’Afrique', 'Vocabulaire thématique n° 115 · Continents et pays', NULL, 215 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'L’Afrique' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'L’Afrique' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'an ailing continent' AS terme, 'un continent mal en point' AS traduction, 'mot' AS type
  UNION ALL SELECT 'a continent in the making', 'un continent en devenir', 'mot'
  UNION ALL SELECT 'a rising continent', 'un continent qui s’éveille', 'mot'
  UNION ALL SELECT 'sub-Saharan Africa', 'l’Afrique subsaharienne', 'mot'
  UNION ALL SELECT 'North Africa', 'l’Afrique du nord', 'mot'
  UNION ALL SELECT 'to be ravaged by famine', 'être ravagé par la famine', 'mot'
  UNION ALL SELECT 'to be riven by conflict', 'être déchirée par les conflits', 'mot'
  UNION ALL SELECT 'to be hard hit by poverty', 'être durement touchée par la pauvreté', 'mot'
  UNION ALL SELECT 'to be drought-stricken', 'être frappée par la sécheresse', 'mot'
  UNION ALL SELECT 'to be decimated by HIV / Aids', 'être décimée par le sida', 'mot'
  UNION ALL SELECT 'to be impoverished by malaria', 'être appauvrie par le paludisme', 'mot'
  UNION ALL SELECT 'to be burdened by unfavourable geography', 'être handicapée par une géographie défavorable', 'mot'
  UNION ALL SELECT 'to be blighted by debt', 'être minée par les dettes', 'mot'
  UNION ALL SELECT 'to suffer from lack of infrastructure', 'souffrir du manque d’infrastructures', 'mot'
  UNION ALL SELECT 'to stamp out / to root out corruption', 'éradiquer la corruption', 'mot'
  UNION ALL SELECT 'corrupt politicians', 'des hommes politiques corrompus', 'mot'
  UNION ALL SELECT 'to get rid of dictators', 'évincer les dictateurs', 'mot'
  UNION ALL SELECT 'to do away with dictatorial regimes', 'en finir avec les régimes dictatoriaux', 'mot'
  UNION ALL SELECT 'to establish democracy', 'établir la démocratie', 'mot'
  UNION ALL SELECT 'to need good governance', 'avoir besoin d’être bien gouverné', 'mot'
  UNION ALL SELECT 'to reduce extreme poverty', 'réduire la misère', 'mot'
  UNION ALL SELECT 'to lift Africa out of poverty', 'sortir l’Afrique de la pauvreté', 'mot'
  UNION ALL SELECT 'to provide financial aid', 'fournir une aide financière', 'mot'
  UNION ALL SELECT 'to supply all Africans with electricity', 'fournir de l’électricité à tous les Africains', 'mot'
  UNION ALL SELECT 'to cancel African countries’ debts', 'annuler les dettes des pays africains', 'mot'
  UNION ALL SELECT 'to put Africa back on track', 'remettre l’Afrique sur les rails', 'mot'
  UNION ALL SELECT 'to help Africa to help itself', 'aider l’Afrique à s’aider elle-même', 'mot'
  UNION ALL SELECT 'to keep one’s promises', 'tenir ses promesses', 'mot'
  UNION ALL SELECT 'to give Africa access to the rich world’s markets', 'permettre à l’Afrique d’accéder aux marchés du monde riche', 'mot'
  UNION ALL SELECT 'to help bridge Africa’s technology gap', 'aider à combler le fossé technologique de l’Afrique', 'mot'
  UNION ALL SELECT 'to fund basic education', 'financer l’éducation de base', 'mot'
  UNION ALL SELECT 'to send many more children to school', 'scolariser beaucoup plus d’enfants', 'mot'
  UNION ALL SELECT 'to move Africa forward', 'faire avancer l’Afrique', 'mot'
  UNION ALL SELECT 'to free itself of western', 'se libérer de l’influence', 'mot'
  UNION ALL SELECT 'influence', 'occidentale', 'mot'
  UNION ALL SELECT 'to take charge of its own destiny', 'prendre en main sa propre destinée', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'sub-Saharan Africa' AS terme, 'Electrification is one of sub-saharan Africa’s most pressing socio-economic challenges.' AS phrase, 'L’électrification est l’un des défis socio-économiques les plus urgents de l’Afrique subsaharienne.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;

-- 116. La Chine
INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) SELECT 'La Chine', 'Vocabulaire thématique n° 116 · Continents et pays', NULL, 216 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = 'La Chine' AND proprietaire_id IS NULL);
SET @p = (SELECT id FROM lexik_paquets WHERE nom = 'La Chine' AND proprietaire_id IS NULL ORDER BY id LIMIT 1);
SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);
INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)
SELECT @p, x.terme, x.traduction, x.type, 'Continents et pays', 'import' FROM (
  SELECT 'the People’s Republic of China' AS terme, 'la République populaire de Chine' AS traduction, 'mot' AS type
  UNION ALL SELECT 'the Chinese / a Chinese', 'les Chinois / un Chinois', 'mot'
  UNION ALL SELECT 'the world’s most populated country', 'le pays le plus peuplé du monde', 'mot'
  UNION ALL SELECT 'to speak Chinese', 'parler chinois', 'mot'
  UNION ALL SELECT 'Mao’s statue', 'la statue de Mao', 'mot'
  UNION ALL SELECT 'the Great Leap Forward', 'le Grand Bond en avant', 'mot'
  UNION ALL SELECT 'to abolish its re-education camps', 'abolir ses camps de rééducation', 'mot'
  UNION ALL SELECT 'a party official', 'un responsable du parti', 'mot'
  UNION ALL SELECT 'today’s China', 'la Chine d’aujourd’hui', 'mot'
  UNION ALL SELECT 'China’s military potential', 'le potentiel militaire de la Chine', 'mot'
  UNION ALL SELECT 'to stand tall in the world', 'être un grand de ce monde', 'mot'
  UNION ALL SELECT 'to be a major space power', 'être une puissance spatiale majeure', 'mot'
  UNION ALL SELECT 'to set the pace in several scientific fields', 'donner le la dans plusieurs domaines scientifiques', 'mot'
  UNION ALL SELECT 'a huge consumer market', 'un vaste marché de consommateurs', 'mot'
  UNION ALL SELECT 'China is modernizing', 'la Chine se modernise', 'mot'
  UNION ALL SELECT 'to modernize the economy', 'moderniser l’économie', 'mot'
  UNION ALL SELECT 'unprecedented economic growth', 'une croissance économique sans précédent', 'mot'
  UNION ALL SELECT 'the world’s largest exporter', 'le premier exportateur mondial', 'mot'
  UNION ALL SELECT 'the world’s largest car manufacturer', 'le premier constructeur automobile mondial', 'mot'
  UNION ALL SELECT 'the world’s cheapest labour force', 'la main-d’œuvre la moins chère du monde', 'mot'
  UNION ALL SELECT 'the workshop of the world', 'l’atelier du monde', 'mot'
  UNION ALL SELECT 'to get materialistic', 'devenir matérialiste', 'mot'
  UNION ALL SELECT 'to be materially obsessed', 'être obsédé par le matérialisme', 'mot'
  UNION ALL SELECT 'to be bursting with consumers', 'regorger de consommateurs', 'mot'
  UNION ALL SELECT 'to become westernized', 's’occidentaliser', 'mot'
  UNION ALL SELECT 'China’s westernization', 'l’occidentalisation de la Chine', 'mot'
  UNION ALL SELECT 'to be heading towards capitalism', 'être en route pour le capitalisme', 'mot'
  UNION ALL SELECT 'rural China', 'la Chine rurale', 'mot'
  UNION ALL SELECT 'China’s urbanization', 'l’urbanisation de la Chine', 'mot'
  UNION ALL SELECT 'the world’s largest polluter', 'le premier pollueur mondial', 'mot'
  UNION ALL SELECT 'lead pollution', 'la pollution par le plomb', 'mot'
  UNION ALL SELECT 'to scrap its one-child policy', 'abandonner sa politique de l’enfant unique', 'mot'
) x WHERE @vide;
INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)
SELECT f.id, x.phrase, x.traduction, x.position FROM (
  SELECT 'the Chinese / a Chinese' AS terme, 'The Chinese could well be the first to build the quantum internet that promises ultra-secure, next-generation communications.' AS phrase, 'Les Chinois pourraient bien être les premiers à créer l’internet quantique qui promet des communications de nouvelle génération ultra-sécurisées.' AS traduction, 0 AS position
) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci WHERE @vide;
