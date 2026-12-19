"""Transforme le dictionnaire de la V1 (dictionnaire.json) en database/donnees_initiales.sql.

Usage : python3 outils/generer_donnees_initiales.py chemin/vers/dictionnaire.json

- Un paquet commun par thème de la V1.
- Le champ « notes » est découpé : « Ex: … » devient un ou plusieurs exemples (séparés par « / »),
  « Signifie: … » devient le sens réel ; le reste va dans les notes.
- Le type (idiome, proverbe, verbe à particule…) est déduit de la catégorie et du terme.
- Le score de transparence n'est PAS calculé ici : l'administration le calcule (includes/transparence.php)
  à la première ouverture de la page Vocabulaire → Mots trop évidents, pour qu'il n'existe qu'une seule règle.
"""
import json
import re
import sys
from pathlib import Path

PARTICULES = r"(up|out|off|on|in|down|over|away|back|through|around|along|across|into)"


def sql(v: str) -> str:
    return "'" + v.replace("\\", "\\\\").replace("'", "''") + "'"


def type_fiche(mot: dict) -> str:
    cat = mot.get("categorie", "").lower()
    terme = mot["anglais"].strip()
    if cat == "proverbe":
        return "proverbe"
    if cat in ("idiome", "expression") or mot.get("theme") == "Expressions":
        return "idiome"
    if re.fullmatch(rf"[A-Za-z]+ {PARTICULES}", terme):
        return "verbe_particule"
    return "mot"


def decouper_notes(notes: str):
    notes = notes.strip()
    exemples, sens, reste = [], "", ""
    m = re.match(r"^Ex\s*:\s*(.*)$", notes, re.S)
    if m:
        exemples = [e.strip() for e in m.group(1).split(" / ") if e.strip()]
    elif (m := re.match(r"^Signifie\s*:\s*(.*)$", notes, re.S)):
        sens = m.group(1).strip()
    else:
        reste = notes
    return exemples, sens, reste


def main(source: Path, cible: Path) -> None:
    data = json.loads(source.read_text(encoding="utf-8-sig"))
    mots = data["words"]
    themes = sorted({m["theme"] for m in mots})
    lignes = [
        "-- Lexik : dictionnaire de départ (repris de la V1), généré par outils/generer_donnees_initiales.py.",
        "-- À importer UNE fois dans phpMyAdmin, après schema.sql, sur une base neuve.",
        "SET NAMES utf8mb4;",
        "",
    ]
    for i, theme in enumerate(themes, 1):
        lignes.append(
            f"INSERT INTO lexik_paquets (id, nom, description, proprietaire_id, position) VALUES "
            f"({i}, {sql(theme)}, {sql('Paquet commun repris de la V1 : ' + theme)}, NULL, {i});"
        )
    lignes.append("")
    exemple_id = 0
    for fid, mot in enumerate(sorted(mots, key=lambda m: m["id"]), 1):
        exemples, sens, reste = decouper_notes(mot.get("notes", ""))
        paquet = themes.index(mot["theme"]) + 1
        lignes.append(
            "INSERT INTO lexik_fiches (id, paquet_id, terme, traduction, type, sens_reel, notes, categorie, origine) VALUES "
            f"({fid}, {paquet}, {sql(mot['anglais'].strip())}, {sql(mot['francais'].strip())}, "
            f"{sql(type_fiche(mot))}, {sql(sens)}, {sql(reste)}, {sql(mot.get('categorie', '').strip())}, 'import');"
        )
        for pos, phrase in enumerate(exemples):
            exemple_id += 1
            lignes.append(
                f"INSERT INTO lexik_exemples (id, fiche_id, phrase, position) VALUES ({exemple_id}, {fid}, {sql(phrase)}, {pos});"
            )
    cible.write_text("\n".join(lignes) + "\n", encoding="utf-8")
    print(f"{len(themes)} paquets, {len(mots)} fiches, {exemple_id} exemples -> {cible}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    racine = Path(__file__).resolve().parent.parent
    main(Path(sys.argv[1]), racine / "database" / "donnees_initiales.sql")
