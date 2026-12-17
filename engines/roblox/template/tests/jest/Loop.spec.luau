-- Jest-Roblox test: runs INSIDE Roblox (CI through Open Cloud Luau Execution, see scripts/roblox/cloud_test.py).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Loop = require(ReplicatedStorage.Shared.Loop)

local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

describe("Loop", function()
	it("gives a bonus for a full load", function()
		local s = Loop.new({ capacity = 1, pointsPerOrb = 10, fullLoadBonus = 5 })
		Loop.collect(s)
		expect((Loop.deliver(s))).toBe(15)
	end)

	it("reaches loop 2 after two deliveries", function()
		local s = Loop.new()
		Loop.collect(s)
		Loop.deliver(s)
		Loop.collect(s)
		Loop.deliver(s)
		expect(s.funnelStep).toBe(5)
	end)
end)
