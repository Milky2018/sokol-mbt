///|
test "both wrong routes back out with their original track settings" {
  for first in [false, true] {
    let g = fixture()
    g.foes.clear()
    let r = g.rec
    let start = r.shuttle_pos(0)
    if first {
      assert_true(g.impact(switch_pos(0), false, start))
    }
    assert_false(g.impact(switch_pos(2), false, start))
    assert_true(g.impact(start, false, start))
    assert_false(g.impact(switch_pos(1), false, start))
    for _ in 0..<(if first { 24 } else { 12 }) {
      g.machinery(0.25)
    }
    assert_true(
      r
      .shuttle_pos(r.trolley)
      .sub(halls[11].p)
      .near(v(if first { 6 } else { -6 }, 1.55, -5), 0.00001),
    )
    g.machinery(0.25)
    assert_false(r.switches[2])
    for _ in 0..<25 {
      g.machinery(0.25)
    }
    assert_eq(r.trolley, 0.0)
    assert_eq(r.switches[0], first)
    assert_false(g.open(12))
  }
}

///|
test "a blocked carrier pauses, recalls, reloads in motion and latches the exit" {
  let g = fixture()
  g.foes.clear()
  let r = g.rec
  let start = r.shuttle_pos(0)
  for i in [1, 0, 1, 1] {
    assert_true(g.impact(switch_pos(i), false, start))
  }
  assert_true(r.switches[0] && r.switches[1])
  assert_true(g.impact(start, false, start))
  g.p = start.add(v(5, -1.55, 0))
  g.machinery(0.25)
  assert_eq(r.trolley, 0.0)
  g.p = halls[11].p.add(north.mul(8))
  for _ in 0..<5 {
    g.machinery(0.25)
  }
  assert_eq(r.trolley, 5.0)
  assert_false(g.impact(r.shuttle_pos(5), false, start))
  assert_true(g.impact(switch_pos(2), false, start))
  for _ in 0..<5 {
    g.machinery(0.25)
  }
  assert_eq(r.trolley, 0.0)
  assert_true(g.impact(start, false, start))
  for _ in 0..<9 {
    g.machinery(0.25)
  }
  let restored : Record = @json.from_json(@json.to_json(r))
  let h = Game::new({ record: restored, settings: Settings::new(), })
  h.start(false)
  h.foes.clear()
  assert_true(h.blocks.any(b => b.mat == Shuttle && b.p == r.shuttle_pos(9)))
  for _ in 0..<17 {
    h.machinery(0.25)
  }
  assert_true(h.open(12))
  assert_false(h.impact(switch_pos(2), false, start))
  assert_false(h.impact(switch_pos(1), false, start))
  assert_eq(h.rec.trolley, 26.0)
}

///|
test "a shield reduces frontal hits but stops an ordinary boost" {
  let g = fixture()
  let guard_bot = enemy(10, Guard, 0)
  guard_bot.facing = north
  g.heading = Pi
  g.speed = 16
  g.ram(guard_bot)
  assert_eq(guard_bot.hp, 5.0)
  g.damage(guard_bot, 1.5, north.mul(-1))
  assert_true((guard_bot.hp - 4.4).abs() < 0.00001)
  g.damage(guard_bot, 1.5, east)
  assert_true((guard_bot.hp - 2.9).abs() < 0.00001)
}

///|
test "reconstruction faces the exit the player took from the hive" {
  let g = fixture()
  g.room = 8
  g.rec.anchor = 8
  g.p = halls[9].p.add(east.mul(18))
  g.foes.clear()
  assert_true(g.advance(east.mul(-0.25)))
  g.hurt_tank(100, g.p)
  g.frames(183)
  assert_true(g.mode == Play && g.room == 8)
  assert_true(dir(g.yaw).near(east.mul(-1), 0.00001))
}

///|
test "the workshop lock can be pulled at the foot or crest of the ramp" {
  for ads in [false, true] {
    for u in [0.17, 0.39, 0.60, 0.78] {
      let g = fixture()
      let e = roads[13]
      g.p = e.point(u)
      g.yaw = if u < 0.5 { e.axis.yaw() } else { e.axis.mul(-1).yaw() }
      g.collect(Magnet)
      g.select(1)
      g.ads = ads
      g.held[12] = true
      for _ in 0..<40 {
        g.fire(1.0 / 60)
      }
      assert_true(g.open(13))
    }
  }
}

///|
/// Key and mouse inputs from the title through the last frame of the ending.
test "new save through all seven regions, reconstruction, docking and completion" {
  let g = Game::new({ record: Record::new(), settings: Settings::new(), })
  let mut last = []
  let mut returned_with_magnet = false
  for row in workshop_inputs.split("\n") {
    if row.is_empty() {
      continue
    }
    let cmd : (Int32, Array[Int32], Double, Double) = @json.from_json(
      @json.parse(row.to_owned()),
    )
    let (n, keys, dx, dy) = cmd
    g.keys(last, keys)
    last = keys
    for _ in 0..<n {
      if g.mode == Play {
        g.look(dx / n.to_double(), dy / n.to_double())
      }
      g.step(1.0 / 60)
      g.cues.clear()
    }
    if g.rec.anchor == 8 &&
      g.safe(g.p) &&
      g.has(Magnet) &&
      !g.has(Mortar) &&
      g.hp == g.max_hp() {
      returned_with_magnet = true
    }
  }
  assert_true(returned_with_magnet)
  assert_true(
    g.mode == Complete && g.rec.anchor == 46 && g.room == 51 && g.rec.completed,
  )
  assert_true(g.rec.won[69] && g.rec.won[3] && g.rec.won[66])
  assert_true(g.has(Drive) && g.has(Magnet) && g.open(12) && g.open(13))
  assert_true(g.rec.won[79] && g.rec.won[15] && g.rec.won[14])
  assert_true(g.open(18) && g.open(19) && g.open(66))
  assert_true(g.has(Mortar) && g.has(Jacket))
  assert_true(g.has(FloatKit) && g.has(Dock) && g.has(Filter) && g.has(Flower))
  for i in [80, 81, 82, 83, 84, 88, 89, 90, 91, 92, 94] {
    assert_true(g.rec.won[i])
  }
  assert_true(
    g.open(24) && g.open(30) && g.rec.switches[7] && g.rec.switches[9],
  )
  assert_eq(g.rec.bloom, 2.0)
  for i in 96..<=111 {
    assert_true(g.rec.won[i])
  }
  assert_true(g.has(Phoenix) && g.has(Nose) && g.has(Band))
  assert_true(
    g.rec.seen[95] && g.rec.won[28] && g.open(31) && g.open(35) && g.open(38),
  )
  assert_true(g.hp > 0 && g.rec.won[50] && g.open(59) && g.open(60))
  assert_true(g.feed_ready() && g.primed())
  assert_true(g.rec.seen[119] && g.has(Laser) && g.has(Lens))
  for i in 113..<=124 {
    if i != 119 {
      assert_true(g.rec.won[i])
    }
  }
  assert_true(g.open(43) && g.open(44) && g.open(144))
  assert_true(g.has(Loop) && g.open(50) && g.open(51) && g.open(52))
  assert_true(g.has(Hearth) && g.rec.seen[44] && g.rec.seen[55])
  assert_true(g.rec.seen[46] && g.rec.seen[163])
  for i in 158..<=198 {
    assert_true(g.rec.seen[i] && g.open(i + 23))
  }
  for i in 135..<=157 {
    assert_true(g.rec.seen[i] && g.open(i + 22))
  }
  assert_true(g.rec.won[37] && g.open(45) && g.open(46))
  for i in 125..<=133 {
    if i != 129 {
      assert_true(g.rec.won[i])
    }
  }
  assert_true(g.rec.switches[6] && g.open(68) && g.open(155) && g.has(Iris))
  let slot : Slot = { record: g.rec, settings: g.settings, }
  let saved : Slot = @json.from_json(@json.to_json(slot))
  let resumed = Game::new(saved)
  resumed.start(false)
  assert_true(resumed.has(Loop) && resumed.open(50) && resumed.safe(resumed.p))
  assert_true(resumed.open(44) && resumed.open(132) && resumed.open(144))
  assert_false(resumed.foes.any(f => f.home is (37 | 117 | 123 | 127 | 131)))
  assert_true(
    resumed.room == 46 &&
    resumed.rec.won[50] &&
    resumed.open(59) &&
    resumed.open(66) &&
    resumed.open(84),
  )
  for i in 158..<=198 {
    assert_true(resumed.open(i + 23))
  }
  assert_false(
    resumed.foes.any(f => {
      f.home is (50 | 160 | 166 | 169 | 174 | 176 | 180 | 182 | 187 | 191 | 196)
    }),
  )
  assert_true(resumed.has(Hearth) && resumed.open(52))
  for i in 135..<=157 {
    assert_true(resumed.open(i + 22))
  }
  assert_false(resumed.foes.any(f => f.home is (137 | 144 | 149 | 155)))
  assert_true(resumed.open(38) && resumed.open(131) && resumed.has(Phoenix))
  assert_false(resumed.foes.any(f => f.home is (28 | 99 | 102)))
  assert_false(resumed.foes.any(f => f.home is (14 | 15 | 75 | 78)))
  assert_true(resumed.has(Mortar) && resumed.has(Jacket))
  assert_true(resumed.open(30) && resumed.has(FloatKit) && resumed.has(Flower))
  assert_eq(resumed.ferry, 1.0)
}
