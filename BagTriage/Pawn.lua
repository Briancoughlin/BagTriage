-- Reads a Pawn scale string the player pastes in. Nothing of Pawn's is shipped with this addon.
local _, NS = ...

local NAMES = {
  Strength = "STRENGTH", Agility = "AGILITY", Stamina = "STAMINA", Intellect = "INTELLECT",
  Spirit = "SPIRIT", Ap = "ATTACK_POWER", SpellDamage = "SPELL_POWER", SpellPower = "SPELL_POWER",
  Dps = "DAMAGE_PER_SECOND",
}
local LABELS = { Class = true, Spec = true }

local function key(name) return "ITEM_MOD_" .. name .. "_SHORT" end

-- Returns weights and the names of stats left out, or nil if there is nothing usable.
function NS.ParsePawn(text, ranged)
  local body = (text or ""):match('%(%s*Pawn:%s*v1:%s*"[^"]*":(.*)%)')
  if not body then return nil end

  local weights, skipped, later = {}, {}, {}
  for name, raw in body:gmatch("(%a+)%s*=%s*([^,%s%)]+)") do
    local value = tonumber(raw)
    if value and not LABELS[name] then
      value = math.max(value, 0)
      if NAMES[name] then
        weights[key(NAMES[name])] = value
      elseif name == "Armor" then
        weights.RESISTANCE0_NAME = value
      elseif name == "Healing" or name == "Rap" or name == "RangedDps" or name == "MeleeDps" then
        later[name] = value
      else
        skipped[#skipped + 1] = name
      end
    end
  end

  -- These depend on what else the string holds, or on the role.
  if later.Healing then
    weights[key("SPELL_POWER")] = weights[key("SPELL_POWER")] or later.Healing
  end
  if ranged then
    weights[key("ATTACK_POWER")] = later.Rap or weights[key("ATTACK_POWER")]
    weights[key("DAMAGE_PER_SECOND")] = later.RangedDps or weights[key("DAMAGE_PER_SECOND")]
  else
    weights[key("DAMAGE_PER_SECOND")] = later.MeleeDps or weights[key("DAMAGE_PER_SECOND")]
  end

  if not next(weights) then return nil end
  return weights, skipped
end
