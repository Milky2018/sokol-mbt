///|
fn fixture() -> Game {
  let g = Game::new({ record: Record::new(), settings: Settings::new(), })
  g.start(true)
  g
}

///|
fn Game::frames(g : Game, n : Int32) -> Unit {
  for _ in 0..<n {
    g.step(1.0 / 60)
  }
}

///|
test "seven cold shots, recovery, boost and circulation share one heat budget" {
  let g = fixture()
  g.p = g.p.add(v(0, 0, 7))
  g.held[12] = true
  for i in 1..<=8 {
    g.cooldown = 0
    g.fire(1.0 / 60)
    assert_eq(g.hot, i == 8)
  }
  assert_eq(g.heat, 100.0)
  g.collect(Drive)
  g.held[0] = true
  g.held[4] = true
  g.drive(1.0 / 60)
  assert_false(g.boost)
  g.collect(Loop)
  g.drive(1.0 / 60)
  assert_true(g.boost && g.hot)
  g.held.fill(false)
  g.frames(150)
  assert_false(g.hot)
}

///|
test "new game, map, pause and remapping preserve simulation time" {
  let g = fixture()
  g.input(501, true)
  assert_true(g.ads)
  g.input(258, true)
  assert_true(g.mode == MapView && !g.ads)
  g.frames(10)
  assert_eq(g.time, 0.0)
  g.input(258, true)
  g.input(256, true)
  g.menu = 3
  g.binding = 0
  g.input(65, true)
  assert_eq(g.settings.keys[1], 87)
  g.input(256, true)
  g.input(256, true)
  assert_true(g.mode == Play)
}

///|
test "all six middle orders operate the grille, water and load with physical shots" {
  for
    order in [
      [Magnet, Mortar, FloatKit],
      [Magnet, FloatKit, Mortar],
      [Mortar, Magnet, FloatKit],
      [Mortar, FloatKit, Magnet],
      [FloatKit, Magnet, Mortar],
      [FloatKit, Mortar, Magnet],
    ] {
    let g = fixture()
    g.collect(Drive)
    for part in order {
      g.collect(part)
      assert_eq(g.support(roads[30].point(0.25)) is Some(_), g.has(FloatKit))
      assert_true(g.support(roads[30].door()) is None)
      if part == FloatKit {
        g.rec.won[92] = true
        assert_true(g.support(roads[30].door()) is Some(_))
        g.rec.won[92] = false
      }
      g.room = 8
      g.p = roads[29].door().add(v(0, 0, 10))
      g.yaw = Pi
      g.select(1)
      g.held[12] = true
      g.frames(44)
      assert_eq(g.open(29), g.has(Magnet))
      g.held[12] = false
      g.frames(100)
    }
    g.room = 26
    g.p = roads[32].start.sub(v(0, 0, 4))
    g.yaw = 0
    g.range = roads[32].door().sub(g.p).flat().len()
    g.select(2)
    g.held[12] = true
    g.frames(1)
    g.held[12] = false
    g.select(0)
    g.frames(160)
    assert_true(g.open(32))
  }
}

///|
test "every unlocked road supports the full crossing including grade changes" {
  let g = fixture()
  g.foes.clear()
  g.blocks.clear()
  g.rec.parts.push(FloatKit)
  g.rec.seen.fill(true)
  g.rec.power.fill(1)
  g.rec.won.fill(true)
  g.rec.switches.fill(true)
  g.rec.trolley = 26
  for i, e in roads {
    if e.bed == Lift {
      continue
    }
    for j in 0..<=128 {
      let t = j.to_double() / 128
      let p = halls[e.a].p.add(e.axis.mul(t * 64))
      let u = ((t * 64 - halls[e.a].radius) / e.length).clamp(min=0, max=1)
      guard g.support(v(p.x, e.point(u).y, p.z)) is Some(_) else {
        fail("road \{i} sample \{j}")
      }
    }
  }
}

///|
test "ordinary driving cannot reverse the entrance or break the orange bulkhead" {
  let g = fixture()
  g.held[0] = true
  g.frames(215)
  assert_true(g.p.z > 42)
  g.yaw = Pi
  g.frames(100)
  assert_true(g.p.z > 40)
  g.collect(Drive)
  g.held[4] = true
  g.frames(450)
  assert_true(g.p.z < 18)
  g.room = 13
  g.p = halls[13].p
  g.yaw = Pi / 2
  g.frames(200)
  assert_false(g.open(38))
  g.collect(Phoenix)
  g.p = halls[13].p
  g.frames(160)
  assert_true(g.open(38))
}

///|
test "projectiles latch the first door alone and target one-sided returns from the earned face" {
  let g = fixture()
  let gate = roads[1]
  g.room = 1
  g.p = gate.start
  g.yaw = Pi / 2
  g.held[12] = true
  g.frames(20)
  assert_true(g.open(1))
  assert_false(g.open(2))
  let back = roads[6]
  let hit = back.door().up(1.8)
  assert_false(g.impact(hit, false, back.end))
  assert_true(g.impact(hit, false, back.start))
}

///|
test "a locked lift has no early shortcut and a released lift carries a rider both ways" {
  let g = fixture()
  for j, e in roads {
    if e.bed != Lift {
      continue
    }
    assert_false(g.open(j))
    g.room = e.a
    g.rec.seen[e.a] = true
    if e.a == 43 {
      assert_false(g.open(j))
      g.rec.won[157] = true
    }
    assert_true(g.open(j))
    g.p = e.lift_center()
    g.lifts[j] = 0
    for _ in 0..<700 {
      g.machinery(1.0 / 60)
      if g.room == e.b {
        break
      }
    }
    assert_eq(g.room, e.b)
    for _ in 0..<700 {
      g.machinery(1.0 / 60)
      if g.room == e.a {
        break
      }
    }
    assert_eq(g.room, e.a)
  }
}

///|
test "laser preview does not latch the optical or furnace circuits" {
  let g = fixture()
  g.collect(Laser)
  for i in [36, 49] {
    g.room = i
    g.p = halls[i].p.sub(v(0, 0, 5))
    let route = if i == 36 { 43 } else { 59 }
    if i == 49 {
      g.laser(0.1)
      assert_eq(g.rec.power[route], 0.0)
      g.power(56)
    }
    g.laser(0)
    assert_eq(g.rec.power[route], 0.0)
    g.laser(0.1)
    assert_true(g.rec.power[route] > 0)
    g.frames(100)
    assert_true(g.open(route))
  }
}

///|
test "reconstruction keeps real discoveries and resets an unfinished seal" {
  let g = fixture()
  g.collect(Dock)
  g.p = halls[8].p
  g.room = 8
  g.frames(1)
  g.power(1)
  g.arena = 15
  g.heat = 91
  g.start(false)
  assert_eq(g.room, 8)
  assert_eq(g.arena, -1)
  assert_eq(g.hp, 30.0)
  let slot : Slot = { record: g.rec, settings: g.settings, }
  let restored : Slot = @json.from_json(
    @json.parse(@json.to_json(slot).stringify()),
  )
  let h = Game::new(restored)
  assert_true(h.has(Dock) && h.open(1) && h.rec.seen[8])
}

///|
test "Keeper victory, interrupted docking and voluntary completion are different states" {
  let g = fixture()
  g.room = 51
  g.p = halls[51].p
  g.rec.won[50] = true
  g.frames(150)
  assert_true(g.mode == Play)
  g.held[5] = true
  g.frames(100)
  g.held[5] = false
  g.frames(10)
  assert_eq(g.dock, 0.0)
  g.held[5] = true
  g.frames(130)
  assert_true(g.mode == Ending && g.rec.completed)
  g.frames(150)
  g.input(32, true)
  assert_true(g.mode == Complete)
  g.input(257, true)
  assert_true(g.mode == Play && g.rec.won[50])
  assert_eq(g.room, 46)
}

///|
test "campaign graph permits every middle order but no missing ability bypasses its stage" {
  // Reachability oracle: try repeatable actions on their accessible side.
  // This checks the topology separately from the simulated drive and shot tests.
  fn closure(parts : Array[Part], wins : Array[Int32]) -> Array[Bool] {
    let reach = Array::make(halls.length(), false)
    reach[0] = true
    let mut changed = true
    while changed {
      changed = false
      for e in roads {
        if reach[e.a] == reach[e.b] {
          continue
        }
        let forward = reach[e.a]
        if e.bed == Water && !parts.contains(FloatKit) {
          continue
        }
        if e.bed == Lift && !forward {
          continue
        }
        if ((e.bed == Reverse && forward) || (e.bed == Belt && !forward)) &&
          !parts.contains(Drive) {
          continue
        }
        let possible = match e.gate {
          Grip => parts.contains(Magnet)
          Tray => parts.contains(Mortar)
          Shutter => parts.contains(Phoenix)
          Thermal => parts.contains(Loop)
          Receiver =>
            parts.contains(Laser) &&
            (if e.a == 46 {
              reach[47] && parts.contains(Mortar)
            } else {
              reach[36] && (e.a != 33 || reach[124])
            })
          Back | Channel => forward
          Sluice => reach[92]
          Proof => reach[105]
          Boss => wins.contains(e.a)
          _ => true
        }
        if possible {
          reach[e.a] = true
          reach[e.b] = true
          changed = true
        }
      }
    }
    reach
  }
  let first = closure([Cannon], [])
  assert_true(first[3] && !first[4] && !first[8])
  for bits in 0..<8 {
    let parts = [Cannon, Drive]
    if (bits & 1) > 0 {
      parts.push(Magnet)
    }
    if (bits & 2) > 0 {
      parts.push(FloatKit)
    }
    if (bits & 4) > 0 {
      parts.push(Mortar)
    }
    let a = closure(parts, [3, 15])
    assert_true(a[12] && a[16] && a[19])
    assert_eq(a[28], bits == 7)
    assert_false(a[32])
  }
  let parts = [Cannon, Drive, Magnet, Mortar, FloatKit, Phoenix]
  let after = closure(parts, [3, 15, 28])
  assert_true(after[35] && !after[37])
  parts.push(Laser)
  assert_false(closure(parts, [3, 15, 28])[39])
  let deep = closure(parts, [3, 15, 28, 37])
  assert_true(deep[42] && !deep[46])
  parts.push(Loop)
  assert_false(closure(parts, [3, 15, 28, 37])[51])
  assert_true(closure(parts, [3, 15, 28, 37, 50]).all(x => x))
}

///|
test "every road gate rejects a hull at its midpoint before release" {
  let g = fixture()
  for i, e in roads {
    if e.bed == Lift || e.gate == Open {
      continue
    }
    assert_false(g.open(i))
    guard g.support(e.door()) is None else {
      fail("gate \{i} has overlapping support")
    }
  }
}

///|
test "all five arenas seal and rear damage permanently unseals them" {
  for i in [3, 15, 28, 37, 50] {
    let g = fixture()
    g.p = halls[i].p.add(v(0, 0, -15))
    g.room = i
    g.frames(1)
    assert_eq(g.arena, i)
    for f in g.foes {
      if f.home == i && f.boss {
        for _ in 0..<55 {
          g.damage(f, 1.5, f.facing)
        }
      }
    }
    assert_true(g.rec.won[i])
    assert_eq(g.arena, -1)
    g.start(false)
    assert_false(g.foes.any(a => a.home == i && a.boss))
  }
}

///|
test "overheat alone cannot open the furnace, red circulation survives the whole run" {
  let g = fixture()
  g.p = halls[39].p
  g.room = 39
  g.collect(Drive)
  g.collect(Phoenix)
  g.add_heat(100)
  g.held[0] = true
  g.held[4] = true
  g.frames(340)
  assert_false(g.open(51))
  g.collect(Loop)
  g.frames(170)
  assert_true(g.open(51))
}

///|
test "furnace walls and roofs stay below the next playable floor" {
  let g = fixture()
  for i, h in halls {
    if h.region != 6 {
      continue
    }
    for upper in halls {
      if h.p.flat() != upper.p.flat() || upper.p.y <= h.p.y {
        continue
      }
      let m = camera(h.p.up(5), h.p.add(north))
      m.refractory(g, i, h.p.add(north.mul(h.radius)), north, true)
      m.furnace_roof(g, i, h)
      for model in [BoxMesh, CasingMesh] {
        let batch = m.instances[model]
        for k = 0; k < batch.length(); k = k + 16 {
          // Instance center and vertical half extent.
          let top = batch[k + 1] + batch[k + 9]
          assert_true(top.to_double() < upper.p.y)
        }
      }
    }
  }
}

///|
test "the scene fits the stream buffer at every hall center" {
  let g = fixture()
  for i, h in halls {
    g.p = h.p
    g.room = i
    g.yaw = i.to_double() * 1.57
    let m = g.camera()
    m.scene(g)
    m.hud(g)
    assert_true(m.data.length() < 4194304)
    assert_eq(m.data.length() % 24, 0)
    let mut size = 0
    for batch in m.instances {
      assert_eq(batch.length() % 16, 0)
      size += batch.length() * 4
    }
    assert_true(size > 0 && size < 4194304)
  }
}

///|
test "the map remembers sighted equipment, switches and lift landings" {
  let g = fixture()
  g.room = 4
  g.p = halls[4].p
  g.yaw = Pi
  g.frames(1)
  assert_false(g.rec.seen_prizes[4])
  g.yaw = 0
  g.frames(1)
  assert_true(g.rec.seen_prizes[4])
  assert_false(g.has(Drive))
  g.room = 11
  g.p = halls[11].p
  g.yaw = Pi
  g.frames(1)
  assert_true(g.rec.seen_switches[2])
  assert_false(g.rec.seen_switches[0])
  g.room = 13
  g.p = halls[13].p
  g.yaw = -Pi / 4
  g.frames(1)
  assert_false(g.rec.known[19])
  g.room = 17
  g.p = halls[17].p
  g.frames(1)
  let slot : Slot = { record: g.rec, settings: g.settings, }
  let saved : Slot = @json.from_json(
    @json.parse(@json.to_json(slot).stringify()),
  )
  let h = Game::new(saved)
  h.start(false)
  assert_true(h.rec.known[19] && h.rec.seen_switches[2] && h.rec.seen_prizes[4])
  h.input(258, true)
  h.map_floor(-1)
  assert_eq(h.map_y, -16.0)
  h.camera().hud(h)
}

///|
test "the conveyor carries the chassis downhill without diverting the sight" {
  let g = fixture()
  g.held[0] = true
  g.frames(150)
  g.held[0] = false
  let m = g.camera()
  let chassis = m.chassis(g.p)
  let tangent = roads[0].end.sub(roads[0].start).unit()
  assert_true(
    chassis.clip(g.p.add(north)).near(m.clip(g.p.add(tangent)), 0.00001),
  )
  assert_true(g.p.y < -8 && g.p.y > -16)
  g.frames(100)
  assert_eq(g.p.y, -16.0)
  let scene = g.camera()
  scene.scene(g)
  scene.hud(g)
}

///|
test "every load tray can be operated from the approach with the base range" {
  for i, e in roads {
    if e.gate != Tray {
      continue
    }
    let g = fixture()
    g.collect(Mortar)
    g.rec.won[198] = true
    g.room = e.a
    g.p = e.start.sub(e.axis.mul(4))
    g.yaw = e.axis.yaw()
    g.range = e.door().sub(g.p).flat().len()
    assert_true(g.range <= g.reach())
    g.held[12] = true
    g.frames(1)
    g.held[12] = false
    g.frames(160)
    if !g.open(i) {
      fail("unreachable load at road \{i}")
    }
  }
}

///|
test "GPU models consist of complete triangles with unit normals" {
  for i in 0..<ModelCount {
    let data = model_vertices(i)
    assert_true(data.length() >= 48)
    assert_eq(data.length() % 24, 0)
    for j in 0..<(data.length() / 8) {
      let k = j * 8 + 4
      let n = v(
        data[k].to_double(),
        data[k + 1].to_double(),
        data[k + 2].to_double(),
      )
      assert_true((n.len() - 1).abs() < 0.00001)
    }
  }
}

///|
test "track links wrap continuously and driving displacement advances the belt" {
  let loop_length = 6.48 + Pi * 1.02
  for k in -60..<=60 {
    let s = k.to_double() * 0.2
    let (z, h, _) = track_link(s)
    let (a, b, _) = track_link(s + loop_length)
    assert_true((z - a).abs() + (h - b).abs() < 0.000001)
    let (x, y, _) = track_link(s + 0.001)
    assert_true((v(x, y, 0).sub(v(z, h, 0)).len() - 0.001).abs() < 0.000001)
  }
  let g = fixture()
  g.input(87, true)
  g.step(1.0 / 60)
  assert_true(g.body_pitch > 0)
  g.frames(29)
  assert_true((g.travel - 5).abs() < 0.00001)
  g.input(87, false)
  g.step(1.0 / 60)
  assert_true(g.body_pitch < 0)
  g.frames(55)
  assert_true(g.body_pitch.abs() < 0.001)
}

///|
test "stereo warning direction, pause timing and muting the echo tail" {
  let g = fixture()
  g.settings.music = false
  g.cues.clear()
  g.sound(1, at=g.p.add(east.mul(6)))
  let m = Mixer::new()
  let buf = m.samples(g, 4410, 44100)
  assert_eq(buf.length(), 8820)
  let mut l = 0.0
  let mut r = 0.0
  for i in 0..<4410 {
    l += buf[i * 2].to_double().abs()
    r += buf[i * 2 + 1].to_double().abs()
  }
  assert_true(r > l * 1.5)
  let t = m.clock
  g.input(256, true)
  assert_true(m.samples(g, 735, 44100).all(a => a == 0.0F))
  assert_eq(m.clock, t)
  g.input(256, true)
  g.settings.effects = false
  assert_true(m.samples(g, 18000, 44100).all(a => a == 0.0F))
}

///|
test "Retina and letterboxed windows hit the same menu row" {
  let g = Game::new({ record: Record::new(), settings: Settings::new(), })
  for
    (w, h, x, y) in [
      (1280, 720, 160, 467),
      (2560, 1440, 320, 934),
      (3840, 2160, 480, 1401),
      (3840, 2400, 480, 1521),
      (5120, 2160, 1120, 1401),
    ] {
    g.focus = 0
    g.event(
      @app.Event::new()
      .set_type(MouseMove)
      .set_framebuffer_width(w)
      .set_framebuffer_height(h)
      .set_mouse_x(Float::from_int(x))
      .set_mouse_y(Float::from_int(y)),
    )
    assert_true(g.last_mouse == v(160, 467, 0))
    assert_eq(g.focus, 1)
  }
}

///|
test "pointer activation uses rendered title and pause rows without losing the save" {
  let g = Game::new({ record: Record::new(), settings: Settings::new(), })
  g.last_mouse = v(160, g.menu_y() + 20, 0)
  g.input(500, true)
  assert_true(g.mode == Play)
  g.room = 8
  g.p = halls[8].p
  g.step(1.0 / 60)
  g.collect(Drive)
  g.input(256, true)
  g.last_mouse = v(150, g.menu_y() + 5 * g.row_h() + 17, 0)
  g.input(500, true)
  assert_true(g.mode == Title)
  assert_eq(g.room, 0)
  assert_eq(g.rec.anchor, 8)
  g.last_mouse = v(160, g.menu_y() + 20, 0)
  g.input(500, true)
  assert_true(g.mode == Play && g.has(Drive))
  assert_eq(g.room, 8)
}

///|
test "a stopped crane cannot teleport its load through a parked vehicle" {
  let g = fixture()
  let load = g.blocks.filter(b => b.mat == Cargo)[0]
  g.p = load.p.add(v(5, -1.8, 0))
  for _ in 0..<180 {
    let last = load.p
    g.time += 1.0 / 60
    g.machinery(1.0 / 60)
    assert_true(load.p.sub(last).len() < 0.13)
    assert_true(load.p.x < g.p.x)
  }
  let paused = load.p.x
  g.p = halls[0].p
  g.machinery(1.0 / 60)
  assert_true(load.p.x > paused && load.p.x - paused < 0.13)
}

///|
test "the foundry supports block both movement and sight" {
  let g = fixture()
  g.room = 1
  let base = halls[1].p.add(north.mul(PressOffset))
  g.p = base.add(v(14, 0, 5.1))
  assert_false(g.advance(v(0, 0, -0.2)))
  assert_false(g.clear(g.p.up(2), base.add(v(14, 2, 0))))
}

///|
test "the press leaves a clear lane to the first side door" {
  let g = fixture()
  g.foes.clear()
  g.room = 1
  g.p = halls[1].p
  for _ in 0..<90 {
    assert_true(g.advance(east.mul(0.25)))
  }
  assert_true(g.clear(g.muzzle(), roads[1].door().up(1.8).sub(east)))
}

///|
test "the input stream holds aim once and releases movement across chunks" {
  let g = fixture()
  g.keys([], [87, 501])
  g.look(14, 0)
  g.frames(30)
  g.keys([87, 501], [501])
  assert_true(g.ads && !g.held[0] && g.yaw > 0)
  g.keys([501], [])
  g.keys([], [501])
  assert_false(g.ads)
}

///|
test "the observation bay registers above the lift and a retry faces Overseer" {
  let g = fixture()
  g.collect(Drive)
  g.room = 27
  g.rec.seen[27] = true
  g.p = roads[112].lift_center()
  g.frames(275)
  assert_eq(g.room, 95)
  g.yaw = Pi * 0.75
  g.held[0] = true
  g.frames(94)
  assert_eq(g.rec.anchor, 95)
  g.held[0] = false
  g.yaw = Pi / 2
  for _ in 0..<2 {
    assert_true(g.safe(g.p))
    g.held[0] = true
    g.held[4] = true
    g.frames(170)
    assert_eq(g.arena, 28)
    g.hurt_tank(100, halls[28].p)
    assert_true(g.mode == Death)
    g.frames(182)
    assert_true(g.mode == Play && g.room == 95 && g.hp == g.max_hp())
  }
}
