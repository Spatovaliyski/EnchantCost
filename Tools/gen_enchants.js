// Regenerates Data/Enchants.lua from WoW Forever client tables (wago.tools DB2 CSV exports).
//
// 1. Put these files in one folder (<dataDir>). Always add &build=<version> to the wowf URLs, using the
//    newest wowf version from https://wago.tools/api/builds (or the client's _forever_ entry in
//    World of Warcraft\.build.info). Without it wago.tools can serve stale reagent data that doesn't
//    match the game.
//      sr_wowf.csv  https://wago.tools/db2/SpellReagents/csv?product=wowf&build=<version>
//      sr.csv       https://wago.tools/db2/SpellReagents/csv?product=wow_classic_era  (only used to report changes)
//      sn_f.csv     https://wago.tools/db2/SpellName/csv?product=wowf&build=<version>
//      item_f.csv   https://wago.tools/db2/ItemSparse/csv?product=wowf&build=<version>
//      sla_f.csv    https://wago.tools/db2/SkillLineAbility/csv?product=wowf&build=<version>    (optional, finds missing enchants)
//      tsc_f.csv    https://wago.tools/db2/TradeSkillCategory/csv?product=wowf&build=<version>  (optional, finds missing enchants)
// 2. node gen_enchants.js <dataDir> ../Data/Enchants.lua [--add]
//
// Enchants are built from Tools/ids.txt, one per line: "<spellID>|<any note>".
// With sla_f.csv and tsc_f.csv present, the script also lists every Forever enchanting recipe that
// ids.txt doesn't have yet; --add appends those to ids.txt before generating.
const fs = require("fs");
const path = require("path");
const args = process.argv.slice(2);
const addMissing = args.includes("--add");
const [dataDir, outFile] = args.filter(a => a !== "--add");

function parseCSV(text) {
  const rows = [];
  let row = [], field = "", q = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (q) {
      if (c === '"') {
        if (text[i + 1] === '"') { field += '"'; i++; } else q = false;
      } else field += c;
    } else if (c === '"') q = true;
    else if (c === ",") { row.push(field); field = ""; }
    else if (c === "\n") { row.push(field); rows.push(row); row = []; field = ""; }
    else if (c !== "\r") field += c;
  }
  if (field.length || row.length) { row.push(field); rows.push(row); }
  const header = rows.shift();
  return rows.map(r => Object.fromEntries(header.map((h, i) => [h, r[i]])));
}
const load = f => parseCSV(fs.readFileSync(path.join(dataDir, f), "utf8"));

function reagentMap(rows) {
  const m = new Map();
  for (const r of rows) {
    const list = [];
    for (let i = 0; i < 8; i++) {
      const id = +r["Reagent_" + i], n = +r["ReagentCount_" + i];
      if (id > 0 && n > 0) list.push([id, n]);
    }
    m.set(+r.SpellID, list);
  }
  return m;
}
const forever = reagentMap(load("sr_wowf.csv"));
const era = reagentMap(load("sr.csv"));
const spellNames = new Map(load("sn_f.csv").map(r => [+r.ID, r.Name_lang]));
const itemNames = new Map(load("item_f.csv").map(r => [+r.ID, r.Display_lang]));

const idsFile = path.join(__dirname, "ids.txt");
const idsText = fs.readFileSync(idsFile, "utf8");
const ids = idsText.trim().split(/\r?\n/).map(l => +l.split("|")[0]);

// Discovery: every Enchanting (SkillLine 333) recipe the Forever profession window files under an
// "... Enchants" category. That skips crafted items (rods, wands, oils, relics) and the leftover
// "SEASON OF DISCOVERY" category, which Forever doesn't use.
const exists = f => fs.existsSync(path.join(dataDir, f));
if (exists("sla_f.csv") && exists("tsc_f.csv")) {
  const enchantCats = new Set(load("tsc_f.csv").filter(r => /Enchants$/.test(r.Name_lang)).map(r => +r.ID));
  const recipes = new Set(load("sla_f.csv")
    .filter(r => +r.SkillLine === 333 && enchantCats.has(+r.TradeSkillCategoryID))
    .map(r => +r.Spell));
  const known = new Set(ids);
  const found = [...recipes].filter(id => !known.has(id) && forever.get(id)?.length);
  const stale = ids.filter(id => !recipes.has(id));
  const lines = found.map(id => `${id}|${spellNames.get(id)}`);
  console.log(`enchanting recipes not in ids.txt: ${found.length}${lines.length ? "\n  " + lines.join("\n  ") : ""}`);
  if (stale.length) console.log(`in ids.txt but not a Forever enchanting recipe: ${stale.join(",")}`);
  if (addMissing && found.length) {
    fs.appendFileSync(idsFile, (idsText.endsWith("\n") ? "" : "\n") + lines.join("\n") + "\n");
    ids.push(...found);
    console.log(`appended ${found.length} to ids.txt`);
  }
} else {
  console.log("sla_f.csv / tsc_f.csv not found, skipping missing-enchant discovery");
}

const SLOTS = [["2H Weapon", "2H Weapon"], ["Weapon", "Weapon"], ["Bracer", "Bracer"], ["Boots", "Boots"],
  ["Chest", "Chest"], ["Cloak", "Cloak"], ["Gloves", "Gloves"], ["Shield", "Shield"], ["Off-Hand", "Off-Hand"],
  ["Necklace", "Necklace"]];
const slotOf = name => { for (const [k, v] of SLOTS) if (name.startsWith("Enchant " + k + " ")) return v; return "Other"; };
const lq = s => '"' + s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';

const out = [], diffs = [], missing = [];
for (const id of ids) {
  const name = spellNames.get(id);
  const reag = forever.get(id);
  if (!name || !reag || !reag.length) { missing.push(id); continue; }
  const e = era.get(id);
  if (e && JSON.stringify(e) !== JSON.stringify(reag)) diffs.push(`${id} ${name}: era=${JSON.stringify(e)} forever=${JSON.stringify(reag)}`);
  const r = reag.map(([i, n]) => `{${i}, ${n}}`).join(", ");
  const c = reag.map(([i, n]) => `${n}x ${itemNames.get(i) || i}`).join(", ");
  out.push({ slot: slotOf(name), name, line: `  { spellID = ${id}, name = ${lq(name)}, slot = ${lq(slotOf(name))}, reagents = { ${r} } }, -- ${c}` });
}
const order = ["Weapon", "2H Weapon", "Bracer", "Boots", "Chest", "Cloak", "Gloves", "Shield", "Off-Hand", "Necklace", "Other"];
out.sort((a, b) => order.indexOf(a.slot) - order.indexOf(b.slot) || a.name.localeCompare(b.name));

const lua = `-- EnchantCost enchant database.
-- Generated from WoW Forever (wowf) client data: SpellReagents / SpellName / ItemSparse via wago.tools.
--
-- Each entry:
--   spellID  = enchant spell ID (used for the tooltip and localized name)
--   name     = English fallback name
--   slot     = filter group: ${order.join(", ")}
--   reagents = { {itemID, count}, ... }
--
-- To add a Forever enchant, append a line in the same format (reagents can be read from
-- wago.tools/db2/SpellReagents?product=wowf, searching by SpellID).

local _, ns = ...

ns.SLOTS = { ${order.map(lq).join(", ")} }

ns.ENCHANTS = {
${out.map(o => o.line).join("\n")}
}
`;
fs.writeFileSync(outFile, lua);
console.log(`wrote ${out.length} enchants; missing: ${missing.join(",") || "none"}`);
console.log(`differences vs Classic Era:\n${diffs.join("\n") || "none"}`);
