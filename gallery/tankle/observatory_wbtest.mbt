///|
test "both mirrors show the Guardian from the approach and reflect onto its rear" {
  let g = fixture()
  g.collect(Laser)
  g.room = 37
  g.arena = 37
  g.p = halls[37].p.sub(north.mul(17))
  g.ads = true
  g.foes.clear()
  let boss = enemy(37, Guardian, 0)
  g.foes.push(boss)
  for i in 0..<2 {
    let (center, n) = mirror(37, i, 0)
    let image = boss.center().sub(n.mul(2 * boss.center().sub(center).dot(n)))
    let ray = image.sub(g.muzzle())
    g.yaw = ray.yaw()
    g.pitch = g.settings.pitch * Pi / 180 - @math.atan2(ray.y, ray.flat().len())
    let hp = boss.hp
    g.beam.clear()
    g.laser(0)
    assert_eq(boss.hp, hp)
    assert_eq(g.beam.length(), 2)
    assert_true(g.rear_sight(boss))
    assert_true(g.beam[0].near(center, 0.5))
    assert_true(g.beam[1].near(boss.center(), boss.radius * 1.15))
    g.beam.clear()
    g.laser(1.0 / 60)
    assert_true(boss.hp < hp)
  }
  let view = g.camera()
  view.scene(g)
  assert_eq(view.mirrors.length(), 2)
  for (p, n) in view.mirrors {
    assert_true(view.eye.sub(p).dot(n) > 0)
    assert_true((n.len() - 1).abs() < 0.00001)
  }
}

///|
test "only light reflected onto the painted collector latches the return" {
  let g = fixture()
  g.collect(Laser)
  g.room = 36
  g.ads = true
  g.pitch = g.settings.pitch * Pi / 180
  let c = halls[36].p
  g.p = c.add(v(7, 0, 9))
  g.yaw = Pi / 2
  g.laser(0.1)
  assert_eq(g.rec.power[43], 0.0)
  g.p = c.add(v(1.54, 0, -6))
  g.yaw = 0
  g.beam.clear()
  g.laser(0.1)
  assert_eq(g.beam.length(), 2)
  assert_eq(g.rec.power[43], 0.0)
  g.p = c.add(v(1.22, 0, -6))
  g.beam.clear()
  g.laser(0.1)
  assert_true(g.rec.power[43] > 0 && g.rec.power[132] > 0)
  assert_eq(g.rec.power[44], 0.0)
  let (pane, n) = mirror(36, 0, 0)
  assert_true(g.beam[0].sub(pane).dot(n).abs() < 0.00001)
}

///|
test "grazing along the glass does not send light back into the room" {
  let g = fixture()
  g.collect(Laser)
  g.room = 36
  g.ads = true
  g.pitch = g.settings.pitch * Pi / 180
  let (pane, n) = mirror(36, 0, 0)
  g.p = pane.up(-1.7).add(n.mul(0.15)).sub(n.right().mul(7))
  g.yaw = n.right().yaw()
  g.laser(0)
  assert_eq(g.beam.length(), 1)
}

///|
test "relay guide describes a complete light path and never moves the glass" {
  for b in relays {
    let g = fixture()
    g.collect(Laser)
    g.room = b.room
    g.p = b.point(b.n / 2)
    g.input(69, true)
    let o = g.optics.unwrap()
    g.input(81, true)
    assert_true(o.guide && o.mirrors == b.mirrors)
    assert_false(b.trace(o.mirrors).connected)
    assert_true(b.trace(b.guide).connected)
    assert_false(g.open(b.room + 20))
    g.frames(22)
    g.input(69, true)
    g.frames(1)
    assert_true(g.optics is None)
  }
}

///|
test "separating two adjacent mirrors needs an undo before they can light both paths" {
  let g = fixture()
  g.room = 122
  g.p = relays[5].point(3)
  g.collect(Laser)
  g.enter_relay(relays[5])
  let o = g.optics.unwrap()
  fn play(keys : String) -> Unit raise {
    for ch in keys {
      let k = match ch {
        'w' => 0
        'a' => 1
        's' => 2
        'd' => 3
        _ => 4
      }
      if !o.push(k) {
        fail("blocked at \{o.cell} going \{k} with \{o.history.length()} moves")
      }
    }
  }
  play("awdaawwwwdddsaaudddsssaaaasawwww")
  play("dwddsddwwa")
  play("sdsa")
  // Both falling diagonals are now touching, with a wall behind them.
  assert_false(o.push(1))
  play("uwaasaawddddsaaa")
  assert_true(o.b.trace(o.mirrors).connected)
}

///|
test "Guardian freezes its aim, shows each lane, locks seekers and clears the court on victory" {
  let g = fixture()
  g.room = 37
  g.arena = 37
  let f = enemy(37, Guardian, 0)
  g.foes.clear()
  g.foes.push(f)
  g.p = f.p.sub(north.mul(17))
  g.damage(f, 9, north)
  assert_eq(f.hp, 36.0)
  for i, count in [5, 2, 6, 2] {
    f.delay = 0
    g.ai(1.0 / 60)
    assert_eq(f.pattern, i + 1)
    let rays = f.rays()
    assert_eq(rays.length(), count)
    g.p = g.p.add(east.mul(if i % 2 == 0 { 4 } else { -4 }))
    for _ in 0..<69 {
      g.ai(1.0 / 60)
    }
    assert_eq(g.shots.length(), count)
    for j, s in g.shots {
      assert_true(s.from == rays[j].0 && s.to == rays[j].1)
      assert_eq(s.drift is Some(_), i == 3)
    }
    if i < 3 {
      g.shots.clear()
    }
  }
  let seeker = g.shots[0]
  let initial = seeker.drift
  for _ in 0..<72 {
    g.projectiles(1.0 / 60)
  }
  assert_true(seeker.locked && seeker.drift != initial)
  let last = seeker.drift
  g.p = g.p.add(east.mul(10))
  for _ in 0..<15 {
    g.projectiles(1.0 / 60)
  }
  assert_true(seeker.drift == last)
  g.damage(f, 36, f.facing)
  g.projectiles(1.0 / 60)
  assert_true(g.rec.won[37] && g.arena < 0 && g.shots.is_empty())
}
