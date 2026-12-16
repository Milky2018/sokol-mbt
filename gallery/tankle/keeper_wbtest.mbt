///|
test "losing a Keeper winding cancels the warning and only stops that belt" {
  let g = fixture()
  g.room = 50
  g.arena = 50
  let f = enemy(50, Keeper, 0)
  g.foes.clear()
  g.foes.push(f)
  f.warn = 0.48
  let left = f.p.sub(east.mul(7))
  let right = f.p.add(east.mul(7))
  assert_true(g.feed_current(left).z > 0 && g.feed_current(right).z < 0)
  g.damage(f, 10, north, contact=left)
  assert_eq(f.warn, 0.0)
  assert_eq(f.hp, 56.25)
  assert_eq(g.feed_current(left).z, 0.0)
  assert_true(g.feed_current(right).z < 0)
  assert_eq(g.gears.length(), 1)
  f.pattern = 2
  assert_true(f.cycle() == Cross)
  g.damage(f, 10, north, contact=right)
  assert_eq(f.hp, 49.5)
  assert_false(f.armored())
  assert_eq(g.feed_current(right).z, 0.0)
  assert_eq(g.gears.length(), 2)
  assert_true(f.cycle() == Fan)
  g.damage(f, 50, north)
  assert_true(g.open(60) && !g.rec.completed && g.retract > 0)
}

///|
test "induction sentries have distinct spawn positions and clearing each group opens the exit" {
  for room in [187, 191, 196] {
    let g = fixture()
    let bots = g.foes.filter(f => f.home == room)
    for i, f in bots {
      for j in 0..<i {
        assert_false(bots[j].p.near(f.p, f.radius + bots[j].radius))
      }
      assert_false(g.open(room + 23))
      g.damage(f, 30, north, red=true)
    }
    assert_true(g.open(room + 23))
  }
}
