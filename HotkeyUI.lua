--[[
    Nama Script: Hotkey UI Manager
    Versi: 4.3 (Added F2 key toggle)
    Author: kotkaaja
    Github: https://github.com/kotkaaja
    Deskripsi: Versi yang kompatibel dengan Moonloader v.026.5 ke atas.
    Syarat: Moonloader v.026 dengan library ImGui dan JSON.
    Perintah: /keyset atau F2
]]

local imgui = require 'imgui'
local samp = require 'lib.samp.events'
local json = require 'json'
local encoding = require 'encoding'

-- Set encoding
encoding.default = 'CP1251'
u8 = encoding.UTF8

-- Lokasi file konfigurasi 
local scriptPath = thisScript().directory
local configFile = scriptPath .. '\\HotkeyUI_Data.json'

-- Data utama
local hotkeyData = {}
local uiVisible = imgui.ImBool(false)
local active_tab = 1

-- Konfigurasi tombol
local VK_MENU = 0x12 -- Tombol ALT
local VK_F2 = 0x71   -- Tombol F2
local hotkeyDelay = 500
local lastHotkeyTime = 0

-- Tabel mapping untuk UI dan logika
local keyGroups = {
    Angka = {
        ['1'] = 0x31, ['2'] = 0x32, ['3'] = 0x33, ['4'] = 0x34, ['5'] = 0x35,
        ['6'] = 0x36, ['7'] = 0x37, ['8'] = 0x38, ['9'] = 0x39, ['0'] = 0x30
    },
    Numpad = {
        ['NUM0'] = 0x60, ['NUM1'] = 0x61, ['NUM2'] = 0x62, ['NUM3'] = 0x63, ['NUM4'] = 0x64,
        ['NUM5'] = 0x65, ['NUM6'] = 0x66, ['NUM7'] = 0x67, ['NUM8'] = 0x68, ['NUM9'] = 0x69
    },
    Huruf = {
        ['A'] = 0x41, ['B'] = 0x42, ['C'] = 0x43, ['D'] = 0x44, ['E'] = 0x45, ['F'] = 0x46,
        ['G'] = 0x47, ['H'] = 0x48, ['I'] = 0x49, ['J'] = 0x4A, ['K'] = 0x4B, ['L'] = 0x4C,
        ['M'] = 0x4D, ['N'] = 0x4E, ['O'] = 0x4F, ['P'] = 0x50, ['Q'] = 0x51, ['R'] = 0x52,
        ['S'] = 0x53, ['T'] = 0x54, ['U'] = 0x55, ['V'] = 0x56, ['W'] = 0x57, ['X'] = 0x58,
        ['Y'] = 0x59, ['Z'] = 0x5A
    }
}

local keyOrder = {
    Angka = {'1', '2', '3', '4', '5', '6', '7', '8', '9', '0'},
    Numpad = {'NUM0', 'NUM1', 'NUM2', 'NUM3', 'NUM4', 'NUM5', 'NUM6', 'NUM7', 'NUM8', 'NUM9'},
    Huruf = {
        'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 
        'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'
    }
}

local groupOrder = {"Angka", "Numpad", "Huruf"}

-- Buffer untuk input teks di UI
local inputBuffers = {}

-- Fungsi untuk menyimpan data
function saveData()
    hotkeyData = {}
    for groupName, group in pairs(keyGroups) do
        for keyName, vkey in pairs(group) do
            if inputBuffers[vkey] then
                local text = inputBuffers[vkey].v
                text = string.gsub(text, "^%s*(.-)%s*$", "%1")
                if text and #text > 0 then
                    hotkeyData[tostring(vkey)] = text
                end
            end
        end
    end
    local file = io.open(configFile, 'w')
    if file then
        file:write(json.encode(hotkeyData))
        file:close()
        sampAddChatMessage("{32CD32}[HotkeyUI]: Pengaturan berhasil disimpan!", -1)
    else
        sampAddChatMessage("{FF0000}[HotkeyUI]: Gagal menyimpan pengaturan!", -1)
    end
end

-- Fungsi untuk memuat data dan mempersiapkan buffer
function loadData()
    hotkeyData = {}
    if doesFileExist(configFile) then
        local file = io.open(configFile, 'r')
        if file then
            local rawData = file:read("*a")
            file:close()
            if rawData then
                local success, decoded = pcall(json.decode, rawData)
                if success and type(decoded) == 'table' then
                    hotkeyData = decoded
                end
            end
        end
    end
    inputBuffers = {}
    for groupName, group in pairs(keyGroups) do
        for keyName, vkey in pairs(group) do
            local savedText = hotkeyData[tostring(vkey)] or ""
            inputBuffers[vkey] = imgui.ImBuffer(u8:encode(savedText, 'CP1251'), 256)
        end
    end
end

-- Fungsi untuk menangani hotkey
function handleHotkeys()
    if sampIsChatInputActive() or sampIsDialogActive() then
        return
    end
    if isKeyDown(VK_MENU) then
        for groupName, group in pairs(keyGroups) do
            for keyName, vkey in pairs(group) do
                if isKeyJustPressed(vkey) then
                    local savedText = hotkeyData[tostring(vkey)]
                    if savedText and #savedText > 0 then
                        local currentTime = os.clock() * 1000
                        if currentTime > lastHotkeyTime + hotkeyDelay then
                            sampSendChat(savedText)
                            lastHotkeyTime = currentTime
                        end
                    end
                end
            end
        end
    end
end

-- Fungsi utama
function main()
    while not isSampAvailable() do wait(100) end
    loadData()
    sampAddChatMessage("{32CD32}[HotkeyUI]:{FFFFFF} Script dimuat by {87CEEB}kotkaaja{FFFFFF}. Ketik {87CEEB}/keyset{FFFFFF} atau tekan {87CEEB}F2{FFFFFF} untuk setting.", -1)
    sampAddChatMessage("{87CEEB}[HotkeyUI]:{FFFFFF} Gunakan ALT + Tombol untuk kirim pesan.", -1)
    sampRegisterChatCommand("keyset", function()
        uiVisible.v = not uiVisible.v
    end)
    while true do
        wait(0)
        
        -- Cek tombol F2 untuk toggle UI
        if isKeyJustPressed(VK_F2) and not sampIsChatInputActive() and not sampIsDialogActive() then
            uiVisible.v = not uiVisible.v
        end

        imgui.Process = uiVisible.v
        handleHotkeys()
    end
end

-- Fungsi yang menggambar UI
function imgui.OnDrawFrame()
    if uiVisible.v then
        local sw, sh = getScreenResolution()
        imgui.SetNextWindowSize(imgui.ImVec2(500, 400), imgui.Cond.FirstUseEver)
        imgui.SetNextWindowPos(imgui.ImVec2(sw / 2, sh / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        if imgui.Begin(u8'Pengaturan Hotkey (ALT + Tombol)', uiVisible) then
            imgui.TextWrapped(u8'Isi kolom dengan teks yang ingin dikirim saat menekan ALT + Tombol.')
            imgui.TextColored(imgui.ImVec4(1, 1, 0, 1), u8'Biarkan kosong jika tidak ingin digunakan.')
            imgui.Separator()
            if imgui.Button(u8'Angka (1-0)', imgui.ImVec2(150, 25)) then active_tab = 1 end
            imgui.SameLine()
            if imgui.Button(u8'Numpad (0-9)', imgui.ImVec2(150, 25)) then active_tab = 2 end
            imgui.SameLine()
            if imgui.Button(u8'Huruf (A-Z)', imgui.ImVec2(150, 25)) then active_tab = 3 end
            imgui.Separator()
            local currentGroupName = groupOrder[active_tab]
            if imgui.BeginChild(u8'KeyList', imgui.ImVec2(0, -60), true) then
                imgui.Text(u8('Grup Aktif: ' .. currentGroupName))
                imgui.Separator()
                for _, keyLabel in ipairs(keyOrder[currentGroupName]) do
                    local vkey = keyGroups[currentGroupName][keyLabel]
                    if vkey and inputBuffers[vkey] then
                        imgui.Text(u8('ALT + ' .. keyLabel .. ':'))
                        imgui.PushItemWidth(400)
                        imgui.InputText(u8('##input_' .. keyLabel), inputBuffers[vkey])
                        imgui.PopItemWidth()
                        imgui.Spacing()
                    end
                end
                imgui.EndChild()
            end
            imgui.Separator()
            if imgui.Button(u8'Simpan', imgui.ImVec2(100, 25)) then saveData() end
            imgui.SameLine()
            if imgui.Button(u8'Tutup', imgui.ImVec2(100, 25)) then uiVisible.v = false end
            imgui.SameLine()
            if imgui.Button(u8'Reset', imgui.ImVec2(100, 25)) then
                loadData()
                sampAddChatMessage("{87CEEB}[HotkeyUI]: Data dimuat ulang.", -1)
            end
            imgui.SameLine()
            local textWidth = imgui.CalcTextSize(u8'by kotkaaja').x
            imgui.SetCursorPosX(imgui.GetWindowWidth() - textWidth - 10)
            imgui.TextColored(imgui.ImVec4(0.6, 0.6, 0.6, 1.0), u8'by kotkaaja')
            imgui.End()
        end
    end
end