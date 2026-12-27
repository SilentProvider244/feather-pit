local function step(sec) for i = 1, math.floor(sec * 60) do W.t += 1 / 60 W.tick(1 / 60) W.drawn = {} W.hud() end end
W.mode = "still" W.x = -5250 step(200)
local free = false for _, l in W.log do free = free or string.find(l, "move on their own", 1, true) ~= nil end
assert(free and (W.walks or 0) > 10 and W.store.scene5 == nil, "without usable clips the birds circle by themselves")
W.x = -4000 step(1) W.lost = true W.x = -5250 step(400) assert(next(W.ents) == nil, "nothing arrives: nothing hangs")
print("free: all fine")
local function logged(t) for _, l in W.log do if string.find(l, t, 1, true) then return l end end return nil end
-- The game does not tell how far the clip is: played at its own speed, timed by the clock.
W.config({ enabled = false }) step(1) W.lost = false W.mode = "clips" W.mute = true W.log = {} NEW() W.x = -5250 step(200)
assert(logged("game tells the time: false") and logged("the birds fight from 7"), table.concat(W.log, "\n"))
-- The clip does not start where it should: noticed, and they move on their own.
W.x = -4000 step(1) W.mute = false W.stuck = true W.log = {} W.x = -5250 step(60)
assert(logged("instead of"), table.concat(W.log, "\n")) W.walks = 0 step(30) assert(W.walks > 10)
print("clock and jump: all fine")
