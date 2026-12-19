local Device = require("device")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local lfs = require("libs/libkoreader-lfs")
local logger = require("logger")

local plugin_dir = (debug.getinfo(1, "S").source or ""):match("^@(.*)/[^/]*$")
    or "plugins/kindlechromium.koplugin"
local chromium_path = "/usr/bin/chromium/bin/kindle_browser"

local function shellQuote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function normalizeURL(value)
    value = tostring(value or ""):match("^%s*(.-)%s*$")
    if value == "" then
        return nil, "Enter a web address."
    end
    if value:find("[%c]") then
        return nil, "The address contains control characters."
    end
    value = value:gsub(" ", "%%20")

    local scheme = value:match("^([%a][%w+.-]*):")
    local host_port, host_port_suffix = value:match("^([%w.-]+:%d+)(.*)$")
    local looks_like_host_port = host_port ~= nil
        and (host_port_suffix == "" or host_port_suffix:match("^[/#?]") ~= nil)
    if not scheme or looks_like_host_port then
        value = "https://" .. value
        scheme = "https"
    else
        value = value:gsub("^([%a][%w+.-]*):", function(found)
            return found:lower() .. ":"
        end)
        scheme = scheme:lower()
    end
    if scheme ~= "http" and scheme ~= "https" then
        return nil, "Only HTTP and HTTPS addresses are supported."
    end
    local authority = value:match("^https?://([^/%?#]+)")
    if not authority or authority == "" then
        return nil, "Incomplete address: enter a domain, for example https://example.com."
    end
    if #value > 4096 then
        return nil, "The address is too long."
    end
    return value
end

local function chromiumExists()
    return lfs.attributes(chromium_path, "mode") == "file"
end

local function fullRefresh()
    pcall(function()
        if Device.screen and Device.screen.refreshFull then
            Device.screen:refreshFull()
        end
    end)
    pcall(function()
        UIManager:setDirty("all", "full")
        UIManager:forceRePaint()
    end)
end

local function releaseInput()
    local input = Device and Device.input
    local paths = {}
    if not input or not input.opened_devices then
        return input, paths
    end
    for path, _ in pairs(input.opened_devices) do
        if type(path) == "string" then
            paths[#paths + 1] = path
        end
    end
    for _, path in ipairs(paths) do
        pcall(function() input:close(path) end)
    end
    return input, paths
end

local function reacquireInput(input, paths)
    if not input then return end
    for _, path in ipairs(paths) do
        pcall(function() input:open(path) end)
    end
end

local function executeSucceeded(status, kind, code)
    -- LuaJIT/Lua 5.1 commonly returns a numeric status; newer Lua returns
    -- true, "exit", 0. Keep both forms working across KOReader builds.
    return status == true or status == 0 or (kind == "exit" and code == 0)
end

local KindleChromium = WidgetContainer:extend{
    name = "kindlechromium",
    is_doc_only = false,
}

function KindleChromium:init()
    self.ui.menu:registerToMainMenu(self)
end

function KindleChromium:addToMainMenu(menu_items)
    menu_items.kindlechromium = {
        text = "KOweb",
        sorting_hint = "tools",
        sub_item_table = {
            {
                text = "Open a website…",
                help_text = "Opens the Chromium browser already on the Kindle; no remote rendering.",
                callback = function() self:showAddressDialog() end,
            },
            {
                text = "About and compatibility",
                callback = function()
                    UIManager:show(InfoMessage:new{
                        text = "This plugin attempts to launch the local Chromium browser from the Kindle firmware.\n\n"
                            .. "Requires " .. chromium_path .. " and KOReader. Returning to KOReader and compatibility "
                            .. "with the specific model and firmware have not been verified. The launcher uses --no-sandbox, "
                            .. "which reduces security isolation.",
                    })
                end,
            },
        },
    }
end

function KindleChromium:showAddressDialog()
    local dialog
    dialog = InputDialog:new{
        title = "Open with local Chromium",
        input = "https://",
        input_hint = "https://example.com",
        buttons = {
            {
                text = "Cancel",
                callback = function() UIManager:close(dialog) end,
            },
            {
                text = "Open",
                is_enter_default = true,
                callback = function()
                    local raw = dialog:getInputText()
                    UIManager:close(dialog)
                    local url, err = normalizeURL(raw)
                    if not url then
                        UIManager:show(InfoMessage:new{ text = err })
                        return
                    end
                    self:openURL(url)
                end,
            },
        },
    }
    UIManager:show(dialog)
    dialog:onShowKeyboard()
end

function KindleChromium:openURL(url)
    if not chromiumExists() then
        UIManager:show(InfoMessage:new{
            text = "Local Chromium not found.\n\n"
                .. "Required path: " .. chromium_path .. "\n"
                .. "The plugin does not download or launch a remote browser.",
        })
        return
    end

    local launcher = plugin_dir .. "/launch.sh"
    if lfs.attributes(launcher, "mode") ~= "file" then
        UIManager:show(InfoMessage:new{ text = "Launcher file missing:\n" .. launcher })
        return
    end

    fullRefresh()
    local input, paths = releaseInput()
    local command = "sh " .. shellQuote(launcher) .. " " .. shellQuote(url)
    logger.info("KindleChromium: launching local browser", url)

    local call_ok, status, kind, code = pcall(os.execute, command)

    reacquireInput(input, paths)
    fullRefresh()

    if not call_ok or not executeSucceeded(status, kind, code) then
        local detail = call_ok and (kind == "exit" and code or status) or status
        logger.err("KindleChromium: Chromium launch or exit failed", detail)
        UIManager:show(InfoMessage:new{
            text = "Chromium did not exit successfully.\n\n"
                .. "Result: " .. tostring(detail)
                .. "\nIf the screen has not returned, try the normal Kindle exit or restart command.",
        })
    end
end

return KindleChromium
