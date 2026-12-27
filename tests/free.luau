local function step(sec) for i = 1, math.floor(sec * 60) do W.t += 1 / 60 W.tick(1 / 60) W.drawn = {} W.hud() end end
W.mode = "still" W.x = -5250 step(200)
local free = false for _, l in W.log do free = free or string.find(l, "move on their own", 1, true) ~= nil end
assert(free and (W.walks or 0) > 10 and W.store.scene4 == nil, "without usable clips the birds circle by themselves")
W.x = -4000 step(1) W.lost = true W.x = -5250 step(400) assert(next(W.ents) == nil, "nothing arrives: nothing hangs")
print("free: all fine")
