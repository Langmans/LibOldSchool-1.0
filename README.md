# LibOldSchool-1.0

[![CI](https://github.com/Langmans/LibOldSchool-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibOldSchool-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibOldSchool-1.0/blob/main/LICENSE)

Frost is blue in one addon, and another blue in the next. This library has **one set of colours for the spell schools**
that the player can change, for every addon that uses it. An addon can also have colours of its own.

> [!NOTE]
> **Inspiration:** Wallop, ElvUI School Castbar and ElvUI PortraitFX. Each had its own list of the same colours.

## How it works

- A colour changed in one addon changes in all of them, at once.
- **Only for this addon** is a switch in the options: what the player changes then stays there, and the other colours
  still follow the shared ones. It is only shown when there is another addon to share with.
- A library cannot save anything itself. Each addon keeps the shared colours in its own saved data, with when they were
  changed last, and the newest are used. So any of the addons can be removed, and one that was off for a while follows
  the others again.

## Using it

```lua
-- Once your saved data is there: in OnInitialize, or at ADDON_LOADED.
local colors = LibStub("LibOldSchool-1.0"):New({
    -- A table of your saved data, shared by all characters.
    saved = function()
        return db.global.schools
    end,
    -- A colour changed, here or in another addon. Not needed if you ask for the colour each time.
    onChange = function()
        MyAddon:Repaint()
    end,
})

local fire = colors:Get(Enum.Damageclass.MaskFire) -- { 1, 0.5, 0 }

-- The options for the player, in AceConfig.
args.schools = colors:Options(10)
```

| Call | Does |
|---|---|
| `colors:Get(school)` | the colour, as `{ r, g, b }`, by the game's number for the school or by name. `nil` for several schools at once, and for a number the game hides |
| `colors:Set(name, r, g, b)` | changes one, for all addons or only this one |
| `colors:Reset()` | the first colours for all addons, or the shared ones again for an addon with its own |
| `colors:IsOwn()`, `colors:SetOwn(on)` | whether the addon has colours of its own |
| `colors:Blend(text, first, second)` | the text, going from one school's colour to the other's: *Frostfire*, *Shadowflame* |
| `colors:Options(order)` | a group for AceConfig: a colour for each school, a reset, and the switch. In the ten languages of the game |

The names are `physical`, `holy`, `fire`, `nature`, `frost`, `shadow` and `arcane`.

Two more fields for `New`:

- `magic = true` leaves Physical out: `Get` gives `nil` for it, and the options do not show it.
- `was = function() return { fire = { r = 1, g = 0, b = 0 } } end` gives the colours your addon had before it used the
  library. They are only used the first time, and only while the player has not changed the shared ones.

A colour from `Get` is not a copy, so do not change it. Ask for it again after `onChange`.

## Embedding

In `.pkgmeta`:

```yaml
externals:
  Libs/LibOldSchool-1.0:
    url: https://github.com/Langmans/LibOldSchool-1.0.git
    tag: 1
```

and include `Libs\LibOldSchool-1.0\lib.xml` after LibStub. The `.toc` also lets it
load on its own, from the AddOns folder.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibOldSchool-2.0`. Within it, `MINOR` (in `LibOldSchool-1.0.lua`) goes up by one
with every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibOldSchool-1.0/blob/main/LICENSE).
