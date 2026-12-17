local _, addon = ...
if not addon:IsForever() then return end

local frame = CreateFrame("Frame")
local members, pending = {}, {}
local elapsed, pendingElapsed = 0, 0
local activeMode
local inWorld = true
local isSecretValue = issecretvalue
local partyUnits = { party1 = true, party2 = true, party3 = true, party4 = true }

local function Readable(value)
    return not (isSecretValue and isSecretValue(value))
end

function addon:GetForeverDeathAlertMode()
    local _, instanceType, _, _, maxPlayers = GetInstanceInfo()
    if not Readable(instanceType) then return end
    if instanceType == "raid" and IsInRaid() then
        return "raid"
    end
    if instanceType == "party" and Readable(maxPlayers) and maxPlayers == 5 and not IsInRaid() then
        return "party"
    end
end

local function CheckMember(unit, baseline)
    local guid = UnitGUID(unit)
    if not Readable(guid) then return end
    if not guid then
        members[unit] = nil
        return
    end
    if activeMode == "raid" then
        local ownGUID = UnitGUID("player")
        if not Readable(ownGUID) or not ownGUID or guid == ownGUID then
            members[unit] = nil
            return
        end
    end

    local member = members[unit]
    if not member or member.guid ~= guid then
        member = { guid = guid }
        members[unit] = member
    end

    local dead = UnitIsDeadOrGhost(unit)
    if not Readable(dead) or type(dead) ~= "boolean" then return end

    local justDied = member.dead == false and dead
    member.dead = dead
    if baseline or not justDied then return end

    local role = UnitGroupRolesAssigned(unit)
    if not Readable(role) or (role ~= "TANK" and role ~= "HEALER") then return end
    local name = UnitName(unit)
    if not Readable(name) or not name then return end
    local _, class = UnitClass(unit)
    addon:NotifyForeverDeath(name, role, class)
end

local function CheckRoster(baseline)
    local count = activeMode == "raid" and GetNumGroupMembers() or 4
    for unit in pairs(members) do
        if tonumber(unit:match("%d+$")) > count then
            members[unit] = nil
            pending[unit] = nil
        end
    end
    for index = 1, count do
        CheckMember(activeMode .. index, baseline)
    end
end

local function OnUpdate(_, delta)
    if activeMode == "party" then
        elapsed = elapsed + delta
    end
    if activeMode == "party" and elapsed >= 1 then
        elapsed = 0
        wipe(pending)
        pendingElapsed = 0
        CheckRoster(false)
    elseif next(pending) then
        pendingElapsed = pendingElapsed + delta
        if pendingElapsed >= 0.1 then
            pendingElapsed = 0
            for unit in pairs(pending) do
                CheckMember(unit, false)
            end
            wipe(pending)
            if activeMode == "raid" then
                frame:SetScript("OnUpdate", nil)
            end
        end
    end
end

function addon:UpdateForeverDeathAlerts(reset)
    local mode
    if inWorld and MessageRadar_settings then
        mode = self:GetForeverDeathAlertMode()
    end
    if (mode == "party" and not MessageRadar_settings.combatDeathAlert)
        or (mode == "raid" and not MessageRadar_settings.combatRaidDeathAlert) then
        mode = nil
    end
    if activeMode and activeMode ~= mode then
        frame:UnregisterEvent("UNIT_FLAGS")
        frame:UnregisterEvent("UNIT_HEALTH")
        if frame:IsEventRegistered("UNIT_DIED") then
            frame:UnregisterEvent("UNIT_DIED")
        end
        frame:SetScript("OnUpdate", nil)
        wipe(members)
        wipe(pending)
        activeMode = nil
    end
    if not mode then return end

    if not activeMode then
        frame:RegisterEvent("UNIT_FLAGS")
        frame:RegisterEvent("UNIT_HEALTH")
        pcall(frame.RegisterEvent, frame, "UNIT_DIED")
        activeMode = mode
        reset = true
    end
    if reset then
        wipe(members)
        wipe(pending)
        elapsed, pendingElapsed = 0, 0
        frame:SetScript("OnUpdate", mode == "party" and OnUpdate or nil)
        CheckRoster(true)
    end
end

local function QueueCheck(unit)
    pending[unit] = true
    if activeMode == "raid" and not frame:GetScript("OnUpdate") then
        frame:SetScript("OnUpdate", OnUpdate)
    end
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent", function(_, event, value)
    if event == "PLAYER_LEAVING_WORLD" then
        inWorld = false
        addon:UpdateForeverDeathAlerts()
    elseif event == "PLAYER_ENTERING_WORLD" then
        inWorld = true
        addon:UpdateForeverDeathAlerts(true)
    elseif event == "GROUP_ROSTER_UPDATE" then
        addon:UpdateForeverDeathAlerts()
        if activeMode then
            CheckRoster(false)
        end
    elseif event == "UNIT_DIED" then
        if not Readable(value) or not value then return end
        for unit, member in pairs(members) do
            if member.guid == value then
                QueueCheck(unit)
                break
            end
        end
    elseif Readable(value) and type(value) == "string" then
        if activeMode == "party" and partyUnits[value] then
            QueueCheck(value)
        elseif activeMode == "raid" then
            local index = tonumber(value:match("^raid([1-9]%d*)$"))
            if index and index <= GetNumGroupMembers() then
                QueueCheck(value)
            end
        end
    end
end)
