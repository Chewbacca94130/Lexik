// Prépare le dossier de livraison a-envoyer-<version>/ et son archive .zip.
//
//   npm run livraison -- 0.2 main     → fichiers modifiés depuis la branche/étiquette « main »
//   npm run livraison -- 0.1          → première installation : tous les fichiers
//
// Contenu produit (voir CLAUDE.md) :
//   site/        fichiers à téléverser (l'application Vue construite + api/, admin/, includes/ modifiés)
//   base/        scripts SQL à lancer dans phpMyAdmin (migrations nouvelles, ou schéma + données pour une installation)
//   CHANGELOG.md et LISEZMOI.md (copié depuis livraisons/LISEZMOI-<version>.md, à écrire pour chaque version)

import { execSync } from "node:child_process";
import { cpSync, existsSync, mkdirSync, rmSync, readdirSync } from "node:fs";
import { join, dirname } from "node:path";

const [version, reference] = process.argv.slice(2);
if (!version) {
  console.error("Usage : npm run livraison -- <version> [référence git]");
  process.exit(1);
}

const racine = process.cwd();
const cible = join(racine, `a-envoyer-${version}`);
const site = join(cible, "site");
const base = join(cible, "base");
const lisezmoi = join(racine, "livraisons", `LISEZMOI-${version}.md`);
if (!existsSync(lisezmoi)) {
  console.error(`Écrivez d'abord ${lisezmoi} (ordre des étapes de mise en ligne).`);
  process.exit(1);
}

// Fichiers du serveur : tout ce qui est téléversé tel quel (hors application Vue, construite à part).
const estFichierServeur = (f) =>
  /^(api|admin|includes)\//.test(f) || [".htaccess", "CHANGELOG.md"].includes(f);
const jamais = (f) => f === "includes/config.php";

// Fichiers suivis par Git, plus les nouveaux fichiers pas encore commités (hors fichiers ignorés).
const suivis = execSync("git ls-files --cached --others --exclude-standard", { encoding: "utf8" }).split("\n").filter(Boolean);
const nouveaux = execSync("git ls-files --others --exclude-standard", { encoding: "utf8" }).split("\n").filter(Boolean);
let fichiersServeur, migrations, appModifiee;
if (reference) {
  const modifies = execSync(`git diff --name-only --diff-filter=ACMR ${reference} -- .`, { encoding: "utf8" })
    .split("\n").filter(Boolean).concat(nouveaux);
  fichiersServeur = modifies.filter((f) => estFichierServeur(f) && !jamais(f));
  migrations = modifies.filter((f) => /^database\/migration_\d+_.*\.sql$/.test(f));
  appModifiee = modifies.some((f) => f.startsWith("app/") || ["package.json", "vite.config.js"].includes(f));
} else {
  fichiersServeur = suivis.filter((f) => estFichierServeur(f) && !jamais(f));
  migrations = ["database/schema.sql", "database/donnees_initiales.sql"];
  appModifiee = true;
}

rmSync(cible, { recursive: true, force: true });
mkdirSync(site, { recursive: true });
mkdirSync(base, { recursive: true });

if (appModifiee) {
  console.log("Construction de l'application Vue…");
  execSync("npm run build", { stdio: "inherit" });
  cpSync(join(racine, "dist"), site, { recursive: true });
}
for (const f of fichiersServeur) {
  mkdirSync(join(site, dirname(f)), { recursive: true });
  cpSync(join(racine, f), join(site, f));
}
for (const f of migrations) cpSync(join(racine, f), join(base, f.split("/").pop()));
cpSync(join(racine, "CHANGELOG.md"), join(cible, "CHANGELOG.md"));
cpSync(lisezmoi, join(cible, "LISEZMOI.md"));
if (!migrations.length) rmSync(base, { recursive: true });

const zip = join(racine, `lexik-a-envoyer-${version}.zip`);
rmSync(zip, { force: true });
// Windows n'a pas la commande « zip » : on utilise « tar », fourni avec Windows 10 et 11 (-a = format choisi d'après l'extension .zip).
if (process.platform === "win32") execSync(`tar -a -c -f "${zip}" *`, { cwd: cible });
else execSync(`zip -qr "${zip}" .`, { cwd: cible });

const lister = (d, p = "") => readdirSync(d, { withFileTypes: true })
  .flatMap((e) => (e.isDirectory() ? lister(join(d, e.name), `${p}${e.name}/`) : [`${p}${e.name}`]));
console.log(`\n${cible}`);
for (const f of lister(cible)) console.log(`  ${f}`);
console.log(`\nArchive : ${zip}`);
