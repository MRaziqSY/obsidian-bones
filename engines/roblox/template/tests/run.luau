-- Offline logic tests with Lune (fast, free, no Roblox): lune run tests/run
-- Only pure modules (no Roblox API) can be required here, e.g. src/shared/Loop.luau.
local Loop = require("../src/shared/Loop")

local failures = 0
local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		print("[ OK ] " .. name)
	else
		failures += 1
		print("[FAIL] " .. name .. ": " .. tostring(err))
	end
end

local function eq(got: any, want: any, what: string)
	if got ~= want then
		error(string.format("%s: expected %s, got %s", what, tostring(want), tostring(got)), 2)
	end
end

test("collect stops at capacity", function()
	local s = Loop.new({ capacity = 2, pointsPerOrb = 10, fullLoadBonus = 5 })
	eq((Loop.collect(s)), true, "first orb")
	eq((Loop.collect(s)), true, "second orb")
	eq((Loop.collect(s)), false, "third orb (full)")
	eq(s.carried, 2, "carried")
end)

test("deliver banks points and gives the full-load bonus", function()
	local s = Loop.new({ capacity = 2, pointsPerOrb = 10, fullLoadBonus = 5 })
	Loop.collect(s)
	Loop.collect(s)
	eq((Loop.deliver(s)), 25, "points")
	eq(s.banked, 25, "banked")
	eq(s.carried, 0, "carried after deliver")
	eq((Loop.deliver(s)), 0, "deliver with empty hands")
end)

test("funnel steps are reached once, in order", function()
	local s = Loop.new()
	local _, a = Loop.collect(s)
	eq(#a, 1, "first action steps")
	eq(Loop.FUNNEL[a[1]], "first_action", "first action name")
	local _, b = Loop.collect(s)
	eq(#b, 0, "no repeat")
	local _, c = Loop.deliver(s)
	eq(table.concat(c, ","), "3,4", "first reward + loop 1")
	Loop.collect(s)
	local _, d = Loop.deliver(s)
	eq(table.concat(d, ","), "5", "loop 2")
end)

if failures > 0 then
	error(failures .. " loop test(s) failed")
end
print("all loop tests passed")
