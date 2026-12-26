-- LibOldSchool-1.0: one set of colours for the spell schools, shared by the addons that use it, or an addon's own.
--
-- A library keeps nothing by itself, so each addon has the shared set in its saved data, with when it was changed last.
-- The newest of them is the one they all go by, so an addon that was off for a while follows the others again.

local MAJOR, MINOR = "LibOldSchool-1.0", 1
---@type LibOldSchool
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

-- The game's bit for a school -> its name here.
---@type table<number|string, string>
local NAMES =
    { [1] = "physical", [2] = "holy", [4] = "fire", [8] = "nature", [16] = "frost", [32] = "shadow", [64] = "arcane" }
-- Told apart on a dark bar, and as text with an outline.
---@type table<string, number[]>
local DEFAULTS = {
    physical = { 0.78, 0.61, 0.43 },
    holy = { 1, 0.9, 0.5 },
    fire = { 1, 0.5, 0 },
    nature = { 0.3, 0.85, 0.3 },
    frost = { 0.4, 0.8, 1 },
    shadow = { 0.6, 0.4, 0.9 },
    arcane = { 1, 0.5, 1 },
}
local LETTER = "[%z\1-\127\194-\244][\128-\191]*" -- one in UTF-8
local BEFORE = 1 -- when colours from before the library were changed: before any that were changed with it

---@type table<string, LibOldSchoolWords>
local WORDS = {
    enUS = {
        title = "Colours of the spell schools",
        own = "Only for this addon",
        ownDesc = "Other addons use these colours too. Switch this on to change them here and nowhere else.",
        reset = "Reset",
    },
    deDE = {
        title = "Farben der Zauberschulen",
        own = "Nur für dieses Addon",
        ownDesc = "Andere Addons nutzen diese Farben auch. Damit änderst du sie nur hier.",
        reset = "Zurücksetzen",
    },
    esES = {
        title = "Colores de las escuelas de magia",
        own = "Solo para este addon",
        ownDesc = "Otros addons también usan estos colores. Actívalo para cambiarlos solo aquí.",
        reset = "Restablecer",
    },
    frFR = {
        title = "Couleurs des écoles de magie",
        own = "Seulement pour cet addon",
        ownDesc = "D'autres addons utilisent aussi ces couleurs. Activez ceci pour ne les changer qu'ici.",
        reset = "Réinitialiser",
    },
    itIT = {
        title = "Colori delle scuole di magia",
        own = "Solo per questo addon",
        ownDesc = "Anche altri addon usano questi colori. Attivalo per cambiarli solo qui.",
        reset = "Ripristina",
    },
    koKR = {
        title = "주문 속성 색상",
        own = "이 애드온에만 적용",
        ownDesc = "다른 애드온도 이 색상을 사용합니다. 켜면 여기에서만 바뀝니다.",
        reset = "초기화",
    },
    ptBR = {
        title = "Cores das escolas de magia",
        own = "Só para este addon",
        ownDesc = "Outros addons também usam estas cores. Ative para mudá-las só aqui.",
        reset = "Redefinir",
    },
    ruRU = {
        title = "Цвета школ магии",
        own = "Только для этого аддона",
        ownDesc = "Эти цвета используют и другие аддоны. Включите, чтобы менять их только здесь.",
        reset = "Сбросить",
    },
    zhCN = {
        title = "法术系别颜色",
        own = "仅用于此插件",
        ownDesc = "其他插件也使用这些颜色。启用后只在此处更改。",
        reset = "重置",
    },
    zhTW = {
        title = "法術系別顏色",
        own = "僅用於此插件",
        ownDesc = "其他插件也使用這些顏色。啟用後只在此處變更。",
        reset = "重設",
    },
}
WORDS.esMX = WORDS.esES
local words = WORDS[GetLocale()] or WORDS.enUS

-- What outlives this copy of the library when a newer one takes over.
---@type LibOldSchoolColors[]
lib.users = lib.users or {}
---@type LibOldSchoolShared
lib.shared = lib.shared or { at = 0, colors = {} }
lib.Colors = lib.Colors or {}
local Colors = lib.Colors
Colors.__index = Colors

---Tells an addon that its colours changed.
---@param user LibOldSchoolColors
local function Tell(user)
    if user.options.onChange then securecallfunction(user.options.onChange) end
end

---Has every addon keep the shared colours, and tells those that see a change.
---@param shared LibOldSchoolShared
---@param except LibOldSchoolColors? one that need not be told
local function Share(shared, except)
    lib.shared = shared
    for _, user in ipairs(lib.users) do
        user.options.saved().shared = shared
        if user ~= except then Tell(user) end
    end
end

---What an addon starts with: what it kept, or its colours from before it had the library.
---@param options LibOldSchoolOptions
---@return LibOldSchoolShared?
local function Kept(options)
    local shared = options.saved().shared
    if shared or not options.was then return shared end
    local was = options.was() --[[@as table<string, LibOldSchoolWas>?]]
    if not was then return end
    ---@type table<string, number[]>
    local colors = {}
    for name, color in pairs(was) do
        colors[name] = { color.r or color[1], color.g or color[2], color.b or color[3] }
    end
    return { at = BEFORE, colors = colors }
end

---The colours for one addon. Its saved data has to be there.
---@param options LibOldSchoolOptions
---@return LibOldSchoolColors
function lib:New(options)
    ---@type LibOldSchoolColors
    local colors = setmetatable({ options = options }, Colors)
    local kept = Kept(options)
    self.users[#self.users + 1] = colors
    if kept and kept.at > self.shared.at then
        Share(kept, colors)
    else
        options.saved().shared = self.shared
    end
    return colors
end

---The colour of a school.
---@param school (number|string)? the game's number, which may be hidden, or a name such as "fire"
---@return number[]? color red, green and blue, not to be changed; nil for several schools at once, or a hidden one
function Colors:Get(school)
    if not school or issecretvalue and issecretvalue(school) then return end
    local name = NAMES[school] or school
    if self.options.magic and name == "physical" then return end
    local saved = self.options.saved()
    return saved.isOwn and saved.own and saved.own[name] or lib.shared.colors[name] or DEFAULTS[name]
end

---Changes the colour of a school: for every addon, or for this one when it has its own.
---@param name string such as "fire"
---@param r number
---@param g number
---@param b number
function Colors:Set(name, r, g, b)
    local saved = self.options.saved()
    if saved.isOwn then
        saved.own = saved.own or {}
        saved.own[name] = { r, g, b }
        Tell(self)
    else
        lib.shared.at, lib.shared.colors[name] = time(), { r, g, b }
        Share(lib.shared)
    end
end

---Back to the first colours for every addon, or to the shared ones for an addon that has its own.
function Colors:Reset()
    local saved = self.options.saved()
    if saved.isOwn then
        saved.own = nil
        Tell(self)
    else
        Share({ at = time(), colors = {} })
    end
end

---Whether the addon has colours of its own.
---@return boolean
function Colors:IsOwn()
    return self.options.saved().isOwn or false
end

---Gives the addon colours of its own, or has it share them again. What it had stays, for the next time.
---@param on boolean
function Colors:SetOwn(on)
    self.options.saved().isOwn = on or nil
    Tell(self)
end

---A text that goes from the colour of one school to that of another, by letter.
---@param text string
---@param first number|string?
---@param second number|string?
---@return string? colored nil when one of the two has no colour
function Colors:Blend(text, first, second)
    local from, to = self:Get(first), self:Get(second)
    if not from or not to then return end
    local _, count = text:gsub(LETTER, "")
    local at = -1
    return (
        text:gsub(LETTER, function(letter)
            at = at + 1
            local part = at / math.max(1, count - 1)
            local color = "|cff"
            for index = 1, 3 do
                color = color .. ("%02x"):format(math.floor(255 * (from[index] + (to[index] - from[index]) * part)))
            end
            return color .. letter .. "|r"
        end)
    )
end

---A group for AceConfig: a colour for each school, a reset, and the switch for colours of its own.
---@param order number
---@return table
function Colors:Options(order)
    ---@type table<string, table>
    local args = {
        own = {
            type = "toggle",
            order = 0,
            width = "full",
            name = words.own,
            desc = words.ownDesc,
            hidden = function()
                return #lib.users == 1
            end,
            get = function()
                return self:IsOwn()
            end,
            ---@param _ table AceConfig's info
            ---@param on boolean
            set = function(_, on)
                self:SetOwn(on)
            end,
        },
        reset = {
            type = "execute",
            order = 100,
            name = words.reset,
            func = function()
                self:Reset()
            end,
        },
    }
    local nameOf = C_Spell and C_Spell.GetSchoolString or GetSchoolString
    for mask, name in pairs(NAMES) do
        if self:Get(name) then
            args[name] = {
                type = "color",
                order = mask,
                name = nameOf(mask --[[@as number]]),
                get = function()
                    return unpack(self:Get(name) --[[@as number[] ]])
                end,
                ---@param _ table AceConfig's info
                ---@param r number
                ---@param g number
                ---@param b number
                set = function(_, r, g, b)
                    self:Set(name, r, g, b)
                end,
            }
        end
    end
    return { type = "group", inline = true, order = order, name = words.title, args = args }
end
