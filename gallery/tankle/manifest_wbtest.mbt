///|
test "one hoist per yard, top-only transfer, returns through the skyline lift" {
  let g = fixture()
  for
    yard, route in [
      [1, 3, 2, 1, 3, 2],
      [1, 4, 2, 1, 3, 2, 3, 4, 2, 3, 2, 3, 1, 2, 1, 2, 4, 1, 4, 1],
      [
        1, 4, 2, 1, 2, 4, 3, 2, 3, 2, 3, 4, 1, 3, 2, 3, 1, 2, 1, 3, 4, 1, 4, 1, 4,
        1,
      ],
      [
        1, 5, 1, 5, 1, 5, 2, 1, 2, 1, 2, 1, 4, 2, 5, 2, 1, 4, 3, 5, 3, 2, 3, 1, 4,
        3, 4, 3, 5, 4, 5, 4, 5, 3,
      ],
    ] {
    g.room = [72, 74, 76, 79][yard]
    let gate = [87, 89, 91, 94][yard]
    assert_false(g.open(gate))
    for j in route {
      g.p = halls[g.room].p.add(bay_offset(j))
      g.input(69, true)
      g.input(69, false)
    }
    assert_true(g.rec.won[g.room] && g.open(gate))
    assert_eq(g.rec.loads.unwrap()[yard][0], 0)
    g.transfer()
    assert_eq(g.rec.loads.unwrap()[yard][0], 0)
  }
  assert_true(g.open(84))
}

///|
test "a held crate survives reconstruction and cannot enter a full stack" {
  let g = fixture()
  g.room = 74
  g.p = halls[74].p.add(bay_offset(1))
  g.transfer()
  g.p = halls[74].p.add(bay_offset(2))
  g.transfer()
  let slot : Slot = { record: g.rec, settings: g.settings, }
  let saved : Slot = @json.from_json(@json.to_json(slot))
  let h = Game::new(saved)
  h.start(false)
  assert_eq(h.rec.loads.unwrap()[1], [1, 2, 32, 13, 0])
}

///|
test "no two halls share a floor and every repair bay services the vehicle" {
  let g = fixture()
  for i, h in halls {
    for j in 0..<i {
      if h.p == halls[j].p {
        fail("rooms \{i} and \{j} overlap")
      }
    }
    if h.hive {
      g.room = i
      g.p = h.p
      g.hp = 5
      g.frames(1)
      g.input(69, true)
      g.input(69, false)
      assert_eq(g.rec.anchor, i)
      assert_eq(g.hp, g.max_hp())
    }
  }
}

///|
test "freight reinforcements start outside the racks, carts and vessels" {
  let g = fixture()
  for f in g.foes {
    if f.home is (75 | 78 | 15 | 127 | 131) {
      assert_false(g.blocks.any(b => b.hit(f.center(), f.radius)))
    }
  }
}

///|
test "Sorter stops only where the rail shield meets its arm" {
  let g = fixture()
  g.room = 15
  g.arena = 15
  let f = g.foes.filter(f => f.home == 15)[0]
  f.facing = east.mul(-1)
  f.pattern = 5
  g.p = f.p.sub(east.mul(15))
  f.attack = 1
  g.frames(20)
  assert_true(f.jam > 1.6 && f.snag < 6)
  assert_eq(g.hp, g.max_hp())
  let initial = f.hp
  g.damage(f, 1.5, east)
  assert_true(initial - f.hp > 2.3)
  g.frames(123)
  assert_eq(f.jam, 0.0)
  g.collect(Magnet)
  g.select(1)
  g.p = f.p.add(v(-12, 0, 10))
  g.yaw = v(6, 0, -10).yaw()
  g.held[12] = true
  for _ in 0..<60 {
    g.fire(1.0 / 60)
  }
  assert_true((g.rec.shield - 10).abs() < 0.00001)
  g.held[12] = false
  g.p = f.p.sub(east.mul(15))
  f.attack = 1
  g.frames(41)
  assert_eq(f.jam, 0.0)
  assert_eq(g.hp, g.max_hp() - 10)
}

///|
test "the battery cable starts only after all four towers are cleared" {
  let g = fixture()
  let guards = g.foes.filter(f => f.home == 14)
  assert_eq(guards.length(), 4)
  for f in guards {
    assert_false(g.rec.won[14])
    g.damage(f, 6, north, overhead=true)
    assert_false(g.open(66))
  }
  assert_true(g.rec.won[14])
  assert_eq(g.gears.length(), 4)
  for a in g.gears {
    assert_true(a.p.y == halls[14].p.y + 0.8)
    assert_false(g.blocks.any(b => b.hit(a.p, 1.65)))
  }
  g.frames(90)
  assert_true(g.open(66))
}

///|
test "overhead view includes the chassis, nearby danger and the entire landing zone" {
  let g = fixture()
  g.collect(Mortar)
  g.select(2)
  g.ads = true
  let e = roads[18]
  g.yaw = e.axis.yaw()
  for reach in [3.0, 14.0, 24.0, 36.0] {
    g.range = reach
    g.p = e.door().sub(e.axis.mul(reach)).up(8)
    let m = g.camera()
    for center in [g.p, g.landing()] {
      for j in 0..<8 {
        let q = m.clip(center.add(dir(j.to_double() * Pi / 4).mul(4)))
        assert_true(q.z > 0 && q.y.abs() < q.z * 0.85 && q.x.abs() < q.z * 0.9)
      }
    }
  }
}
