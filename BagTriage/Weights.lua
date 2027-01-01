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

local spellBalance = weights({ STA = 0.6, INT = 0.7, SPI = 0.5, SP = 1.0, ARMOR = 0.01 })

NS.WEIGHTS = {
  warrior = weights({ STR = 1.0, AGI = 0.6, STA = 0.6, SPI = 0.3, AP = 0.5, DPS = 6, ARMOR = 0.01 }),
  ret = weights({ STR = 1.0, AGI = 0.5, STA = 0.6, INT = 0.4, SPI = 0.3, AP = 0.5, DPS = 6, ARMOR = 0.01 }),
  enhancement = weights({ STR = 1.0, AGI = 0.7, STA = 0.6, INT = 0.5, SPI = 0.3, AP = 0.5, DPS = 5, ARMOR = 0.01 }),
  rogue = weights({ STR = 0.6, AGI = 1.0, STA = 0.6, SPI = 0.2, AP = 0.5, DPS = 5, ARMOR = 0.01 }),
  cat = weights({ STR = 1.0, AGI = 0.8, STA = 0.6, INT = 0.3, SPI = 0.4, AP = 0.5, ARMOR = 0.01 }),
  hunter = weights({ AGI = 1.0, STA = 0.6, INT = 0.4, SPI = 0.3, AP = 0.4, DPS = 4, ARMOR = 0.01 }),
  protwarrior = weights({ STR = 0.8, AGI = 0.6, STA = 1.0, DPS = 3, ARMOR = 0.05 }),
  protpaladin = weights({ STR = 0.8, AGI = 0.4, STA = 1.0, INT = 0.5, DPS = 2, ARMOR = 0.05 }),
  bear = weights({ STR = 0.8, AGI = 0.7, STA = 1.0, ARMOR = 0.1 }),
  caster = weights({ STA = 0.6, INT = 0.6, SPI = 0.7, SP = 1.0, ARMOR = 0.01 }),
  balance = spellBalance,
  elemental = spellBalance,
  healer = weights({ STA = 0.5, INT = 0.9, SPI = 0.9, SP = 1.0, ARMOR = 0.01 }),
}

-- Level 60: WoWSims runs (healer: SixtySim), readable stats only, shared specs averaged.
-- Stamina and armor are tie-breakers. Tanks and bear keep the levelling values.
local function max60(short)
  short.ARMOR = 0.01
  short.STA = 0.1
  return weights(short)
end

NS.WEIGHTS_MAX = {
  warrior = max60({ STR = 1.0, AGI = 0.74, AP = 0.45, DPS = 6.2 }),
  ret = max60({ STR = 2.4, AGI = 1.8, INT = 1.09, AP = 1.0, SP = 1.44, DPS = 14.21 }),
  enhancement = max60({ STR = 2.2, AGI = 1.6, INT = 2.25, AP = 1.0, SP = 1.41, DPS = 14.26 }),
  rogue = max60({ STR = 1.1, AGI = 1.9, AP = 1.0, DPS = 8.56 }),
  cat = max60({ STR = 1.0, AGI = 1.06, AP = 0.41, DPS = 3.68 }),
  hunter = max60({ AGI = 1.0, INT = 0.47, SPI = 0.06, AP = 0.32, DPS = 2.57 }),
  caster = max60({ INT = 0.48, SPI = 0.15, SP = 1.0 }),
  balance = max60({ INT = 0.26, SPI = 0.05, SP = 1.0 }),
  elemental = max60({ INT = 0.24, SPI = 0.05, SP = 1.0 }),
  healer = max60({ INT = 1.74, SPI = 0.94, SP = 1.0 }),
  protwarrior = NS.WEIGHTS.protwarrior,
  protpaladin = NS.WEIGHTS.protpaladin,
  bear = NS.WEIGHTS.bear,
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
  WARRIOR = { "warrior", "protwarrior" },
  PALADIN = { "ret", "protpaladin", "healer" },
  SHAMAN = { "enhancement", "elemental", "healer" },
  DRUID = { "cat", "bear", "balance", "healer" },
  HUNTER = { "hunter" },
  ROGUE = { "rogue" },
  PRIEST = { "caster", "healer" },
  MAGE = { "caster" },
  WARLOCK = { "caster" },
}
