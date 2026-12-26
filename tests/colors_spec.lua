-- The colours of the schools, shared by the addons that use the library or an addon's own.

local PHYSICAL, HOLY, FIRE, FROST, FROSTFIRE = 1, 2, 4, 16, 20
local RED, BLUE = { 1, 0, 0 }, { 0, 0, 1 }

describe("LibOldSchool", function()
    local client

    before_each(function()
        client = NewClient()
    end)
    after_each(function()
        assert.are.same({}, client.errors)
    end)

    ---A table as the next session has it: without what it shared with another.
    local function reloaded(value)
        if type(value) ~= "table" then return value end
        local copy = {}
        for key, inner in pairs(value) do
            copy[key] = reloaded(inner)
        end
        return copy
    end

    describe("gives a colour", function()
        it("by the game's number for a school, or its name", function()
            local colors = client:Addon().colors
            assert.are.same({ 1, 0.5, 0 }, colors:Get(FIRE))
            assert.are.equal(colors:Get(FIRE), colors:Get("fire"))
            assert.are.same({ 0.78, 0.61, 0.43 }, colors:Get(PHYSICAL))
        end)

        it("not for several at once, none, or a school the game hides", function()
            local colors = client:Addon().colors
            assert.is_nil(colors:Get(FROSTFIRE))
            assert.is_nil(colors:Get(nil))
            assert.is_nil(colors:Get(SECRET))
        end)

        it("not for Physical when the addon only colours magic", function()
            local colors = client:Addon({ magic = true }).colors
            assert.is_nil(colors:Get(PHYSICAL))
            assert.is_nil(colors:Get("physical"))
            assert.is_not_nil(colors:Get(HOLY))
        end)

        it("on a client that hides nothing", function()
            client = NewClient({ old = true })
            assert.are.same({ 1, 0.5, 0 }, client:Addon().colors:Get(FIRE))
        end)
    end)

    describe("shares the colours", function()
        it("with every addon, which are told of it", function()
            local one, two = client:Addon(), client:Addon()
            one.colors:Set("fire", 1, 0, 0)
            assert.are.same(RED, two.colors:Get(FIRE))
            assert.are.equal(1, one.changes)
            assert.are.equal(1, two.changes)
            two.colors:Reset()
            assert.are.same({ 1, 0.5, 0 }, one.colors:Get(FIRE))
            assert.are.equal(2, one.changes)
        end)

        it("in the saved data of each, so any of them can go", function()
            local one, two = client:Addon(), client:Addon()
            one.colors:Set("fire", 1, 0, 0)
            local kept = reloaded(two.saved)
            client = NewClient()
            assert.are.same(RED, client:Addon({ saved = kept }).colors:Get(FIRE))
        end)

        it("as they were changed last, whichever addon was there and loads first", function()
            local one, two = client:Addon(), client:Addon()
            one.colors:Set("fire", 1, 0, 0)
            local old = reloaded(one.saved)
            client:Later()
            two.colors:Set("fire", 0, 0, 1)
            local new = reloaded(two.saved)
            for first = 1, 2 do
                client = NewClient()
                local both = { client:Addon({ saved = reloaded(first == 1 and old or new) }) }
                both[2] = client:Addon({ saved = reloaded(first == 1 and new or old) })
                assert.are.same(BLUE, both[1].colors:Get(FIRE))
                assert.are.same(BLUE, both[2].colors:Get(FIRE))
                assert.are.equal(first == 1 and 1 or 0, both[1].changes)
                assert.are.same(BLUE, both[1].saved.shared.colors.fire)
                assert.are.same(BLUE, both[2].saved.shared.colors.fire)
            end
        end)

        it("also when an addon emptied its saved data", function()
            local one, two = client:Addon(), client:Addon()
            one.saved = {}
            two.colors:Set("fire", 1, 0, 0)
            assert.are.same(RED, one.saved.shared.colors.fire)
        end)

        it("from the colours an addon had before it had the library, until one is changed", function()
            local was = function()
                return { fire = { r = 1, g = 0, b = 0 }, frost = BLUE }
            end
            local wallop, castbar = client:Addon(), client:Addon({ was = was })
            assert.are.same(RED, wallop.colors:Get(FIRE))
            assert.are.same(BLUE, wallop.colors:Get(FROST))
            wallop.colors:Reset()
            local kept = reloaded(castbar.saved)
            client = NewClient()
            assert.are.same({ 1, 0.5, 0 }, client:Addon({ was = was, saved = kept }).colors:Get(FIRE), "only once")
            client = NewClient()
            wallop = client:Addon()
            wallop.colors:Set("fire", 0, 0, 1)
            client:Addon({ was = was })
            assert.are.same(BLUE, wallop.colors:Get(FIRE))
        end)

        it("with one that asks each time, and need not be told", function()
            local saved = {}
            local colors = client.lib:New({
                saved = function()
                    return saved
                end,
            })
            client:Addon().colors:Set("fire", 1, 0, 0)
            assert.are.same(RED, colors:Get(FIRE))
        end)

        it("with the others when one of them breaks", function()
            local broken, fine = client:Addon({ breaks = true }), client:Addon()
            broken.colors:Set("fire", 1, 0, 0)
            assert.are.equal(1, fine.changes)
            assert.are.equal(1, #client.errors)
            client.errors = {}
        end)
    end)

    describe("lets an addon have colours of its own", function()
        it("and the rest of them stay those of all", function()
            local one, two = client:Addon(), client:Addon()
            assert.is_false(one.colors:IsOwn())
            one.colors:SetOwn(true)
            assert.is_true(one.colors:IsOwn())
            one.colors:Set("fire", 1, 0, 0)
            assert.are.same(RED, one.colors:Get(FIRE))
            assert.are.same({ 1, 0.5, 0 }, two.colors:Get(FIRE))
            assert.are.equal(0, two.changes)
            two.colors:Set("frost", 0, 0, 1)
            assert.are.same(BLUE, one.colors:Get(FROST))
        end)

        it("which it has again when switched back on, until they are reset", function()
            local one, two = client:Addon(), client:Addon()
            two.colors:Set("fire", 0, 0, 1)
            one.colors:SetOwn(true)
            one.colors:Set("fire", 1, 0, 0)
            one.colors:SetOwn(false)
            assert.are.same(BLUE, one.colors:Get(FIRE))
            one.colors:SetOwn(true)
            assert.are.same(RED, one.colors:Get(FIRE))
            one.colors:Reset()
            assert.are.same(BLUE, one.colors:Get(FIRE))
            assert.are.same(BLUE, two.colors:Get(FIRE))
        end)
    end)

    it("blends a text from one school to another, by its letters", function()
        local colors = client:Addon().colors
        colors:Set("fire", 1, 0, 0)
        colors:Set("frost", 0, 0, 1)
        assert.are.equal("|cffff0000a|r|cff7f007fé|r|cff0000ffb|r", colors:Blend("aéb", FIRE, FROST))
        assert.are.equal("|cffff0000a|r", colors:Blend("a", FIRE, FROST))
        assert.is_nil(colors:Blend("a", FIRE, FROSTFIRE))
        assert.is_nil(colors:Blend("a", nil, FIRE))
    end)

    describe("has the options for AceConfig", function()
        it("a colour for each school, by the game's name for it", function()
            local addon = client:Addon()
            local options = addon.colors:Options(7)
            assert.are.equal("group", options.type)
            assert.is_true(options.inline)
            assert.are.equal(7, options.order)
            assert.are.equal("Colours of the spell schools", options.name)
            local fire = options.args.fire
            assert.are.equal("school 4", fire.name)
            fire.set({ "fire" }, 1, 0, 0)
            assert.are.same(RED, { fire.get({ "fire" }) })
            options.args.reset.func()
            assert.are.same({ 1, 0.5, 0 }, { fire.get({ "fire" }) })
            assert.is_nil(client:Addon({ magic = true }).colors:Options(1).args.physical)
        end)

        it("and a switch for its own, when there is another addon to share with", function()
            local addon = client:Addon()
            local own = addon.colors:Options(1).args.own
            assert.is_true(own.hidden())
            client:Addon()
            assert.is_false(own.hidden())
            own.set({}, true)
            assert.is_true(own.get())
            assert.is_true(addon.colors:IsOwn())
        end)

        it("in the player's language", function()
            client = NewClient({ locale = "deDE", old = true })
            local options = client:Addon().colors:Options(1)
            assert.are.equal("Farben der Zauberschulen", options.name)
            assert.are.equal("school 4", options.args.fire.name)
            client = NewClient({ locale = "enGB" })
            assert.are.equal("Colours of the spell schools", client:Addon().colors:Options(1).name)
        end)
    end)

    it("goes on with a newer copy of itself", function()
        local addon = client:Addon()
        addon.colors:Set("fire", 1, 0, 0)
        LibStub.minors["LibOldSchool-1.0"] = 0
        LoadLibrary()
        assert.are.same(RED, client:Addon().colors:Get(FIRE))
        LoadLibrary()
        assert.are.equal(client.lib, LibStub("LibOldSchool-1.0"))
    end)
end)
