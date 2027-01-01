-- =============================================================
-- Jiang Zemin / Three Represents
--   1. Encampment and Commercial Hub cannot coexist in one city
--      and cannot be adjacent to one another.
--   2. The first completed J-10 grants one random unresearched,
--      non-Future technology.
--   3. J-10 attacks against non-air targets are compensated for
--      defensive anti-air fire. The engine exposes no direct
--      "ignore anti-air" modifier, so this is the gameplay bridge.
--
-- Standalone Gameplay context.
-- =============================================================

local CIV_TYPE = 'CIVILIZATION_MODERN_CHINA'
local JIANG_LEADER = 'LEADER_JIANG'
local DISTRICT_ENCAMPMENT = 'DISTRICT_ENCAMPMENT'
local DISTRICT_COMMERCIAL_HUB = 'DISTRICT_COMMERCIAL_HUB'
local UNIT_JIANG_J10 = 'UNIT_JIANG_J10'
local TECH_FUTURE_TECH = 'TECH_FUTURE_TECH'
local KEY_J10_TECH_GRANTED = 'MC_JIANG_J10_TECH_GRANTED'

local function Log(msg)
    print('[ModernChina][Jiang] ' .. tostring(msg))
end

local function Safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        Log('ERROR: ' .. tostring(err))
    end
    return ok
end

local function IsJiang(pid)
    local cfg = pid ~= nil and PlayerConfigurations[pid]
    return cfg ~= nil
        and cfg:GetCivilizationTypeName() == CIV_TYPE
        and cfg:GetLeaderTypeName() == JIANG_LEADER
end

local function FindRow(collection, field, value)
    for row in collection() do
        if row[field] == value then return row end
    end
    return nil
end

local function FindDistrictRow(runtimeIndex)
    local row = GameInfo.Districts[runtimeIndex]
    if row ~= nil then return row end
    return FindRow(GameInfo.Districts, 'Index', runtimeIndex)
end

local function FindUnitRow(runtimeIndex)
    local row = GameInfo.Units[runtimeIndex]
    if row ~= nil then return row end
    return FindRow(GameInfo.Units, 'Index', runtimeIndex)
end

local function IsValidUnitRef(ref)
    return ref ~= nil
        and ref.player ~= nil and ref.player >= 0
        and ref.id ~= nil and ref.id >= 0
end

local function OppositeDistrictType(districtType)
    if districtType == DISTRICT_ENCAMPMENT then
        return DISTRICT_COMMERCIAL_HUB
    elseif districtType == DISTRICT_COMMERCIAL_HUB then
        return DISTRICT_ENCAMPMENT
    end
    return nil
end

local function HasAdjacentOwnedDistrict(pid, x, y, otherRow)
    local neighbors = Map.GetAdjacentPlots(x, y)
    if neighbors == nil then return false end
    for i = 1, 6 do
        local plot = neighbors[i]
        if plot ~= nil
            and plot:GetOwner() == pid
            and plot:GetDistrictType() == otherRow.Index then
            return true
        end
    end
    return false
end

local function GetDistrictRuleViolation(pid, city, districtRow, x, y)
    local otherType = OppositeDistrictType(districtRow.DistrictType)
    if otherType == nil then return nil end
    local otherRow = FindRow(GameInfo.Districts, 'DistrictType', otherType)
    if otherRow == nil or city == nil then return nil end

    local cityDistricts = city:GetDistricts()
    if cityDistricts ~= nil
        and cityDistricts:GetNumDistrictsOfType(otherType) > 0 then
        return 'same_city'
    end
    if HasAdjacentOwnedDistrict(pid, x, y, otherRow) then
        return 'adjacent'
    end
    return nil
end

local function CancelInvalidDistrict(pid, city, districtRow, x, y, phase, reason)
    local queue = city:GetBuildQueue()
    if queue ~= nil then
        queue:RemoveDistrict(districtRow.Index)
    end

    -- Completion should normally be unreachable because placement is cancelled.
    if phase == 'constructed' then
        local districts = city:GetDistricts()
        if districts ~= nil
            and districts:GetNumDistrictsOfType(districtRow.DistrictType) > 0 then
            districts:RemoveDistrict(districtRow.Index)
        end
    end
    Log(string.format('%s district rejected for pid=%d at (%d,%d): %s',
        districtRow.DistrictType, pid, x, y, reason or phase))
end

local function OnDistrictAddedToMap(pid, districtID, cityID, x, y, runtimeDistrictType)
    if not IsJiang(pid) then return end
    local districtRow = FindDistrictRow(runtimeDistrictType)
    if districtRow == nil or OppositeDistrictType(districtRow.DistrictType) == nil then
        return
    end

    local pPlayer = Players[pid]
    local city = pPlayer ~= nil and pPlayer:GetCities():FindID(cityID)
    if city == nil then return end

    local reason = GetDistrictRuleViolation(pid, city, districtRow, x, y)
    if reason ~= nil then
        CancelInvalidDistrict(pid, city, districtRow, x, y, 'placement', reason)
    end
end

local function OnDistrictConstructed(pid, runtimeDistrictType, x, y)
    if not IsJiang(pid) then return end
    local districtRow = FindDistrictRow(runtimeDistrictType)
    if districtRow == nil or OppositeDistrictType(districtRow.DistrictType) == nil then
        return
    end

    local city = Cities.GetCityInPlot(x, y)
    if city == nil then return end
    local reason = GetDistrictRuleViolation(pid, city, districtRow, x, y)
    if reason ~= nil then
        CancelInvalidDistrict(pid, city, districtRow, x, y, 'constructed', reason)
    end
end

local function GrantRandomTechnology(pid, cityID)
    local pPlayer = Players[pid]
    if pPlayer == nil or pPlayer:GetProperty(KEY_J10_TECH_GRANTED) then return end

    local pTechs = pPlayer:GetTechs()
    local candidates = {}
    for row in GameInfo.Technologies() do
        if row.TechnologyType ~= TECH_FUTURE_TECH and not pTechs:HasTech(row.Index) then
            candidates[#candidates + 1] = row
        end
    end
    if #candidates == 0 then
        Log('J-10 completed but no eligible unresearched technology exists')
        return
    end

    local pick = Game.GetRandNum(#candidates, 'Jiang J-10 random technology') + 1
    local chosen = candidates[pick]
    local ok = Safe(function() pTechs:SetTech(chosen.Index, false) end)
    if ok then
        pPlayer:SetProperty(KEY_J10_TECH_GRANTED, true)
        Log(string.format('first J-10 completed in cityID=%d: granted %s',
            cityID, tostring(chosen.TechnologyType)))
    end
end

local function OnCityProductionCompleted(pid, cityID, orderType, runtimeUnitType, canceled)
    if canceled == true or canceled == 1 or orderType ~= 0 then return end
    if not IsJiang(pid) then return end
    local unitRow = FindUnitRow(runtimeUnitType)
    if unitRow == nil or unitRow.UnitType ~= UNIT_JIANG_J10 then return end
    GrantRandomTechnology(pid, cityID)
end

local function IsAirUnit(pUnit)
    if pUnit == nil then return false end
    local row = FindUnitRow(pUnit:GetType())
    return row ~= nil and row.Domain == 'DOMAIN_AIR'
end

-- Engine bridge for "ignores anti-aircraft fire": when a J-10 attacks a
-- non-air target and only defensive anti-air fires back, restore the damage
-- recorded in the combat result. Interceptor combat is deliberately skipped
-- because its damage cannot be separated reliably in the public Lua API.
local function CompensateAntiAirFire(combatResult)
    local attacker = combatResult[CombatResultParameters.ATTACKER]
    local defender = combatResult[CombatResultParameters.DEFENDER]
    local antiAir = combatResult[CombatResultParameters.ANTI_AIR]
    if attacker == nil or defender == nil or antiAir == nil then return end

    local attackerID = attacker[CombatResultParameters.ID]
    if attackerID == nil or attackerID.type ~= ComponentType.UNIT then return end
    if not IsJiang(attackerID.player) then return end

    local pUnit = UnitManager.GetUnit(attackerID.player, attackerID.id)
    if pUnit == nil then return end
    local unitRow = FindUnitRow(pUnit:GetType())
    if unitRow == nil or unitRow.UnitType ~= UNIT_JIANG_J10 then return end

    local defenderID = defender[CombatResultParameters.ID]
    if defenderID ~= nil and defenderID.type == ComponentType.UNIT then
        local pDefender = UnitManager.GetUnit(defenderID.player, defenderID.id)
        if IsAirUnit(pDefender) then return end
    end

    local interceptor = combatResult[CombatResultParameters.INTERCEPTOR]
    if interceptor ~= nil and IsValidUnitRef(interceptor[CombatResultParameters.ID]) then
        return
    end
    if not IsValidUnitRef(antiAir[CombatResultParameters.ID]) then return end

    local damage = attacker[CombatResultParameters.FINAL_DAMAGE_TO]
    if damage == nil then damage = attacker[CombatResultParameters.DAMAGE_TO] end
    damage = tonumber(damage) or 0
    local heal = math.min(damage, pUnit:GetDamage())
    if heal > 0 then
        pUnit:ChangeDamage(-heal)
        Log(string.format('J-10 ignored %d anti-air damage', heal))
    end
end

local function Initialize()
    Log('=== script loading ===')
    Safe(function()
        Events.DistrictAddedToMap.Add(function(pid, districtID, cityID, x, y, runtimeDistrictType)
            Safe(OnDistrictAddedToMap, pid, districtID, cityID, x, y, runtimeDistrictType)
        end)
    end)
    Safe(function()
        GameEvents.OnDistrictConstructed.Add(function(pid, runtimeDistrictType, x, y)
            Safe(OnDistrictConstructed, pid, runtimeDistrictType, x, y)
        end)
    end)
    Safe(function()
        Events.CityProductionCompleted.Add(function(pid, cityID, orderType, runtimeUnitType, canceled)
            Safe(OnCityProductionCompleted, pid, cityID, orderType, runtimeUnitType, canceled)
        end)
    end)
    Safe(function()
        Events.Combat.Add(function(combatResult)
            Safe(CompensateAntiAirFire, combatResult)
        end)
    end)
    Log('=== script initialized ===')
end

Safe(Initialize)
