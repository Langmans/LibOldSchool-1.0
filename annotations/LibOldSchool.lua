---@meta
-- Editor-only types for the library. Not listed in the .toc, not in releases.

---The colours the addons share, by the school's name.
---@class LibOldSchoolShared
---@field at number when they were changed last, 0 for never
---@field colors table<string, number[]>

---@class LibOldSchoolSaved
---@field shared? LibOldSchoolShared
---@field isOwn? boolean the addon has colours of its own
---@field own? table<string, number[]> those that differ from the shared ones

---@class LibOldSchoolOptions
---@field saved fun(): LibOldSchoolSaved a table of the addon's saved data, for all characters
---@field onChange? fun() a colour changed, here or in another addon
---@field magic? boolean no colour for Physical
---@field was? fun(): table<string, LibOldSchoolWas>? the colours the addon had before the library, by name

---A colour as { r = 1, g = 0, b = 0 } or as { 1, 0, 0 }.
---@class LibOldSchoolWas
---@field r? number
---@field g? number
---@field b? number
---@field [number] number

---@class LibOldSchoolColors
---@field __index table
---@field options LibOldSchoolOptions
---@field Get fun(self: LibOldSchoolColors, school: (number|string)?): number[]?
---@field Set fun(self: LibOldSchoolColors, name: string, r: number, g: number, b: number)
---@field Reset fun(self: LibOldSchoolColors)
---@field IsOwn fun(self: LibOldSchoolColors): boolean
---@field SetOwn fun(self: LibOldSchoolColors, on: boolean)
---@field Blend fun(self: LibOldSchoolColors, text: string, first: (number|string)?, second: (number|string)?): string?
---@field Options fun(self: LibOldSchoolColors, order: number): table

---@class LibOldSchoolWords
---@field title string
---@field own string
---@field ownDesc string
---@field reset string

---@class LibOldSchool
---@field users LibOldSchoolColors[]
---@field shared LibOldSchoolShared
---@field Colors LibOldSchoolColors the methods
---@field New fun(self: LibOldSchool, options: LibOldSchoolOptions): LibOldSchoolColors
