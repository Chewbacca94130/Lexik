"""Transforme le livre de vocabulaire thématique (PDF « Vocabulaire 1 » à « Vocabulaire 10 ») en migration SQL.

Usage : python3 outils/generer_vocabulaire_thematique.py fichier1.pdf fichier2.pdf … > database/migration_NNN_vocabulaire_thematique.sql
        (les PDF dans l'ordre du livre ; nécessite le module pdfplumber : pip install pdfplumber)

Mise en page du livre :
- chaque thème commence par « N. TITRE ANGLAIS » puis le titre français ;
- deux colonnes : l'anglais en gras à gauche, le français en italique à partir de x ≈ 310 ;
  une entrée peut tenir sur plusieurs lignes (lignes rapprochées, moins de 22 points d'écart) ;
- puis une partie « Les mots au service des idées » : phrases anglaises (gras) suivies de leur traduction (italique).

Ce que fait le script :
- un paquet commun par thème (116 paquets), dans l'ordre du livre, après les paquets existants ;
- « to » devant chaque verbe (le livre le met presque partout ; les quelques oublis sont corrigés ci-dessous) ;
- plusieurs sens français séparés par une virgule deviennent « / » (comme dans le reste de Lexik) ;
- un terme déjà présent (dans un thème précédent ou dans le dictionnaire de départ) n'est pas ajouté une 2e fois ;
- chaque phrase « au service des idées » devient un exemple (avec sa traduction) de la fiche du thème
  dont le terme y apparaît (2 exemples au plus par fiche) ;
- la migration peut être relancée sans créer de doublons : un paquet qui contient déjà des fiches est sauté.
"""
import re
import sys
from pathlib import Path

import pdfplumber

COLONNE_FR = 305          # abscisse qui sépare la colonne anglaise de la colonne française
ECART_SUITE = 22          # écart vertical (points) en dessous duquel une ligne prolonge l'entrée précédente
MAX_EXEMPLES = 2

# Noms des paquets (titres français du sommaire, corrigés) et grandes parties du livre.
NOMS = """La population mondiale|La pauvreté|Les inégalités dans le monde|La famine|Les sans-abri|L’immigration|
Le terrorisme|La lutte contre le terrorisme|Le racisme|La maltraitance des enfants|La maltraitance des femmes|
L’égalité des sexes|L’avortement|Les femmes au foyer|Les femmes et le travail|La famille|La dénatalité|
Délinquance et criminalité|Les jeunes aujourd’hui|La peine de mort|La ville|La vie urbaine|La circulation urbaine|
La voiture|Les transports urbains|La sécurité routière|Les droits de l’homme|Les droits des animaux|L’euthanasie|
La presse|La recherche du bonheur|L’ère de la vitesse|L’atteinte à la vie privée|L’importance de l’anglais|
L’éducation (1)|L’éducation (2)|La religion|La justice|Les systèmes politiques, la vie politique|
L’état de la planète|La prise de conscience écologique|Le réchauffement de la planète|Les océans en danger|
La crise de l’eau|Les espèces en danger|Les forêts en danger|Les catastrophes climatiques|L’invasion du plastique|
La société de gaspillage|Le gaspillage alimentaire|Le recyclage|Les énergies fossiles|La pollution de l’air|
Les énergies renouvelables|L’énergie nucléaire|La situation économique|La crise économique|Le chômage|
Le monde du travail|La révolution du travail|Le monde de l’entreprise|Salaires et agitation sociale|
La protection sociale|La retraite|L’économie souterraine|Une société fondée sur l’argent|La publicité|
Le commerce mondial|Le commerce : la distribution|Le transport aérien|Le transport des marchandises|L’agriculture|
Le commerce équitable|Consumérisme et décroissance|La mondialisation|L’altermondialisme|
Les progrès de la médecine|Les manipulations génétiques|La biotechnologie|La révolution robotique|
Travailler à l’heure de la haute technologie|L’ère informatique, l’ère numérique|Le téléphone|
L’exploration spatiale|Destination Mars|La santé : les soins médicaux|Principaux problèmes de santé|
Les maladies infectieuses|La covid-19|Le sida|L’obésité|La drogue|L’alcoolisme|Le tabac|La sexualité|
La vieillesse|Comment vivre jusqu’à cent ans|Le sport|Les jeux olympiques|Le football|Les sports extrêmes|
Sport, technologie et argent|Le dopage|Voyages et tourisme|La télévision|Les États-Unis d’Amérique|
Les institutions et la vie politique américaines|La violence et les armes aux États-Unis|Le Royaume-Uni|
Le Royaume-Uni : le Brexit|Les institutions et la vie politique britanniques|La monarchie britannique|L’Europe|
L’Inde|L’Afrique|La Chine""".replace("\n", "").split("|")

PARTIES = [
    (39, "Les grands problèmes actuels"),
    (55, "L’environnement"),
    (76, "L’économie"),
    (85, "Science et technologie"),
    (97, "La santé"),
    (105, "Sport et loisirs"),
    (116, "Continents et pays"),
]

# Verbes sans « to » dans le livre (2e ou 3e variante d'une entrée) : texte exact → texte corrigé.
CORRECTIONS_EN = {
    "extend maternity / paternity leave": "to extend maternity / paternity leave",
    "to attack sb / assault sb / mug sb": "to attack sb / to assault sb / to mug sb",
    "to go bankrupt / go broke / go bust": "to go bankrupt / to go broke / to go bust",
    "to protect / preserve the environment": "to protect / to preserve the environment",
    "to store / convert energy": "to store / to convert energy",
    "to cut / raise interest rates": "to cut / to raise interest rates",
    "to draw / get / receive one’s pension": "to draw / to get / to receive one’s pension",
    "to twist / sprain one’s ankle": "to twist / to sprain one’s ankle",
    "to cough / sneeze into your elbow": "to cough / to sneeze into your elbow",
    "to put on / lose weight": "to put on / to lose weight",
    "to be / go on a diet": "to be / to go on a diet",
    "to stop kissing / shaking hands": "to stop kissing / to stop shaking hands",
    "to be pensioned off / put out to grass": "to be pensioned off / to be put out to grass",
    "to be hospitalized / taken to hospital": "to be hospitalized / to be taken to hospital",
}

PARTICULES = r"(up|out|off|on|in|down|over|away|back|through|around|about|along|across|into|by)"


# ---------------------------------------------------------------------------
# Lecture des PDF
# ---------------------------------------------------------------------------

def lignes(page):
    mots = sorted(page.extract_words(extra_attrs=["fontname", "size"]), key=lambda w: (w["top"], w["x0"]))
    res = []
    for w in mots:
        if res and abs(res[-1][0]["top"] - w["top"]) < 3:
            res[-1].append(w)
        else:
            res.append([w])
    return [sorted(l, key=lambda w: w["x0"]) for l in res]


def texte(mots):
    return " ".join(w["text"] for w in mots)


def lire_livre(fichiers):
    themes, theme, mode = [], None, None
    for f in fichiers:
        for page in pdfplumber.open(f).pages:
            haut_prec = None
            for l in lignes(page):
                taille = round(max(w["size"] for w in l))
                police = l[0]["fontname"]
                t = texte(l)
                if taille < 14 or taille >= 27:        # numéros de page, exposants, titres de partie
                    continue
                if taille >= 20:                         # titres
                    m = re.match(r"^(\d+)\.\s+(.*)$", t)
                    if m and "Bold" in police and "Italic" not in police:
                        theme = {"n": int(m.group(1)), "entrees": [], "phrases": []}
                        themes.append(theme)
                        mode = "titre"
                    elif theme and ("SERVICE" in t or "IDÉES" in t or t.startswith("LES MOTS")):
                        mode = "phrases"
                    continue
                if theme is None:                        # sommaire
                    continue
                if mode == "titre":
                    mode = "vocabulaire"
                if mode == "vocabulaire":
                    en = [w for w in l if w["x0"] < COLONNE_FR]
                    fr = [w for w in l if w["x0"] >= COLONNE_FR]
                    haut = l[0]["top"]
                    rapprochee = haut_prec is not None and haut - haut_prec < ECART_SUITE
                    haut_prec = haut
                    E = theme["entrees"]
                    if not E or (en and fr and not rapprochee):
                        E.append({"en": texte(en), "fr": texte(fr)})
                    else:
                        if en:
                            E[-1]["en"] = (E[-1]["en"] + " " + texte(en)).strip()
                        if fr:
                            E[-1]["fr"] = (E[-1]["fr"] + " " + texte(fr)).strip()
                else:
                    P = theme["phrases"]
                    francais = "Italic" in police and l[0]["x0"] > 90
                    if not francais:
                        if P and not P[-1]["fr"]:
                            P[-1]["en"] += " " + t
                        else:
                            P.append({"en": t, "fr": ""})
                    elif P:
                        P[-1]["fr"] = (P[-1]["fr"] + " " + t).strip()
    return themes


# ---------------------------------------------------------------------------
# Nettoyage
# ---------------------------------------------------------------------------

def nettoyer(t):
    t = t.replace("( ", "(").replace(" )", ")")
    t = re.sub(r"/\s*/", "/", t)
    t = re.sub(r"(\w)- (\w)", r"\1-\2", t)            # coupures de ligne : « mi- temps »
    t = re.sub(r"(\d) (st|nd|rd|th)\b", r"\1\2", t)     # « 21 st century »
    t = re.sub(r"\s*/\s*", " / ", t) if " / " in t or "/ " in t or " /" in t else t
    t = re.sub(r"workers’rights", "workers’ rights", t)
    return re.sub(r"\s+", " ", t).strip()


def siecle(fr, en):
    """Les siècles en petites capitales (« xxie ») disparaissent à la lecture du PDF : on les reprend de l'anglais."""
    m = re.search(r"\b(\d\d)(st|nd|rd|th) century", en)
    if m and " e siècle" in fr:
        romains = {"18": "XVIIIe", "19": "XIXe", "20": "XXe", "21": "XXIe", "22": "XXIIe"}
        fr = fr.replace(" e siècle", " " + romains.get(m.group(1), m.group(1) + "e") + " siècle")
    return fr


def virgules_en_barres(fr):
    """« les estimations, les prévisions » → « les estimations / les prévisions » (hors parenthèses et nombres)."""
    res, prof = [], 0
    for i, c in enumerate(fr):
        if c == "(":
            prof += 1
        elif c == ")":
            prof = max(0, prof - 1)
        if c == "," and prof == 0 and not (i > 0 and fr[i - 1].isdigit() and i + 1 < len(fr) and fr[i + 1].isdigit()):
            res.append(" /")
        else:
            res.append(c)
    return re.sub(r"\s+", " ", "".join(res)).strip()


def cle(terme):
    """Clé de comparaison pour repérer les doublons."""
    t = terme.lower().replace("’", "'")
    t = re.sub(r"\s+", " ", t).strip()
    return re.sub(r"^to ", "", t)


def type_fiche(terme):
    variantes = terme.split(" / ")
    if all(re.fullmatch(rf"to [a-z]+ {PARTICULES}( (sth|sb))?", v) for v in variantes):
        return "verbe_particule"
    return "mot"


# ---------------------------------------------------------------------------
# Exemples : rattacher chaque phrase à la fiche du thème dont le terme y apparaît
# ---------------------------------------------------------------------------

VIDES = r"^(to be |to |a |an |the |be )+"


def motifs(terme):
    res = []
    for variante in terme.split(" / "):
        v = re.sub(r"\([^)]*\)", " ", variante.lower().replace("’", "'"))
        v = re.sub(r"\b(sb|sth|one's|sb's|your|his|her)\b", " ", v)
        v = re.sub(VIDES, "", v.strip())
        v = re.sub(r"[^a-z' -]", " ", v)
        mots = v.split()
        if not mots or len(" ".join(mots)) < 5:
            continue
        parties = []
        for i, m in enumerate(mots):
            if (i == 0 or i == len(mots) - 1) and len(m) > 3:
                racine = m[:-1] if m.endswith(("e", "y")) else m
                parties.append(re.escape(racine) + r"[a-z]{0,4}")
            else:
                parties.append(re.escape(m))
        res.append((len(" ".join(mots)), re.compile(r"\b" + r"\s+".join(parties) + r"\b")))
    return res


def rattacher(fiches, phrases):
    for f in fiches:
        f["exemples"] = []
        f["motifs"] = motifs(f["terme"])
    for p in phrases:
        if not p["en"] or not p["fr"]:
            continue
        phrase = p["en"].lower().replace("’", "'")
        meilleur, longueur = None, 0
        for f in fiches:
            if len(f["exemples"]) >= MAX_EXEMPLES:
                continue
            for lg, motif in f["motifs"]:
                if lg > longueur and motif.search(phrase):
                    meilleur, longueur = f, lg
        if meilleur:
            meilleur["exemples"].append(p)


# ---------------------------------------------------------------------------
# Écriture SQL
# ---------------------------------------------------------------------------

def sql(v):
    return "'" + v.replace("\\", "\\\\").replace("'", "''") + "'"


def termes_existants(racine):
    """Termes du dictionnaire de départ (pour ne pas les ajouter une 2e fois)."""
    source = (racine / "database" / "donnees_initiales.sql").read_text(encoding="utf-8")
    return {cle(m.replace("''", "'")) for m in re.findall(r"VALUES \(\d+, \d+, '((?:[^']|'')*)'", source)}


def main(fichiers):
    racine = Path(__file__).resolve().parent.parent
    themes = lire_livre(fichiers)
    if [t["n"] for t in themes] != list(range(1, len(NOMS) + 1)):
        sys.exit("Thèmes inattendus : " + ", ".join(str(t["n"]) for t in themes))
    vus = termes_existants(racine)
    sortie, nb_fiches, nb_exemples, nb_doublons = [], 0, 0, 0
    for theme in themes:
        n = theme["n"]
        partie = next(nom for fin, nom in PARTIES if n <= fin)
        fiches = []
        for e in theme["entrees"]:
            en, fr = nettoyer(e["en"]), virgules_en_barres(nettoyer(e["fr"]))
            en = CORRECTIONS_EN.get(en, en)
            fr = siecle(fr, en)
            if not en or not fr:
                continue
            if cle(en) in vus:
                nb_doublons += 1
                continue
            vus.add(cle(en))
            fiches.append({"terme": en[:190], "traduction": fr[:255]})
        phrases = [{"en": nettoyer(p["en"]), "fr": siecle(nettoyer(p["fr"]), nettoyer(p["en"]))} for p in theme["phrases"]]
        rattacher(fiches, phrases)

        nom = NOMS[n - 1]
        description = f"Vocabulaire thématique n° {n} · {partie}"
        sortie.append(f"\n-- {n}. {nom}")
        sortie.append(
            "INSERT INTO lexik_paquets (nom, description, proprietaire_id, position) "
            f"SELECT {sql(nom)}, {sql(description)}, NULL, {100 + n} FROM DUAL "
            f"WHERE NOT EXISTS (SELECT 1 FROM lexik_paquets WHERE nom = {sql(nom)} AND proprietaire_id IS NULL);"
        )
        sortie.append(f"SET @p = (SELECT id FROM lexik_paquets WHERE nom = {sql(nom)} AND proprietaire_id IS NULL ORDER BY id LIMIT 1);")
        sortie.append("SET @vide = (SELECT COUNT(*) = 0 FROM lexik_fiches WHERE paquet_id = @p);")
        rangs = [
            f"SELECT {sql(f['terme'])} AS terme, {sql(f['traduction'])} AS traduction, {sql(type_fiche(f['terme']))} AS type"
            if i == 0 else
            f"  UNION ALL SELECT {sql(f['terme'])}, {sql(f['traduction'])}, {sql(type_fiche(f['terme']))}"
            for i, f in enumerate(fiches)
        ]
        sortie.append(
            "INSERT INTO lexik_fiches (paquet_id, terme, traduction, type, categorie, origine)\n"
            f"SELECT @p, x.terme, x.traduction, x.type, {sql(partie)}, 'import' FROM (\n  "
            + "\n".join(rangs)
            + "\n) x WHERE @vide;"
        )
        exemples = [(f, pos, ex) for f in fiches for pos, ex in enumerate(f["exemples"])]
        if exemples:
            rangs = [
                f"SELECT {sql(f['terme'])} AS terme, {sql(ex['en'][:500])} AS phrase, {sql(ex['fr'][:500])} AS traduction, {pos} AS position"
                if i == 0 else
                f"  UNION ALL SELECT {sql(f['terme'])}, {sql(ex['en'][:500])}, {sql(ex['fr'][:500])}, {pos}"
                for i, (f, pos, ex) in enumerate(exemples)
            ]
            sortie.append(
                "INSERT INTO lexik_exemples (fiche_id, phrase, traduction, position)\n"
                "SELECT f.id, x.phrase, x.traduction, x.position FROM (\n  "
                + "\n".join(rangs)
                + "\n) x JOIN lexik_fiches f ON f.paquet_id = @p AND f.terme = x.terme COLLATE utf8mb4_unicode_ci "
                "WHERE @vide;"
            )
        nb_fiches += len(fiches)
        nb_exemples += len(exemples)

    print(f"-- Fiches : {nb_fiches} ; exemples : {nb_exemples} ; doublons écartés : {nb_doublons}", file=sys.stderr)
    print("\n".join(sortie))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
