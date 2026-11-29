-- EnchantCost enchant database.
-- Generated from WoW Forever (wowf) client data: SpellReagents / SpellName / ItemSparse via wago.tools.
--
-- Each entry:
--   spellID  = enchant spell ID (used for the tooltip and localized name)
--   name     = English fallback name
--   slot     = filter group: Weapon, 2H Weapon, Bracer, Boots, Chest, Cloak, Gloves, Shield, Off-Hand, Necklace, Other
--   reagents = { {itemID, count}, ... }
--
-- To add a Forever enchant, append a line in the same format (reagents can be read from
-- wago.tools/db2/SpellReagents?product=wowf, searching by SpellID).

local _, ns = ...

ns.SLOTS = { "Weapon", "2H Weapon", "Bracer", "Boots", "Chest", "Cloak", "Gloves", "Shield", "Off-Hand", "Necklace", "Other" }

ns.ENCHANTS = {
  { spellID = 23800, name = "Enchant Weapon - Agility", slot = "Weapon", reagents = { {14344, 6}, {16203, 6}, {16204, 4}, {7082, 2} } }, -- 6x Large Brilliant Shard, 6x Greater Eternal Essence, 4x Illusion Dust, 2x Essence of Air
  { spellID = 20034, name = "Enchant Weapon - Crusader", slot = "Weapon", reagents = { {14344, 4}, {12811, 2} } }, -- 4x Large Brilliant Shard, 2x Righteous Orb
  { spellID = 13915, name = "Enchant Weapon - Demonslaying", slot = "Weapon", reagents = { {11177, 1}, {11176, 1}, {9224, 1} } }, -- 1x Small Radiant Shard, 1x Dream Dust, 1x Potion of Demon Slaying
  { spellID = 13898, name = "Enchant Weapon - Fiery Weapon", slot = "Weapon", reagents = { {11177, 2}, {7078, 1} } }, -- 2x Small Radiant Shard, 1x Essence of Fire
  { spellID = 13943, name = "Enchant Weapon - Greater Striking", slot = "Weapon", reagents = { {11178, 1}, {11175, 1} } }, -- 1x Large Radiant Shard, 1x Greater Nether Essence
  { spellID = 22750, name = "Enchant Weapon - Healing Power", slot = "Weapon", reagents = { {14344, 4}, {16203, 8}, {12803, 6}, {7080, 6}, {12811, 1} } }, -- 4x Large Brilliant Shard, 8x Greater Eternal Essence, 6x Living Essence, 6x Essence of Water, 1x Righteous Orb
  { spellID = 20029, name = "Enchant Weapon - Icy Chill", slot = "Weapon", reagents = { {14343, 4}, {7080, 1}, {7082, 1}, {13467, 1} } }, -- 4x Small Brilliant Shard, 1x Essence of Water, 1x Essence of Air, 1x Icecap
  { spellID = 1248757, name = "Enchant Weapon - Insight", slot = "Weapon", reagents = { {10940, 10}, {11084, 4}, {11082, 4}, {249391, 4}, {249399, 4} } }, -- 10x Strange Dust, 4x Large Glimmering Shard, 4x Greater Astral Essence, 4x Pyrite, 4x Frilled Lichen
  { spellID = 13653, name = "Enchant Weapon - Lesser Beastslayer", slot = "Weapon", reagents = { {5637, 1}, {11138, 1} } }, -- 1x Large Fang, 1x Small Glowing Shard
  { spellID = 13655, name = "Enchant Weapon - Lesser Elemental Slayer", slot = "Weapon", reagents = { {7067, 1}, {11138, 1} } }, -- 1x Elemental Earth, 1x Small Glowing Shard
  { spellID = 13503, name = "Enchant Weapon - Lesser Striking", slot = "Weapon", reagents = { {11083, 1}, {11084, 1} } }, -- 1x Soul Dust, 1x Large Glimmering Shard
  { spellID = 20032, name = "Enchant Weapon - Lifestealing", slot = "Weapon", reagents = { {14344, 6}, {12808, 6}, {12803, 6} } }, -- 6x Large Brilliant Shard, 6x Essence of Undeath, 6x Living Essence
  { spellID = 23804, name = "Enchant Weapon - Mighty Intellect", slot = "Weapon", reagents = { {14344, 15}, {16203, 12}, {16204, 20} } }, -- 15x Large Brilliant Shard, 12x Greater Eternal Essence, 20x Illusion Dust
  { spellID = 23803, name = "Enchant Weapon - Mighty Spirit", slot = "Weapon", reagents = { {14344, 10}, {16203, 8}, {16204, 15} } }, -- 10x Large Brilliant Shard, 8x Greater Eternal Essence, 15x Illusion Dust
  { spellID = 7786, name = "Enchant Weapon - Minor Beastslayer", slot = "Weapon", reagents = { {10940, 2}, {10939, 1} } }, -- 2x Strange Dust, 1x Greater Magic Essence
  { spellID = 7788, name = "Enchant Weapon - Minor Striking", slot = "Weapon", reagents = { {10940, 1}, {10938, 1}, {10978, 1} } }, -- 1x Strange Dust, 1x Lesser Magic Essence, 1x Small Glimmering Shard
  { spellID = 1248760, name = "Enchant Weapon - Recovery", slot = "Weapon", reagents = { {11083, 6}, {11084, 4}, {11082, 6}, {249391, 4}, {2775, 4} } }, -- 6x Soul Dust, 4x Large Glimmering Shard, 6x Greater Astral Essence, 4x Pyrite, 4x Silver Ore
  { spellID = 1248805, name = "Enchant Weapon - Revelation", slot = "Weapon", reagents = { {11083, 8}, {11084, 6}, {11082, 2}, {249409, 4}, {249410, 4} } }, -- 8x Soul Dust, 6x Large Glimmering Shard, 2x Greater Astral Essence, 4x Cerulean Dye, 4x Sulfuric Acid
  { spellID = 22749, name = "Enchant Weapon - Spell Power", slot = "Weapon", reagents = { {14344, 4}, {16203, 12}, {7078, 4}, {7080, 4}, {7082, 4}, {13926, 2} } }, -- 4x Large Brilliant Shard, 12x Greater Eternal Essence, 4x Essence of Fire, 4x Essence of Water, 4x Essence of Air, 2x Golden Pearl
  { spellID = 23799, name = "Enchant Weapon - Strength", slot = "Weapon", reagents = { {14344, 6}, {16203, 6}, {16204, 4}, {7076, 2} } }, -- 6x Large Brilliant Shard, 6x Greater Eternal Essence, 4x Illusion Dust, 2x Essence of Earth
  { spellID = 13693, name = "Enchant Weapon - Striking", slot = "Weapon", reagents = { {11135, 1}, {11139, 1} } }, -- 1x Greater Mystic Essence, 1x Large Glowing Shard
  { spellID = 20031, name = "Enchant Weapon - Superior Striking", slot = "Weapon", reagents = { {14344, 2}, {16203, 10} } }, -- 2x Large Brilliant Shard, 10x Greater Eternal Essence
  { spellID = 20033, name = "Enchant Weapon - Unholy Weapon", slot = "Weapon", reagents = { {14344, 4}, {12808, 4} } }, -- 4x Large Brilliant Shard, 4x Essence of Undeath
  { spellID = 21931, name = "Enchant Weapon - Winter's Might", slot = "Weapon", reagents = { {11135, 1}, {11137, 1}, {11139, 1}, {3819, 1} } }, -- 1x Greater Mystic Essence, 1x Vision Dust, 1x Large Glowing Shard, 1x Wintersbite
  { spellID = 27837, name = "Enchant 2H Weapon - Agility", slot = "2H Weapon", reagents = { {14344, 10}, {16203, 6}, {16204, 14}, {7082, 4} } }, -- 10x Large Brilliant Shard, 6x Greater Eternal Essence, 14x Illusion Dust, 4x Essence of Air
  { spellID = 13937, name = "Enchant 2H Weapon - Greater Impact", slot = "2H Weapon", reagents = { {11178, 1}, {11176, 1} } }, -- 1x Large Radiant Shard, 1x Dream Dust
  { spellID = 13695, name = "Enchant 2H Weapon - Impact", slot = "2H Weapon", reagents = { {11137, 2}, {11139, 1} } }, -- 2x Vision Dust, 1x Large Glowing Shard
  { spellID = 1248510, name = "Enchant 2H Weapon - Lesser Agility", slot = "2H Weapon", reagents = { {11137, 2}, {11139, 1}, {11174, 1} } }, -- 2x Vision Dust, 1x Large Glowing Shard, 1x Lesser Nether Essence
  { spellID = 13529, name = "Enchant 2H Weapon - Lesser Impact", slot = "2H Weapon", reagents = { {11083, 1}, {11084, 1} } }, -- 1x Soul Dust, 1x Large Glimmering Shard
  { spellID = 7793, name = "Enchant 2H Weapon - Lesser Intellect", slot = "2H Weapon", reagents = { {10938, 4} } }, -- 4x Lesser Magic Essence
  { spellID = 13380, name = "Enchant 2H Weapon - Lesser Spirit", slot = "2H Weapon", reagents = { {10998, 1}, {10940, 3} } }, -- 1x Lesser Astral Essence, 3x Strange Dust
  { spellID = 1248511, name = "Enchant 2H Weapon - Lesser Strength", slot = "2H Weapon", reagents = { {11137, 1}, {11139, 1}, {11174, 2} } }, -- 1x Vision Dust, 1x Large Glowing Shard, 2x Lesser Nether Essence
  { spellID = 20036, name = "Enchant 2H Weapon - Major Intellect", slot = "2H Weapon", reagents = { {16203, 12}, {14344, 2} } }, -- 12x Greater Eternal Essence, 2x Large Brilliant Shard
  { spellID = 20035, name = "Enchant 2H Weapon - Major Spirit", slot = "2H Weapon", reagents = { {16203, 12}, {14344, 2} } }, -- 12x Greater Eternal Essence, 2x Large Brilliant Shard
  { spellID = 1248636, name = "Enchant 2H Weapon - Mighty Healing Power", slot = "2H Weapon", reagents = { {248819, 4}, {16203, 6}, {249726, 4}, {249274, 4}, {20725, 4}, {248820, 4} } }, -- 4x Fel Crystal, 6x Greater Eternal Essence, 4x Azerothium Bar, 4x Stranglevine, 4x Nexus Crystal, 4x Torbernite
  { spellID = 1248607, name = "Enchant 2H Weapon - Mighty Spell Power", slot = "2H Weapon", reagents = { {248819, 4}, {16203, 6}, {7076, 4}, {12808, 4}, {20725, 4}, {248820, 2} } }, -- 4x Fel Crystal, 6x Greater Eternal Essence, 4x Essence of Earth, 4x Essence of Undeath, 4x Nexus Crystal, 2x Torbernite
  { spellID = 7745, name = "Enchant 2H Weapon - Minor Impact", slot = "2H Weapon", reagents = { {10940, 1}, {10978, 1} } }, -- 1x Strange Dust, 1x Small Glimmering Shard
  { spellID = 1219580, name = "Enchant 2H Weapon - Spellblasting", slot = "2H Weapon", reagents = { {20725, 3}, {16204, 24}, {12938, 1}, {8831, 6} } }, -- 3x Nexus Crystal, 24x Illusion Dust, 1x Blood of Heroes, 6x Purple Lotus
  { spellID = 1248668, name = "Enchant 2H Weapon - Strength", slot = "2H Weapon", reagents = { {14344, 8}, {16203, 10}, {16204, 8}, {12363, 4} } }, -- 8x Large Brilliant Shard, 10x Greater Eternal Essence, 8x Illusion Dust, 4x Arcane Crystal
  { spellID = 20030, name = "Enchant 2H Weapon - Superior Impact", slot = "2H Weapon", reagents = { {14344, 4}, {16204, 10} } }, -- 4x Large Brilliant Shard, 10x Illusion Dust
  { spellID = 1248497, name = "Enchant Bracer - Agility", slot = "Bracer", reagents = { {11137, 1} } }, -- 1x Vision Dust
  { spellID = 13931, name = "Enchant Bracer - Deflection", slot = "Bracer", reagents = { {11174, 2}, {11176, 1} } }, -- 2x Lesser Nether Essence, 1x Dream Dust
  { spellID = 1248500, name = "Enchant Bracer - Greater Agility", slot = "Bracer", reagents = { {11176, 3}, {11174, 1} } }, -- 3x Dream Dust, 1x Lesser Nether Essence
  { spellID = 20008, name = "Enchant Bracer - Greater Intellect", slot = "Bracer", reagents = { {16202, 2} } }, -- 2x Lesser Eternal Essence
  { spellID = 1220624, name = "Enchant Bracer - Greater Spellpower", slot = "Bracer", reagents = { {16203, 3}, {16204, 9}, {12808, 12}, {8831, 2} } }, -- 3x Greater Eternal Essence, 9x Illusion Dust, 12x Essence of Undeath, 2x Purple Lotus
  { spellID = 13846, name = "Enchant Bracer - Greater Spirit", slot = "Bracer", reagents = { {11174, 1}, {11137, 1} } }, -- 1x Lesser Nether Essence, 1x Vision Dust
  { spellID = 13945, name = "Enchant Bracer - Greater Stamina", slot = "Bracer", reagents = { {11176, 3} } }, -- 3x Dream Dust
  { spellID = 13939, name = "Enchant Bracer - Greater Strength", slot = "Bracer", reagents = { {11176, 1}, {11174, 2} } }, -- 1x Dream Dust, 2x Lesser Nether Essence
  { spellID = 23802, name = "Enchant Bracer - Healing Power", slot = "Bracer", reagents = { {14344, 2}, {16204, 20}, {16203, 4}, {12803, 6} } }, -- 2x Large Brilliant Shard, 20x Illusion Dust, 4x Greater Eternal Essence, 6x Living Essence
  { spellID = 7418, name = "Enchant Bracer - Inferior Stamina", slot = "Bracer", reagents = { {247786, 1} } }, -- 1x Mote of Magic
  { spellID = 13822, name = "Enchant Bracer - Intellect", slot = "Bracer", reagents = { {11174, 1} } }, -- 1x Lesser Nether Essence
  { spellID = 1248460, name = "Enchant Bracer - Lesser Agility", slot = "Bracer", reagents = { {11134, 1} } }, -- 1x Lesser Mystic Essence
  { spellID = 13646, name = "Enchant Bracer - Lesser Deflection", slot = "Bracer", reagents = { {11134, 1}, {11083, 1} } }, -- 1x Lesser Mystic Essence, 1x Soul Dust
  { spellID = 1248498, name = "Enchant Bracer - Lesser Healing Power", slot = "Bracer", reagents = { {11134, 2} } }, -- 2x Lesser Mystic Essence
  { spellID = 13622, name = "Enchant Bracer - Lesser Intellect", slot = "Bracer", reagents = { {11082, 1} } }, -- 1x Greater Astral Essence
  { spellID = 7859, name = "Enchant Bracer - Lesser Spirit", slot = "Bracer", reagents = { {10998, 1} } }, -- 1x Lesser Astral Essence
  { spellID = 13501, name = "Enchant Bracer - Lesser Stamina", slot = "Bracer", reagents = { {11083, 1} } }, -- 1x Soul Dust
  { spellID = 13536, name = "Enchant Bracer - Lesser Strength", slot = "Bracer", reagents = { {11083, 1} } }, -- 1x Soul Dust
  { spellID = 23801, name = "Enchant Bracer - Mana Regeneration", slot = "Bracer", reagents = { {16204, 16}, {16203, 4}, {7080, 2} } }, -- 16x Illusion Dust, 4x Greater Eternal Essence, 2x Essence of Water
  { spellID = 7779, name = "Enchant Bracer - Minor Agility", slot = "Bracer", reagents = { {10940, 1}, {10938, 2} } }, -- 1x Strange Dust, 2x Lesser Magic Essence
  { spellID = 7428, name = "Enchant Bracer - Minor Deflect", slot = "Bracer", reagents = { {10938, 1} } }, -- 1x Lesser Magic Essence
  { spellID = 1248459, name = "Enchant Bracer - Minor Healing Power", slot = "Bracer", reagents = { {10938, 2} } }, -- 2x Lesser Magic Essence
  { spellID = 1248458, name = "Enchant Bracer - Minor Intellect", slot = "Bracer", reagents = { {10938, 1} } }, -- 1x Lesser Magic Essence
  { spellID = 7766, name = "Enchant Bracer - Minor Spirit", slot = "Bracer", reagents = { {10938, 1} } }, -- 1x Lesser Magic Essence
  { spellID = 7457, name = "Enchant Bracer - Minor Stamina", slot = "Bracer", reagents = { {10940, 2} } }, -- 2x Strange Dust
  { spellID = 7782, name = "Enchant Bracer - Minor Strength", slot = "Bracer", reagents = { {10940, 3} } }, -- 3x Strange Dust
  { spellID = 13642, name = "Enchant Bracer - Spirit", slot = "Bracer", reagents = { {11134, 1} } }, -- 1x Lesser Mystic Essence
  { spellID = 13648, name = "Enchant Bracer - Stamina", slot = "Bracer", reagents = { {11083, 3} } }, -- 3x Soul Dust
  { spellID = 13661, name = "Enchant Bracer - Strength", slot = "Bracer", reagents = { {11137, 1} } }, -- 1x Vision Dust
  { spellID = 1248599, name = "Enchant Bracer - Superior Agility", slot = "Bracer", reagents = { {16204, 3}, {16203, 3}, {14344, 1} } }, -- 3x Illusion Dust, 3x Greater Eternal Essence, 1x Large Brilliant Shard
  { spellID = 1248665, name = "Enchant Bracer - Superior Deflection", slot = "Bracer", reagents = { {14344, 3} } }, -- 3x Large Brilliant Shard
  { spellID = 1248661, name = "Enchant Bracer - Superior Intellect", slot = "Bracer", reagents = { {16203, 10} } }, -- 10x Greater Eternal Essence
  { spellID = 20009, name = "Enchant Bracer - Superior Spirit", slot = "Bracer", reagents = { {16202, 2}, {11176, 7} } }, -- 2x Lesser Eternal Essence, 7x Dream Dust
  { spellID = 20011, name = "Enchant Bracer - Superior Stamina", slot = "Bracer", reagents = { {16204, 15} } }, -- 15x Illusion Dust
  { spellID = 20010, name = "Enchant Bracer - Superior Strength", slot = "Bracer", reagents = { {16204, 6}, {16203, 6} } }, -- 6x Illusion Dust, 6x Greater Eternal Essence
  { spellID = 13935, name = "Enchant Boots - Agility", slot = "Boots", reagents = { {11175, 1} } }, -- 1x Greater Nether Essence
  { spellID = 20023, name = "Enchant Boots - Greater Agility", slot = "Boots", reagents = { {16203, 8} } }, -- 8x Greater Eternal Essence
  { spellID = 20020, name = "Enchant Boots - Greater Stamina", slot = "Boots", reagents = { {11176, 6} } }, -- 6x Dream Dust
  { spellID = 13637, name = "Enchant Boots - Lesser Agility", slot = "Boots", reagents = { {11083, 1} } }, -- 1x Soul Dust
  { spellID = 13687, name = "Enchant Boots - Lesser Spirit", slot = "Boots", reagents = { {11134, 2} } }, -- 2x Lesser Mystic Essence
  { spellID = 13644, name = "Enchant Boots - Lesser Stamina", slot = "Boots", reagents = { {11083, 2} } }, -- 2x Soul Dust
  { spellID = 7867, name = "Enchant Boots - Minor Agility", slot = "Boots", reagents = { {10940, 3}, {10998, 1} } }, -- 3x Strange Dust, 1x Lesser Astral Essence
  { spellID = 13890, name = "Enchant Boots - Minor Speed", slot = "Boots", reagents = { {11177, 1}, {7909, 1}, {11174, 1} } }, -- 1x Small Radiant Shard, 1x Aquamarine, 1x Lesser Nether Essence
  { spellID = 7863, name = "Enchant Boots - Minor Stamina", slot = "Boots", reagents = { {10940, 4} } }, -- 4x Strange Dust
  { spellID = 1328948, name = "Enchant Boots - Speed", slot = "Boots", reagents = { {11178, 2}, {11176, 8}, {11175, 2}, {12361, 1} } }, -- 2x Large Radiant Shard, 8x Dream Dust, 2x Greater Nether Essence, 1x Blue Sapphire
  { spellID = 20024, name = "Enchant Boots - Spirit", slot = "Boots", reagents = { {16203, 2}, {16202, 1} } }, -- 2x Greater Eternal Essence, 1x Lesser Eternal Essence
  { spellID = 13836, name = "Enchant Boots - Stamina", slot = "Boots", reagents = { {11137, 2} } }, -- 2x Vision Dust
  { spellID = 1249071, name = "Enchant Chest - Absorption", slot = "Chest", reagents = { {11176, 10}, {11175, 4}, {11178, 2} } }, -- 10x Dream Dust, 4x Greater Nether Essence, 2x Large Radiant Shard
  { spellID = 13663, name = "Enchant Chest - Greater Intellect", slot = "Chest", reagents = { {11134, 1} } }, -- 1x Lesser Mystic Essence
  { spellID = 13640, name = "Enchant Chest - Greater Stamina", slot = "Chest", reagents = { {11083, 2} } }, -- 2x Soul Dust
  { spellID = 20025, name = "Enchant Chest - Greater Stats", slot = "Chest", reagents = { {14344, 4}, {16204, 15}, {16203, 10} } }, -- 4x Large Brilliant Shard, 15x Illusion Dust, 10x Greater Eternal Essence
  { spellID = 7420, name = "Enchant Chest - Inferior Stamina", slot = "Chest", reagents = { {10940, 1} } }, -- 1x Strange Dust
  { spellID = 13607, name = "Enchant Chest - Intellect", slot = "Chest", reagents = { {11082, 1} } }, -- 1x Greater Astral Essence
  { spellID = 13538, name = "Enchant Chest - Lesser Absorption", slot = "Chest", reagents = { {10940, 1}, {10998, 1}, {11084, 1} } }, -- 1x Strange Dust, 1x Lesser Astral Essence, 1x Large Glimmering Shard
  { spellID = 7776, name = "Enchant Chest - Lesser Intellect", slot = "Chest", reagents = { {10938, 2} } }, -- 2x Lesser Magic Essence
  { spellID = 7748, name = "Enchant Chest - Lesser Stamina", slot = "Chest", reagents = { {10940, 1}, {10938, 1} } }, -- 1x Strange Dust, 1x Lesser Magic Essence
  { spellID = 13700, name = "Enchant Chest - Lesser Stats", slot = "Chest", reagents = { {11135, 1}, {11137, 1}, {11139, 1} } }, -- 1x Greater Mystic Essence, 1x Vision Dust, 1x Large Glowing Shard
  { spellID = 20028, name = "Enchant Chest - Major Intellect", slot = "Chest", reagents = { {16203, 3}, {14343, 1} } }, -- 3x Greater Eternal Essence, 1x Small Brilliant Shard
  { spellID = 20026, name = "Enchant Chest - Major Stamina", slot = "Chest", reagents = { {16204, 6}, {14343, 1} } }, -- 6x Illusion Dust, 1x Small Brilliant Shard
  { spellID = 7426, name = "Enchant Chest - Minor Absorption", slot = "Chest", reagents = { {10938, 1} } }, -- 1x Lesser Magic Essence
  { spellID = 7443, name = "Enchant Chest - Minor Intellect", slot = "Chest", reagents = { {10938, 1} } }, -- 1x Lesser Magic Essence
  { spellID = 13626, name = "Enchant Chest - Minor Stats", slot = "Chest", reagents = { {10998, 1}, {11083, 1}, {11084, 1} } }, -- 1x Lesser Astral Essence, 1x Soul Dust, 1x Large Glimmering Shard
  { spellID = 7857, name = "Enchant Chest - Stamina", slot = "Chest", reagents = { {10940, 2}, {10998, 1} } }, -- 2x Strange Dust, 1x Lesser Astral Essence
  { spellID = 13941, name = "Enchant Chest - Stats", slot = "Chest", reagents = { {11178, 1}, {11176, 1}, {11175, 1} } }, -- 1x Large Radiant Shard, 1x Dream Dust, 1x Greater Nether Essence
  { spellID = 13917, name = "Enchant Chest - Superior Intellect", slot = "Chest", reagents = { {11175, 1} } }, -- 1x Greater Nether Essence
  { spellID = 13858, name = "Enchant Chest - Superior Stamina", slot = "Chest", reagents = { {11137, 3} } }, -- 3x Vision Dust
  { spellID = 1219587, name = "Enchant Cloak - Agility", slot = "Cloak", reagents = { {16203, 3}, {16204, 9}, {7078, 1} } }, -- 3x Greater Eternal Essence, 9x Illusion Dust, 1x Essence of Fire
  { spellID = 13635, name = "Enchant Cloak - Defense", slot = "Cloak", reagents = { {11138, 1}, {11083, 1} } }, -- 1x Small Glowing Shard, 1x Soul Dust
  { spellID = 25086, name = "Enchant Cloak - Dodge", slot = "Cloak", reagents = { {20725, 3}, {14344, 8}, {12809, 8} } }, -- 3x Nexus Crystal, 8x Large Brilliant Shard, 8x Guardian Stone
  { spellID = 13657, name = "Enchant Cloak - Fire Resistance", slot = "Cloak", reagents = { {11134, 1}, {7068, 1} } }, -- 1x Lesser Mystic Essence, 1x Elemental Fire
  { spellID = 13746, name = "Enchant Cloak - Greater Defense", slot = "Cloak", reagents = { {11137, 1} } }, -- 1x Vision Dust
  { spellID = 25081, name = "Enchant Cloak - Greater Fire Resistance", slot = "Cloak", reagents = { {20725, 3}, {14344, 8}, {7078, 4} } }, -- 3x Nexus Crystal, 8x Large Brilliant Shard, 4x Essence of Fire
  { spellID = 25082, name = "Enchant Cloak - Greater Nature Resistance", slot = "Cloak", reagents = { {20725, 2}, {14344, 8}, {12803, 4} } }, -- 2x Nexus Crystal, 8x Large Brilliant Shard, 4x Living Essence
  { spellID = 20014, name = "Enchant Cloak - Greater Resistance", slot = "Cloak", reagents = { {16202, 1}, {7077, 1}, {7075, 1}, {7079, 1}, {7081, 1}, {7972, 1} } }, -- 1x Lesser Eternal Essence, 1x Heart of Fire, 1x Core of Earth, 1x Globe of Water, 1x Breath of Wind, 1x Ichor of Undeath
  { spellID = 13882, name = "Enchant Cloak - Lesser Agility", slot = "Cloak", reagents = { {11174, 1} } }, -- 1x Lesser Nether Essence
  { spellID = 7861, name = "Enchant Cloak - Lesser Fire Resistance", slot = "Cloak", reagents = { {6371, 1}, {10998, 1} } }, -- 1x Fire Oil, 1x Lesser Astral Essence
  { spellID = 13421, name = "Enchant Cloak - Lesser Protection", slot = "Cloak", reagents = { {10940, 3}, {10978, 1} } }, -- 3x Strange Dust, 1x Small Glimmering Shard
  { spellID = 13522, name = "Enchant Cloak - Lesser Shadow Resistance", slot = "Cloak", reagents = { {10998, 1}, {6048, 1} } }, -- 1x Lesser Astral Essence, 1x Shadow Protection Potion
  { spellID = 13419, name = "Enchant Cloak - Minor Agility", slot = "Cloak", reagents = { {10998, 1} } }, -- 1x Lesser Astral Essence
  { spellID = 7771, name = "Enchant Cloak - Minor Protection", slot = "Cloak", reagents = { {10940, 2} } }, -- 2x Strange Dust
  { spellID = 7454, name = "Enchant Cloak - Minor Resistance", slot = "Cloak", reagents = { {10940, 1}, {10938, 1} } }, -- 1x Strange Dust, 1x Lesser Magic Essence
  { spellID = 13794, name = "Enchant Cloak - Resistance", slot = "Cloak", reagents = { {11174, 1} } }, -- 1x Lesser Nether Essence
  { spellID = 25083, name = "Enchant Cloak - Stealth", slot = "Cloak", reagents = { {20725, 3}, {14344, 8}, {13468, 2} } }, -- 3x Nexus Crystal, 8x Large Brilliant Shard, 2x Black Lotus
  { spellID = 25084, name = "Enchant Cloak - Subtlety", slot = "Cloak", reagents = { {20725, 4}, {14344, 6}, {11754, 2} } }, -- 4x Nexus Crystal, 6x Large Brilliant Shard, 2x Black Diamond
  { spellID = 20015, name = "Enchant Cloak - Superior Defense", slot = "Cloak", reagents = { {16204, 8} } }, -- 8x Illusion Dust
  { spellID = 13868, name = "Enchant Gloves - Advanced Herbalism", slot = "Gloves", reagents = { {11137, 2}, {8838, 1} } }, -- 2x Vision Dust, 1x Sungrass
  { spellID = 13841, name = "Enchant Gloves - Advanced Mining", slot = "Gloves", reagents = { {11137, 2}, {6037, 1} } }, -- 2x Vision Dust, 1x Truesilver Bar
  { spellID = 1248528, name = "Enchant Gloves - Advanced Skinning", slot = "Gloves", reagents = { {11176, 2}, {15407, 1} } }, -- 2x Dream Dust, 1x Cured Rugged Hide
  { spellID = 13815, name = "Enchant Gloves - Agility", slot = "Gloves", reagents = { {11137, 1} } }, -- 1x Vision Dust
  { spellID = 1213626, name = "Enchant Gloves - Arcane Power", slot = "Gloves", reagents = { {20725, 2}, {14344, 5}, {12753, 2} } }, -- 2x Nexus Crystal, 5x Large Brilliant Shard, 2x Skin of Shadow
  { spellID = 25078, name = "Enchant Gloves - Fire Power", slot = "Gloves", reagents = { {20725, 2}, {14344, 10}, {7078, 4} } }, -- 2x Nexus Crystal, 10x Large Brilliant Shard, 4x Essence of Fire
  { spellID = 13620, name = "Enchant Gloves - Fishing", slot = "Gloves", reagents = { {11083, 1}, {6370, 1} } }, -- 1x Soul Dust, 1x Blackmouth Oil
  { spellID = 25074, name = "Enchant Gloves - Frost Power", slot = "Gloves", reagents = { {20725, 3}, {14344, 10}, {7080, 4} } }, -- 3x Nexus Crystal, 10x Large Brilliant Shard, 4x Essence of Water
  { spellID = 20012, name = "Enchant Gloves - Greater Agility", slot = "Gloves", reagents = { {16202, 2}, {16204, 2} } }, -- 2x Lesser Eternal Essence, 2x Illusion Dust
  { spellID = 20013, name = "Enchant Gloves - Greater Strength", slot = "Gloves", reagents = { {16203, 4}, {16204, 4} } }, -- 4x Greater Eternal Essence, 4x Illusion Dust
  { spellID = 25079, name = "Enchant Gloves - Healing Power", slot = "Gloves", reagents = { {20725, 3}, {14344, 8}, {12811, 1} } }, -- 3x Nexus Crystal, 8x Large Brilliant Shard, 1x Righteous Orb
  { spellID = 13617, name = "Enchant Gloves - Herbalism", slot = "Gloves", reagents = { {11083, 1}, {3356, 1} } }, -- 1x Soul Dust, 1x Kingsblood
  { spellID = 1213622, name = "Enchant Gloves - Holy Power", slot = "Gloves", reagents = { {20725, 2}, {14344, 5}, {13180, 5}, {12735, 2} } }, -- 2x Nexus Crystal, 5x Large Brilliant Shard, 5x Stratholme Holy Water, 2x Frayed Abomination Stitching
  { spellID = 1294054, name = "Enchant Gloves - Lotus Claw", slot = "Gloves", reagents = { {248822, 1}, {14343, 2}, {16204, 12}, {16202, 4} } }, -- 1x Death Lotus, 2x Small Brilliant Shard, 12x Illusion Dust, 4x Lesser Eternal Essence
  { spellID = 13612, name = "Enchant Gloves - Mining", slot = "Gloves", reagents = { {11083, 1}, {2772, 1} } }, -- 1x Soul Dust, 1x Iron Ore
  { spellID = 13948, name = "Enchant Gloves - Minor Haste", slot = "Gloves", reagents = { {11178, 1}, {8153, 1} } }, -- 1x Large Radiant Shard, 1x Wildvine
  { spellID = 1248645, name = "Enchant Gloves - Natural Power", slot = "Gloves", reagents = { {20725, 2}, {14344, 5}, {248822, 4} } }, -- 2x Nexus Crystal, 5x Large Brilliant Shard, 4x Death Lotus
  { spellID = 13947, name = "Enchant Gloves - Riding Skill", slot = "Gloves", reagents = { {11178, 1}, {11176, 2} } }, -- 1x Large Radiant Shard, 2x Dream Dust
  { spellID = 25073, name = "Enchant Gloves - Shadow Power", slot = "Gloves", reagents = { {20725, 3}, {14344, 10}, {12808, 6} } }, -- 3x Nexus Crystal, 10x Large Brilliant Shard, 6x Essence of Undeath
  { spellID = 13698, name = "Enchant Gloves - Skinning", slot = "Gloves", reagents = { {11137, 1}, {7392, 1} } }, -- 1x Vision Dust, 1x Green Whelp Scale
  { spellID = 13887, name = "Enchant Gloves - Strength", slot = "Gloves", reagents = { {11174, 1}, {11137, 2} } }, -- 1x Lesser Nether Essence, 2x Vision Dust
  { spellID = 25080, name = "Enchant Gloves - Superior Agility", slot = "Gloves", reagents = { {20725, 3}, {14344, 8}, {7082, 4} } }, -- 3x Nexus Crystal, 8x Large Brilliant Shard, 4x Essence of Air
  { spellID = 1248640, name = "Enchant Gloves - Superior Strength", slot = "Gloves", reagents = { {20725, 4}, {16203, 8}, {7076, 4} } }, -- 4x Nexus Crystal, 8x Greater Eternal Essence, 4x Essence of Earth
  { spellID = 25072, name = "Enchant Gloves - Threat", slot = "Gloves", reagents = { {20725, 4}, {14344, 6}, {18512, 8} } }, -- 4x Nexus Crystal, 6x Large Brilliant Shard, 8x Larval Acid
  { spellID = 1220623, name = "Enchant Shield - Critical Strike", slot = "Shield", reagents = { {14344, 5}, {16204, 15}, {12938, 1} } }, -- 5x Large Brilliant Shard, 15x Illusion Dust, 1x Blood of Heroes
  { spellID = 1219581, name = "Enchant Shield - Excellent Stamina", slot = "Shield", reagents = { {14344, 6}, {16204, 18}, {7076, 2} } }, -- 6x Large Brilliant Shard, 18x Illusion Dust, 2x Essence of Earth
  { spellID = 13933, name = "Enchant Shield - Frost Resistance", slot = "Shield", reagents = { {11178, 1}, {3829, 1} } }, -- 1x Large Radiant Shard, 1x Frost Oil
  { spellID = 13905, name = "Enchant Shield - Greater Spirit", slot = "Shield", reagents = { {11174, 2}, {11176, 1} } }, -- 2x Lesser Nether Essence, 1x Dream Dust
  { spellID = 20017, name = "Enchant Shield - Greater Stamina", slot = "Shield", reagents = { {11176, 6} } }, -- 6x Dream Dust
  { spellID = 13689, name = "Enchant Shield - Lesser Block", slot = "Shield", reagents = { {11135, 1}, {11137, 1}, {11139, 1} } }, -- 1x Greater Mystic Essence, 1x Vision Dust, 1x Large Glowing Shard
  { spellID = 13464, name = "Enchant Shield - Lesser Protection", slot = "Shield", reagents = { {10940, 1}, {10978, 1} } }, -- 1x Strange Dust, 1x Small Glimmering Shard
  { spellID = 13485, name = "Enchant Shield - Lesser Spirit", slot = "Shield", reagents = { {10998, 1}, {10940, 2} } }, -- 1x Lesser Astral Essence, 2x Strange Dust
  { spellID = 13631, name = "Enchant Shield - Lesser Stamina", slot = "Shield", reagents = { {11134, 1} } }, -- 1x Lesser Mystic Essence
  { spellID = 13378, name = "Enchant Shield - Minor Stamina", slot = "Shield", reagents = { {10998, 1}, {10940, 1} } }, -- 1x Lesser Astral Essence, 1x Strange Dust
  { spellID = 13659, name = "Enchant Shield - Spirit", slot = "Shield", reagents = { {11134, 1}, {11137, 1} } }, -- 1x Lesser Mystic Essence, 1x Vision Dust
  { spellID = 13817, name = "Enchant Shield - Stamina", slot = "Shield", reagents = { {11137, 2} } }, -- 2x Vision Dust
  { spellID = 20016, name = "Enchant Shield - Superior Spirit", slot = "Shield", reagents = { {16203, 2}, {16204, 4} } }, -- 2x Greater Eternal Essence, 4x Illusion Dust
  { spellID = 1219578, name = "Enchant Off-Hand - Excellent Spirit", slot = "Off-Hand", reagents = { {20725, 2}, {16204, 18}, {7080, 2} } }, -- 2x Nexus Crystal, 18x Illusion Dust, 2x Essence of Water
  { spellID = 1219577, name = "Enchant Off-Hand - Superior Intellect", slot = "Off-Hand", reagents = { {20725, 2}, {16204, 18}, {7082, 2} } }, -- 2x Nexus Crystal, 18x Illusion Dust, 2x Essence of Air
  { spellID = 1219579, name = "Enchant Off-Hand - Wisdom", slot = "Off-Hand", reagents = { {14344, 6}, {16204, 18}, {7082, 1}, {7080, 1} } }, -- 6x Large Brilliant Shard, 18x Illusion Dust, 1x Essence of Air, 1x Essence of Water
  { spellID = 1249059, name = "Enchant Necklace - Agility", slot = "Necklace", reagents = { {11175, 2}, {11178, 8}, {11176, 6}, {249410, 4}, {249430, 4} } }, -- 2x Greater Nether Essence, 8x Large Radiant Shard, 6x Dream Dust, 4x Sulfuric Acid, 4x Magenta Dye
  { spellID = 1249060, name = "Enchant Necklace - Deflection", slot = "Necklace", reagents = { {11175, 8}, {11178, 2}, {11176, 2}, {249409, 4}, {249430, 4} } }, -- 8x Greater Nether Essence, 2x Large Radiant Shard, 2x Dream Dust, 4x Cerulean Dye, 4x Magenta Dye
  { spellID = 1249058, name = "Enchant Necklace - Healing Power", slot = "Necklace", reagents = { {11175, 3}, {11178, 5}, {11176, 4}, {249391, 4}, {249424, 4} } }, -- 3x Greater Nether Essence, 5x Large Radiant Shard, 4x Dream Dust, 4x Pyrite, 4x Rosecap
  { spellID = 1249057, name = "Enchant Necklace - Spell Power", slot = "Necklace", reagents = { {11175, 5}, {11178, 3}, {11176, 8}, {249409, 4}, {249430, 4} } }, -- 5x Greater Nether Essence, 3x Large Radiant Shard, 8x Dream Dust, 4x Cerulean Dye, 4x Magenta Dye
  { spellID = 1249019, name = "Enchant Necklace - Strength", slot = "Necklace", reagents = { {11175, 4}, {11178, 4}, {11176, 10}, {249410, 4}, {249425, 4} } }, -- 4x Greater Nether Essence, 4x Large Radiant Shard, 10x Dream Dust, 4x Sulfuric Acid, 4x Bauxite
}
