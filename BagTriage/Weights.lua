-- Levelling weights (hand-set judgment calls, not simulated) and who may use which.
local _, NS = ...

local SHORT = {
  STR = "STRENGTH", AGI = "AGILITY", STA = "STAMINA", INT = "INTELLECT", SPI = "SPIRIT",
  AP = "ATTACK_POWER", SP = "SPELL_POWER", DPS = "DAMAGE_PER_SECOND",
}

NS.DPS_KEY = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"
NS.KNOWN = { RESISTANCE0_NAME = true, ITEM_MOD_FISHING_SHORT = true }
for _, name in pairs(SHORT) do NS.KNOWN["ITEM_MOD_" .. name .. "_SHORT"] = true end

local function weights(short)
  local full = {}
  for name, value in pairs(short) do
    full[name == "ARMOR" and "RESISTANCE0_NAME" or "ITEM_MOD_" .. SHORT[name] .. "_SHORT"] = value
  end
  return full
end

-- Below 60 related specs start from the same hand-set numbers; the player can tune each.
local function share(list, short)
  local set = weights(short)
  for _, role in ipairs(list) do NS.WEIGHTS[role] = set end
end

NS.WEIGHTS = {}
share({ "arms", "fury" }, { STR = 1.0, AGI = 0.6, STA = 0.6, SPI = 0.3, AP = 0.5, DPS = 6, ARMOR = 0.01 })
share({ "ret" }, { STR = 1.0, AGI = 0.5, STA = 0.6, INT = 0.4, SPI = 0.3, AP = 0.5, DPS = 6, ARMOR = 0.01 })
share({ "enhancement" }, { STR = 1.0, AGI = 0.7, STA = 0.6, INT = 0.5, SPI = 0.3, AP = 0.5, DPS = 5, ARMOR = 0.01 })
share({ "assassination", "combat", "subtlety" },
      { STR = 0.6, AGI = 1.0, STA = 0.6, SPI = 0.2, AP = 0.5, DPS = 5, ARMOR = 0.01 })
share({ "cat" }, { STR = 1.0, AGI = 0.8, STA = 0.6, INT = 0.3, SPI = 0.4, AP = 0.5, ARMOR = 0.01 })
share({ "beastmastery", "marksmanship", "survival" },
      { AGI = 1.0, STA = 0.6, INT = 0.4, SPI = 0.3, AP = 0.4, DPS = 4, ARMOR = 0.01 })
share({ "protwarrior" }, { STR = 0.8, AGI = 0.6, STA = 1.0, DPS = 3, ARMOR = 0.05 })
share({ "protpaladin" }, { STR = 0.8, AGI = 0.4, STA = 1.0, INT = 0.5, DPS = 2, ARMOR = 0.05 })
share({ "bear" }, { STR = 0.8, AGI = 0.7, STA = 1.0, ARMOR = 0.1 })
share({ "shadow", "arcane", "fire", "frost", "affliction", "demonology", "destruction" },
      { STA = 0.6, INT = 0.6, SPI = 0.7, SP = 1.0, ARMOR = 0.01 })
share({ "balance", "elemental" }, { STA = 0.6, INT = 0.7, SPI = 0.5, SP = 1.0, ARMOR = 0.01 })
share({ "holypaladin", "holypriest", "discipline", "restoshaman", "restodruid" },
      { STA = 0.5, INT = 0.9, SPI = 0.9, SP = 1.0, ARMOR = 0.01 })

-- Level 60: WoWSims runs (healers: SixtySim), readable stats only.
-- Stamina and armor are tie-breakers. Tanks and bear keep the levelling values.
local function max60(short)
  short.ARMOR = 0.01
  short.STA = 0.1
  return weights(short)
end

NS.WEIGHTS_MAX = {
  arms = max60({ STR = 1.0, AGI = 0.81, AP = 0.45, DPS = 7.57 }),
  fury = max60({ STR = 1.0, AGI = 0.66, AP = 0.45, DPS = 4.84 }),
  protwarrior = NS.WEIGHTS.protwarrior,
  ret = max60({ STR = 2.4, AGI = 1.8, INT = 1.09, AP = 1.0, SP = 1.44, DPS = 14.21 }),
  protpaladin = NS.WEIGHTS.protpaladin,
  holypaladin = max60({ INT = 1.95, SPI = 0.56, SP = 1.0 }),
  enhancement = max60({ STR = 2.2, AGI = 1.6, INT = 2.25, AP = 1.0, SP = 1.41, DPS = 14.26 }),
  elemental = max60({ INT = 0.24, SPI = 0.05, SP = 1.0 }),
  restoshaman = max60({ INT = 1.93, SPI = 0.74, SP = 1.0 }),
  cat = max60({ STR = 1.0, AGI = 1.06, AP = 0.41, DPS = 3.68 }),
  bear = NS.WEIGHTS.bear,
  balance = max60({ INT = 0.26, SPI = 0.05, SP = 1.0 }),
  restodruid = max60({ INT = 1.43, SPI = 1.11, SP = 1.0 }),
  beastmastery = max60({ AGI = 1.0, INT = 0.41, SPI = 0.02, AP = 0.33, DPS = 2.58 }),
  marksmanship = max60({ AGI = 1.0, INT = 0.52, SPI = 0.08, AP = 0.33, DPS = 2.59 }),
  survival = max60({ AGI = 1.0, INT = 0.48, SPI = 0.08, AP = 0.31, DPS = 2.53 }),
  assassination = max60({ STR = 1.1, AGI = 1.95, AP = 1.0, DPS = 7.39 }),
  combat = max60({ STR = 1.1, AGI = 1.86, AP = 1.0, DPS = 9.57 }),
  subtlety = max60({ STR = 1.1, AGI = 1.89, AP = 1.0, DPS = 8.72 }),
  shadow = max60({ INT = 0.26, SP = 1.0 }),
  discipline = max60({ INT = 1.63, SPI = 0.89, SP = 1.0 }),
  holypriest = max60({ INT = 1.76, SPI = 1.4, SP = 1.0 }),
  arcane = max60({ INT = 1.05, SPI = 0.32, SP = 1.0 }),
  fire = max60({ INT = 0.66, SPI = 0.35, SP = 1.0 }),
  frost = max60({ INT = 0.2, SPI = 0.06, SP = 1.0 }),
  affliction = max60({ INT = 0.32, SPI = 0.01, SP = 1.0 }),
  demonology = max60({ INT = 0.44, SPI = 0.21, SP = 1.0 }),
  destruction = max60({ INT = 0.42, SPI = 0.09, SP = 1.0 }),
}

local MAX_LEVEL = 60

function NS.Band()
  return UnitLevel("player") >= MAX_LEVEL and "max" or "leveling"
end

function NS.DefaultWeights(role, band)
  return (band == "max" and NS.WEIGHTS_MAX or NS.WEIGHTS)[role]
end

-- The player's own numbers if saved, else the defaults.
function NS.Weights(role, band)
  local saved = BagTriageCharDB and BagTriageCharDB.weights
  return saved and saved[role] and saved[role][band] or NS.DefaultWeights(role, band)
end

function NS.SaveWeights(role, band, values)
  BagTriageCharDB = BagTriageCharDB or {}
  local all = BagTriageCharDB.weights or {}
  BagTriageCharDB.weights = all
  all[role] = all[role] or {}
  all[role][band] = values
end

function NS.ResetWeights(role, band)
  local saved = BagTriageCharDB and BagTriageCharDB.weights
  if saved and saved[role] then saved[role][band] = nil end
end

-- The first role listed is the default.
NS.ROLES = {
  WARRIOR = { "arms", "fury", "protwarrior" },
  PALADIN = { "ret", "protpaladin", "holypaladin" },
  SHAMAN = { "enhancement", "elemental", "restoshaman" },
  DRUID = { "cat", "bear", "balance", "restodruid" },
  HUNTER = { "beastmastery", "marksmanship", "survival" },
  ROGUE = { "combat", "assassination", "subtlety" },
  PRIEST = { "shadow", "discipline", "holypriest" },
  MAGE = { "frost", "arcane", "fire" },
  WARLOCK = { "affliction", "demonology", "destruction" },
}

NS.LABELS = {
  arms = "Arms", fury = "Fury", protwarrior = "Protection", ret = "Retribution", protpaladin = "Protection",
  holypaladin = "Holy", enhancement = "Enhancement", elemental = "Elemental", restoshaman = "Restoration",
  cat = "Cat", bear = "Bear", balance = "Balance", restodruid = "Restoration",
  beastmastery = "Beast Mastery", marksmanship = "Marksmanship", survival = "Survival",
  combat = "Combat", assassination = "Assassination", subtlety = "Subtlety",
  shadow = "Shadow", discipline = "Discipline", holypriest = "Holy",
  frost = "Frost", arcane = "Arcane", fire = "Fire",
  affliction = "Affliction", demonology = "Demonology", destruction = "Destruction",
}
