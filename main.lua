local _addonName, _addon = ...;
local L = _addon:GetLocalization();
_G["MessageRadar"] = _addon;

local isForever = (WOW_PROJECT_CAMELOT and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT)
    or select(4, GetBuildInfo()) == 16001
local hasLegacyDeathAlerts = not isForever and type(CombatLogGetCurrentEventInfo) == "function"
local isSecretValue = issecretvalue

function _addon:IsForever()
    return isForever
end

function _addon:HasDeathAlerts()
    return isForever or hasLegacyDeathAlerts
end

function _addon:GetChatWindowCount()
    local chatConstants = Constants and Constants.ChatFrameConstants
    return NUM_CHAT_WINDOWS or (chatConstants and chatConstants.MaxChatWindows) or 1
end

local foreverAlert
local silentActive = false;
local silentReady = false;
local silentLoadAnnounced = false;
local pendingWorldEnter = nil;

--- Combat Death Alert Logic
local function ShowDeathAlert(name, guid, class)
    if not name then return end
    
    local coloredName = name
    local classFile = class
    if not classFile and guid and GetPlayerInfoByGUID then
        local _
        _, classFile = GetPlayerInfoByGUID(guid)
    end

    if not (isSecretValue and isSecretValue(classFile)) and classFile then
        local classColors = CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
        local classColor = classColors and classColors[classFile]
        if classColor then
            coloredName = string.format("|c%s%s|r", classColor.colorStr, name)
        end
    end
    
    local message = string.format(L["UI_COMBAT_DEATH_FORMAT"], coloredName)
    
    -- 动态设置字体大小
    local fontSize = (MessageRadar_settings and MessageRadar_settings.combatFontSize) or 24
    if isForever then
        if not foreverAlert then
            foreverAlert = CreateFrame("MessageFrame", nil, UIParent)
            foreverAlert:SetSize(600, 80)
            foreverAlert:SetPoint("TOP", UIParent, "TOP", 0, -100)
            foreverAlert:SetFrameStrata("HIGH")
            foreverAlert:SetTimeVisible(2)
            foreverAlert:SetFadeDuration(0.3)
        end
        foreverAlert:SetFont(STANDARD_TEXT_FONT, fontSize, "OUTLINE")
        foreverAlert:AddMessage(message, 1, 1, 1)
        _addon:PlayNotificationSound(MessageRadar_settings.soundId)
        return
    end
    local fontPath, _, fontFlags = UIErrorsFrame:GetFont()
    UIErrorsFrame:SetFont(fontPath, fontSize, fontFlags)
    
    -- 使用 UIErrorsFrame 显示在屏幕中上方
    -- 第三个参数是颜色 (白色)，因为名字已经着色，第四个是显示时长 (2秒)
    UIErrorsFrame:AddMessage(message, 1.0, 1.0, 1.0, 1.0, 2)
    
    -- 播放提示音
    _addon:PlayNotificationSound(MessageRadar_settings and MessageRadar_settings.soundId)
end

function _addon:NotifyForeverDeath(name, role, class)
    local scope = MessageRadar_settings.combatRoleScope or "BOTH"
    if (role == "TANK" or role == "HEALER") and (scope == role or scope == "BOTH") then
        ShowDeathAlert(name, nil, class)
    end
end

--- Test function for death alert
-- @param name Player name
-- @param class Player class (English name)
-- @param role Player role (tank, healer)
function _addon:DeathAlertTest(name, class, role)
    if not self:HasDeathAlerts() then
        print(L["UI_COMBAT_DEATH_UNAVAILABLE"])
        return
    end

    if not name or not class or not role then
        print("|cFF00FF00MessageRadar|r: 参数错误。用法: /run MessageRadar:DeathAlertTest(\"姓名\", \"职业\", \"职责\")")
        print("职责可选: tank, healer, damager")
        return
    end

    print("|cFF00FF00MessageRadar|r: 正在开始死亡信息提醒功能测试...")
    
    -- 1. 测试“启用”勾选按钮是否有用
    local isEnabled = MessageRadar_settings and MessageRadar_settings.combatDeathAlert
    local foreverMode = isForever and self:GetForeverDeathAlertMode()
    if foreverMode == "raid" then
        isEnabled = MessageRadar_settings and MessageRadar_settings.combatRaidDeathAlert
    end
    print("|cFF00FF00MessageRadar|r: 1. 启用状态检查: " .. (isEnabled and "|cFF00FF00已启用|r" or "|cFFFF0000未启用|r"))
    
    -- 2. 测试死亡信息提醒功能是否只在副本内才可用
    local _, instanceType = GetInstanceInfo()
    local isInInstance = isForever and foreverMode ~= nil
        or not isForever and (instanceType == "party" or instanceType == "raid")
    print("|cFF00FF00MessageRadar|r: 2. 副本环境检查: " .. (isInInstance and "|cFF00FF00在副本内|r" or "|cFFFF0000不在副本内|r"))
    
    -- 3. 测试在监控范围中选择对应的职责是否有用
    local scope = MessageRadar_settings and MessageRadar_settings.combatRoleScope or "BOTH"
    local roleUpper = string.upper(role)
    -- 不需要再手动映射 dps，直接使用传入的 damager 转换为 DAMAGER
    
    local isRoleMatch = false
    
    if scope == "BOTH" then
        if roleUpper == "TANK" or roleUpper == "HEALER" then
            isRoleMatch = true
        end
    elseif scope == "TANK" then
        if roleUpper == "TANK" then
            isRoleMatch = true
        end
    elseif scope == "HEALER" then
        if roleUpper == "HEALER" then
            isRoleMatch = true
        end
    end
    
    print("|cFF00FF00MessageRadar|r: 3. 监控职责范围检查 (|cFFFFFF00" .. scope .. "|r vs |cFFFFFF00" .. roleUpper .. "|r): " .. (isRoleMatch and "|cFF00FF00匹配|r" or "|cFFFF0000不匹配|r"))
    
    -- 4. 测试提醒交互是否正常
    if isEnabled and isInInstance and isRoleMatch then
        print("|cFF00FF00MessageRadar|r: 4. 所有条件满足，触发提醒交互测试。")
        ShowDeathAlert(name, nil, class)
    else
        print("|cFFFF0000MessageRadar|r: 4. 条件未满足，无法触发提醒交互。请检查设置或当前环境。")
    end
end

local function OnCombatLogEvent()
    if not MessageRadar_settings or not MessageRadar_settings.combatDeathAlert then return end
    
    -- 只在副本内生效
    local _, instanceType = GetInstanceInfo()
    if instanceType ~= "party" and instanceType ~= "raid" then return end

    local timestamp, subevent, hideCaster, sourceGUID, sourceName, sourceFlags, sourceRaidFlags, destGUID, destName, destFlags, destRaidFlags = CombatLogGetCurrentEventInfo()
    
    if subevent == "UNIT_DIED" then
        -- 排除自身
        if destGUID == UnitGUID("player") then return end
        
        -- 必须是玩家
        if not (bit.band(destFlags, COMBATLOG_OBJECT_TYPE_PLAYER) > 0) then return end
        
        -- 获取职责
        local role = UnitGroupRolesAssigned(destName)
        local scope = MessageRadar_settings.combatRoleScope or "BOTH"
        
        local shouldAlert = false
        if scope == "BOTH" then
            if role == "TANK" or role == "HEALER" then
                shouldAlert = true
            end
        elseif scope == "TANK" then
            if role == "TANK" then
                shouldAlert = true
            end
        elseif scope == "HEALER" then
            if role == "HEALER" then
                shouldAlert = true
            end
        end
        
        if shouldAlert then
            ShowDeathAlert(destName, destGUID)
        end
    end
end

local frame = CreateFrame("Frame");
local handlers = {};
local playerName = UnitName("player");

---- { keep spam from entering the notifier channel
local anti_spam = CreateFrame("Frame")
local lasttenseconds = {}
local function lasttenseconds_updater()
    if not lasttenseconds then return end
    if not anti_spam.lastcheck then anti_spam.lastcheck = GetTime() end
    
    -- 使用保存的设置值而不是硬编码的值
    local antiSpamWindow = MessageRadar_settings and MessageRadar_settings.antiSpamWindow or 10
    
    if GetTime() - anti_spam.lastcheck < antiSpamWindow*2 then return end
    for s, t in pairs(lasttenseconds) do
        if GetTime()-t > antiSpamWindow then
            lasttenseconds[s] = nil
        end
    end
    anti_spam.lastcheck = GetTime()
end
anti_spam:SetScript("OnUpdate", lasttenseconds_updater)
---- hk }

---- { For searching efficiency 
local searchcache = {}
searchcache.blocker = {}

local function addToCache(search)
    local t = {}
    t["block"] = {}
    t["match"] = {}
    t.blocker = false
    for k in string.gmatch(search, "-([^&%-]+)") do
        table.insert(t.block, k)
    end
    for k in string.gmatch(search, "&([^&%-]+)") do
        table.insert(t.match, k)
    end

    if string.sub(search, 1, 1) ~= "-" then     
        local head = string.match(search, "^(.-)[&%-]")
        if head then 
            table.insert(t.match, head) 
        end
    end
    if next(t.match)==nil then t.isBlocker = true end
    searchcache[search] = t
end

local function _hfind(msglow, search)
    local fstart, fend
    if string.find(search,"[&%-]") then
        if not searchcache[search] then addToCache(search) end
        local t = searchcache[search]
        if t.isBlocker then return nil, nil end
        for _, k in pairs(t.block) do
            fstart = string.find(msglow, k)
            if fstart then return nil, nil end
        end
        for _, k in pairs(t.match) do
            fstart, fend = string.find(msglow, k)
            if not fstart then return nil, nil end
        end
        return fstart, fend
    end
    return string.find(msglow, search)
end

local function ShouldBlock(msg)
    for _, data in pairs(MessageRadar_data) do
        if data.active then
            for _, search in pairs(data.words) do
                if string.sub(search, 1, 1) == "-" and not string.find(search,"&") then
                    for k in string.gmatch(search, "-([^%-]+)") do
                        if string.find(msg, k) then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false;
end
---- hk }



--- Add new entry to the list
-- @param search The string to search for
function _addon:AddToList(search)
    local ntable = {
        active = true,
        words = {}
    };
    
    for found in string.gmatch(search, "([^,]+)") do
        table.insert(ntable.words, strtrim(found):lower());
    end

    MessageRadar_data[search] = ntable;
    _addon:MainUI_UpdateList();
    -- 添加这一行，确保在添加新关键词后更新插件状态
    _addon:UpdateAddonState();
end

--- Remove entry from list
-- @param search The string to remove
function _addon:RemoveFromList(search)
    MessageRadar_data[search] = nil;
    _addon:MainUI_UpdateList();
end

--- Toggle entry active state
-- @param search The search string to toggle
-- @return the new state
function _addon:ToggleEntry(search)
    if MessageRadar_data[search] ~= nil then
        MessageRadar_data[search].active = not MessageRadar_data[search].active;
        -- 添加这一行，确保在切换关键词状态后更新插件状态
        _addon:UpdateAddonState();
        return MessageRadar_data[search].active;
    end
    return false;
end

--- Clear the whole list
function _addon:ClearList()
    wipe(MessageRadar_data);
    _addon:MainUI_UpdateList();
    -- 添加这一行，确保在清空列表后更新插件状态
    _addon:UpdateAddonState();
end

-- Replace tokens only in the original template. Values are inserted as-is and are not searched again.
local NOTIFY_TEMPLATE_TOKENS = { "{MS}", "{MF}", "{ME}", "{K}", "{S}", "{T}", "{P}" };

local function ApplyNotifyTemplate(template, replacements)
    local parts = {};
    local index = 1;
    local length = string.len(template);
    while index <= length do
        local brace = string.find(template, "{", index, true);
        if not brace then
            table.insert(parts, string.sub(template, index));
            break;
        end

        local token;
        for i = 1, #NOTIFY_TEMPLATE_TOKENS do
            local candidate = NOTIFY_TEMPLATE_TOKENS[i];
            local tokenEnd = brace + string.len(candidate) - 1;
            if tokenEnd <= length and string.sub(template, brace, tokenEnd) == candidate then
                token = candidate;
                break;
            end
        end

        if token then
            if brace > index then
                table.insert(parts, string.sub(template, index, brace - 1));
            end
            local value = replacements[token];
            if value == nil then
                value = "";
            end
            table.insert(parts, value);
            index = brace + string.len(token);
        else
            table.insert(parts, string.sub(template, index, brace));
            index = brace + 1;
        end
    end
    return table.concat(parts);
end

--- Form notification msg from msg format template
-- @param search The found keyword
-- @param source The source of the message
-- @param from The player it is from
-- @param msg The message from chat
-- @param searchstart Start position of found keyword in message
-- @param searchend End position of found keyword in message
-- @param guid The GUID of the player (for class color)
-- @return The finished message string
function _addon:FormNotifyMsg(search, source, from, msg, searchstart, searchend, guid)
    local formed = MessageRadar_settings.outputFormat;
    
    -- Default color
    local fstart, fend = string.find(formed, "<<%x%x%x%x%x%x>>");
    local defaultColor = "|r";
    if fstart ~= nil then
        defaultColor = "|cFF" .. string.sub(formed, fstart+2, fend-2);
        formed = string.gsub(formed, "<<%x%x%x%x%x%x>>", defaultColor);
    end
    formed = string.gsub(formed, "<>", defaultColor);

    -- Colors
    fstart, fend = string.find(formed, "<%x%x%x%x%x%x>");
    while fstart ~= nil do
        formed = string.gsub(formed, string.sub(formed, fstart, fend), "|cFF"..string.sub(formed, fstart+1, fend-1));
        fstart, fend = string.find(formed, "<%x%x%x%x%x%x>");
    end

    -- remove server dash
    local dashLoc = string.find(from, "-");
    if dashLoc ~= nil then
        from = string.sub(from, 1, dashLoc-1);
    end

    -- 应用职业着色
    local playerStr = from
    if guid and GetPlayerInfoByGUID then
        local _, englishClass = GetPlayerInfoByGUID(guid)
        if not (isSecretValue and isSecretValue(englishClass)) and englishClass then
            -- 定义职业颜色表
            local CLASS_COLORS = {
                ["WARRIOR"] = "C79C6E",
                ["PALADIN"] = "F58CBA",
                ["HUNTER"] = "ABD473",
                ["ROGUE"] = "FFF569",
                ["PRIEST"] = "FFFFFF",
                ["SHAMAN"] = "0070DE",
                ["MAGE"] = "69CCF0",
                ["WARLOCK"] = "9482C9",
                ["DRUID"] = "FF7D0A",
            }
            
            -- 尝试使用游戏内置的职业颜色
            local colorStr
            if RAID_CLASS_COLORS and RAID_CLASS_COLORS[englishClass] then
                colorStr = RAID_CLASS_COLORS[englishClass].colorStr
                if colorStr and string.sub(colorStr, 1, 2) == "ff" then
                    colorStr = string.sub(colorStr, 3)
                end
            end
            
            -- 如果游戏内置颜色不可用，使用我们自定义的颜色
            if not colorStr and CLASS_COLORS[englishClass] then
                colorStr = CLASS_COLORS[englishClass]
            end
            
            if colorStr then
                playerStr = "|cff" .. colorStr .. playerStr .. "|r"
            end
        end
    end

    -- 创建一个安全的玩家链接
    local playerLink = string.format("|Hplayer:%s|h%s|h", from, playerStr)
    
    -- 准备所有替换值
    local timeStr = date("%H:%M")
    local msText = ""
    if searchstart > 1 then
        msText = string.sub(msg, 1, searchstart-1)
    end
    
    local mfText = string.sub(msg, searchstart, searchend)
    
    local meText = ""
    if searchend < msg:len() then
        meText = string.sub(msg, searchend+1, msg:len())
    end
    
    return ApplyNotifyTemplate(formed, {
        ["{K}"] = search,
        ["{S}"] = source,
        ["{T}"] = timeStr,
        ["{P}"] = playerLink,
        ["{MS}"] = msText,
        ["{MF}"] = mfText,
        ["{ME}"] = meText
    });
end

--- Output message to set chatframe
-- @param notiMsg The message to post to chat
-- @param frameNum The chat tab to output to
function _addon:PostNotification(notiMsg, frameNum)
    if strtrim(notiMsg):len() == 0 then
        _addon:PrintError(L["ERR_NOTIFY_FORMAT_MISSING"]);
    else
        -- 检查聊天框是否存在
        local chatFrame = _G["ChatFrame"..frameNum];
        if chatFrame then
            chatFrame:AddMessage(notiMsg);
        else
            DEFAULT_CHAT_FRAME:AddMessage(notiMsg);
        end
    end

    -- 播放声音
    self:PlayNotificationSound(MessageRadar_settings.soundId);
    
    -- 闪烁聊天标签
    local chatFrame = _G["ChatFrame"..frameNum];
    if chatFrame then
        FCF_StartAlertFlash(chatFrame);
    else
        FCF_StartAlertFlash(DEFAULT_CHAT_FRAME);
    end
end

-- 修改 SearchMessage 函数，将其作为 _addon 的方法，并恢复复杂搜索功能
function _addon:SearchMessage(msg, from, source, guid)
    if isSecretValue then
        if isSecretValue(msg) or isSecretValue(from) or isSecretValue(source) then
            return
        end
        if isSecretValue(guid) then
            guid = nil
        end
    end

    local msglow = string.lower(msg);
    if ShouldBlock(msglow) then return end
    
    -- 添加反刷屏检查
    local message_hash = from .. ":" .. msglow
    local currentTime = GetTime()
    
    -- 使用保存的设置值而不是直接访问可能尚未初始化的设置
    local antiSpamWindow = MessageRadar_settings and MessageRadar_settings.antiSpamWindow or 10
    
    if lasttenseconds[message_hash] and (currentTime - lasttenseconds[message_hash] < antiSpamWindow) then
        return -- 在设置的时间窗口内，忽略此消息
    end
    lasttenseconds[message_hash] = currentTime
    
    local fstart, fend;
    for _, data in pairs(MessageRadar_data) do
        if data.active then
            for _, search in pairs(data.words) do
                fstart, fend = _hfind(msglow, search);
                if fstart ~= nil then
                    if from == playerName then
                        return;
                    end

                    -- 静默只停提醒。防刷屏记录已经写过，离开后同一条不会马上再响。
                    if self:IsChatSilenced() then
                        return;
                    end
                    
                    local notiMsg = self:FormNotifyMsg(search, source, from, msg, fstart, fend, guid)
                    self:PostNotification(notiMsg, MessageRadar_settings.chatFrame)
                    return;
                end
            end
        end
    end
end

-- 修复 UpdateAddonState 函数结构
function _addon:UpdateAddonState()
    if not MessageRadar_settings then return end
    
    -- 更新小地图按钮图标
    if self.MinimapButtonUpdate then
        self:MinimapButtonUpdate()
    end
    
    -- 如果主界面存在，更新其状态
    if MRUI_MainUI then
        MRUI_MainUI:UpdateAddonState()
    end
    
    if isForever then
        self:UpdateForeverDeathAlerts()
    elseif hasLegacyDeathAlerts then
        if MessageRadar_settings.combatDeathAlert then
            frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        else
            frame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        end
    end
    
    if self.UpdateSilentModeLabel then
        self:UpdateSilentModeLabel()
    end

    -- 聊天监控逻辑由 isActive 独立控制。静默不改这个开关。
    if MessageRadar_settings.isActive then
        -- 检查是否有任何关键词处于激活状态
        local hasActiveKeywords = false
        for _, data in pairs(MessageRadar_data or {}) do
            if data.active then
                hasActiveKeywords = true
                break
            end
        end
        
        -- 根据是否有激活的关键词来注册或取消注册聊天相关事件
        if hasActiveKeywords then
            frame:RegisterEvent("CHAT_MSG_CHANNEL")
            frame:RegisterEvent("CHAT_MSG_SAY")
            frame:RegisterEvent("CHAT_MSG_YELL")
        else
            frame:UnregisterEvent("CHAT_MSG_CHANNEL")
            frame:UnregisterEvent("CHAT_MSG_SAY")
            frame:UnregisterEvent("CHAT_MSG_YELL")
        end
    else
        frame:UnregisterEvent("CHAT_MSG_CHANNEL")
        frame:UnregisterEvent("CHAT_MSG_SAY")
        frame:UnregisterEvent("CHAT_MSG_YELL")
    end
end


function handlers.ADDON_LOADED(addonName)
    if addonName ~= _addonName then 
        return; 
    end
    frame:UnregisterEvent("ADDON_LOADED");
    
    -- 首先调用 SetupSettings 来确保 MessageRadar_settings 被正确初始化
    _addon:SetupSettings();
    
    -- 确保 antiSpamWindow 设置有效
    if MessageRadar_settings.antiSpamWindow == nil or MessageRadar_settings.antiSpamWindow < 0 then
        MessageRadar_settings.antiSpamWindow = 10;
    end
    
    -- 确保 chatFrame 设置有效
    if not MessageRadar_settings.chatFrame then
        MessageRadar_settings.chatFrame = 1;
    end
    
    -- 确保战斗提醒设置有效
    if MessageRadar_settings.combatDeathAlert == nil then
        MessageRadar_settings.combatDeathAlert = false;
    end
    if MessageRadar_settings.combatRoleScope == nil then
        MessageRadar_settings.combatRoleScope = "BOTH";
    end
    if MessageRadar_settings.combatFontSize == nil then
        MessageRadar_settings.combatFontSize = 24;
    end
    
    _addon:MainUI_UpdateList();
    if _addon.RefreshDeathAlertSettings then
        _addon:RefreshDeathAlertSettings();
    end
     _addon:UpdateAddonState();
    if pendingWorldEnter ~= nil then
        local enteredAsLogin = pendingWorldEnter;
        pendingWorldEnter = nil;
        if enteredAsLogin or not silentReady then
            _addon:RefreshSilentMode("load");
        else
            _addon:RefreshSilentMode("zone");
        end
    end

    -- 添加插件加载时的提示逻辑
    if MessageRadar_settings.isActive then
        -- 检查是否有任何关键词处于激活状态
        local hasActiveKeywords = false
        for _, data in pairs(MessageRadar_data or {}) do
            if data.active then
                hasActiveKeywords = true
                break
            end
        end
        
        if hasActiveKeywords then
            print("|cFF00FF00MessageRadar|r: 已启用聊天监控")
        else
            print("|cFF00FF00MessageRadar|r: 没有启用任何关键词监控")
        end
    else
        print("|cFF00FF00MessageRadar|r: 聊天监控已关闭")
    end

    if MessageRadar_notice and MessageRadar_notice.deathAlertMoveShown then
        -- already told this character
    elseif not _addon:HasDeathAlerts() then
        MessageRadar_notice = MessageRadar_notice or {};
        MessageRadar_notice.deathAlertMoveShown = true;
    elseif MessageRadar_settings.firstStart then
        MessageRadar_notice = MessageRadar_notice or {};
        MessageRadar_notice.deathAlertMoveShown = true;
    else
        print(L["UI_DEATH_ALERT_MOVED"]);
        MessageRadar_notice = MessageRadar_notice or {};
        MessageRadar_notice.deathAlertMoveShown = true;
    end

    if MessageRadar_settings.firstStart then
        _addon:MainUI_OpenList();
        print(L["FIRST_START_MSG"]);
        MessageRadar_settings.firstStart = false;
        -- 仅在用户没有自定义格式时设置默认格式
        if MessageRadar_settings.outputFormat == "" then
            MessageRadar_settings.outputFormat = L["CHAT_NOTIFY_FORMAT"];
        end
    end
end

-- 修改事件处理函数，确保它们调用 _addon:SearchMessage
-- 修改事件处理函数，移除调试代码
function handlers.CHAT_MSG_CHANNEL(text, playerName, _, channelName, _, _, _, _, _, _, _, guid)
    _addon:SearchMessage(text, playerName, channelName, guid);
end

function handlers.CHAT_MSG_SAY(text, playerName, _, _, _, _, _, _, _, _, _, guid)
    _addon:SearchMessage(text, playerName, L["VICINITY"], guid);
end

function handlers.CHAT_MSG_YELL(text, playerName, _, _, _, _, _, _, _, _, _, guid)
    _addon:SearchMessage(text, playerName, L["VICINITY"], guid);
end

handlers["COMBAT_LOG_EVENT_UNFILTERED"] = function()
    OnCombatLogEvent();
end

frame:SetScript("OnEvent", function(self, event, ...) 
    if handlers[event] then
        handlers[event](...);
    end
end)

function _addon:IsInSilentInstance()
    local _, instanceType, _, _, maxPlayers = GetInstanceInfo();
    if not instanceType or (isSecretValue and isSecretValue(instanceType)) then
        return false;
    end
    if instanceType == "raid" then
        return true;
    end
    if instanceType ~= "party" or (isSecretValue and isSecretValue(maxPlayers)) then
        return false;
    end
    return maxPlayers == 5;
end

function _addon:IsChatSilenced()
    return MessageRadar_settings
        and MessageRadar_settings.silentMode == true
        and self:IsInSilentInstance();
end

function _addon:UpdateSilentModeLabel()
    if MRUI_MainUI and MRUI_MainUI.UpdateSilentMode then
        MRUI_MainUI:UpdateSilentMode();
    end
end

--- Apply silent mode without writing the master switch.
-- @param reason "load" announces the current state once. Other reasons only announce a real change.
function _addon:RefreshSilentMode(reason)
    if not MessageRadar_settings then return end
    local now = self:IsChatSilenced();
    local was = silentActive;
    local hadState = silentReady;
    silentActive = now;
    silentReady = true;
    self:UpdateSilentModeLabel();

    if not MessageRadar_settings.isActive then
        return;
    end
    if reason == "load" then
        if now and not silentLoadAnnounced then
            print(L["SILENT_MODE_ENTERED"]);
        end
        silentLoadAnnounced = true;
        return;
    end
    if not hadState or now == was then
        return;
    end
    print(L[now and "SILENT_MODE_ENTERED" or "SILENT_MODE_LEFT"]);
end

function handlers.PLAYER_ENTERING_WORLD(isLogin, isReload)
    if not MessageRadar_settings then
        pendingWorldEnter = isLogin or isReload;
        return;
    end
    if isLogin or isReload or not silentReady then
        _addon:RefreshSilentMode("load");
    else
        _addon:RefreshSilentMode("zone");
    end
end

frame:RegisterEvent("ADDON_LOADED");
frame:RegisterEvent("PLAYER_ENTERING_WORLD");


------------------------------------------------
-- Slash command
------------------------------------------------

SLASH_MESSAGERADAR1 = "/mr";
SlashCmdList["MESSAGERADAR"] = function(arg)
    _addon:MainUI_OpenList();
end;


SLASH_MRFRAME1 = "/mrframe";
SlashCmdList["MRFRAME"] = function(arg)
    -- 显示当前聊天框信息
    local currentFrame = MessageRadar_settings.chatFrame;
    local currentName = GetChatWindowInfo(currentFrame);
    
    -- 如果名称为空或无效，使用默认名称
    if not currentName or currentName == "" then
        currentName = "聊天窗口"..currentFrame;
    end
    
    print("|cFF00FF00MessageRadar|r: 当前使用的聊天窗口: " .. currentFrame .. " (" .. currentName .. ")");
    print("可用的聊天窗口:");
    
    local foundFrames = false;
    for i = 1, _addon:GetChatWindowCount() do
        local name, _, _, _, _, _, shown, _, docked = GetChatWindowInfo(i);
        if (shown or docked) then
            foundFrames = true;
            -- 如果名称为空或无效，使用默认名称
            if not name or name == "" then
                name = "聊天窗口"..i;
            end
            
            if i == currentFrame then
                print("  |cFF00FF00" .. i .. ": " .. name .. " (当前选择)|r");
           else
                print("  " .. i .. ": " .. name);
            end
        end
    end
    
    if not foundFrames then
        print("  未检测到任何聊天窗口");
    end
end;

------------------------------------------------
-- Import/Export Logic
------------------------------------------------
function _addon:ExportConfig()
    if not LibStub then
        print("|cFFFF0000MessageRadar Error: LibStub not found!|r")
        return ""
    end

    local LibSerialize = LibStub("LibSerialize", true)
    local LibDeflate = LibStub("LibDeflate", true)
    
    if not LibSerialize or not LibDeflate then
        print("|cFFFF0000MessageRadar Error: Libraries not found (LibSerialize or LibDeflate)|r")
        return ""
    end
    
    local exportTable = {
        settings = MessageRadar_settings,
        data = MessageRadar_data,
        version = 1 -- Internal version for future compatibility
    }
    
    local success, serialized = pcall(LibSerialize.Serialize, LibSerialize, exportTable)
    if not success then
        print("|cFFFF0000MessageRadar Error: Serialization failed: |r" .. tostring(serialized))
        return ""
    end
    
    local compressed = LibDeflate:CompressDeflate(serialized)
    local encoded = LibDeflate:EncodeForPrint(compressed)
    
    return encoded
end

function _addon:ImportConfig(encoded)
    if not LibStub then
        print("|cFFFF0000MessageRadar Error: LibStub not found!|r")
        return false
    end

    local LibSerialize = LibStub("LibSerialize", true)
    local LibDeflate = LibStub("LibDeflate", true)
    
    if not LibSerialize or not LibDeflate then
        print("|cFFFF0000MessageRadar Error: Libraries not found (LibSerialize or LibDeflate)|r")
        return false
    end
    
    if not encoded or encoded == "" then return false end
    
    local decoded = LibDeflate:DecodeForPrint(encoded)
    if not decoded then return false end
    
    local decompressed = LibDeflate:DecompressDeflate(decoded)
    if not decompressed then return false end
    
    local success, importTable = LibSerialize:Deserialize(decompressed)
    if not success or type(importTable) ~= "table" then return false end
    
    -- Basic validation
    if not importTable.settings or not importTable.data then return false end
    
    -- Overwrite settings and data
    _G["MessageRadar_settings"] = importTable.settings
    _G["MessageRadar_data"] = importTable.data
    
    return true
end

-- StaticPopupDialogs
StaticPopupDialogs["MESSAGERADAR_EXPORT"] = {
    text = L["EXPORT_TITLE"] .. "\n\n" .. L["EXPORT_DESC"],
    button1 = CLOSE,
    hasEditBox = true,
    maxLetters = 0,
    OnShow = function(self)
        local editBox = self.editBox or _G[self:GetName().."EditBox"]
        if editBox then
            local encoded = _addon:ExportConfig()
            editBox:SetText(encoded)
            editBox:HighlightText()
            editBox:SetFocus()
        end
    end,
    EditBoxOnEnterPressed = function(self)
        self:GetParent():Hide()
    end,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
};

StaticPopupDialogs["MESSAGERADAR_IMPORT"] = {
    text = L["IMPORT_TITLE"] .. "\n\n" .. L["IMPORT_DESC"],
    button1 = OKAY,
    button2 = CANCEL,
    hasEditBox = true,
    maxLetters = 0,
    OnAccept = function(self)
        local editBox = self.editBox or _G[self:GetName().."EditBox"]
        if not editBox then return end
        local encoded = editBox:GetText()
        if _addon:ImportConfig(encoded) then
            print("|cFF00FF00MessageRadar|r: " .. L["IMPORT_SUCCESS"])
            ReloadUI()
        else
            print("|cFFFF0000MessageRadar|r: " .. L["IMPORT_ERROR"])
        end
    end,
    EditBoxOnEnterPressed = function(self)
        local parent = self:GetParent()
        if StaticPopupDialogs[parent.which].OnAccept then
            StaticPopupDialogs[parent.which].OnAccept(parent)
        end
        parent:Hide()
    end,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
};
