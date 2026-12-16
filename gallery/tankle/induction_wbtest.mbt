///|
test "the final feed needs induction and remembers the original supply route" {
  let g = fixture()
  let e = roads[56]
  assert_eq(e.a, 47)
  g.room = e.a
  let q = e.door().up(2.6)
  assert_false(g.primed())
  assert_false(g.impact(q, true, halls[47].p))
  g.rec.won[198] = true
  assert_true(g.impact(q, true, halls[47].p))
  g.rec.won[198] = false
  assert_true(g.primed())
  g.frames(200)
  assert_true(g.open(56) && g.feed_ready())
}

///|
test "dual winding locks together, breaks at distance and resets without unlocking" {
  let g = fixture()
  g.room = 195
  g.p = halls[195].p
  let keys = g.settings.keys
  g.input(keys[5], true)
  g.input(keys[12], true)
  g.input(keys[13], true)
  let t = g.tow.unwrap()
  g.frames(86)
  for core in t.cores {
    assert_true(core.coupled && core.p.near(g.p, 0.3))
  }
  g.input(keys[12], false)
  g.frames(1)
  assert_false(t.cores[0].coupled)
  assert_true(t.cores[1].coupled)
  g.p = t.line.spot(1)
  g.frames(1)
  assert_false(t.cores[1].coupled)
  g.input(keys[5], true)
  assert_true(g.tow is None)
  assert_false(g.open(218))
}

///|
test "each induction socket is clear of a live repulsor" {
  for line in induction_lines {
    for n in line.sockets {
      assert_true(line.in_bounds(line.spot(n)))
      assert_false(line.poles.contains(n.abs()))
    }
    assert_eq(line.sockets.last().unwrap().abs(), 13)
  }
}
