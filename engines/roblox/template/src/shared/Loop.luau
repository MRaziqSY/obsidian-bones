--!strict
-- Core loop logic in pure Luau (no Roblox API), so it is tested offline by Lune (tests/run.luau)
-- and inside Roblox by Jest-Roblox (tests/jest). Gray-box sample loop, replace it with yours:
-- collect orbs -> carry up to `capacity` -> deliver at the base -> points (+ bonus for a full load).

export type Config = {
	capacity: number,
	pointsPerOrb: number,
	fullLoadBonus: number,
}

export type State = {
	config: Config,
	carried: number,
	banked: number,
	loopsDone: number,
	funnelStep: number,
}

local Loop = {}

-- Onboarding funnel (bones/templates/FUNNEL.md): step number -> event name
Loop.FUNNEL = { "spawn", "first_action", "first_reward", "loop_1_done", "loop_2_done" }

local DEFAULT: Config = { capacity = 5, pointsPerOrb = 10, fullLoadBonus = 5 }
Loop.DEFAULT = DEFAULT

function Loop.new(config: Config?): State
	return { config = config or DEFAULT, carried = 0, banked = 0, loopsDone = 0, funnelStep = 1 }
end

-- Moves the funnel forward and returns the steps reached just now, so the caller logs each step once.
local function advance(state: State, step: number): { number }
	local reached = {}
	while state.funnelStep < step do
		state.funnelStep += 1
		table.insert(reached, state.funnelStep)
	end
	return reached
end

-- Picks up one orb. Returns false when the player already carries a full load.
function Loop.collect(state: State): (boolean, { number })
	if state.carried >= state.config.capacity then
		return false, {}
	end
	state.carried += 1
	return true, advance(state, 2)
end

-- Delivers everything carried. Returns the points earned (0 when carrying nothing).
function Loop.deliver(state: State): (number, { number })
	if state.carried == 0 then
		return 0, {}
	end
	local points = state.carried * state.config.pointsPerOrb
	if state.carried >= state.config.capacity then
		points += state.config.fullLoadBonus
	end
	state.banked += points
	state.carried = 0
	state.loopsDone += 1
	local target = 4
	if state.loopsDone >= 2 then
		target = 5
	end
	return points, advance(state, target)
end

return Loop
