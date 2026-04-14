local frame = CreateFrame("Button", "DelItem")
frame:SetScript("OnClick", function()
    DeleteCursorItem()
    ClearCursor()
end)

-- Глобальная таблица для хранения настроек
PurgeBagsDB = PurgeBagsDB or {
    itemsToPurge = {},
    enabled = true
}

-- Функция инициализации
function PurgeBags_OnLoad(frame)
    SLASH_PURGEBAGS1 = "/purgebags"
    SLASH_PURGEBAGS2 = "/pb"
    SlashCmdList["PURGEBAGS"] = PurgeBags_CommandHandler

    PurgeBags_Print("PurgeBags loaded! Type /pb for help.")
end

-- Обработчик команд
function PurgeBags_CommandHandler(msg)
    local cmd, args = strsplit(" ", msg, 2)
    cmd = cmd and cmd:lower()

    if not cmd then
        PurgeBags_ShowHelp()
        return
    end

    if cmd == "add" then
        if args then
            PurgeBags_ProcessItemLink(args)
        else
            PurgeBags_Print("Usage: /pb add <item name>")
        end
    elseif cmd == "rem" then
        if args then
            PurgeBags_RemoveFromList(args)
        else
            PurgeBags_Print("Usage: /pb rem <item name>")
        end
    elseif cmd == "list" then
        PurgeBags_Print("Items in purge list:")
        for i, item in ipairs(PurgeBagsDB.itemsToPurge) do
            PurgeBags_Print(i .. ". " .. item)
        end
    elseif cmd == "toggle" then
        PurgeBagsDB.enabled = not PurgeBagsDB.enabled
        PurgeBags_Print("PurgeBags is now " .. (PurgeBagsDB.enabled and "ENABLED" or "DISABLED"))
    elseif cmd == "purge" then
        PurgeBags_ScanAndPurge()
    else
        PurgeBags_ShowHelp()
    end
end

-- Показать справку
function PurgeBags_ShowHelp()
    PurgeBags_Print("PurgeBags Commands:")
    PurgeBags_Print("/pb add <link> - Add item to purge list")
    PurgeBags_Print("/pb rem <index> - Remove item from list")
    PurgeBags_Print("/pb list - Show current list")
    PurgeBags_Print("/pb toggle - Enable/disable addon")
    PurgeBags_Print("/pb purge - Scan and purge items now")
end

-- Функция для вывода сообщений в чат
function PurgeBags_Print(message)
    -- DEFAULT_CHAT_FRAME — стандартный чат в WoW
    -- AddMessage — метод для добавления сообщения
    -- "|cffff7f3fPurgeBags:|r" — цветной префикс:
    --   |cffff7f3f — код цвета (розово‑фиолетовый)
    --   PurgeBags: — текст префикса
    --   |r — сброс цвета к стандартному
    DEFAULT_CHAT_FRAME:AddMessage("|cffff7f3fPurgeBags:|r " .. message)
end

-- Обработка ItemLink
function PurgeBags_ProcessItemLink(iLink)
    -- Получаем информацию о предмете
    local itemName = GetItemInfo(iLink)

    if not itemName then
        PurgeBags_Print("Item information not available yet. Please try again.")
        return
    end

    -- Добавляем предмет в список на удаление
    tinsert(PurgeBagsDB.itemsToPurge, itemName)
    PurgeBags_Print("Added '" .. itemName .. "' to purge list.")
end

-- Удалить предмет из списка
function PurgeBags_RemoveFromList(itemIndex)
    local idx = tonumber(itemIndex)

    if (not idx) then
        PurgeBags_Print("Invalid number " .. itemIndex)
    end

    if (idx > #PurgeBagsDB.itemsToPurge) then
        PurgeBags_Print("Invalid item index " .. idx)
    end

    PurgeBags_Print("Removed '" .. PurgeBagsDB.itemsToPurge[idx] .. "' from purge list.")
    table.remove(PurgeBagsDB.itemsToPurge, idx)
end

function PurgeBags_FindNext()
    for bag = 0, 4 do
        local numSlots = C_Container.GetContainerNumSlots(bag)

        if numSlots > 0 then
            for slot = 1, numSlots do
                local itemLink = C_Container.GetContainerItemLink(bag, slot)

                if itemLink then
                    local itemName = GetItemInfo(itemLink)

                    if itemName then
                        for _, purgeItem in ipairs(PurgeBagsDB.itemsToPurge) do
                            if itemName:lower() == purgeItem:lower() then
                                return bag, slot
                            end
                        end
                    end
                end
            end
        end
    end

end

function PurgeBags_ScanAndPurge()
    if not PurgeBagsDB.enabled then
        PurgeBags_Print("PurgeBags is disabled. Use /pb toggle to enable.")
        return
    end

    local actionButton = _G["DelItem"]

    local bag, slot = PurgeBags_FindNext()
    if (bag and slot) then
        C_Container.PickupContainerItem(bag, slot)

        actionButton:Click()
    end
end
