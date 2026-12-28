-- A made-up world: it checks every value that goes into the game and moves four birds the way the clips might.
local W = { t = 0, x = -5200, y = -3023, z = 3, cash = 5000, mission = false, ents = {}, n = 1, keys = {}, log = {}, mode = "clips", drawn = {}, store = {}, blips = 0, lost = false }
local ZERO = string.rep("\0", 16)
local function num(v) assert(type(v) == "number" and v == v and math.abs(v) < 1e6, "bad number " .. tostring(v)) return v end
local function H(n) local b = buffer.create(16) buffer.writeu32(b, 0, n) buffer.writeu32(b, 8, 7) return buffer.tostring(b) end
local ME = H(1)
local function add(kind, model, x, y, z, a) W.n += 1 local h = H(W.n) W.ents[h] = { h = h, kind = kind, model = model, x = num(x), y = num(y), z = num(z), a = num(a) } return h end
local function E(h) local e = W.ents[h] assert(e, "command to something that is gone") return e end
local F = {}
local CLIPS = { [0x96E8A6E7] = 3, [0xAA26CD63] = 4 }
F["PLAYER::PLAYER_PED_ID"] = function() return ME end
F["ENTITY::DOES_ENTITY_EXIST"] = function(h) return h == ME or W.ents[h] ~= nil end
local RX, RY, TURN = -5251.838, -3027.455, 0.75046
-- The scene as it was seen in the game: all in one place, carried up high, put down at the two ends, then the fight.
local SEEN = {{0.48,-0.91,-0.30,-0.44,1.09,-0.30},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.00,-0.01,0.01,-0.00,-0.00,0.00},{-0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.01,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{0.01,-0.00,0.00,-0.00,-0.00,0.00},{0.00,-0.00,0.00,-0.00,-0.00,0.00},{-0.01,-0.02,0.04,-0.00,-0.00,0.00},{0.01,-0.01,0.12,-0.00,-0.00,0.00},{0.02,-0.01,0.10,-0.00,-0.00,0.00},{-0.01,-0.02,0.14,-0.00,-0.00,0.00},{-0.04,-0.02,0.16,-0.00,-0.00,0.00},{-0.07,0.03,0.16,-0.00,-0.00,0.00},{-0.01,-0.01,0.16,-0.00,-0.00,0.00},{-0.00,-0.01,0.16,-0.04,0.00,0.00},{0.01,0.05,0.18,-0.03,-0.00,-0.00},{-0.04,0.24,0.19,-0.01,-0.04,0.00},{-0.07,0.32,0.20,-0.01,-0.01,0.00},{-0.12,0.40,0.17,0.00,0.25,0.02},{-0.09,0.55,0.04,-0.02,0.29,0.00},{-0.10,0.68,0.30,-0.07,0.36,-0.05},{-0.04,0.78,0.77,-0.17,0.51,-0.10},{0.26,0.69,1.23,-0.31,0.73,0.33},{0.47,0.75,1.41,-0.37,0.78,0.71},{0.61,1.00,1.71,-0.49,0.76,0.71},{0.87,1.28,1.76,-0.58,0.84,0.67},{1.50,1.41,1.56,-0.55,1.03,0.61},{1.92,1.39,1.21,-0.80,1.16,0.67},{2.29,1.21,1.08,-0.95,1.22,0.73},{2.56,0.60,1.01,-1.15,1.18,0.72},{2.61,-0.40,1.02,-1.37,0.97,0.68},{2.38,-1.20,1.07,-1.57,0.73,0.76},{2.48,-1.85,1.05,-1.81,0.51,0.71},{1.91,-2.21,1.03,-1.86,0.23,0.63},{1.76,-2.03,1.07,-1.50,-0.17,0.87},{1.80,-1.87,1.28,-1.48,-0.23,0.87},{1.59,-2.20,1.09,-1.39,-0.60,0.77},{0.78,-2.87,1.10,-1.36,-0.91,0.76},{0.58,-3.30,1.02,-1.26,-1.09,0.80},{0.21,-4.00,1.17,-1.12,-1.19,0.80},{0.11,-4.66,1.54,-1.11,-1.31,0.80},{0.09,-5.17,1.95,-1.17,-1.44,0.86},{0.24,-6.04,1.68,-1.17,-1.49,0.83},{0.36,-6.68,1.64,-1.09,-1.46,0.77},{0.09,-6.89,1.98,-1.22,-1.48,0.76},{-0.33,-6.90,1.77,-1.28,-1.45,0.72},{0.19,-6.68,1.15,-1.19,-1.42,0.79},{0.65,-6.76,1.13,-1.08,-1.40,0.81},{0.42,-6.40,1.08,-1.01,-1.37,0.80},{0.15,-6.45,1.00,-1.08,-1.37,0.76},{0.16,-6.16,0.97,-1.26,-1.50,0.70},{-0.02,-5.97,1.14,-1.31,-1.52,0.68},{-0.15,-6.11,1.02,-1.21,-1.47,0.69},{-0.19,-6.19,0.58,-1.21,-1.56,0.70},{-0.20,-6.26,0.02,-1.13,-1.65,0.34},{-0.23,-6.10,-0.06,-1.08,-1.87,-0.17},{-0.24,-6.01,-0.06,-1.04,-2.00,-0.22},{-0.25,-5.95,-0.06,-0.98,-2.15,-0.22},{-0.25,-5.89,-0.06,-0.92,-2.29,-0.22},{-0.24,-5.76,-0.05,-0.86,-2.42,-0.22},{-0.24,-5.71,-0.06,-0.80,-2.59,-0.22},{-0.24,-5.58,-0.06,-0.69,-2.71,-0.22},{-0.24,-5.51,-0.06,-0.59,-2.84,-0.22},{-0.24,-5.40,-0.05,-0.47,-3.01,-0.21},{-0.23,-5.36,-0.05,-0.31,-3.17,-0.21},{-0.24,-5.21,-0.05,-0.12,-3.38,-0.21},{-0.24,-5.15,-0.05,-0.07,-3.42,-0.18},{-0.24,-4.99,-0.03,-0.04,-3.37,-0.16},{-0.46,-4.14,0.30,-0.17,-3.05,-0.17},{-0.56,-3.71,0.02,-0.20,-2.48,-0.12},{-0.05,-3.94,-0.10,0.00,-2.62,0.29},{-0.13,-3.85,-0.00,0.00,-2.71,0.07},{-0.22,-3.79,-0.01,-0.08,-2.81,-0.13},{-0.30,-3.92,0.01,0.10,-2.75,0.06},{-0.37,-4.03,0.11,0.18,-2.96,-0.16},{-0.11,-4.36,-0.12,0.00,-3.03,-0.16},{-0.40,-4.30,0.12,-0.33,-3.18,-0.11},{-0.42,-4.33,-0.09,0.11,-2.67,-0.15},{-0.09,-3.76,-0.03,0.63,-2.35,-0.15},{-0.01,-3.45,0.18,0.55,-2.42,0.05},{0.14,-3.61,-0.11,0.44,-2.41,-0.15},{0.27,-3.24,0.05,0.26,-2.48,-0.20},{-0.24,-3.93,0.02,0.27,-2.54,-0.18},{-0.83,-4.31,-0.03,0.04,-2.70,-0.08},{-0.76,-3.99,-0.09,-0.18,-2.87,-0.07},{-0.64,-3.97,-0.07,-0.30,-2.76,-0.13},{-0.64,-4.06,-0.07,-0.12,-2.89,0.13},{-0.81,-4.03,0.04,-0.19,-3.11,-0.12},{-0.94,-4.18,-0.07,-0.24,-3.07,-0.14},{-1.01,-4.02,-0.20,-0.24,-3.07,-0.37},{-1.51,-2.38,-0.46,-0.22,-2.99,-0.37}}
local function clip_at(k, t)
	if k < 3 or W.mode == "still" then return 0, 0, -0.08 end
	-- Two birds as they were seen in the game, 53 seconds of it.
	local i = math.floor((t - 40) * 2) + 1
	local r = SEEN[math.clamp(i, 1, #SEEN)]
	if i > #SEEN then return 0, 2, 1.1 end
	if k == 3 then return r[1], r[2], r[3] end
	return r[4], r[5], r[6]
end
F["ENTITY::GET_ENTITY_COORDS"] = function(h)
	if h == ME then return W.x, W.y, W.z end
	local e = E(h)
	if e.clip then
		local t = (e.start * 126.07 + (W.t - e.at) * e.rate)
		t = math.min(t, 126)
		local u, v, w = clip_at(e.clip, t)
		return e.ox + u * math.cos(TURN) - v * math.sin(TURN), e.oy + u * math.sin(TURN) + v * math.cos(TURN), e.oz + w
	end
	return e.x, e.y, e.z
end
F["ENTITY::GET_ENTITY_MODEL"] = function(h) return tonumber("0x" .. string.sub(E(h).model, 11)) end
F["VISE::_IS_MISSION_ACTIVE"] = function() return W.mission end
F["ANIMSCENE::_IS_CUTSCENE_PLAYING"] = function() return false end
F["MISC::_GET_PAUSE_STATE_FLAGS"] = function() return 0 end
F["CLOCK::GET_CLOCK_HOURS"] = function() return 22 end
F["LOCALIZATION::GET_CURRENT_LANGUAGE"] = function() return vise.joaat("de-de") - 4294967296 end
F["ENTITY::GET_ENTITY_ANIM_CURRENT_TIME"] = function(h, d, c) local e = E(h) if W.mute or e.clip ~= CLIPS[c] then return 0 end return math.min(1, e.start + (W.t - e.at) * e.rate / 126.07) end
F["ENTITY::GET_ENTITY_HEADING"] = function(h) return E(h).a end
F["ENTITY::SET_ENTITY_HEADING"] = function(h, a) E(h).a = num(a) end
F["TASK::TASK_START_SCENARIO_IN_PLACE_HASH"] = function(h, _, _, _, _, a) assert(math.abs(a - E(h).a) < 1e-6) if W.spin then E(h).a += math.pi end end
F["STREAMING::REQUEST_COLLISION_AT_COORD"] = function(x) num(x) W.asked = true end
F["MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD"] = function(x, y, z, a, b)
	num(x) num(y) num(z)
	if W.x > -5200 or (W.bad or 0) > 0 then W.bad = (W.bad or 0) - 1 return false end
	local dx, dy = x - RX, y - RY
	local v = dy * math.cos(TURN) - dx * math.sin(TURN)
	buffer.writef32(a, 0, if math.abs(v) > 2.9 and math.abs(v) < 3.4 and z > 3.2 then 3.31 else 2.27)
	return true
end
F["PATH::IS_POINT_ON_ROAD"] = function() return false end
F["INTERIOR::GET_INTERIOR_AT_COORDS"] = function() return 0 end
F["WATER::GET_WATER_HEIGHT_NO_WAVES"] = function() return false end
F["VEHICLE::GET_CLOSEST_VEHICLE"] = function() return ZERO end
F["PED::IS_PED_IN_ANY_VEHICLE"] = function() return false end
F["MAP::BLIP_ADD_FOR_COORDS"] = function(s, x, y, z) num(x) W.blips += 1 return 40 + W.blips end
F["MAP::REMOVE_BLIP"] = function(b) assert(buffer.readi32(b, 0) > 40) W.blips -= 1 end
F["MAP::_BLIP_SET_TEXT_BY_HASH"] = function(id, k) assert(id > 40 and k == 903) W.named = true end
F["MAP::BLIP_ADD_FOR_COORDS"] = function(s, x) num(x) W.blips += 1 W.style = s return 40 + W.blips end
W.signs, W.late = 0, 1
local function given(id) return function() if W.late > 0 then return nil, "not_ready" end W.signs += 1 return id end end
local function back(id) return function(h) assert(h == id) W.signs -= 1 return true end end
local MAP = { style_remove = back(902), sprite_remove = back(901) }
function MAP.sprite_add(_, o) assert(#o.rgba == o.width * o.height * 4 and o.shape == "pin" and o.fit == "inside") return given(901)() end
function MAP.style_add(_, o) assert(o.parent and o.sprite) local id, e = given(902)() W.late -= 1 return id, e end
F["VISE::_ADD_CASH"] = function(w, d) assert(w == 0x96F2DE61 and d == math.floor(d)) if W.refuse and d < 0 then return -1 end W.cash += d assert(W.cash >= 0) return W.cash end
F["STREAMING::HAS_ANIM_DICT_LOADED"] = function(d) assert(d == 0x938BAACE) return true end
F["STREAMING::IS_MODEL_VALID"] = function() return true end
F["STREAMING::HAS_MODEL_LOADED"] = function() return true end
F["MISC::GET_MODEL_DIMENSIONS"] = function(m, a, b) buffer.writef32(a, 0, -.6) buffer.writef32(b, 0, .6) buffer.writef32(b, 4, .5) buffer.writef32(b, 8, .6) end
F["VISE::_CREATE_OBJECT"] = function(m, x, y, z) if not W.lost then add("thing", m, x, y, z, 0) end return 1 end
F["VISE::_CREATE_PED"] = function(m, x, y, z, a) if not W.lost then add("ped", m, x, y, z + (if m == "0x502A0DAC6F986643" or m == "0x3851359D5123190C" then 0.2 else 0), a) end return 1 end
F["OBJECT::GET_CLOSEST_OBJECT_OF_TYPE"] = function(x, y, z, r, m) for h, e in W.ents do if e.model == m and math.abs(e.x - x) + math.abs(e.y - y) < .1 then return h end end return ZERO end
F["PED::GET_CLOSEST_PED"] = function(x, y, z, r, _, _, out) local best, bd = nil, r for h, e in W.ents do if e.kind == "ped" then local d = math.sqrt((e.x - x) ^ 2 + (e.y - y) ^ 2) if d < bd then best, bd = h, d end end end if best then buffer.writestring(out, 0, best) return true end return false end
local function del(b) local h = buffer.tostring(b) E(h) W.ents[h] = nil end
F["PED::DELETE_PED"] = del
F["OBJECT::DELETE_OBJECT"] = del
F["ENTITY::SET_ENTITY_COORDS_NO_OFFSET"] = function(h, x, y, z) local e = E(h) e.x, e.y, e.z = num(x), num(y), num(z) end
for n, two in { { 0x06714277, 0x99ABB2F5 }, { 0xBCA5AEE1, 0x60B1C102 }, { 0x7C88AEA8, 0x76E0ED60 }, { 0x6AE60B63, 0xCE2D1BF7 }, { 0xB24F1A48, 0xE25D4457 }, { 0xC60F41C8, 0xA97F529C }, { 0x43C33D1E, 0xBFCC7F36 }, { 0x73F78831, 0x95E204D5 }, { 0x20C3A1A6, 0x731803B7 } } do CLIPS[two[1]] = 10 + n CLIPS[two[2]] = 10 + n end
F["TASK::PLAY_ENTITY_SCRIPTED_ANIM"] = function(h, p) local e = E(h)
	assert(buffer.readu32(p, 8) == 0x938BAACE) e.clip = assert(CLIPS[buffer.readu32(p, 12)]) e.rate = buffer.readf32(p, 20) assert(e.rate == 1 or e.rate == 3) if W.stuck then e.start = 0 else e.start = buffer.readf32(p, 16) end assert(e.start >= 0 and e.start <= 1) e.at = W.t
	assert(math.abs(buffer.readf32(p, 0x70) - TURN) < 1e-4 and buffer.readf32(p, 0x68) == 0) local fl = buffer.readu32(p, 0x38) assert(fl == 2)
	e.ox, e.oy, e.oz = num(buffer.readf32(p, 0x58)), num(buffer.readf32(p, 0x5c)), num(buffer.readf32(p, 0x60)) end
F["TASK::STOP_ANIM_TASK"] = function(h) E(h).clip = nil end
F["TASK::TASK_GO_STRAIGHT_TO_COORD"] = function(h, x, y, z, pace) E(h) num(x) num(y) assert(pace > 6000 * 4294967296 and pace < 6001 * 4294967296) W.walks = (W.walks or 0) + 1 end
F["ENTITY::SET_ENTITY_ALPHA"] = function(h, a) E(h).alpha = a end
vise = { gameui = { map = MAP, text_key = given(903), text_key_release = back(903) }, log = function(t) table.insert(W.log, t) if string.find(t, "failed") then error(t) end end,
	joaat = function(s) local h = 0 for i = 1, #s do h = bit32.band(h * 31 + string.byte(s, i), 0xffffffff) end return h end,
	native = { call = function(n, sig, ...)
		local f = F[n]
		local a = { ... }
		local want = 0
		for part in string.gmatch(string.match(sig, "^(.-)%->"), "[^,]+") do want += if part == "v3" then 3 else 1 end
		assert(select("#", ...) == want, n .. " got " .. select("#", ...) .. " values for " .. sig)
		for part in string.gmatch(string.match(sig, "^(.-)%->"), "[^,]+") do if part == "h" then assert(a[1] == ME or W.ents[a[1]], n .. ": gone") end break end
		if f then return f(...) end
	end, handle_valid = function(h) return h == ME or W.ents[h] ~= nil end },
	storage = { get = function(k) return W.store[k] end, set = function(k, v) W.store[k] = v end },
	input = { just_pressed = function(k) local r = W.keys[k] W.keys[k] = nil return r == true end, pad_just_pressed = function() return false end },
	events = { on = function(_, f) W.config = f end }, on_tick = function(f) W.tick = f end, on_unload = function(f) W.unload = f end,
	ui = { on_hud = function(f) W.hud = f end, load_font = function() return 3 end, viewport_size = function() return 3840, 2160 end, measure_text = function(t, f) assert(type(t) == "string") return #t * 10 end,
		draw_line = function(...) for _, v in { ... } do num(v) end end, draw_rect = function(...) for _, v in { ... } do num(v) end end, draw_text = function(x, y, t) num(x) num(y) table.insert(W.drawn, t) end } }
