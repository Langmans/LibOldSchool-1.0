-- Loaded once by busted before the spec files (see .busted), from the repository root: the test client.

SECRET = {} -- what a hidden value looks like to an addon: only issecretvalue tells it apart

---Runs the library's file, as an addon that embeds it does.
function LoadLibrary()
    assert(loadfile("LibOldSchool-1.0.lua"))("LibOldSchool-1.0", {})
end

---A fresh client with the library loaded, at a moment that goes on with each `client:Later()`.
---@param opts { old: boolean?, locale: string? }? old: a client without hidden values and C_Spell's names
---@return table
function NewClient(opts)
    local client = { now = 1700000000, errors = {} }
    LibStub = nil
    dofile("Libs/LibStub/LibStub.lua")
    time = function()
        return client.now
    end
    GetLocale = function()
        return opts and opts.locale or "enUS"
    end
    -- As in the game: an error goes to the error handler, and the caller goes on.
    securecallfunction = function(run, ...)
        local ok, message = pcall(run, ...)
        if not ok then client.errors[#client.errors + 1] = message end
    end
    local function schoolString(mask)
        return "school " .. mask
    end
    C_Spell, GetSchoolString, issecretvalue = { GetSchoolString = schoolString }, nil, nil
    if opts and opts.old then
        C_Spell, GetSchoolString = nil, schoolString
    else
        issecretvalue = function(value)
            return value == SECRET
        end
    end
    LoadLibrary()
    client.lib = LibStub("LibOldSchool-1.0")

    function client:Later()
        self.now = self.now + 60
    end
    ---An addon that uses the library; `changes` counts how often it was told of a change.
    function client:Addon(options)
        options = options or {}
        local addon = { saved = options.saved or {}, changes = 0 }
        addon.colors = self.lib:New({
            saved = function()
                return addon.saved
            end,
            onChange = function()
                addon.changes = addon.changes + 1
                if options.breaks then error("broken") end
            end,
            magic = options.magic,
            was = options.was,
        })
        return addon
    end
    return client
end
