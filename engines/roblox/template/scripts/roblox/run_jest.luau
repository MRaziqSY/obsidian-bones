-- Executed inside the TEST place by Open Cloud Luau Execution (scripts/roblox/cloud_test.py).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local runCLI = require(ReplicatedStorage.DevPackages.Jest).runCLI
local status, result = runCLI(ReplicatedStorage.Tests, { verbose = false, ci = true }, { ReplicatedStorage.Tests }):awaitStatus()
if status == "Rejected" then
	error(tostring(result))
end
local r = result.results
print(string.format("Jest-Roblox: %d passed, %d failed", r.numPassedTests, r.numFailedTests))
if r.numFailedTests > 0 or r.numFailedTestSuites > 0 then
	error("Jest-Roblox tests failed")
end
