///|
test "existing journeys extend discovery arrays and keep a previously opened court" {
  let rec = Record::new()
  rec.started = true
  rec.power[2] = 1
  for a in [rec.seen, rec.seen_prizes, rec.seen_receivers, rec.won] {
    while a.length() > 61 {
      ignore(a.pop())
    }
  }
  while rec.known.length() > 73 {
    ignore(rec.known.pop())
    ignore(rec.power.pop())
  }
  rec.seen[56] = true
  let data = @json.to_json(rec)
  guard data is Object(obj) else { fail("expected record") }
  obj.remove("valves")
  let restored : Record = @json.from_json(data)
  let g = Game::new({ record: restored, settings: Settings::new(), })
  g.start(false)
  assert_true(g.open(2) && g.rec.seen[56] && !g.rec.seen[69])
  assert_eq(g.rec.power.length(), roads.length())
  assert_eq(g.rec.valves.unwrap(), initial_valves())
}

///|
test "each casting circuit connects from its own inlet, latches and persists" {
  let g = fixture()
  assert_false(g.impact(roads[2].door().up(1.8), false, halls[2].p))
  for line in castings {
    let a = g.rec.valves.unwrap()
    assert_false(line.flow(a).1)
    g.room = line.room
    g.p = halls[line.room].p.add(v(18, 0, 0))
    let before = a.copy()
    g.input(69, true)
    g.input(69, false)
    assert_eq(a, before)
    for j in 0..<line.cells.length() {
      let p = line.point(j)
      let prev = if j == 0 {
        p.add(cardinal(line.inlet).mul(10))
      } else {
        line.point(j - 1)
      }
      let next = if j + 1 == line.cells.length() {
        p.add(cardinal(line.outlet).mul(10))
      } else {
        line.point(j + 1)
      }
      let mut need = 0
      for k in 0..<4 {
        let dst = p.add(cardinal(k).mul(10))
        if dst == prev || dst == next {
          need = need | (1 << k)
        }
      }
      g.p = p
      for _ in 0..<3 {
        if a[line.first + j] == need {
          break
        }
        g.input(69, true)
        g.input(69, false)
      }
      assert_eq(a[line.first + j], need)
    }
    assert_true(g.rec.won[line.room])
    let incoming = line.flow(a).0
    assert_eq(incoming[0], line.inlet)
    for k in 1..<line.cells.length() {
      assert_true(incoming[k] >= 0)
      assert_true(
        line.point(k).add(cardinal(incoming[k]).mul(10)) == line.point(k - 1),
      )
    }
    let complete = a.copy()
    g.input(69, true)
    g.input(69, false)
    assert_eq(complete, a)
    g.start(false)
    assert_true(g.rec.won[line.room])
    for i, e in roads {
      if e.a == line.room && e.gate == Channel {
        assert_true(g.open(i))
      }
    }
  }
  assert_false(g.open(2))
  assert_true(g.impact(roads[2].door().up(1.8), false, halls[2].p))
  assert_true(g.open(2))
}

///|
test "captive ingot takes five pushes, cannot be pulled sideways or delivered twice" {
  let g = fixture()
  g.room = 66
  let load = g.blocks.filter(b => b.mat == Ingot)[0]
  let start = load.p
  g.p = start.add(v(-4.1, -1.34, 0))
  assert_false(g.advance(east.mul(0.2)))
  assert_true(load.p == start)
  for j in 0..<(rail_path.length() - 1) {
    let a = load.rail_direction()
    let dest = halls[66].p.add(rail_path[j + 1])
    g.p = load.p.up(-load.size.y).sub(a.mul(5))
    for _ in 0..<180 {
      if load.phase.to_int() > j {
        break
      }
      let moved = g.advance(a.mul(1.0 / 6))
      assert_true(moved || load.phase.to_int() > j)
    }
    assert_true(load.p.up(-load.size.y).near(dest, 0.0001))
  }
  assert_true(g.rec.won[66] && load.hp == 0)
  g.start(false)
  assert_false(g.blocks.any(b => b.mat == Ingot))
}

///|
test "an off-grid final push leaves space to strafe immediately at the corner" {
  let g = fixture()
  g.room = 66
  let b = g.blocks.filter(b => b.mat == Ingot)[0]
  let stop = halls[66].p.add(rail_path[1])
  b.p = stop.up(b.size.y).sub(north.mul(0.035))
  g.p = b.p.up(-b.size.y).sub(north.mul(4.04))
  ignore(g.advance(north.mul(1.0 / 6)))
  assert_eq(b.phase, 1.0)
  assert_false(b.hit(g.p.up(1), 2.15))
  assert_true(g.advance(east.mul(-0.15)))
}

///|
test "a press trips once under load and releases its lane" {
  let g = fixture()
  let b = g.blocks.filter(b => b.mat == Stamp)[0]
  g.room = 63
  g.p = v(b.p.x, halls[63].p.y, b.p.z)
  b.phase = 3.45
  for _ in 0..<45 {
    g.stamp(b, 1.0 / 60)
  }
  assert_eq(g.hp, 20.0)
  assert_false(b.hit(g.p.up(1), 2.15))
  assert_true(slag(v(8, 0, 11), 0) && !slag(v(8, 0, 0), 0))
}
