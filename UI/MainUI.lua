local _addonName, _addon = ...;
local L = _addon:GetLocalization();

local LIST_ITEM_HEIGHT = 27;
local MAX_ITEMS = 10;
local MIN_ITEMS = 10;
local HEIGHT_NO_CONTENT = 100;

-- Main frame
local frame = CreateFrame("Frame", "MRUI_MainUI", UIParent, "ButtonFrameTemplate");
local portrait = frame.portrait or frame.PortraitContainer.portrait;
local titleText = frame.TitleText or frame.TitleContainer.TitleText;
frame:SetPoint("CENTER", 0, 0);
frame:SetWidth(400);
frame:SetHeight(370);
frame:SetResizable(false);
frame:SetClampedToScreen(true);
frame:SetMovable(true);
frame:EnableMouse(true);
titleText:SetText(_addonName);
portrait:SetTexture([[Interface\AddOns\MessageRadar\img\logo]]);
frame:Hide();

ButtonFrameTemplate_HideButtonBar(frame);

-- Tab contents containers
frame.ChatTabContent = CreateFrame("Frame", nil, frame.Inset);
frame.ChatTabContent:SetAllPoints();
frame.ChatTabContent:Show();

frame.CombatTabContent = CreateFrame("Frame", "MRUI_CombatTabContent", frame.Inset);
frame.CombatTabContent:SetAllPoints();
frame.CombatTabContent:Hide();

-- Combat Tab Title
frame.CombatTabContent.title = frame.CombatTabContent:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2");
frame.CombatTabContent.title:SetPoint("TOPLEFT", 15, -15);
frame.CombatTabContent.title:SetText(L[_addon:IsForever() and "UI_COMBAT_DEATH_TITLE" or "UI_COMBAT_DEATH_ALERT"]);

local function CreateDeathAlertControls()
    if not _addon:HasDeathAlerts() then
        local status = frame.CombatTabContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
        status:SetPoint("TOPLEFT", 15, -45);
        status:SetText(L["UI_COMBAT_DEATH_UNAVAILABLE"]);
        return;
    end

    local isForever = _addon:IsForever();
    local function MakeDeathAlertCheckbox(name, setting, label, y)
        local checkbox = CreateFrame("CheckButton", name, frame.CombatTabContent, "InterfaceOptionsCheckButtonTemplate");
        checkbox:SetPoint("TOPLEFT", 15, y);
        _G[checkbox:GetName() .. "Text"]:SetText(L[label]);
        checkbox:SetScript("OnClick", function(self)
            MessageRadar_settings[setting] = self:GetChecked();
            _addon:UpdateAddonState();
        end);
        return checkbox;
    end
    frame.CombatTabContent.deathAlertCb = MakeDeathAlertCheckbox("$parentDeathAlertCb", "combatDeathAlert",
        isForever and "UI_COMBAT_DEATH_FIVE_PLAYER" or "UI_ENABLE", -45);
    if isForever then
        local raidCheckbox = MakeDeathAlertCheckbox("$parentRaidDeathAlertCb", "combatRaidDeathAlert",
            "UI_COMBAT_DEATH_RAID", -72);
        frame.CombatTabContent.raidDeathAlertCb = raidCheckbox;
        raidCheckbox:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
            GameTooltip:SetText(L["UI_COMBAT_DEATH_RAID_TT"], 1, 1, 1, 1, true);
            GameTooltip:Show();
        end);
        raidCheckbox:HookScript("OnLeave", function(self)
            if GameTooltip:IsOwned(self) then
                GameTooltip:Hide();
            end
        end);
    end

    -- Role Scope Dropdown
    frame.CombatTabContent.roleLabel = frame.CombatTabContent:CreateFontString(nil, "OVERLAY", "GameFontNormal");
    if isForever then
        frame.CombatTabContent.roleLabel:SetPoint("TOPLEFT", 19, -112);
    else
        frame.CombatTabContent.roleLabel:SetPoint("LEFT", frame.CombatTabContent.deathAlertCb, "RIGHT", 80, 0);
    end
    frame.CombatTabContent.roleLabel:SetText(L["UI_COMBAT_ROLE_SCOPE"]);

    frame.CombatTabContent.roleDropdown = CreateFrame("Frame", "$parentRoleDropdown", frame.CombatTabContent, "UIDropDownMenuTemplate");
    frame.CombatTabContent.roleDropdown:SetPoint("LEFT", frame.CombatTabContent.roleLabel, "RIGHT", -10, -3);
    UIDropDownMenu_SetWidth(frame.CombatTabContent.roleDropdown, 100);

    local roleOptions = {
        { text = L["UI_COMBAT_ROLE_BOTH"], value = "BOTH" },
        { text = L["UI_COMBAT_ROLE_TANK"], value = "TANK" },
        { text = L["UI_COMBAT_ROLE_HEALER"], value = "HEALER" },
    };

    UIDropDownMenu_Initialize(frame.CombatTabContent.roleDropdown, function(self, level, menuList)
        local info = UIDropDownMenu_CreateInfo();
        for _, opt in ipairs(roleOptions) do
            info.text = opt.text;
            info.arg1 = opt.value;
            info.arg2 = opt.text;
            info.func = function(self, arg1, arg2)
                UIDropDownMenu_SetSelectedValue(frame.CombatTabContent.roleDropdown, arg1);
                UIDropDownMenu_SetText(frame.CombatTabContent.roleDropdown, arg2);
                if MessageRadar_settings then
                    MessageRadar_settings.combatRoleScope = arg1;
                end
            end
            info.checked = (UIDropDownMenu_GetSelectedValue(frame.CombatTabContent.roleDropdown) == opt.value);
            UIDropDownMenu_AddButton(info);
        end
    end);
    UIDropDownMenu_SetSelectedValue(frame.CombatTabContent.roleDropdown, "BOTH");
    UIDropDownMenu_SetText(frame.CombatTabContent.roleDropdown, L["UI_COMBAT_ROLE_BOTH"]);

    -- Font Size Slider
    frame.CombatTabContent.fontSlider = CreateFrame("Slider", "$parentFontSlider", frame.CombatTabContent, "OptionsSliderTemplate, BackdropTemplate");
    frame.CombatTabContent.fontSlider:SetPoint("TOPLEFT", 15, isForever and -157 or -100);
    frame.CombatTabContent.fontSlider:SetMinMaxValues(12, 48);
    frame.CombatTabContent.fontSlider:SetValueStep(1);
    frame.CombatTabContent.fontSlider:SetObeyStepOnDrag(true);
    frame.CombatTabContent.fontSlider:SetWidth(180);

    -- 强制显示背景和边框纹理，确保 UI 完整
    frame.CombatTabContent.fontSlider:SetBackdrop({
        bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
        edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
        tile = true, tileSize = 8, edgeSize = 8,
        insets = { left = 3, right = 3, top = 6, bottom = 6 }
    })

    _G[frame.CombatTabContent.fontSlider:GetName() .. "Text"]:SetText(L["UI_FONT_SIZE"]);
    _G[frame.CombatTabContent.fontSlider:GetName() .. "Low"]:SetText("12");
    _G[frame.CombatTabContent.fontSlider:GetName() .. "High"]:SetText("48");

    frame.CombatTabContent.fontValue = frame.CombatTabContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    frame.CombatTabContent.fontValue:SetPoint("TOP", frame.CombatTabContent.fontSlider, "BOTTOM", 0, -2);

    frame.CombatTabContent.fontSlider:SetScript("OnValueChanged", function(self, value)
        local val = math.floor(value);
        frame.CombatTabContent.fontValue:SetText(val);
        if MessageRadar_settings then
            MessageRadar_settings.combatFontSize = val;
        end
    end);
end
CreateDeathAlertControls();

-- Add drag area
frame.dragBar = CreateFrame("Frame", nil, frame);
frame.dragBar:SetPoint("TOPLEFT");
frame.dragBar:SetPoint("BOTTOMRIGHT", frame.CloseButton, "TOPLEFT", 0, -40);
frame.dragBar:SetScript("OnMouseDown", function(self)
    self:GetParent():StartMoving();
end);
frame.dragBar:SetScript("OnMouseUp", function(self)
    self:GetParent():StopMovingOrSizing();
end);

-- Delete button for delete all function
frame.deleteBtn = CreateFrame("Button", nil, frame.ChatTabContent);
frame.deleteBtn:SetSize(18, 18);
frame.deleteBtn:SetPoint("TOPRIGHT", frame.ChatTabContent, "TOPRIGHT", -12, -8);
frame.deleteBtn:SetNormalTexture([[Interface\AddOns\MessageRadar\img\trash]]);
frame.deleteBtn:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\trash]]);

-- Add button for switching to add content
frame.addBtn = CreateFrame("Button", nil, frame.ChatTabContent);
frame.addBtn:SetSize(15, 15);
frame.addBtn:SetPoint("RIGHT", frame.deleteBtn, "LEFT", -15, 0);
frame.addBtn:SetNormalTexture([[Interface\AddOns\MessageRadar\img\iplus]]);
frame.addBtn:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\iplus]]);

-- Add button for toggling addon on/off
frame.toggleBtn = CreateFrame("Button", nil, frame.ChatTabContent);
frame.toggleBtn:SetSize(15, 15);
frame.toggleBtn:SetPoint("RIGHT", frame.addBtn, "LEFT", -15, 0);
frame.toggleBtn:SetNormalTexture([[Interface\AddOns\MessageRadar\img\on]]);
frame.toggleBtn:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\on]]);

-- Import button
frame.importBtn = CreateFrame("Button", nil, frame.ChatTabContent, "UIPanelButtonTemplate");
frame.importBtn:SetSize(45, 20);
frame.importBtn:SetPoint("TOPLEFT", frame.ChatTabContent, "TOPLEFT", 10, -8);
frame.importBtn:SetText(L["UI_IMPORT_SHORT"] or "导入");
if frame.importBtn.Text then
    frame.importBtn.Text:SetFont(frame.importBtn.Text:GetFont(), 10);
end

-- Export button
frame.exportBtn = CreateFrame("Button", nil, frame.ChatTabContent, "UIPanelButtonTemplate");
frame.exportBtn:SetSize(45, 20);
frame.exportBtn:SetPoint("LEFT", frame.importBtn, "RIGHT", 6, 0);
frame.exportBtn:SetText(L["UI_EXPORT_SHORT"] or "导出");
if frame.exportBtn.Text then
    frame.exportBtn.Text:SetFont(frame.exportBtn.Text:GetFont(), 10);
end

-- Settings button
frame.settingsBtn = CreateFrame("Button", nil, frame);
frame.settingsBtn:SetSize(18, 18);
frame.settingsBtn:SetPoint("TOPLEFT", 70, -35);
frame.settingsBtn:SetNormalTexture([[interface/scenarios/scenarioicon-interact.blp]]);
frame.settingsBtn:SetHighlightTexture([[interface/scenarios/scenarioicon-interact.blp]]);


-- Content frames
----------------------------------------------------------------------------------------------------------------

-- Scrollframe for the list
frame.scrollFrame = CreateFrame("ScrollFrame", nil, frame.ChatTabContent, "FauxScrollFrameTemplate");
frame.scrollFrame:SetPoint("TOPLEFT", 3, -32);
frame.scrollFrame:SetPoint("BOTTOMRIGHT", -3, 3);
frame.scrollFrame.ScrollBar:ClearAllPoints();
frame.scrollFrame.ScrollBar:SetPoint("TOPRIGHT", -1, -18);
frame.scrollFrame.ScrollBar:SetPoint("BOTTOMRIGHT", -1, 16);

frame.scrollFrame.ScrollBarTop = frame.scrollFrame:CreateTexture(nil, "BACKGROUND");
frame.scrollFrame.ScrollBarTop:SetPoint("TOPRIGHT", 6, 2);
frame.scrollFrame.ScrollBarTop:SetTexture ([[Interface\PaperDollInfoFrame\UI-Character-ScrollBar]]);
frame.scrollFrame.ScrollBarTop:SetSize(31, 256);
frame.scrollFrame.ScrollBarTop:SetTexCoord(0, 0.484375, 0, 1);

frame.scrollFrame.ScrollBarBottom = frame.scrollFrame:CreateTexture(nil, "BACKGROUND");
frame.scrollFrame.ScrollBarBottom:SetPoint("BOTTOMRIGHT", 6, -2);
frame.scrollFrame.ScrollBarBottom:SetTexture ([[Interface\PaperDollInfoFrame\UI-Character-ScrollBar]]);
frame.scrollFrame.ScrollBarBottom:SetSize(31, 106);
frame.scrollFrame.ScrollBarBottom:SetTexCoord(0.515625, 1, 0, 0.4140625);

frame.scrollFrame.ScrollBarMiddle = frame.scrollFrame:CreateTexture(nil, "BACKGROUND");
frame.scrollFrame.ScrollBarMiddle:SetPoint("BOTTOM", frame.scrollFrame.ScrollBarBottom, "TOP", 0, 0);
frame.scrollFrame.ScrollBarMiddle:SetPoint("TOP", frame.scrollFrame.ScrollBarTop, "BOTTOM", 0, 0);
frame.scrollFrame.ScrollBarMiddle:SetTexture ([[Interface\PaperDollInfoFrame\UI-Character-ScrollBar]]);
frame.scrollFrame.ScrollBarMiddle:SetSize(31, 60);
frame.scrollFrame.ScrollBarMiddle:SetTexCoord(0, 0.484375, 0.75, 1);

frame.scrollFrame:SetClipsChildren(true);

--- Make a basic content frame
-- @param name The object name
-- @param title The title to show
local function MakeSubFrame(title)
    local sframe = CreateFrame("Frame", nil, frame.ChatTabContent);
    sframe:SetPoint("TOPLEFT", 0, 0);
    sframe:SetPoint("BOTTOMRIGHT", 0, 0);
    sframe:Hide();
    sframe.title = sframe:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2");
    sframe.title:SetPoint("TOPLEFT", 20, -15);
    sframe.title:SetPoint("TOPRIGHT", -20, -15);
    sframe.title:SetText(title);
    return sframe;
end

--- Make an editbox
-- @param parent The parent frame
-- @param maxLen Maxmimum input length
-- @param height (optional)
-- @param isMultiline (optional)
local function MakeEditBox(parent, maxLen, height, isMultiline)
    local edit = CreateFrame("EditBox", nil, parent, "BackdropTemplate");
    edit:SetMaxLetters(maxLen);
    edit:SetAutoFocus(false);
    if height then
        edit:SetHeight(height);
    end
    ---START CHANGES
    edit:SetFont("Fonts\\FRIZQT__.TTF", 11, "");
    --edit:SetFont("Fonts\\FRIZQT__.TTF", 11);
    ---END CHANGES
    edit:SetJustifyH("LEFT");
    edit:SetJustifyV("MIDDLE");
    edit:SetTextInsets(7,7,7,7);
    edit:SetBackdrop({
        bgFile = [[Interface\Buttons\WHITE8x8]],
        edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
        edgeSize = 14,
        insets = {left = 3, right = 3, top = 3, bottom = 3},
    });
    edit:SetBackdropColor(0, 0, 0);
    edit:SetBackdropBorderColor(0.3, 0.3, 0.3);
    if isMultiline then
        edit:SetSpacing(3);
        edit:SetMultiLine(true);
    end
    edit:SetScript("OnEnterPressed", function(self) self:ClearFocus(); end);
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus(); end);
    edit:SetScript("OnEditFocusLost", function(self) EditBox_ClearHighlight(self); end);

    return edit;
end

-- Subframe with add form
do
    local addFrame = MakeSubFrame(L["UI_ADDFORM_TITLE"]);
    addFrame.searchLabel = addFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal");
    addFrame.searchLabel:SetPoint("TOPLEFT", addFrame.title, "BOTTOMLEFT", 0, -16);
    addFrame.searchLabel:SetPoint("TOPRIGHT", addFrame.title, "BOTTOMRIGHT", 0, -16);
    addFrame.searchLabel:SetText(L["UI_ADDFORM_NAME"]);
    addFrame.searchLabel:SetJustifyH("LEFT");
    addFrame.searchEdit = MakeEditBox(addFrame, 40, 27, false);
    addFrame.searchEdit:SetPoint("TOPLEFT", addFrame.searchLabel, "BOTTOMLEFT", 0, -4);
    addFrame.searchEdit:SetPoint("TOPRIGHT", addFrame.searchLabel, "BOTTOMRIGHT", 0, -4);
    
    -- 获取当前游戏使用的字体，或使用支持中文的默认字体
    local fontFamily, fontSize, fontFlags = ChatFontNormal:GetFont()
    if fontFamily then
        addFrame.searchEdit:SetFont(fontFamily, 12, "")
    else
        -- 如果无法获取当前字体，使用游戏内置的支持中文的字体
        addFrame.searchEdit:SetFont("Fonts\\ARHeiGB.ttf", 12, "")
    end
    
    addFrame.okbutton = CreateFrame("Button", nil, addFrame, "UIPanelButtonTemplate");
    addFrame.okbutton:SetText(L["UI_ADDFORM_ADD_BUTTON"]);
    addFrame.okbutton:SetPoint("TOPLEFT", addFrame.searchEdit, "BOTTOMLEFT", 0, -10);
    addFrame.okbutton:SetWidth(125);
    addFrame.backbutton = CreateFrame("Button", nil, addFrame, "UIPanelButtonTemplate");
    addFrame.backbutton:SetText(L["UI_BACK"]);
    addFrame.backbutton:SetPoint("TOPRIGHT", addFrame.searchEdit, "BOTTOMRIGHT", 0, -10);
    addFrame.backbutton:SetWidth(75);
    frame.addFrame = addFrame;
end

-- 添加编辑表单界面
do
    local editFrame = MakeSubFrame(L["UI_EDITFORM_TITLE"]);
    editFrame.searchLabel = editFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal");
    editFrame.searchLabel:SetPoint("TOPLEFT", editFrame.title, "BOTTOMLEFT", 0, -16);
    editFrame.searchLabel:SetPoint("TOPRIGHT", editFrame.title, "BOTTOMRIGHT", 0, -16);
    editFrame.searchLabel:SetText(L["UI_ADDFORM_NAME"]);
    editFrame.searchLabel:SetJustifyH("LEFT");
    
    editFrame.searchEdit = MakeEditBox(editFrame, 40, 27, false);
    editFrame.searchEdit:SetPoint("TOPLEFT", editFrame.searchLabel, "BOTTOMLEFT", 0, -4);
    editFrame.searchEdit:SetPoint("TOPRIGHT", editFrame.searchLabel, "BOTTOMRIGHT", 0, -4);
    
    -- 获取当前游戏使用的字体，或使用支持中文的默认字体
    local fontFamily, fontSize, fontFlags = ChatFontNormal:GetFont()
    if fontFamily then
        editFrame.searchEdit:SetFont(fontFamily, 12, "")
    else
        -- 如果无法获取当前字体，使用游戏内置的支持中文的字体
        editFrame.searchEdit:SetFont("Fonts\\ARHeiGB.ttf", 12, "")
    end
    
    editFrame.okbutton = CreateFrame("Button", nil, editFrame, "UIPanelButtonTemplate");
    editFrame.okbutton:SetText(L["UI_EDITFORM_CONFIRM_BUTTON"]);
    editFrame.okbutton:SetPoint("TOPLEFT", editFrame.searchEdit, "BOTTOMLEFT", 0, -10);
    editFrame.okbutton:SetWidth(125);
    
    editFrame.backbutton = CreateFrame("Button", nil, editFrame, "UIPanelButtonTemplate");
    editFrame.backbutton:SetText(L["UI_BACK"]);
    editFrame.backbutton:SetPoint("TOPRIGHT", editFrame.searchEdit, "BOTTOMRIGHT", 0, -10);
    editFrame.backbutton:SetWidth(75);
    
    frame.editFrame = editFrame;
end

-- Subframe with delete all form
do
    local deleteAllFrame = MakeSubFrame(L["UI_RMALL_TITLE"]);
    deleteAllFrame.desc = deleteAllFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal");
    deleteAllFrame.desc:SetPoint("TOPLEFT", deleteAllFrame.title, "BOTTOMLEFT", 0, -16);
    deleteAllFrame.desc:SetPoint("TOPRIGHT", deleteAllFrame.title, "BOTTOMRIGHT", 0, -16);
    deleteAllFrame.desc:SetText(L["UI_RMALL_DESC"]);
    deleteAllFrame.desc:SetJustifyH("LEFT");
    deleteAllFrame.desc:SetJustifyV("MIDDLE");
    deleteAllFrame.okbutton = CreateFrame("Button", nil, deleteAllFrame, "UIPanelButtonTemplate");
    deleteAllFrame.okbutton:SetText(L["UI_RMALL_REMOVE"]);
    deleteAllFrame.okbutton:SetPoint("TOPLEFT", deleteAllFrame.desc, "BOTTOMLEFT", 0, -10);
    deleteAllFrame.okbutton:SetWidth(125);
    deleteAllFrame.backbutton = CreateFrame("Button", nil, deleteAllFrame, "UIPanelButtonTemplate");
    deleteAllFrame.backbutton:SetText(L["UI_CANCEL"]);
    deleteAllFrame.backbutton:SetPoint("TOPRIGHT", deleteAllFrame.desc, "BOTTOMRIGHT", 0, -10);
    deleteAllFrame.backbutton:SetWidth(75);
    frame.deleteAllFrame = deleteAllFrame;
end

----------------------------------------------------------------------------------------------------------------
-- List items for scroll frame
----------------------------------------------------------------------------------------------------------------

frame.scrollFrame.items = {};

--- Toggle the list item on/off
local function ToggleItem(self)
    local keyword = self:GetParent().searchString:GetText()
    local isActive = _addon:ToggleEntry(keyword)
    
    if isActive then
        self:SetNormalTexture([[Interface\AddOns\MessageRadar\img\on]]);
        self:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\on]]);
        self:GetParent():SetBackdropColor(0.2,0.2,0.2,0.8);
        self:GetParent().searchString:SetTextColor(1, 1, 1, 1);
    else
        self:SetNormalTexture([[Interface\AddOns\MessageRadar\img\off]]);
        self:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\off]]);
        self:GetParent():SetBackdropColor(0.2,0.2,0.2,0.4);
        self:GetParent().searchString:SetTextColor(0.5, 0.5, 0.5, 1);
        
        -- 只在关闭最后一个关键词时显示提示
        if MessageRadar_settings.isActive then
            -- 检查是否还有其他激活的关键词
            local hasActiveKeywords = false
            for _, data in pairs(MessageRadar_data or {}) do
                if data.active then
                    hasActiveKeywords = true
                    break
                end
            end
            
            if not hasActiveKeywords then
                print("|cFF00FF00MessageRadar|r: 没有启用任何关键词监控")
            end
        end
    end
    
    -- 更新插件状态（注册/取消注册事件等）
    _addon:UpdateAddonState()
end

--- Remove the list item
local function RemoveItem(self)
    _addon:RemoveFromList(self:GetParent().searchString:GetText());
end

for i = 1, MAX_ITEMS, 1 do	
    local item = CreateFrame("Frame", nil, frame.scrollFrame, "BackdropTemplate");
    
	item:SetHeight(LIST_ITEM_HEIGHT);
    item:SetPoint("TOPLEFT", 0, -LIST_ITEM_HEIGHT * (i-1));
    item:SetPoint("TOPRIGHT", -23, -LIST_ITEM_HEIGHT * (i-1));
    item:SetBackdrop({bgFile = [[Interface\AddOns\MessageRadar\img\bar]]});
    item:SetBackdropColor(0.2,0.2,0.2,0.8);
	
	item.searchString = item:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
    item.searchString:SetPoint("LEFT", 10, 0);
    item.searchString:SetPoint("RIGHT", -70, 0);
    item.searchString:SetHeight(10);
    item.searchString:SetJustifyH("LEFT");
    
	item.delb = CreateFrame("Button", nil, item);
	item.delb:SetWidth(12);
	item.delb:SetHeight(12);
	item.delb:SetPoint("RIGHT", item, "RIGHT", -10, 0);
	item.delb:SetNormalTexture([[Interface\AddOns\MessageRadar\img\iclose]]);
	item.delb:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\iclose]]);
    item.delb:SetScript("OnClick", RemoveItem);

    item.disb = CreateFrame("Button", nil, item);
	item.disb:SetWidth(12);
	item.disb:SetHeight(12);
	item.disb:SetPoint("RIGHT", item.delb, "LEFT", -17, 0);
	item.disb:SetNormalTexture([[Interface\AddOns\MessageRadar\img\on]]);
	item.disb:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\on]]);
    item.disb:SetScript("OnClick", ToggleItem);
	
    -- 在创建列表项的地方添加编辑按钮
item.edit = CreateFrame("Button", nil, item)
item.edit:SetWidth(15);
item.edit:SetHeight(15);
item.edit:SetPoint("RIGHT", item.disb, "LEFT", -10, 0)
item.edit:SetNormalTexture([[Interface\AddOns\MessageRadar\img\pencil.tga]])
item.edit:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\pencil.tga]])
item.edit:SetScript("OnClick", function(self)
    local currentItem = self:GetParent()
    local currentText = currentItem.searchString:GetText()
    frame.editFrame.oldText = currentText -- 保存旧文本
    frame.editFrame.searchEdit:SetText(currentText)
    frame:ShowContent("EDIT")
end)

	frame.scrollFrame.items[i] = item;
end


----------------------------------------------------------------------------------------------------------------
-- Frame functions
----------------------------------------------------------------------------------------------------------------

--- Switch displayed content
-- @param name Which frame to show, "LIST", "ADD", "RM" , "RMALL", "RMOTHER", defaults to "LIST"
function frame:ShowContent(name)
    if name == "ADD" then
        self.deleteAllFrame:Hide();
        self.scrollFrame:Hide();
        self.addFrame:Show();
        self.editFrame:Hide();
        self.deleteBtn:Hide();
        self.addBtn:Hide();
        self.toggleBtn:Hide();
        self.importBtn:Hide();
        self.exportBtn:Hide();
        return;
    end

    if name == "RM" then
        self.addFrame:Hide();
        self.scrollFrame:Hide();
        self.deleteAllFrame:Show();
        self.editFrame:Hide();
        self.deleteBtn:Hide();
        self.addBtn:Hide();
        self.toggleBtn:Hide();
        self.importBtn:Hide();
        self.exportBtn:Hide();
        return;
    end

    if name == "EDIT" then
        self.addFrame:Hide();
        self.scrollFrame:Hide();
        self.deleteAllFrame:Hide();
        self.editFrame:Show();
        self.deleteBtn:Hide();
        self.addBtn:Hide();
        self.toggleBtn:Hide();
        self.importBtn:Hide();
        self.exportBtn:Hide();
        return;
    end
    
    self.deleteAllFrame:Hide();
    self.addFrame:Hide();
    self.scrollFrame:Show();
    self.editFrame:Hide();
    self.deleteBtn:Show();
    self.addBtn:Show();
    self.toggleBtn:Show();
    self.importBtn:Show();
    self.exportBtn:Show();
end

--- Update to current addon state
-- 修改这个函数，确保它绑定到全局变量 MRUI_MainUI
function frame:UpdateAddonState()
    if MessageRadar_settings.isActive then
        self.toggleBtn:SetNormalTexture([[Interface\AddOns\MessageRadar\img\on]]);
        self.toggleBtn:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\on]]);
        portrait:SetTexture([[Interface\AddOns\MessageRadar\img\logo]]);
        titleText:SetTextColor(1, 0.82, 0, 1);
    else
        self.toggleBtn:SetNormalTexture([[Interface\AddOns\MessageRadar\img\off]]);
        self.toggleBtn:SetHighlightTexture([[Interface\AddOns\MessageRadar\img\off]]);
        portrait:SetTexture([[Interface\AddOns\MessageRadar\img\logoo]]);
        titleText:SetTextColor(1, 0, 0, 1);
    end
end

-- 添加这一行，确保 MRUI_MainUI 也有 UpdateAddonState 方法
MRUI_MainUI.UpdateAddonState = frame.UpdateAddonState;

-- 修改编辑表单的确认按钮处理函数
frame.editFrame.okbutton:SetScript("OnClick", function()
    local oldText = frame.editFrame.oldText
    local newText = frame.editFrame.searchEdit:GetText()
    if oldText and oldText ~= newText then
        _addon:RemoveFromList(oldText)
        _addon:AddToList(newText)
    end
    frame:ShowContent("LIST")
end)

frame.editFrame.backbutton:SetScript("OnClick", function()
    frame:ShowContent("LIST")
end)

----------------------------------------------------------------------------------------------------------------
-- Tabs
----------------------------------------------------------------------------------------------------------------

-- Tab switching function
function frame:SelectTab(tabID)
    PanelTemplates_SetTab(self, tabID);
    
    if tabID == 1 then
        self.ChatTabContent:Show();
        self.CombatTabContent:Hide();
    elseif tabID == 2 then
        self.ChatTabContent:Hide();
        self.CombatTabContent:Show();
    end
    
    PanelTemplates_UpdateTabs(self);
end

-- Create Tabs
local isForever = _addon:IsForever();
local tabTemplate = isForever and "PanelTabButtonTemplate" or "CharacterFrameTabButtonTemplate";
frame.numTabs = 2;
for i = 1, frame.numTabs do
    local tab = CreateFrame("Button", "$parentTab"..i, frame, tabTemplate);
    tab:SetID(i);
    tab:SetText(i == 1 and L["UI_TAB_CHAT"] or L["UI_TAB_COMBAT"]);
    if isForever then
        PanelTemplates_TabResize(tab, 0);
    end
    tab:SetScript("OnClick", function(self)
        frame:SelectTab(self:GetID());
    end);
    
    if i == 1 then
        tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 15, 2);
    elseif not isForever then
        tab:SetPoint("LEFT", _G[frame:GetName().."Tab"..(i-1)], "RIGHT", -16, 0);
    end
end

PanelTemplates_SetNumTabs(frame, frame.numTabs);
frame:SelectTab(1);

-- Update Combat Tab UI from DB
function frame:UpdateCombatUI()
    if MessageRadar_settings and self.CombatTabContent.deathAlertCb then
        self.CombatTabContent.deathAlertCb:SetChecked(MessageRadar_settings.combatDeathAlert);
        if self.CombatTabContent.raidDeathAlertCb then
            self.CombatTabContent.raidDeathAlertCb:SetChecked(MessageRadar_settings.combatRaidDeathAlert);
        end
        UIDropDownMenu_SetSelectedValue(self.CombatTabContent.roleDropdown, MessageRadar_settings.combatRoleScope or "BOTH");
        UIDropDownMenu_SetText(self.CombatTabContent.roleDropdown, 
            (MessageRadar_settings.combatRoleScope == "TANK" and L["UI_COMBAT_ROLE_TANK"]) or 
            (MessageRadar_settings.combatRoleScope == "HEALER" and L["UI_COMBAT_ROLE_HEALER"]) or 
            L["UI_COMBAT_ROLE_BOTH"]);
        
        local fontSize = MessageRadar_settings.combatFontSize or 24;
        self.CombatTabContent.fontSlider:SetValue(fontSize);
        self.CombatTabContent.fontValue:SetText(fontSize);
    end
end
