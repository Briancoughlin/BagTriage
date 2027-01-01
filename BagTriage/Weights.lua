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
