# Journal des versions — Lexik

## Version 0.64 (en préparation, 29 décembre 2026) : invitations envoyées par courriel

Dans **Administration → Famille → Membres et invitations** :

- **L'invitation part toute seule** : indiquez l'adresse de la personne et son rôle, puis *Inviter*. Elle reçoit un courriel avec un bouton *Créer mon compte*. Si elle répond, sa réponse arrive à la personne qui l'a invitée.
- **Relancer** : chaque invitation en attente a un bouton *Relancer*. Il renvoie le courriel avec un nouveau lien, valable 14 jours de plus (l'ancien lien ne marche plus). La date du dernier envoi est affichée.
- Les invitations **expirées** restent dans la liste, pour pouvoir les relancer ou les annuler.
- Une invitation créée sans adresse peut être envoyée plus tard : tapez l'adresse sur sa ligne, puis *Envoyer*.
- Sans adresse, ou si le courriel ne peut pas partir, le lien à copier s'affiche comme avant.

### Pour la mise en ligne
- **Migrations à lancer d'abord** dans phpMyAdmin, dans l'ordre : `base/migration_004_sens_et_groupes.sql` (sauf si la 0.63 est déjà en ligne), puis `base/migration_005_envoi_invitations.sql` (ajoute une colonne à `lexik_invitations`). Les deux peuvent être relancées sans danger.
- Puis téléverser depuis `site/` (ce dossier contient aussi la 0.62 et la 0.63) :
  - `index.html` et **tout le dossier `assets/`** (inutile si la 0.63 est déjà en ligne) ;
  - `admin/admin.css`, `admin/membres.php` ;
  - `api/_boot.php`, `api/accueil.php`, `api/reglages.php`, `api/revision.php` ;
  - `includes/activite.php`, `includes/courriel.php` (nouveau), `includes/invitations.php`, `includes/revision.php`, `includes/session.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Facultatif : pour choisir l'adresse d'expéditeur, ajouter `'courriel_expediteur' => 'adresse@votre-domaine'` dans `includes/config.php`. Sans cette ligne, c'est `lexik@` suivi du domaine principal.
- Ne pas écraser `includes/config.php` ni le `.htaccess`.

## Version 0.63 (en préparation, 20 décembre 2026) : sens des questions et nouvelles fiches par groupes

Deux nouveaux réglages dans **Réglages**, propres à chaque membre.

- **Sens des questions** : *Alterner anglais → français et français → anglais* (le réglage par défaut), *Toujours anglais → français* ou *Toujours français → anglais*. Il s'applique aux choix multiples (en français → anglais : on voit le mot français et on choisit le mot anglais), aux traductions à taper, aux exercices sur les expressions et aux phrases à trous (qui sont en français → anglais). En mode alterné, même les choix multiples changent de sens d'une fois à l'autre. La dictée reste proposée dans tous les cas, sauf si on coupe le son.
- **Nouvelles fiches apprises à la suite** (de 1 à 10, 3 par défaut) : on découvre ce nombre de nouvelles fiches l'une après l'autre, puis Lexik pose une question sur chacune (dans le désordre) avant de passer au groupe suivant. Avec 1, chaque fiche est interrogée tout de suite après sa découverte. « Je connais déjà » retire la fiche du groupe.
- Le nombre de nouvelles fiches par jour se règle toujours au même endroit (*Nouvelles fiches par jour*).

### Pour la mise en ligne
- **Migration à lancer d'abord** dans phpMyAdmin : `base/migration_004_sens_et_groupes.sql` (ajoute deux colonnes à `lexik_utilisateurs`, peut être relancée sans danger). Sans elle, la connexion ne marche plus avec le nouveau code.
- Puis téléverser depuis `site/` (ce dossier contient aussi la 0.62 : il convient que la 0.62 soit déjà en ligne ou non) :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/_boot.php`, `api/accueil.php`, `api/reglages.php`, `api/revision.php` ;
  - `includes/revision.php`, `includes/session.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php` ni au `.htaccess`.

## Version 0.62 (en préparation, 20 décembre 2026) : ordre aléatoire et choix des thèmes de la séance

- **Ordre aléatoire** : les fiches d'une séance arrivent maintenant dans le désordre. Les nouvelles fiches sont tirées au hasard dans les thèmes de la séance (avant, elles arrivaient par ordre alphabétique), et les révisions du jour sont mélangées (les plus en retard restent prioritaires quand il y en a plus de 100).
- **Choisir les thèmes de la séance** : sur l'accueil, sous « Aujourd'hui », le lien *Thèmes de la séance* ouvre la liste des thèmes. Cochez-en un ou plusieurs (un groupe de thèmes) : les chiffres du jour et la séance ne portent plus que sur eux, « Apprendre 10 fiches de plus » aussi. Le choix est retenu sur l'appareil, pour chaque membre. *Revenir à tous mes thèmes* (ou tout décocher) reprend tous les thèmes que vous étudiez.
- On peut aussi cocher un thème qu'on n'étudie pas d'habitude, pour une séance ponctuelle. La séance « mes mots ratés » reste sur tous les thèmes.

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/accueil.php`, `api/revision.php` ;
  - `includes/revision.php`, `includes/version.php` ;
  - `CHANGELOG.md`.

## Version 0.61 (20 décembre 2026) : continuer après les nouvelles fiches du jour

Après les 10 nouvelles fiches du jour, Lexik n'avait plus rien à proposer avant le lendemain.

- Un bouton **Apprendre 10 fiches de plus** apparaît en fin de séance et sur l'accueil, une fois les nouvelles fiches du jour vues. On peut le réutiliser autant de fois qu'on veut.
- Le réglage *Nouvelles fiches par jour* ne change pas : le lendemain, on repart avec le nombre habituel.

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Par-dessus la **0.5 ou la 0.6**, téléverser tout le contenu de `site/` :
  - `index.html`, `manifest.webmanifest`, `sw.js`, les icônes et tout le dossier `assets/` ;
  - `api/revision.php` ;
  - `includes/revision.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php` ni au `.htaccess`.

## Version 0.6 (en préparation, 20 décembre 2026) : dictée, expressions et Lexik sur l'écran d'accueil

Deux nouveaux exercices dans les séances, et Lexik s'installe comme une application.

- **Dictée** : Lexik prononce le mot ou l'expression en anglais, et on l'écrit (la traduction est donnée en indice). Le bouton 🔊 *Écouter* permet de réécouter. Dans le bus ou en réunion, *Pas de son pour l'instant* remplace les dictées par un autre exercice jusqu'à la fin de la séance.
- **Exercice sur les expressions** (idiomes, proverbes, verbes à particule) : soit retrouver **ce que l'expression veut vraiment dire** parmi 4 propositions (avec le mot à mot en aide, pour voir le piège), soit retrouver **l'expression anglaise** qui correspond à un sens en français. Il remplace, pour ces fiches, la traduction tapée en français, difficile à corriger.
- **Les exercices tournent** : à chaque révision d'une fiche, Lexik passe au suivant (traduction, phrase à trous, anglais à écrire, dictée…), pour la connaître dans les deux sens, à l'écrit comme à l'oral.
- **Lexik sur l'écran d'accueil** : sur téléphone, tablette ou ordinateur, Lexik peut s'installer comme une application (icône, plein écran). Le bouton *Installer Lexik* se trouve dans **Réglages** ; sur iPhone, Réglages explique comment faire depuis Safari.
- **Réseau qui coupe** : une séance commencée continue sans réseau. Les réponses sont gardées dans le téléphone et envoyées dès que la connexion revient (un message l'indique). La date de chaque réponse est conservée, donc les prochaines révisions sont bien calculées. Il faut tout de même du réseau pour ouvrir Lexik et lancer la séance.

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `manifest.webmanifest`, `sw.js`, `icone-192.png`, `icone-512.png`, `icone-masquable-512.png`, `apple-touch-icon.png` (**nouveaux**, à la racine de Lexik, à côté de `index.html`) ;
  - `api/revision.php` ;
  - `includes/revision.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php` ni au `.htaccess`.

## Version 0.5 (20 décembre 2026) : l'IA aide à remplir les fiches

Créer une fiche complète prend du temps : l'IA (Claude, d'Anthropic) propose maintenant le contenu, et chacun relit avant d'enregistrer.

- **Bouton « ✨ Suggérer avec l'IA »** dans l'écran de création et de modification d'une fiche. On tape le mot ou l'expression en anglais, et l'IA propose la traduction, le type (idiome, verbe à particule, faux ami…), le sens mot à mot et le vrai sens, l'équivalent français, le registre, l'accent, le niveau (A1 à C2), la prononciation et deux ou trois exemples traduits.
- **Rien n'est écrasé** : l'IA ne remplit que les champs encore vides. Si l'orthographe tapée semble fausse, elle le signale (« Orthographe proposée par l'IA : … ») sans la changer.
- **Toujours relire** : la fiche n'est enregistrée que quand on clique sur *Enregistrer*, après correction si besoin.
- **Dépenses sous contrôle** : nouvelle page Administration → Réglages → **Aide de l'IA**, où l'administrateur active ou coupe le bouton, choisit le modèle (Opus 5.5 par défaut, Sonnet 5.5 ou Haiku 5.5 moins chers) et fixe un **plafond mensuel** (2 $ US par défaut, soit environ 200 suggestions avec Opus). Une fois le plafond atteint, plus de suggestion jusqu'au 1er du mois suivant. Chaque membre est aussi limité à 50 suggestions par jour.
- **Suivi** : la même page montre ce qui a été dépensé ce mois-ci, par membre et par mois (coût estimé d'après les jetons). Les suggestions apparaissent aussi dans les statistiques d'utilisation.
- **Désactivée tant qu'aucune clé n'est configurée** : sans clé, le bouton n'apparaît pas. La clé reste sur le serveur, elle n'est jamais envoyée au navigateur.

### Pour la mise en ligne
- Aucune migration : la base ne change pas (la table `lexik_ia_consommation` existe depuis la 0.1).
- Pour activer l'IA : ajouter la clé de l'API Claude dans `includes/config.php` du serveur (ligne `'cle_api_claude' => '...'`), voir le LISEZMOI.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/ia.php` (**nouveau**), `api/_boot.php` ;
  - `admin/ia.php` (**nouveau**), `admin/_init.php`, `admin/admin.css` ;
  - `includes/ia.php` (**nouveau**), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas écraser `includes/config.php` : le modifier sur le serveur, à la main.

## Version 0.43 (20 décembre 2026) : 12 grands thèmes

Les 122 paquets communs étaient trop nombreux : ils sont regroupés en 12 grands thèmes, et le mot « paquet » disparaît.

- **12 thèmes** : *Expressions et idiomes*, *Vie quotidienne*, *Cuisine et alimentation*, *Voyages et transports*, *Société et famille*, *Politique, justice et droits*, *Environnement*, *Économie, travail et affaires*, *Science et technologie*, *Santé*, *Sport, loisirs et médias*, *Pays et continents*.
- **« Paquet » devient « thème »** partout, en français (*topic* en anglais).
- **Sous-thèmes** : les anciens paquets du livre (*La pauvreté*, *Le recyclage*, *La covid-19*…) deviennent les sous-thèmes de leurs fiches. Sur la page d'un thème, un nouveau filtre **Sous-thème** permet de n'afficher qu'eux. Les sous-thèmes de moins de 5 fiches sont réunis dans *Autres*.
- **Rien n'est perdu** : les fiches, les exemples et la progression de chacun sont conservés. Les paquets personnels ne bougent pas ; ils s'appellent maintenant thèmes personnels.
- **« J'étudie ce thème »** : si vous aviez choisi vos paquets, un thème est coché dès que vous étudiiez au moins un de ses anciens paquets. Vos séances peuvent donc proposer plus de nouvelles fiches qu'avant ; décochez les thèmes qui ne vous intéressent pas.
- **Séances** : les nouvelles fiches arrivent maintenant tous thèmes mélangés (d'abord le dictionnaire de départ, puis le livre dans son ordre), sinon un grand thème bloquerait les autres pendant des semaines. Dans les choix multiples, les mauvaises réponses viennent de préférence du même sous-thème.
- Dans une fiche, le champ *Thème* s'appelle *Sous-thème* et se trouve à côté du choix du thème.

### Pour la mise en ligne
- **Migration à lancer d'abord** dans phpMyAdmin (onglet Importer) : `database/migration_003_grands_themes.sql`. Celle de la 0.41 doit déjà avoir été lancée.
- Téléverser depuis `site/` :
  - `index.html`, `icon.svg` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/vocabulaire.php`, `api/revision.php` ;
  - `admin/evidents.php`, `admin/index.php`, `admin/statistiques.php` ;
  - `includes/activite.php`, `includes/revision.php`, `includes/roles.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.42 (19 décembre 2026) : correction des cases à cocher

- **Cases à cocher lisibles** : depuis la 0.4, le texte à côté des cases (*J'étudie ce paquet*, *Afficher les mots trop évidents*, *Rester connecté sur cet appareil*…) était écrasé dans une colonne très étroite, un mot par ligne. Il s'affiche de nouveau normalement.

### Pour la mise en ligne
- Aucune migration : la base ne change pas (celle de la 0.41 doit déjà avoir été lancée).
- Téléverser depuis `site/` :
  - `index.html`, `icon.svg` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.41 (19 décembre 2026) : 4 200 mots et expressions par thème

Le vocabulaire du livre thématique d'Olivier entre dans Lexik.

- **116 nouveaux paquets communs**, un par thème du livre, dans le même ordre : *La population mondiale*, *La pauvreté*… jusqu'à *La Chine*. Chaque fiche indique sa grande partie (Les grands problèmes actuels, L'environnement, L'économie, Science et technologie, La santé, Sport et loisirs, Continents et pays).
- **Environ 4 200 fiches** : mots, expressions et tournures, avec leur traduction. Quand le livre donne plusieurs façons de dire la même chose (« to soar / to spiral / to skyrocket »), elles sont sur la même fiche et chacune est acceptée comme bonne réponse.
- **Environ 500 exemples traduits**, repris des phrases « Les mots au service des idées » du livre, rattachés à la fiche dont le mot apparaît dans la phrase (2 au plus par fiche).
- Les termes déjà présents dans un autre paquet ne sont pas ajoutés une deuxième fois.
- **« to » devant chaque verbe**, pour les distinguer des noms et des adjectifs : c'est le cas de toutes les nouvelles fiches, et 40 verbes du dictionnaire de départ deviennent « to alleviate », « to simmer », « to tidy up »… Comme avant, « to » n'est pas exigé quand on tape la réponse.
- **Mots trop évidents** : le calcul ignore maintenant « to » et les articles (« a census » / « un recensement »), sinon les mots transparents des nouveaux paquets n'étaient pas repérés. Les scores de toutes les fiches sont recalculés à la prochaine ouverture de l'administration.
- Les nouvelles fiches arrivent dans les séances **après** celles des paquets existants, au rythme des nouvelles fiches par jour de chacun. Si vous avez choisi vos paquets (case *J'étudie ce paquet*), les nouveaux paquets ne s'ajoutent pas tout seuls : cochez ceux qui vous intéressent.

### Pour la mise en ligne
- **Migration à lancer d'abord** dans phpMyAdmin (onglet Importer) : `database/migration_002_vocabulaire_thematique.sql` (environ 600 Ko). Elle ajoute les paquets et les fiches et met « to » devant les verbes ; elle peut être relancée sans créer de doublons.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (reconstruits avec le nouveau numéro de version ; les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `includes/transparence.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.4 (19 décembre 2026) : écran de progression

Chacun voit où il en est et ce qui l'attend.

- **Nouvel écran Progression** (lien en haut de l'application, et bouton *Ma progression* sur l'accueil).
- **Série de jours** : nombre de jours de suite avec au moins une réponse, et le record. Si rien n'a encore été fait aujourd'hui, un rappel invite à réviser pour garder la série.
- **Où j'en suis** : pour l'ensemble et pour chaque paquet étudié, une barre montre les fiches pas encore vues, en cours, maîtrisées (retenues plus de 21 jours) et déjà connues.
- **Révisions des 7 prochains jours** : combien de fiches reviendront chaque jour (aujourd'hui inclut le retard).
- **Calendrier d'activité** sur 12 semaines : une case par jour, plus foncée quand on a beaucoup révisé.
- **Taux de bonnes réponses** sur 30 jours et nombre de fiches maîtrisées.
- **Mes mots les plus ratés** : les 10 fiches les plus ratées sur 30 jours, et le bouton **Réviser mes mots ratés**, qui lance une séance avec ces fiches même si leur date de révision n'est pas encore arrivée (aussi accessible depuis l'accueil).

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/progression.php` (**nouveau**), `api/revision.php` ;
  - `includes/revision.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.3 (19 décembre 2026) : séances de révision avec répétition espacée

Lexik devient un vrai outil d'apprentissage : chaque membre a sa séance du jour, à son rythme.

- **Séance du jour** : l'accueil affiche « 12 révisions et 5 nouvelles fiches », avec le bouton *Commencer la séance* et une barre d'objectif quotidien. Le lien *Réviser* en haut de l'application y mène aussi. Les révisions en retard passent d'abord, puis les nouvelles fiches.
- **Nouvelles fiches** : d'abord une découverte de la fiche complète (traduction, sens, exemples), avec *Continuer* ou *Je connais déjà*. Quelques fiches plus loin, un QCM vérifie qu'elle est retenue.
- **Exercices selon le stade** : QCM à 4 choix pendant l'apprentissage, puis en révision une alternance entre traduire en français, traduire en anglais et compléter une phrase d'exemple (phrase à trous). Les petites fautes de frappe sont tolérées (« Presque ! »), les accents, les majuscules, « to » et les articles ne sont pas exigés.
- **Note après chaque réponse** : *À revoir*, *Difficile*, *Bien* ou *Facile*. La note proposée dépend de la réponse (une erreur propose *À revoir*). Sur ordinateur, les touches 1 à 4 et Entrée vont plus vite. Une fiche ratée revient un peu plus loin dans la même séance.
- **Répétition espacée (FSRS)**, l'algorithme moderne d'Anki : chaque réponse calcule la prochaine date de révision de la fiche, pour chaque membre. Une fiche bien sue revient dans quelques jours, puis de plus en plus tard ; une fiche oubliée revient vite.
- **Bilan de fin de séance** : nombre de réponses, pourcentage de bonnes réponses, nouvelles fiches découvertes et durée.
- **Prononciation** : un bouton 🔊 fait entendre le mot ou l'exemple en anglais (voix du navigateur, gratuite), avec l'accent britannique ou américain choisi.
- **Mes réglages** (lien *Réglages*) : nouvelles fiches par jour (10 par défaut), objectif quotidien, accent, et réviser ou non les mots trop évidents.
- **Choisir ses paquets** : dans un paquet, la case *J'étudie ce paquet* décide si ses fiches arrivent dans les séances. Au départ, chacun étudie tous les paquets communs et ses propres paquets.
- **Ma progression sur une fiche** : l'écran d'une fiche indique où on en est (pas encore étudiée, en révision…), la date de la prochaine révision, et propose *Je connais déjà* (la fiche sort de ses révisions, pas de celles des autres) ou *Remettre dans mes révisions*. Dans un paquet, les fiches en cours et connues sont signalées.
- **Statistiques** : les fins de séance (nombre de réponses et de bonnes réponses), les fiches marquées « Je connais déjà » et les réglages apparaissent dans le journal.

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/revision.php` et `api/reglages.php` (**nouveaux**), `api/accueil.php`, `api/vocabulaire.php` ;
  - `includes/fsrs.php` et `includes/revision.php` (**nouveaux**), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.2 (19 décembre 2026) : créer et modifier les fiches et les paquets

Chacun peut maintenant enrichir le vocabulaire depuis l'application, sur ordinateur comme sur téléphone.

- **Nouvel écran Vocabulaire** (lien en haut de l'application) : les paquets sont classés en *Mes paquets*, *Paquets communs* et *Paquets partagés par la famille*, avec le nombre de fiches de chacun. Les paquets de l'accueil sont aussi cliquables.
- **Paquets personnels pour tous**, apprenants compris : chacun crée ses paquets et y ajoute ses propres mots et expressions. Une case *Visible par la famille* (cochée par défaut) permet de le partager en lecture ou de le garder pour soi. Personne d'autre ne peut modifier un paquet personnel, pas même l'administrateur.
- **Paquets communs** : l'administrateur et les contributeurs peuvent en créer, les renommer et modifier toutes leurs fiches. Un paquet ne se supprime que lorsqu'il est vide, pour ne jamais perdre de fiches par erreur.
- **Fiche complète** : anglais, français (plusieurs sens séparés par « / »), type (mot, verbe à particule, expression courante, expression idiomatique, proverbe, faux ami) et jusqu'à 10 exemples avec leur traduction. Le lien *Plus de détails* ouvre les autres champs : sens mot à mot, ce que ça veut dire, équivalent français, registre (familier, soutenu…), anglais britannique ou américain, niveau (A1 à C2), thème, prononciation et notes.
- **Doublons évités** : si le mot anglais existe déjà dans un paquet visible, l'application le signale avec un lien vers la fiche existante. On peut alors annuler ou *Enregistrer quand même*.
- **Mots trop évidents** : le score de ressemblance est calculé dès qu'une fiche est créée ou que son anglais ou son français change. Une fiche trop évidente apparaît en grisé et reste à valider dans Administration → Vocabulaire, comme les autres.
- **Dans un paquet** : recherche (accents et majuscules ignorés) dans l'anglais, le français et le thème, filtre par type, et case pour afficher ou cacher les mots trop évidents.
- **Déplacer ou supprimer une fiche** depuis l'écran de modification. Une fiche supprimée disparaît pour tout le monde mais reste dans la base, avec la progression qui s'y rattache.
- **Statistiques** : les créations, modifications et suppressions de fiches et de paquets apparaissent dans le journal (Administration → Statistiques).
- **Livraison** : le paquet de livraison se crée maintenant aussi sous Windows (l'archive .zip ne se faisait pas).

### Pour la mise en ligne
- Aucune migration : la base ne change pas.
- Téléverser depuis `site/` :
  - `index.html` et **tout le dossier `assets/`** (les anciens fichiers de `assets/` peuvent être supprimés du serveur) ;
  - `api/vocabulaire.php` (**nouveau**) ;
  - `includes/vocabulaire.php` (**nouveau**), `includes/activite.php`, `includes/textes_en.php`, `includes/version.php` ;
  - `CHANGELOG.md`.
- Ne pas toucher à `includes/config.php`.

## Version 0.1 (mise en ligne le 19 décembre 2026) : comptes de la famille, rôles et dictionnaire de départ

Première version de la nouvelle application. Elle pose les fondations ; les révisions arrivent dans les versions suivantes.

- **Comptes sur invitation.** Pas d'inscription libre : l'administrateur crée un lien d'invitation (valable 14 jours, utilisable une seule fois) et l'envoie à la personne, qui choisit son prénom et son mot de passe. Le premier compte créé sur un site neuf devient administrateur.
- **Trois rôles** : *Administrateur* (accès complet), *Contributeur* (apprend et enrichit le vocabulaire commun) et *Apprenant* (apprend à son rythme). **Tout le monde peut créer ses propres fiches** dans un paquet personnel (l'écran de création arrive avec la version 0.2) ; seuls l'administrateur et les contributeurs modifient le vocabulaire commun. Le tableau des droits est visible dans Administration → Famille → Rôles. Le rôle se change à tout moment ; il reste toujours au moins un administrateur.
- **Rester connecté** : case cochée par défaut, la connexion dure 60 jours sur l'appareil. Après 8 mauvais mots de passe, il faut attendre 15 minutes.
- **Dictionnaire de départ** : les 432 fiches de l'ancienne application, réparties en 6 paquets communs (Affaires, Expressions, Nourriture, Quotidien, Technologie, Voyage). Les exemples (« Ex: … ») deviennent de vrais exemples (370), les explications des idiomes (« Signifie: … ») deviennent le sens réel, et le type de chaque fiche (idiome, proverbe, verbe à particule…) est déduit automatiquement.
- **Mots trop évidents** (Administration → Vocabulaire) : chaque fiche reçoit un score de ressemblance entre l'anglais et le français, de 0 à 100. À partir de 80, elle est proposée à la validation : *Masquer* (trop évident, ne sera pas révisé), *Garder* (utile malgré la ressemblance) ou *Faux ami* (jamais masqué). Environ 80 fiches sont concernées au départ (Buffet, Brunch, Algorithm…). Un onglet signale aussi les doublons possibles. Seul l'administrateur peut changer le seuil.
- **Statistiques d'utilisation** (Administration → Analyse) : membres actifs, connexions, jours d'utilisation par membre, appareils, écrans les plus ouverts et journal des derniers événements, sur 7 jours à 12 mois. Aucune adresse IP n'est conservée.
- **Nouveautés** (Administration → Analyse) : ce journal des versions, consultable dans l'application.
- **Accueil** : nombre de fiches à apprendre (hors mots trop évidents) et liste des paquets.
- **Français ou anglais** : un bouton FR/EN en haut de l'application et de l'administration change la langue de l'interface. Le choix est retenu sur l'appareil ; au premier passage, la langue du navigateur est utilisée. Le contenu (fiches, noms des paquets) et ce journal des versions restent tels qu'ils ont été saisis.
- **Application construite avec Vue**, un outil moderne qui facilitera l'ajout des écrans de révision. Rien à installer sur le serveur : le paquet de livraison contient l'application déjà prête.

### Pour la mise en ligne
- Nouvelle installation : choisir la base MySQL (celle de debacker.ca convient : toutes les tables de Lexik commencent par `lexik_` et ne se mélangent pas avec les autres), en faire une sauvegarde, puis importer `database/schema.sql` et ensuite `database/donnees_initiales.sql` dans phpMyAdmin.
- Copier `includes/config.exemple.php` en `includes/config.php` et le remplir (accès à la base, adresse du site).
- Téléverser tout le dossier `site/` du paquet de livraison (premier envoi : tous les fichiers sont nouveaux, dont `index.html`, `icon.svg` et le dossier `assets/`).
- Ouvrir l'adresse du site et créer le compte administrateur.
