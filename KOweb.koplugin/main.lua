local Device = require("device")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local lfs = require("libs/libkoreader-lfs")
local logger = require("logger")

local plugin_dir = (debug.getinfo(1, "S").source or ""):match("^@(.*)/[^/]*$")
    or "plugins/KOweb.koplugin"
local launcher = plugin_dir .. "/launch.sh"

local function shellQuote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function normalizeURL(value)
    value = tostring(value or ""):match("^%s*(.-)%s*$")
    if value == "" then return nil, "Enter a web address." end
    if value:find("[%c]") then return nil, "The address contains control characters." end
    value = value:gsub(" ", "%%20")
    local scheme = value:match("^([%a][%w+.-]*):")
    local host_port, suffix = value:match("^([%w.-]+:%d+)(.*)$")
    local host_port_only = host_port and (suffix == "" or suffix:match("^[/#?]"))
    if not scheme or host_port_only then
        value, scheme = "https://" .. value, "https"
    else
        value = value:gsub("^([%a][%w+.-]*):", function(s) return s:lower() .. ":" end)
        scheme = scheme:lower()
    end
    if scheme ~= "http" and scheme ~= "https" then
        return nil, "Only HTTP and HTTPS addresses are supported."
    end
    local authority = value:match("^https?://([^/%?#]+)")
    if not authority or authority == "" then
        return nil, "Incomplete address: enter a domain, for example https://example.com."
    end
    if #value > 4096 then return nil, "The address is too long." end
    return value
end

local function fullRefresh()
    pcall(function()
        if Device.screen and Device.screen.refreshFull then Device.screen:refreshFull() end
    end)
    pcall(function() UIManager:setDirty("all", "full"); UIManager:forceRePaint() end)
end

-- KOReader owns the evdev handles. Release them while the external browser runs,
-- then reopen exactly the handles that were open; do not stop Kindle services.
local function releaseInput()
    local input, paths = Device and Device.input, {}
    if not input or not input.opened_devices then return input, paths end
    for path, _ in pairs(input.opened_devices) do
        if type(path) == "string" then paths[#paths + 1] = path end
    end
    for _, path in ipairs(paths) do pcall(function() input:close(path) end) end
    return input, paths
end

local function reacquireInput(input, paths)
    if not input then return end
    for _, path in ipairs(paths) do pcall(function() input:open(path) end) end
end

local function executeSucceeded(status, kind, code)
    return status == true or status == 0 or (kind == "exit" and code == 0)
end

local KOweb = WidgetContainer:extend{ name = "KOweb", is_doc_only = false }

function KOweb:init()
    self.ui.menu:registerToMainMenu(self)
end

function KOweb:addToMainMenu(menu_items)
    menu_items.koweb = {
        text = "Web Browser",
        sorting_hint = "tools",
        sub_item_table = {
            { text = "Open a website…", callback = function() self:showAddressDialog() end },
            { text = "About KOweb", callback = function()
                UIManager:show(InfoMessage:new{ text =
                    "KOweb starts the independent ARMHF Chromium placed in KOweb.koplugin/runtime.\n\n"
                    .. "The normal Chromium window is used; KOweb does not stop or restart Kindle UI services.\n\n"
                    .. "The launcher uses --no-sandbox by default because this is required by some Kindle runtimes. "
                    .. "That reduces Chromium security isolation: use trusted sites only.\n\n"
                    .. "Return to KOReader is handled when Chromium exits. Device-specific behavior must be checked on the target Kindle." })
            end },
        },
    }
end

function KOweb:showAddressDialog()
    local dialog
    dialog = InputDialog:new{
        title = "Open with Chromium",
        input = "https://",
        input_hint = "https://example.com",
        buttons = {
            { text = "Cancel", callback = function() UIManager:close(dialog) end },
            { text = "Open", is_enter_default = true, callback = function()
                local url, err = normalizeURL(dialog:getInputText())
                UIManager:close(dialog)
                if not url then UIManager:show(InfoMessage:new{ text = err }); return end
                self:openURL(url)
            end },
        },
    }
    UIManager:show(dialog)
    dialog:onShowKeyboard()
end

function KOweb:openURL(url)
    if lfs.attributes(launcher, "mode") ~= "file" then
        UIManager:show(InfoMessage:new{ text = "KOweb launcher missing:\n" .. launcher }); return
    end
    fullRefresh()
    local input, paths = releaseInput()
    local command = "sh " .. shellQuote(launcher) .. " " .. shellQuote(url)
    logger.info("KOweb: launching local Chromium")
    local call_ok, status, kind, code = pcall(os.execute, command)
    reacquireInput(input, paths)
    fullRefresh()
    if not call_ok or not executeSucceeded(status, kind, code) then
        local detail = call_ok and (kind == "exit" and code or status) or status
        logger.err("KOweb: Chromium launch or exit failed", detail)
        UIManager:show(InfoMessage:new{ text = "Chromium did not exit successfully.\n\nResult: " .. tostring(detail) })
    end
end

return KOweb
