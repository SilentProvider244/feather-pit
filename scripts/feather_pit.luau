--!strict
-- Feather Pit 0.2.0, SilentProvider244, GPL-3.0-or-later.
-- Rooster fights with bets, in the hall the story uses for them: the ring, the board and the lamps are the game's own.
-- Birds and crowd move with the scene that was made for this ring. It is played around its own middle, and a short look
-- through it tells from when to when two birds really fight: the rest of it is waiting and being carried.

local LOG = "[FeatherPit] "
local ZERO = string.rep("\0", 16)
local N = vise.native.call

-- The ring as it stands in the hall: middle, floor, turn, and half its width and length up to the boards.
local RING = { x = -5251.838, y = -3027.455, z = 2.29, turn = 0.75046, wide = 2.1, long = 3.3 }
-- Where the scene has its middle, with the ring's turn.
local STAGE = { x = -5254.09, y = -3024.09, z = 3.2 }
local AREA = RING
local STAND = 0.27 -- a bird on its feet: its middle over the floor
local NEAR, FAR = 45.0, 75.0 -- built up from here, gone from there
local DICT = 0x938BAACE
local COCKS = { 0x043C8191, 0x1582241C, 0x96E8A6E7, 0xAA26CD63 }
local CLIP_S = 126.07
local RED_MODEL = { "0x502A0DAC6F986643", 0x6F986643 } -- crb_chicken_cubalaya_m_00
local BLUE_MODEL = { "0x3851359D5123190C", 0x5123190C } -- crb_chicken_leghorn_m_00
local CROWD = {
	{ "0xB2E0D4CE7C575834", 0x7C575834 }, { "0xF404154F7CFDECAE", 0x7CFDECAE }, { "0xF1B508C8730603AF", 0x730603AF },
	{ "0xE71F9664820D1C17", 0x820D1C17 }, { "0xD29FC74C66D40506", 0x66D40506 }, { "0x91D8F38C82134E06", 0x82134E06 },
	{ "0x7C560DE7DD8B77C6", 0xDD8B77C6 }, { "0x307FDBB5E2D7B09B", 0xE2D7B09B },
}
-- The people of the scene: during a fight, and before and after it. The last one calls the fights.
local SPECS = {
	{ 0x06714277, 0x99ABB2F5 }, { 0xBCA5AEE1, 0x60B1C102 }, { 0x7C88AEA8, 0x76E0ED60 }, { 0x6AE60B63, 0xCE2D1BF7 }, { 0xB24F1A48, 0xE25D4457 },
	{ 0xC60F41C8, 0xA97F529C }, { 0x43C33D1E, 0xBFCC7F36 }, { 0x73F78831, 0x95E204D5 }, { 0x20C3A1A6, 0x731803B7 },
}
local ACTS = { "stand_armscrossed", "stand_drink", "stand_armscrossed", "stand_smoke" }
local WALLET = 0x96F2DE61
local STAKES = { 100, 250, 500, 1000, 2500, 5000, 10000 }
local BIRDS = {
	{ id = "colonel", name = "Colonel Sanderson", power = 74, red = true },
	{ id = "machete", name = "Machete", power = 82, red = true },
	{ id = "abuela", name = "Abuela's Revenge", power = 63, red = true },
	{ id = "sunday", name = "Sunday Roast", power = 45, red = true },
	{ id = "bleach", name = "Bleach", power = 78, red = false },
	{ id = "tax", name = "Tax Evader", power = 69, red = false },
	{ id = "nugget", name = "Nugget", power = 52, red = false },
	{ id = "ghost", name = "Dockside Ghost", power = 85, red = false },
}
local TEXT = {
	en = {
		bet = "Place a bet", title = "NEXT FIGHT", stake = "Stake", wins = "wins", pays = "pays", cash = "Cash",
		help = "Left/Right bird   Up/Down stake   Enter/Cross bet   Backspace/Circle leave",
		poor = "Not enough cash", soon = "The birds go in", won = "wins the fight", you_won = "You win $%s", you_lost = "You lose $%s",
		no_bet = "No bet this time", yours = "YOUR BIRD", wait = "Next pair is on its way", refund = "Fight called off, stake returned",
		says = { "They circle", "A quick jump", "Feathers everywhere", "Good hit", "Back on its feet", "The crowd gets loud", "Neither gives way" },
		tired = "%s is getting tired", quits = "%s has had enough",
	},
	de = {
		bet = "Wette setzen", title = "NÄCHSTER KAMPF", stake = "Einsatz", wins = "Siege", pays = "zahlt", cash = "Bargeld",
		help = "Links/Rechts Hahn   Hoch/Runter Einsatz   Enter/Kreuz setzen   Rücktaste/Kreis weg",
		poor = "Nicht genug Bargeld", soon = "Die Hähne kommen rein", won = "gewinnt den Kampf", you_won = "Du gewinnst $%s", you_lost = "Du verlierst $%s",
		no_bet = "Diesmal keine Wette", yours = "DEIN HAHN", wait = "Das nächste Paar kommt", refund = "Kampf abgesagt, Einsatz zurück",
		says = { "Sie umkreisen sich", "Ein schneller Sprung", "Überall Federn", "Guter Treffer", "Wieder auf den Beinen", "Die Leute werden laut", "Keiner gibt nach" },
		tired = "%s wird müde", quits = "%s hat genug",
	},
}

local enabled = true
local clock = 0.0
local T: any = TEXT.en
local warned: { [string]: boolean } = {}
local function say(text: string)
	vise.log(LOG .. text)
end
local function call(name: string, sig: string, ...: any): ...any
	local r = table.pack(pcall(N, name, sig, ...))
	if r[1] then
		return table.unpack(r, 2, r.n)
	end
	if not warned[name] then
		warned[name] = true
		say("command failed: " .. name .. ": " .. tostring(r[2]))
	end
	return nil
end
local function yes(name: string, sig: string, ...: any): boolean
	local r = call(name, sig, ...)
	return r == true or r == 1
end
local function money(v: number): string
	local s = tostring(math.floor(v))
	while true do
		local t, n = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
		s = t
		if n == 0 then
			return s
		end
	end
end
local function valid(h: any): boolean
	return type(h) == "string" and h ~= ZERO and vise.native.handle_valid(h) and yes("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
end
local function where(h: any): (number?, number?, number?)
	local x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
	if type(x) == "number" and type(y) == "number" and type(z) == "number" and x == x and y == y and z == z then
		return x, y, z
	end
	return nil
end
local function stored(key: string): any
	local ok, v = pcall(vise.storage.get, key)
	return if ok then v else nil
end

-- Wins and losses per bird, kept between sessions.
local records: any = stored("records")
if type(records) ~= "table" then
	records = {}
end
local function record(b: any): (number, number)
	local r = records[b.id]
	if type(r) == "table" and type(r[1]) == "number" and type(r[2]) == "number" then
		return r[1], r[2]
	end
	-- A past to start with, in keeping with how good the bird is.
	local fights = 14 + #b.name
	local w = math.floor(fights * (b.power - 20) / 90 + 0.5)
	return w, fights - w
end

-- ---- The world -------------------------------------------------------------------------------

local pit: any = nil -- where the pit stands: x, y, z
local built: any = nil -- everything in the world: things, people, birds
local jobs: { any } = {}
local site_wait, gone = 0.0, 0
local scene: any = stored("scene4") -- what the look through the scene told: pair, from, to, heights, people
local match: any = nil
local phase, phase_t = "none", 0.0
local panel, side, stake_at = false, 1, 3
local bet: any = nil
local toast, toast_until = "", 0.0
local cash = 0
local paused = false
local blip: number? = nil
local last_near = false

local function tell(text: string, seconds: number?)
	toast, toast_until = text, clock + (seconds or 4.0)
end

local zb, nb = buffer.create(16), buffer.create(32)
local function ground(x: number, y: number, z: number): number?
	if yes("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", x, y, z, zb, nb) then
		local g = buffer.readf32(zb, 0)
		if g == g and math.abs(g) < 500 then
			return g
		end
	end
	return nil
end

-- A place in the ring: across and along, from its middle.
local function spot(u: number, v: number): (number, number)
	local c, w = math.cos(RING.turn), math.sin(RING.turn)
	return RING.x + u * c - v * w, RING.y + u * w + v * c
end
local function in_ring(x: number, y: number): boolean
	local c, w = math.cos(RING.turn), math.sin(RING.turn)
	local dx, dy = x - RING.x, y - RING.y
	return math.abs(dx * c + dy * w) < RING.wide + 0.2 and math.abs(dy * c - dx * w) < RING.long + 0.2
end
-- The floor of the ring once the hall is loaded, nil before.
local function hall(): number?
	local g = ground(RING.x, RING.y, RING.z + 1.0)
	return if g and math.abs(g - RING.z) < 0.45 then g else nil
end

local function drop(h: any, name: string)
	if valid(h) then
		local b = buffer.create(16)
		buffer.writestring(b, 0, h)
		call(name, "buf->", b)
	end
end
local function drop_ped(h: any)
	drop(h, "PED::DELETE_PED")
end

local function unpin()
	if blip then
		local b = buffer.create(16)
		buffer.writei32(b, 0, blip)
		call("MAP::REMOVE_BLIP", "buf->", b)
		blip = nil
	end
end
-- The sign on the map: a white rooster on red, with its own name. Without VISE's map tools it is the plain symbol of
-- a hideout, which is still easier to find than the small dollar sign it was before.
local ROOSTER = {
	"........................",
	"............r.r.........",
	"...........rrrrr........",
	"...........wwwwr........",
	"..........wwwwww........",
	"..........wwbwwwyy......",
	"..........wwwwwwyyy.....",
	"..........wwwwwrr.......",
	".g.g......wwwwwrr.......",
	"ggg.g....wwwwwwr........",
	"gggggg...wwwwwww........",
	".ggggggwwwwwwwww........",
	".gggggwwwwwwwwwww.......",
	"ggggggwwwwwwwwwww.......",
	".gggggwwwggggwwww.......",
	"..ggggwwggggggwww.......",
	"...ggwwwwggggwwww.......",
	".....wwwwwwwwwww........",
	"......wwwwwwwww.........",
	".......wwwwwww..........",
	".........y.y............",
	".........y.y............",
	"........yy.yy...........",
	"........................",
}
local HIDEOUT = 0x944E8C34
local PROPERTY = 0xFA79D23F
local sign_tries = 0
local sign: any = nil -- { sprite, style, text }: made once, kept until the script goes
local function made(f: any, ...: any): number?
	if type(f) ~= "function" then
		return nil
	end
	local ok, id = pcall(f, ...)
	return if ok and type(id) == "number" and id > 0 then id else nil
end
local function make_sign()
	local ui: any = vise.gameui or {}
	local map: any = ui.map or {}
	local ink = { ["."] = "\200\30\45\255", w = "\255\255\255\255", g = "\255\214\120\255", r = "\255\170\150\255", y = "\255\200\40\255", b = "\20\20\24\255" }
	local px = {}
	for _, row in ROOSTER do
		for c in string.gmatch(row, ".") do
			table.insert(px, ink[c])
		end
	end
	sign = { again = clock + 10 }
	sign.sprite = made(map.sprite_add, "feather_pit_rooster", { shape = "pin", fit = "inside", width = 24, height = 24, rgba = table.concat(px), rim = 6, rim_color = 0xFFFFFF, ground = 0xC81E2D })
	sign.style = made(map.style_add, "feather_pit", { parent = PROPERTY, sprite = sign.sprite or HIDEOUT, sprite_color = if sign.sprite then 0xFFFFFF else 0xFFC828, frame_color = 0x15242E })
	sign.text = made(ui.text_key, "Feather Pit")
	say(string.format("map sign: picture %s, style %s, name %s", tostring(sign.sprite ~= nil), tostring(sign.style ~= nil), tostring(sign.text ~= nil)))
end
local function drop_sign()
	if not sign then
		return
	end
	local ui: any = vise.gameui or {}
	local map: any = ui.map or {}
	if sign.style then
		pcall(map.style_remove, sign.style)
	end
	if sign.sprite then
		pcall(map.sprite_remove, sign.sprite)
	end
	if sign.text then
		pcall(ui.text_key_release, sign.text)
	end
	sign = nil
end
local function pin()
	unpin()
	if not sign then
		make_sign()
	end
	local p = pit or AREA
	local id = call("MAP::BLIP_ADD_FOR_COORDS", "u32,v3->i32", sign.style or PROPERTY, p.x, p.y, p.z)
	if type(id) ~= "number" or id == 0 then
		return
	end
	blip = id
	call("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, 0x52521B55) -- short range: not stuck to the edge of the radar
	if not sign.style then
		call("MAP::SET_BLIP_SPRITE", "i32,u32,b->", id, HIDEOUT, true)
	end
	if sign.text then
		call("MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, sign.text)
	end
end

-- Pays the stake back when a fight cannot be finished. Whoever just walks away has their bet settled.
local function settle()
	if bet and match then
		if bet.side == match.winner then
			call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, bet.pays)
		end
	elseif bet then
		call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, bet.stake)
	end
	bet = nil
end

local function tear_down(why: string)
	if not built then
		return
	end
	settle()
	for _, h in built.birds do
		drop_ped(h)
	end
	for _, h in built.people do
		drop_ped(h)
	end
	for _, h in built.things do
		drop(h, "OBJECT::DELETE_OBJECT")
	end
	call("STREAMING::REMOVE_ANIM_DICT", "u32->", DICT)
	built, match, jobs, panel, phase, scan = nil, nil, {}, false, "none", nil
	say("pit cleared: " .. why)
end

-- ---- Ordering people, birds and things, one after the other ------------------------------------

local function ours(h: any): boolean
	if h == call("PLAYER::PLAYER_PED_ID", "->h") then
		return true
	end
	return built ~= nil and (table.find(built.birds, h) ~= nil or table.find(built.people, h) ~= nil or table.find(built.things, h) ~= nil)
end
local function look_for(j: any): any
	local h: any
	if j.thing then
		h = call("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", j.x, j.y, j.z, 0.8, j.model[1], 0, false)
	else
		local out = buffer.create(16)
		if not yes("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", j.x, j.y, j.z + 0.4, 1.6, true, true, out, true, true, true, true) then
			return nil
		end
		h = buffer.tostring(out)
		if valid(h) and call("ENTITY::GET_ENTITY_MODEL", "h->u32", h) ~= j.model[2] then
			return nil
		end
	end
	return if valid(h) and not ours(h) then h else nil
end
local function put(h: any, x: number, y: number, z: number, heading: number)
	call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, x, y, z, false, false, false, -1.0)
	call("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, heading)
end
local function show(h: any, on: boolean)
	call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, on)
	call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, if on then 255 else 0, false)
end
local function work(dt: number)
	local j = jobs[1]
	if not j then
		return
	end
	j.t = (j.t or 0) + dt
	if not j.sent then
		if j.thing then
			call("STREAMING::REQUEST_MODEL", "u64->", j.model[1])
			if not yes("STREAMING::HAS_MODEL_LOADED", "u64->b", j.model[1]) then
				if j.t > 8 then
					table.remove(jobs, 1)
				end
				return
			end
			j.sent = call("VISE::_CREATE_OBJECT", "u64,v3,b->i32", j.model[1], j.x, j.y, j.z, false) == 1
		else
			j.sent = call("VISE::_CREATE_PED", "u64,v3,f32->i32", j.model[1], j.x, j.y, j.z + 0.1, j.heading) == 1
		end
		if j.t > 10 then
			table.remove(jobs, 1)
			say("not possible: " .. j.model[1])
		end
		return
	end
	local h = look_for(j)
	if h then
		table.remove(jobs, 1)
		call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
		j.done(h)
	elseif j.t > 12 then
		table.remove(jobs, 1)
		say("did not appear: " .. j.model[1])
	end
end

local function build()
	built = { birds = {}, people = {}, things = {}, home = {}, tall = 1.0 }
	call("STREAMING::REQUEST_ANIM_DICT", "u32->", DICT)
	local places = {}
	for _, v in { -0.8, 0.8, -2.4, 2.4, 0.0 } do
		for _, u in { -2.95, 2.95, -3.7 } do
			local x, y = spot(u, v)
			local g = ground(x, y, pit.z + 1.9)
			-- Free floor only: a table or a crate would be higher.
			if g and math.abs(g - pit.z) < 0.25 and (u ~= -3.7 or v == 0.0) and #places < #SPECS then
				table.insert(places, { x = x, y = y, z = g, face = RING.turn + (if u < 0 then -1 else 1) * math.pi / 2 })
			end
		end
	end
	for k, s in places do
		table.insert(jobs, { model = CROWD[(k - 1) % #CROWD + 1], x = s.x, y = s.y, z = s.z + 1.0, heading = s.face, done = function(h: any)
			table.insert(built.people, h)
			built.home[h] = { x = s.x, y = s.y, z = s.z, face = s.face, act = ACTS[k % #ACTS + 1], spec = 0 }
			call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
			call("PED::SET_PED_FLEE_ATTRIBUTES", "h,i32,b->", h, 0x7FF, false)
			call("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, s.face)
			show(h, scene ~= nil)
		end })
	end
	if #places < 5 then
		say("only " .. #places .. " places are free by the ring")
	end
end
local function order_bird(model: any, k: number, n: number)
	local x, y = spot(if n > 2 then (k % 2) - 0.5 else 0.0, if n > 2 then k - 2.5 else (if k == 1 then 2.5 else -2.5))
	local a = RING.turn + (if k == 1 then math.pi else 0.0)
	table.insert(jobs, { model = model, x = x, y = y, z = pit.z + 0.1, heading = a, done = function(h: any)
		built.birds[k] = h
		show(h, false)
		call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
		call("PED::SET_PED_FLEE_ATTRIBUTES", "h,i32,b->", h, 0, false)
		call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", h, true)
	end })
end
local function clear_birds()
	if built then
		for _, h in built.birds do
			drop_ped(h)
		end
		built.birds = {}
	end
end

-- ---- The clips -----------------------------------------------------------------------------------

-- Settings of the command, read from the game: dictionary and clip at 0x08 and 0x0C, start, rate and weight at 0x10,
-- 0x14 and 0x18, blends at 0x20, 0x24 and 0x50, time at 0x28, flags at 0x38 (1 goes round, 2 holds the end), the scene's
-- place at 0x58 (metres) and its turn at 0x68, 0x6C and 0x70 (radians).
local function play(h: any, clip: number, start: number, blend: number, z: number, flags: number?)
	local p = buffer.create(0x100)
	buffer.writeu32(p, 0x08, DICT)
	buffer.writeu32(p, 0x0C, clip)
	buffer.writef32(p, 0x10, start)
	buffer.writef32(p, 0x14, 1.0)
	buffer.writef32(p, 0x18, 1.0)
	buffer.writef32(p, 0x20, blend)
	buffer.writef32(p, 0x24, 0.25)
	buffer.writei32(p, 0x28, -1)
	buffer.writeu32(p, 0x38, flags or 2)
	buffer.writef32(p, 0x50, blend)
	buffer.writef32(p, 0x58, STAGE.x)
	buffer.writef32(p, 0x5C, STAGE.y)
	buffer.writef32(p, 0x60, z)
	buffer.writef32(p, 0x70, RING.turn)
	call("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", h, p)
end

local STEPS = 63 -- one look every two seconds
local scan: any = nil
-- When do two of them fight? Both low, inside the ring and close together, but not in one and the same place: that is
-- where all of them wait before they are carried in.
local function read_pair(s: any, a: number, b: number): any
	local low = 1e9
	for i = 1, STEPS do
		local p, q = s[i][a], s[i][b]
		if p and q and in_ring(p[1], p[2]) and in_ring(q[1], q[2]) then
			low = math.min(low, p[3], q[3])
		end
	end
	local best: any, run, from, miss = nil, 0, 1, 0
	for i = 1, STEPS do
		local p, q = s[i][a], s[i][b]
		local ok = false
		if p and q and in_ring(p[1], p[2]) and in_ring(q[1], q[2]) then
			local d = math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
			ok = d > 0.2 and d < 4.8 and math.min(p[3], q[3]) < low + 0.35 and math.max(p[3], q[3]) < low + 1.2
		end
		if ok then
			if run == 0 then
				from = i
			end
			run, miss = run + 1 + miss, 0
			if not best or run > best.run then
				best = { a = a, b = b, run = run, from = (from - 1) / STEPS, to = (from + run - 2) / STEPS, low = low }
			end
		elseif run > 0 then
			miss += 1
			if miss > 1 then
				run, miss = 0, 0
			end
		end
	end
	return best
end
local function read_scan(s: any): any
	local best: any = nil
	for a = 1, 3 do
		for b = a + 1, 4 do
			local f = read_pair(s, a, b)
			if f and f.run >= 4 then
				say(string.format("birds %d and %d are at each other from %.0f to %.0f s", a, b, f.from * CLIP_S, f.to * CLIP_S))
				if not best or f.run > best.run then
					best = f
				end
			end
		end
	end
	return best
end
-- Who of the scene's people can be used here: on the floor, outside the ring, and not walking about.
local function read_people(s: any, f: any): { any }
	local good, lifts = {}, {}
	local first, last = math.floor(f.from * STEPS) + 1, math.min(STEPS, math.ceil(f.to * STEPS))
	for k = 1, #SPECS do
		local at: any, ok, way, why = nil, true, 0.0, ""
		for i = first, last do
			local p = s[i][4 + k]
			if not p then
				ok, why = false, "not there"
				break
			end
			at = at or p
			way = math.max(way, math.sqrt((p[1] - at[1]) ^ 2 + (p[2] - at[2]) ^ 2))
			if in_ring(p[1], p[2]) or math.sqrt((p[1] - pit.x) ^ 2 + (p[2] - pit.y) ^ 2) > 8 then
				ok, why = false, "place"
			end
		end
		if ok and at then
			local g = ground(at[1], at[2], pit.z + 1.9)
			if not g or math.abs(g - pit.z) > 0.3 then
				ok, why = false, "no floor"
			elseif way > 1.2 then
				ok, why = false, "walks"
			else
				table.insert(lifts, g + built.tall - at[3])
				table.insert(good, { spec = k, x = at[1], y = at[2] })
			end
		end
		if at then
			say(string.format("person %d: %.1f %.1f %.2f, moves %.1f%s", k, at[1], at[2], at[3], way, if ok then "" else ", not used: " .. why))
		end
	end
	table.sort(lifts)
	local lift = lifts[(#lifts + 1) // 2] or 0.0
	for _, g in good do
		g.lift = lift
	end
	return good
end
local function scan_all(i: number)
	for k = 1, 4 do
		play(built.birds[k], COCKS[k], (i - 1) / STEPS, 0.0, STAGE.z)
	end
	for k, h in built.people do
		play(h, SPECS[k][1], (i - 1) / STEPS, 0.0, STAGE.z)
	end
end
local function scan_step(dt: number): boolean
	if not scan then
		scan = { at = 1, t = 0.0, points = {} }
		local h = built.people[1]
		if h then
			local _, _, hz = where(h)
			built.tall = if hz then math.clamp(hz - built.home[h].z, 0.8, 1.2) else 1.0
		end
		scan_all(1)
		return false
	end
	scan.t += dt
	if scan.t < 0.2 then
		return false
	end
	local row = {}
	for k = 1, 4 + #built.people do
		local x, y, z = where(if k <= 4 then built.birds[k] else built.people[k - 4])
		if x and y and z then
			row[k] = { x, y, z }
		end
	end
	scan.points[scan.at] = row
	scan.at += 1
	scan.t = 0.0
	if scan.at <= STEPS then
		scan_all(scan.at)
		return false
	end
	local found = read_scan(scan.points)
	if found then
		found.lift = pit.z + STAND - found.low
		found.people = read_people(scan.points, found)
		say(string.format("clips: birds %d and %d, %.2f to %.2f, lift %.2f, %d people", found.a, found.b, found.from, found.to, found.lift, #found.people))
		scene = found
		pcall(vise.storage.set, "scene4", scene)
	else
		scene = { free = true, people = {} }
		for i = 1, STEPS, 6 do
			local line = ""
			for k = 1, 4 do
				local p = scan.points[i][k]
				line ..= if p then string.format(" | %.1f %.1f %.1f", p[1] - RING.x, p[2] - RING.y, p[3]) else " | -"
			end
			say(string.format("at %.0f s%s", (i - 1) / STEPS * CLIP_S, line))
		end
		say("the scene did not bring two birds together, they move on their own this time")
	end
	scan = nil
	return true
end

-- ---- A fight -----------------------------------------------------------------------------------

local function chance(a: any, b: any): number
	return 1 / (1 + math.exp((b.power - a.power) / 16))
end
local function odds(p: number): number
	return math.clamp(math.floor(0.93 / p * 20 + 0.5) / 20, 1.1, 8)
end
-- How much each has left over the fight: falls in steps, the loser ends at nothing.
local function curve(length: number, last: number): { any }
	local steps, sum, t = {}, 0.0, 2.0
	while t < length - 2 do
		local w = 0.4 + math.random()
		sum += w
		table.insert(steps, { t, w })
		t += 1.6 + math.random() * 2.4
	end
	table.insert(steps, { length, 1.2 })
	sum += 1.2
	for _, s in steps do
		s[2] = s[2] / sum * (1 - last)
	end
	return steps
end
local function left(steps: { any }, t: number): number
	local v = 1.0
	for _, s in steps do
		v -= s[2] * math.clamp((t - s[1]) / 0.4, 0, 1)
	end
	return math.clamp(v, 0, 1)
end
local last_pair = ""
local function new_match()
	local reds, blues = {}, {}
	for _, b in BIRDS do
		table.insert(if b.red then reds else blues, b)
	end
	local r, b
	repeat
		r, b = reds[math.random(#reds)], blues[math.random(#blues)]
	until r.id .. b.id ~= last_pair
	last_pair = r.id .. b.id
	local p = chance(r, b)
	local winner = if math.random() < p then 1 else 2
	local length = 38 + math.random() * 16
	local ends = { 0.0, 0.0 }
	ends[winner] = 0.18 + math.random() * 0.4
	if not scene.free then
		length = math.clamp((scene.to - scene.from) * CLIP_S - 0.5, 8, length)
	end
	match = {
		birds = { r, b }, odds = { odds(p), odds(1 - p) }, winner = winner, length = length,
		curves = { curve(length, ends[1]), curve(length, ends[2]) }, swap = math.random() < 0.5, line = "", line_at = 0.0, step = 0.0,
	}
end
local function go(name: string)
	phase, phase_t = name, 0.0
end
local function start_clips()
	if scene.free then
		return
	end
	local a, b = built.birds[1], built.birds[2]
	if match.swap then
		a, b = b, a
	end
	local span = scene.to - scene.from
	local need = math.min(span, match.length / CLIP_S)
	match.clip_from = scene.from + math.random() * (span - need)
	match.clip_until = phase_t + (scene.to - match.clip_from) * CLIP_S - 0.5
	play(a, COCKS[scene.a], match.clip_from, 0.2, STAGE.z + scene.lift)
	play(b, COCKS[scene.b], match.clip_from, 0.2, STAGE.z + scene.lift)
	for _, h in built.people do
		local s = built.home[h].part
		if s then
			play(h, SPECS[s.spec][1], match.clip_from, 0.5, STAGE.z + s.lift)
		end
	end
end
local function walk(h: any, x: number, y: number, speed: number)
	-- Speed and time share a cell; without a time the game drops the order.
	local b = buffer.create(8)
	buffer.writef32(b, 0, speed)
	buffer.writei32(b, 4, 6000)
	local pace = buffer.readu32(b, 0) + buffer.readu32(b, 4) * 4294967296
	call("TASK::TASK_GO_STRAIGHT_TO_COORD", "h,v3,u64,i32,f32,i32,i32,i32,i32,i32->", h, x, y, pit.z, pace, 0, 40000.0, 0, 0, 0, 0, 0)
end
-- Without the clips: around each other, in and out.
local function circle()
	match.step = phase_t + 0.9
	match.turn = (match.turn or 0) + 0.9
	local r = if math.random() < 0.5 then 0.25 else 0.7
	for k = 1, 2 do
		local a = match.turn + k * math.pi
		walk(built.birds[k], pit.x + r * math.cos(a), pit.y + r * math.sin(a), 2.0)
	end
end
local function finish()
	local w = match.winner
	local win, lose = match.birds[w], match.birds[3 - w]
	for k = 1, 2 do
		if not scene.free then
			for _, c in { scene.a, scene.b } do
				call("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", built.birds[k], DICT, COCKS[c], -4.0)
			end
		end
	end
	local a = math.random() * 2 * math.pi
	local ex, ey = spot(1.4 * math.cos(a), 2.6 * math.sin(a))
	walk(built.birds[3 - w], ex, ey, 3.0)
	walk(built.birds[w], pit.x, pit.y, 1.0)
	local ww, wl = record(win)
	local lw, ll = record(lose)
	records[win.id], records[lose.id] = { ww + 1, wl }, { lw, ll + 1 }
	pcall(vise.storage.set, "records", records)
	if bet then
		match.paid = if bet.side == w then bet.pays else 0
		match.stake = bet.stake
		say(string.format("%s beat %s, stake %d, paid %d", win.name, lose.name, bet.stake, match.paid))
		settle()
	end
	for i, h in built.people do
		if i % 3 ~= 0 and not built.home[h].part then
			call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH", "h,u32,i32,b,b,f32,b->", h, vise.joaat("stand_cheer"), -1, true, false, 0.0, false)
		end
	end
	go("result")
end
local function calm_down()
	for _, h in built.people do
		local home = built.home[h]
		if home.part then
			play(h, SPECS[home.part.spec][2], 0.0, 0.5, STAGE.z + home.part.lift, 1)
		else
			call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH", "h,u32,i32,b,b,f32,b->", h, vise.joaat(home.act), -1, true, false, 0.0, false)
		end
	end
end
-- Everybody to their place: the scene's own where it fits, a free one by the ring otherwise.
local function seat_people()
	local parts = (scene and scene.people) or {}
	for k, h in built.people do
		local home = built.home[h]
		home.part = parts[k]
		if not home.part then
			-- Nobody of the scene may stand there already.
			local free = true
			for _, s in parts do
				free = free and math.sqrt((s.x - home.x) ^ 2 + (s.y - home.y) ^ 2) > 0.7
			end
			call("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", h, DICT, SPECS[k][1], -8.0)
			put(h, home.x, home.y, home.z + built.tall, home.face)
			show(h, free)
			call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, free, true, false)
		else
			show(h, true)
		end
	end
	calm_down()
end

-- ---- Betting --------------------------------------------------------------------------------------

local function pressed(keys: { any }, pads: { string }): boolean
	for _, k in keys do
		local ok, r = pcall(vise.input.just_pressed, k)
		if ok and r then
			return true
		end
	end
	for _, p in pads do
		local ok, r = pcall(vise.input.pad_just_pressed, p)
		if ok and r then
			return true
		end
	end
	return false
end
local BLOCK = {}
for _, name in {
	"INPUT_PHONE", "INPUT_JUMP", "INPUT_ENTER", "INPUT_ATTACK", "INPUT_ATTACK2", "INPUT_AIM", "INPUT_RELOAD", "INPUT_DUCK", "INPUT_COVER",
	"INPUT_SPRINT", "INPUT_MELEE_ATTACK", "INPUT_MELEE_ATTACK_LIGHT", "INPUT_MELEE_ATTACK_HEAVY", "INPUT_MELEE_ATTACK_ALTERNATE",
	"INPUT_OPEN_WHEEL_MENU", "INPUT_SELECT_WEAPON", "INPUT_NEXT_WEAPON", "INPUT_PREV_WEAPON", "INPUT_SELECT_NEXT_WEAPON",
	"INPUT_SELECT_PREV_WEAPON", "INPUT_QUICK_EQUIP_ITEM", "INPUT_TOGGLE_HOLSTER", "INPUT_PICKUP",
} do
	table.insert(BLOCK, vise.joaat(name))
end
local function purse(): number
	local v = call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, 0)
	return if type(v) == "number" and v >= 0 then v else 0
end
local function place_bet()
	local stake = STAKES[stake_at]
	local before = purse()
	if before < stake then
		tell(T.poor, 2.5)
		return
	end
	local after = call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, -stake)
	-- Only a stake that really left the wallet is a bet.
	if type(after) ~= "number" or after > before - stake then
		say("the wallet did not take the stake")
		tell(T.poor, 2.5)
		return
	end
	bet = { side = side, stake = stake, pays = math.floor(stake * match.odds[side] + 0.5) }
	match.mine = side
	cash = after
	panel = false
	go("ready")
end
local function betting()
	if not panel then
		if last_near and pressed({ "E" }, { "DPAD_RIGHT" }) then
			panel, side, cash = true, 1, purse()
		end
		return
	end
	for _, h in BLOCK do
		call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false)
	end
	if not last_near or pressed({ 8 }, { "B" }) then
		panel = false
	elseif pressed({ 37 }, { "DPAD_LEFT" }) then
		side = 1
	elseif pressed({ 39 }, { "DPAD_RIGHT" }) then
		side = 2
	elseif pressed({ 38 }, { "DPAD_UP" }) then
		stake_at = math.min(#STAKES, stake_at + 1)
	elseif pressed({ 40 }, { "DPAD_DOWN" }) then
		stake_at = math.max(1, stake_at - 1)
	elseif pressed({ 13, "E" }, { "A" }) then
		place_bet()
	end
end

-- ---- Frame by frame ---------------------------------------------------------------------------------

local function birds_there(n: number): boolean
	for k = 1, n do
		if not built.birds[k] or not valid(built.birds[k]) then
			return false
		end
	end
	return true
end
local function run(dt: number)
	phase_t += dt
	work(dt)
	if phase == "none" then
		if #jobs > 0 then
			return
		end
		if scene == nil then
			for k = 1, 4 do
				order_bird(RED_MODEL, k, 4)
			end
			go("measure")
		elseif not yes("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", DICT) then
			if phase_t > 60 then
				say("the fight clips did not load")
				scene = { free = true, people = {} }
			end
		else
			seat_people()
			go("pair")
		end
	elseif phase == "measure" then
		if #jobs > 0 or not yes("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", DICT) then
			if phase_t > 60 then
				say("the fight clips did not load")
				scene = { free = true, people = {} }
				jobs = {}
				clear_birds()
				seat_people()
				go("pair")
			end
		elseif not birds_there(4) then
			scene = { free = true, people = {} }
			clear_birds()
			seat_people()
			go("pair")
		elseif phase_t > 1.5 and scan_step(dt) then
			clear_birds()
			seat_people()
			go("pair")
		end
	elseif phase == "pair" then
		if not match then
			clear_birds()
			new_match()
			order_bird(RED_MODEL, 1, 2)
			order_bird(BLUE_MODEL, 2, 2)
		elseif #jobs == 0 then
			if birds_there(2) then
				for k = 1, 2 do
					-- In their corners until the fight.
					local x, y = spot(0.0, if k == 1 then 2.3 else -2.3)
					put(built.birds[k], x, y, pit.z + STAND, RING.turn + (if k == 1 then math.pi else 0.0))
					call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", built.birds[k], true)
					show(built.birds[k], true)
				end
				calm_down()
				go("bets")
			else
				match = nil
				if phase_t > 60 then
					tear_down("no birds")
					site_wait = clock + 60
				end
			end
		end
	elseif phase == "bets" then
		if not birds_there(2) then
			match = nil
			panel = false
			go("pair")
			return
		end
		betting()
		-- Nobody has to bet: the evening goes on without you.
		if phase == "bets" and not panel and phase_t > 45 then
			go("ready")
		end
	elseif phase == "ready" then
		if phase_t > 2.5 then
			go("fight")
			for k = 1, 2 do
				call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", built.birds[k], false)
			end
			start_clips()
		end
	elseif phase == "fight" then
		if not birds_there(2) then
			if bet then
				call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, bet.stake)
				bet = nil
				tell(T.refund, 5)
			end
			match = nil
			go("pair")
			return
		end
		if scene.free then
			if phase_t >= match.step then
				circle()
			end
		elseif phase_t >= match.clip_until then
			start_clips()
		end
		if phase_t >= match.line_at then
			match.line_at = phase_t + 5 + math.random() * 3
			local weak = 0
			for k = 1, 2 do
				if left(match.curves[k], phase_t) < 0.3 then
					weak = k
				end
			end
			match.line = if weak > 0 and math.random() < 0.6 then string.format(T.tired, match.birds[weak].name) else T.says[math.random(#T.says)]
		end
		if phase_t >= match.length then
			finish()
		end
	elseif phase == "result" then
		if phase_t > 9 then
			match = nil
			go("pair")
		end
	end
end

local slow = 0.0
local allowed = false
local function tick(dt: number)
	clock += dt
	slow -= dt
	if slow <= 0 then
		slow = 0.25
		allowed = enabled and not yes("VISE::_IS_MISSION_ACTIVE", "->b") and not yes("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b")
		paused = (tonumber(call("MISC::_GET_PAUSE_STATE_FLAGS", "->i32")) or 0) > 0
		local id = call("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
		T = if id == 2 then TEXT.de else TEXT.en
	end
	local me = call("PLAYER::PLAYER_PED_ID", "->h")
	local x, y, z
	if valid(me) then
		x, y, z = where(me)
	end
	if not allowed or not x or not y or not z then
		tear_down(if not enabled then "switched off" elseif not allowed then "mission" else "no player")
		unpin()
		last_near = false
		return
	end
	if not blip then
		pin()
	elseif sign and not (sign.style and sign.text) and clock > sign.again and sign_tries < 6 then
		-- The map's styles can come later than the player.
		sign_tries += 1
		unpin()
		drop_sign()
		pin()
	end
	local p = pit or AREA
	local d = math.sqrt((x - p.x) ^ 2 + (y - p.y) ^ 2)
	if built then
		last_near = d < 7.5 and math.abs(z - pit.z) < 4 and not yes("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", me, false, false, false)
		if d > FAR then
			tear_down("you left")
			return
		end
		if paused then
			return
		end
		if clock >= site_wait then
			-- The hall can go while you are still not far away.
			site_wait = clock + 1
			gone = if hall() then 0 else gone + 1
			if gone > 2 then
				gone = 0
				tear_down("the hall is gone")
				return
			end
		end
		run(dt)
	elseif d < NEAR and clock >= site_wait and not paused then
		site_wait = clock + 1
		local floor = hall()
		if floor then
			pit = { x = RING.x, y = RING.y, z = floor }
			say(string.format("the ring is there, floor %.2f", floor))
			gone = 0
			build()
			go("none")
		end
	end
end

-- ---- What you see --------------------------------------------------------------------------------------

local TEAL, YELLOW, WHITE, GREY = { 0.25, 0.85, 0.78 }, { 0.98, 0.80, 0.22 }, { 1, 1, 1 }, { 0.72, 0.74, 0.78 }
local fonts: { [string]: any } = {}
local function font(px: number, bold: boolean): number
	px = math.clamp(math.floor(px + 0.5), 10, 90)
	local key = (if bold then "b" else "n") .. px
	if fonts[key] == nil then
		local ok, id = pcall(vise.ui.load_font, "FeatherPitFonts/" .. (if bold then "BarlowCondensed-Bold.ttf" else "Inter-Regular.ttf"), px)
		fonts[key] = if ok and id then id else 0
	end
	return fonts[key]
end
local function draw()
	if not built or paused or not allowed then
		return
	end
	local ui = vise.ui
	local sw, sh = ui.viewport_size()
	if sw < 320 or sh < 200 then
		return
	end
	local s = sh / 1080
	local function rect(x: number, y: number, w: number, h: number, c: any, a: number, r: number?)
		ui.draw_rect(x, y, w, h, c[1], c[2], c[3], a, (r or 0) * s)
	end
	-- align: 0 left, 0.5 middle, 1 right
	local function text(x: number, y: number, t: string, px: number, bold: boolean, c: any, align: number?)
		local f = font(px * s, bold)
		local w = ui.measure_text(t, f)
		ui.draw_text(x - w * (align or 0), y, t, c[1], c[2], c[3], 1, f)
		return w
	end
	local mid = sw / 2
	local dark = { 0.04, 0.05, 0.07 }
	if clock < toast_until then
		text(mid, sh * 0.70, toast, 30, true, WHITE, 0.5)
	end
	if not match or not last_near and phase ~= "fight" and phase ~= "result" then
		return
	end
	-- Your bird is teal, the other one yellow.
	local mine = match.mine or (if panel then side else 0)
	local function colour(k: number): any
		return if mine == 0 then (if k == 1 then YELLOW else TEAL) elseif k == mine then TEAL else YELLOW
	end
	if phase == "bets" and not panel then
		local t = "E / D-Pad >   " .. T.bet
		local w = ui.measure_text(t, font(24 * s, true)) + 40 * s
		rect(mid - w / 2, sh * 0.86, w, 44 * s, dark, 0.72, 8)
		text(mid, sh * 0.86 + 9 * s, t, 24, true, WHITE, 0.5)
	elseif phase == "bets" then
		local w, h = 720 * s, 300 * s
		local x, y = mid - w / 2, sh * 0.62
		rect(x, y, w, h, dark, 0.84, 12)
		text(mid, y + 14 * s, T.title, 26, true, GREY, 0.5)
		for k = 1, 2 do
			local b = match.birds[k]
			local cx = x + (if k == 1 then 20 else 370) * s
			local on = side == k
			rect(cx, y + 54 * s, 330 * s, 122 * s, if on then { 0.10, 0.22, 0.22 } else { 0.10, 0.11, 0.14 }, 0.95, 8)
			if on then
				rect(cx, y + 54 * s, 5 * s, 122 * s, TEAL, 1, 2)
			end
			text(cx + 18 * s, y + 62 * s, b.name, 32, true, if on then TEAL else WHITE)
			local won, lost = record(b)
			text(cx + 18 * s, y + 104 * s, string.format("%d-%d %s", won, lost, T.wins), 20, false, GREY)
			text(cx + 18 * s, y + 134 * s, string.format("%s %.2f", T.pays, match.odds[k]), 26, true, YELLOW)
		end
		local stake = STAKES[stake_at]
		text(x + 20 * s, y + 194 * s, string.format("%s  $%s", T.stake, money(stake)), 32, true, if cash >= stake then WHITE else { 0.95, 0.35, 0.3 })
		text(x + w - 20 * s, y + 194 * s, "> $" .. money(stake * match.odds[side]), 32, true, TEAL, 1)
		text(x + 20 * s, y + 234 * s, string.format("%s $%s", T.cash, money(cash)), 20, false, GREY)
		text(mid, y + 268 * s, T.help, 18, false, GREY, 0.5)
	elseif phase == "ready" then
		text(mid, sh * 0.12, T.soon, 34, true, WHITE, 0.5)
	elseif phase == "fight" or phase == "result" then
		local w, y = 330 * s, 40 * s
		for k = 1, 2 do
			local b, c = match.birds[k], colour(k)
			local x = if k == 1 then mid - w - 24 * s else mid + 24 * s
			local v = left(match.curves[k], if phase == "fight" then phase_t else 1e6)
			text(if k == 1 then x else x + w, y, b.name, 26, true, c, if k == 1 then 0 else 1)
			rect(x, y + 34 * s, w, 9 * s, dark, 0.7, 4)
			rect(if k == 1 then x + w * (1 - v) else x, y + 34 * s, w * v, 9 * s, c, 1, 4)
			if bet and k == mine then
				text(if k == 1 then x else x + w, y + 48 * s, string.format("%s  $%s", T.yours, money(bet.stake)), 18, false, WHITE, if k == 1 then 0 else 1)
			end
		end
		if phase == "fight" then
			text(mid, y + 74 * s, match.line, 22, false, WHITE, 0.5)
		else
			text(mid, sh * 0.16, match.birds[match.winner].name .. " " .. T.won, 40, true, WHITE, 0.5)
			text(mid, sh * 0.16 + 46 * s, string.format(T.quits, match.birds[3 - match.winner].name), 22, false, GREY, 0.5)
			if match.paid == nil then
				text(mid, sh * 0.16 + 80 * s, T.no_bet, 22, false, GREY, 0.5)
			elseif match.paid > 0 then
				text(mid, sh * 0.16 + 80 * s, string.format(T.you_won, money(match.paid)), 34, true, TEAL, 0.5)
			else
				text(mid, sh * 0.16 + 80 * s, string.format(T.you_lost, money(match.stake)), 34, true, YELLOW, 0.5)
			end
		end
	end
end

vise.events.on("feather_pit:config", function(payload: any)
	if type(payload) == "table" and type(payload.enabled) == "boolean" then
		enabled = payload.enabled
	end
end)
vise.on_tick(tick)
vise.ui.on_hud(draw)
vise.on_unload(function()
	tear_down("unload")
	unpin()
	drop_sign()
end)
say("ready")
