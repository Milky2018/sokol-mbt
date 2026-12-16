///|
test "all requests can be served, and the central release is required for the return" {
  for e in stations {
    let g = fixture()
    g.room = e.room
    g.p = halls[e.room].p
    g.collect(Drive)
    g.collect(Phoenix)
    g.collect(Loop)
    g.input(69, true)
    g.input(69, false)
    let r = g.run.unwrap()
    for j, k in e.calls {
      g.p = r.port(k)
      g.frames(1)
      if r.index > j {
        continue
      }
      g.p = r.source(k > 0)
      g.frames(1)
      assert_eq(r.index, j)
      assert_eq(r.load, if k > 0 { 1 } else { -1 })
      g.p = r.port(k)
      g.frames(1)
      assert_eq(r.index, j + 1)
    }
    assert_false(g.open(e.room + 22))
    g.p = halls[e.room].p
    g.frames(80)
    assert_true(g.run is None && g.open(e.room + 22))
  }
}

///|
test "an unpowered pass through a bleed valve loses the cargo but keeps the route" {
  let g = fixture()
  g.room = 140
  g.p = halls[140].p
  g.enter_exchange(stations[1])
  let r = g.run.unwrap()
  g.p = r.source(false)
  g.frames(1)
  g.p = r.port(-1)
  g.frames(1)
  assert_eq(r.index, 1)
  g.p = r.source(true)
  g.frames(1)
  assert_eq(r.load, 1)
  g.p = r.vent(0)
  g.frames(1)
  assert_eq(r.load, 0)
  assert_eq(r.index, 1)
  assert_true(r.leak > 0)
  g.input(69, true)
  assert_true(g.run is None && !g.open(162))
}

///|
test "the furnace lift discharges into a clear lane at the lower landing" {
  let g = fixture()
  g.rec.won[157] = true
  g.room = 43
  g.p = roads[52].lift_center()
  g.frames(318)
  assert_eq(g.room, 44)
  for _ in 0..<22 {
    assert_true(g.advance(north.mul(-0.5)))
  }
  assert_true(g.p.near(halls[44].p.add(east.mul(-11)), 0.1))
}
