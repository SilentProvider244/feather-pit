local function step(sec, stop) for i = 1, math.floor(sec * 60) do W.t += 1 / 60 W.tick(1 / 60) W.drawn = {} W.hud() if stop and stop() then return true end end return false end
local function logged(t) for _, l in W.log do if string.find(l, t, 1, true) then return l end end return nil end
local function drawn(t) for _, l in W.drawn do if string.find(l, t, 1, true) then return true end end return false end
local function count(k) local n = 0 for _, e in W.ents do if e.kind == k then n += 1 end end return n end
W.bad = 5 -- the hall is not loaded yet
W.x = -5000 step(2) assert(count("ped") == 0 and W.blips == 1, "far away there is only the pin")
-- built up from a hundred metres away, but the scene is not played through from there
W.x, W.y, W.z = -5251.8, -3027.4 + 115, 3 step(3) assert(count("ped") == 0, "115 m: nobody")
W.y = -3027.4 + 97 step(20) assert(W.asked and count("ped") == 11, "97 m: all there, " .. count("ped")) assert(not logged("looked through"))
W.y = -3027.4 + 104 step(3) assert(count("ped") == 11, "104 m: still there") W.y = -3027.4 + 112 step(1) assert(count("ped") == 0, "112 m: gone")
W.x, W.y, W.z = -5250, -3022, 3 step(66) assert(logged("the ring is there"), "the hall was found")
assert(logged("the birds fight from"), table.concat(W.log, "\n")) print(logged("looked through")) print(logged("the birds fight from"))
assert(count("ped") == 11 and count("thing") == 0, "crowd and birds stand: " .. count("ped"))
-- nobody bets: they fight all the same, and soon
assert(step(60, function() return drawn("gewinnt den Kampf") end), "a fight without a bet") assert(logged("fight on, clip at"))
assert(step(60, function() return drawn("Wette setzen") end)) assert(step(16, function() return drawn("Die Hähne kommen rein") end), "not long after")
-- whoever turns away is turned back
W.spin = true step(80) W.spin = false step(1.2) assert(logged("looked away"))
for _, e in W.ents do if e.kind == "ped" and e.model ~= "0x502A0DAC6F986643" and e.model ~= "0x3851359D5123190C" then
	local dx, dy = -math.sin(e.a), math.cos(e.a) assert(dx * (-5251.838 - e.x) + dy * (-3027.455 - e.y) > 0, "looks at the ring") end end
local px, py = -5251.838, -3027.455
local wins, spent, start = 0, 0, W.cash
for n = 1, 60 do
	assert(step(90, function() return drawn("Wette setzen") end), "the bet is offered")
	W.keys.E = true step(0.1) assert(drawn("Dein Geld auf einen der beiden?") and drawn(" gegen "), "the menu is open")
	if n % 2 == 0 then W.keys[40] = true step(0.05) end
	W.keys[13] = true step(0.05) assert(drawn("Dein Geld auf ") and drawn("Wie viel?"), "the stakes") W.keys[40] = true step(0.05) W.keys[40] = true step(0.05)
	local before = W.cash
	if before < 500 then W.cash = 5000 before = 5000 end
	W.keys[13] = true step(0.1) assert(W.cash == before - 500, "the stake is paid")
	local far = 0
	assert(step(80, function()
		local b = {}
		for h, e in W.ents do if e.clip and e.clip < 5 then table.insert(b, { F["ENTITY::GET_ENTITY_COORDS"](h) }) end end
		if #b == 2 then far = math.max(far, math.sqrt((b[1][1] - px) ^ 2 + (b[1][2] - py) ^ 2), math.sqrt((b[1][1] - b[2][1]) ^ 2 + (b[1][2] - b[2][2]) ^ 2)) assert(b[1][3] > 2.3 and b[1][3] < 3.1, "height " .. b[1][3]) end
		return drawn("gewinnt den Kampf")
	end), "the fight ends")
	assert(far < 4.6 and far > 0.3, "the birds stay together in the ring: " .. far)
	if W.cash > before - 500 then wins += 1 assert(drawn("Du gewinnst")) else assert(drawn("Du verlierst")) end
	assert(count("ped") == 11)
end
assert(wins > 12 and wins < 48, "wins " .. wins)
-- no money: no bet
assert(step(90, function() return drawn("Wette setzen") end)) W.cash = 50 W.keys.E = true step(.1) W.keys[13] = true step(.1) assert(drawn("nicht genug Bargeld")) W.keys[13] = true step(.1) assert(W.cash == 50 and drawn("Nicht genug Bargeld")) W.keys[38] = true step(.1) W.keys[13] = true step(.1) assert(drawn("gegen")) W.keys[8] = true step(.1) assert(not drawn("gegen"))
-- a wallet that refuses the stake: no bet
W.cash = 5000 W.keys.E = true step(.1) W.keys[13] = true step(.1) W.refuse = true W.keys[13] = true step(.1) W.refuse = false
assert(W.cash == 5000 and logged("the wallet did not take the stake"), "a refused stake is no bet") W.keys[8] = true step(.1) W.keys[8] = true step(.1)
-- called off in the middle of a fight: the stake comes back, whoever would have won
local called = { mission = { function() W.mission = true end, function() W.mission = false end }, off = { function() W.config({ enabled = false }) end, function() W.config({ enabled = true }) end } }
for what, f in called do
	for n = 1, 12 do
		assert(step(120, function() return drawn("Wette setzen") end), "the bet is offered") W.cash = 5000
		W.keys.E = true step(.1) W.keys[13] = true step(.1) W.keys[13] = true step(.1) assert(W.cash < 5000, "the stake is paid")
		step(6) f[1]() step(1) assert(W.cash == 5000, what .. ": the stake comes back, not " .. W.cash) f[2]() step(1) assert(W.cash == 5000, "only once")
	end
end
-- a mission clears everything, and it comes back after
W.mission = true step(1) assert(count("ped") == 0 and count("thing") == 0 and W.blips == 0, "a mission has the place for itself")
W.mission = false step(20) assert(count("ped") == 11 and W.blips == 1)
-- walking away settles and clears
W.x = -4000 step(1) assert(count("ped") == 0 and count("thing") == 0)
-- clips that move nobody: the birds go by themselves
W.config({ enabled = false }) step(1) assert(W.blips == 0) W.config({ enabled = true })
assert(W.named and W.style == 902 and W.signs == 3, "the sign") W.unload() assert(W.blips == 0 and W.signs == 0)
print("rules: all fine, wins " .. wins .. " of 60")
