// Regenerates Data/Enchants.lua from WoW Forever client tables (wago.tools DB2 CSV exports).
//
// 1. Put these files in one folder (<dataDir>):
//      sr_wowf.csv  https://wago.tools/db2/SpellReagents/csv?product=wowf
//      sr.csv       https://wago.tools/db2/SpellReagents/csv?product=wow_classic_era  (only used to report changes)
//      sn_f.csv     https://wago.tools/db2/SpellName/csv?product=wowf
//      item_f.csv   https://wago.tools/db2/ItemSparse/csv?product=wowf
//      ids.txt      one enchant per line: "<spellID>|<any note>"  (see Tools/ids.txt; append Forever enchants here)
// 2. node gen_enchants.js <dataDir> ../Data/Enchants.lua
const fs = require("fs");
const path = require("path");
const [dataDir, outFile] = process.argv.slice(2);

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

const ids = fs.readFileSync(path.join(dataDir, "ids.txt"), "utf8").trim().split(/\r?\n/)
  .map(l => +l.split("|")[0]);

const SLOTS = [["2H Weapon", "2H Weapon"], ["Weapon", "Weapon"], ["Bracer", "Bracer"], ["Boots", "Boots"],
  ["Chest", "Chest"], ["Cloak", "Cloak"], ["Gloves", "Gloves"], ["Shield", "Shield"], ["Necklace", "Necklace"]];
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
const order = ["Weapon", "2H Weapon", "Bracer", "Boots", "Chest", "Cloak", "Gloves", "Shield", "Necklace", "Other"];
out.sort((a, b) => order.indexOf(a.slot) - order.indexOf(b.slot) || a.name.localeCompare(b.name));

const lua = `-- EnchantCost enchant database.
-- Generated from WoW Forever (wowf) client data: SpellReagents / SpellName / ItemSparse via wago.tools.
--
-- Each entry:
--   spellID  = enchant spell ID (used for the tooltip and localized name)
--   name     = English fallback name
--   slot     = filter group: Weapon, 2H Weapon, Bracer, Boots, Chest, Cloak, Gloves, Shield, Necklace, Other
--   reagents = { {itemID, count}, ... }
--
-- To add a Forever enchant, append a line in the same format (reagents can be read from
-- wago.tools/db2/SpellReagents?product=wowf, searching by SpellID).

local _, ns = ...

ns.SLOTS = { "Weapon", "2H Weapon", "Bracer", "Boots", "Chest", "Cloak", "Gloves", "Shield", "Necklace", "Other" }

ns.ENCHANTS = {
${out.map(o => o.line).join("\n")}
}
`;
fs.writeFileSync(outFile, lua);
console.log(`wrote ${out.length} enchants; missing: ${missing.join(",") || "none"}`);
console.log(`differences vs Classic Era:\n${diffs.join("\n") || "none"}`);
