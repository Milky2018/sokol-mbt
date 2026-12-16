///|
test "thermal return cools both its approach and its bridge without cooling the furnace" {
  let g = fixture()
  g.room = 42
  g.collect(Loop)
  let grate = halls[42].p.add(v(9, 0, 7))
  let ramp = roads[50].point(0.25)
  let furnace = roads[51].point(0.25)
  g.p = grate
  g.frames(60)
  assert_true((g.heat - 28).abs() < 0.001)
  assert_true(g.support(ramp) is Some((_, Heat, _)))
  let door = roads[50].door()
  g.p = door.sub(east.mul(2))
  ignore(g.advance(east.mul(0.4)))
  assert_false(g.open(50))
  g.add_heat(100)
  ignore(g.advance(east.mul(0.4)))
  assert_true(g.open(50))
  assert_true(g.support(ramp) is Some((_, Dry, _)))
  assert_true(g.support(grate) is Some((_, Dry, _)))
  assert_true(g.support(furnace) is Some((_, Heat, _)))
}

///|
test "the circulation landing registers a local retry facing the cold service route" {
  let g = fixture()
  g.p = halls[39].p
  g.room = 39
  g.frames(1)
  assert_eq(g.rec.anchor, 39)
  g.p = halls[41].p
  g.room = 41
  g.hurt_tank(g.hp, g.p.add(east))
  assert_true(g.mode == Death)
  g.frames(182)
  assert_true(g.mode == Play && g.room == 39 && g.safe(g.p))
  assert_true(dir(g.yaw).dot(roads[47].axis) > 0.99)
  assert_false(g.has(Loop) || g.open(51))
}
