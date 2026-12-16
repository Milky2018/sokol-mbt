///|
test "the bench rolls, coasts, pauses, brakes and restarts at its last live socket" {
  let g = fixture()
  let b = test_rigs[2]
  g.room = b.room
  g.p = b.station()
  g.input(69, true)
  g.input(69, false)
  let t = g.table.unwrap()
  g.held[3] = true
  g.frames(47)
  g.held[3] = false
  let speed = t.velocity.len()
  assert_true(speed > 6 && t.p.x > 1 && t.pole != vertical)
  let before = t.p
  g.input(258, true)
  g.frames(30)
  assert_true(g.mode == MapView && t.p == before)
  g.input(258, true)
  g.frames(6)
  assert_true(t.p.x > before.x && t.velocity.len() < speed)
  g.held[4] = true
  g.frames(25)
  assert_true(t.velocity.len() < 0.1)
  t.p = b.sockets[0]
  g.frames(1)
  assert_eq(t.lit, 1)
  t.p = b.drains[0]
  g.frames(1)
  assert_true(t.fall > 0)
  g.frames(41)
  assert_true(t.p == b.sockets[0] && t.velocity == zero && t.lit == 1)
  g.input(69, true)
  assert_true(g.table is None && !g.rec.won[g.room] && !g.held[4])
}

///|
test "a glancing impact reverses only the normal component of the ball's motion" {
  let g = fixture()
  let r = test_rigs[0]
  g.p = r.station()
  g.begin_table(r)
  let t = g.table.unwrap()
  t.p = v(15.99, 0, 0)
  t.velocity = v(12, 0, 3)
  let impulse = t.move_ball(1.0 / 60)
  assert_eq(impulse, 12.0)
  assert_eq(t.velocity.z, 3.0)
  assert_true(t.velocity.x < 0 && t.velocity.len() < 6)
  assert_true((t.p.x + BallRadius - 17.1).abs() < 0.00001)
}

///|
test "magnet transfers conserve the charge and one hold cannot select two cylinders" {
  let g = fixture()
  g.collect(Magnet)
  g.room = 97
  let forward = bank_axis(97)
  g.p = halls[97].p.sub(forward.mul(6))
  g.frames(1)
  let p = g.pump.unwrap()
  g.yaw = cylinder(97, 0).sub(g.p).yaw()
  g.held[12] = true
  g.frames(30)
  assert_eq(p.from, 0)
  g.yaw = forward.yaw()
  g.frames(30)
  assert_eq(p.remaining, 0)
  g.held[12] = false
  g.frames(1)
  g.held[12] = true
  g.frames(2)
  assert_eq(p.remaining, 4)
  assert_false(p.select(2))
  g.held[12] = false
  for _ in 0..<52 {
    g.frames(1)
    assert_eq(p.amount[0] + p.amount[1] + p.amount[2], 6)
  }
  assert_eq(p.amount, [2, 4, 0])
  g.input(69, true)
  assert_eq(g.pump.unwrap().amount, [6, 0, 0])
  assert_false(g.open(115))
}

///|
test "a complete transfer is mandatory and each load target can be met" {
  for (room, steps) in [(97, 2), (100, 7), (103, 11)] {
    let p = Manifold::new(room)
    let start = p.amount.copy()
    let queue = [(start, 0)]
    let seen = [start]
    let mut best = -1
    let mut head = 0
    while head < queue.length() {
      let (levels, n) = queue[head]
      head += 1
      if levels == p.demand {
        best = n
        break
      }
      for a in 0..<3 {
        for b in 0..<3 {
          if a == b {
            continue
          }
          let q = levels.copy()
          let delta = q[a].min(p.capacity[b] - q[b])
          q[a] -= delta
          q[b] += delta
          if !seen.contains(q) {
            seen.push(q)
            queue.push((q, n + 1))
          }
        }
      }
    }
    assert_eq(best, steps)
  }
}

///|
test "a rotating tray only measures descending loads over the active plate" {
  let g = fixture()
  g.room = 104
  g.p = halls[104].p
  for j in 0..<5 {
    let a = platen(j, g.time).up(1)
    assert_false(g.open(122))
    assert_false(g.impact(a, false, g.p))
    assert_false(g.impact(a.add(east.mul(3.1)), true, g.p))
    assert_true(g.impact(a, true, g.p))
    g.time += 1.35
  }
  assert_true(g.open(122) && !g.open(31))
  g.rec.won[105] = true
  assert_true(g.open(31) && g.open(123))
}

///|
test "deck rejects a repeated plate, supports undo and holds the finish until last" {
  let g = fixture()
  let b = decks[0]
  g.room = b.room
  g.p = b.point(b.n / 2)
  g.test_deck()
  let d = g.deck.unwrap()
  g.frames(21)
  fn tap(key : Int32) -> Unit {
    g.input(g.settings.keys[key], true)
    g.input(g.settings.keys[key], false)
    g.frames(21)
  }
  tap(3)
  tap(1)
  assert_eq(d.path, [2, 3])
  tap(4)
  assert_eq(d.path, [2])
  for k in [3, 0, 0, 0, 0, 1] {
    tap(k)
  }
  assert_true(d.alarm > 0 && !g.rec.won[g.room])
  assert_eq(d.path, [2, 3, 8, 13, 18, 23])
  tap(5)
  assert_true(g.deck is None)
}

///|
test "each crash deck admits a single-stroke path with the marked exit last" {
  for k, b in decks {
    let used = Array::make(b.live.length(), false)
    fn paths(j : Int32, left : Int32) -> Int32 {
      if j == b.end {
        return if left == 1 { 1 } else { 0 }
      }
      used[j] = true
      let mut n = 0
      for key in 0..<4 {
        let next = b.next(j, key)
        if next >= 0 && !used[next] {
          n += paths(next, left - 1)
        }
      }
      used[j] = false
      n
    }
    assert_eq(paths(b.n / 2, b.total), [1, 1, 1, 2, 1, 1][k])
  }
}

///|
test "Overseer shutters cycle separately, then one reserve pair guards the core" {
  let g = fixture()
  g.foes.clear()
  let f = enemy(28, Overseer, 0)
  g.foes.push(f)
  g.room = 28
  g.arena = 28
  g.p = f.p.sub(east.mul(17))
  g.damage(f, 12, east, contact=f.hub(0))
  assert_eq(f.hp, 36.0)
  f.stations[0].target = g.p
  f.stations[0].warn = 0.01
  g.ai(1.0 / 60)
  assert_eq(g.shots.length(), 3)
  assert_true(f.open_side(0) && !f.open_side(1))
  g.damage(f, 12, east, contact=f.hub(1))
  assert_eq(f.hp, 36.0)
  f.stations[1].warn = 0.01
  g.damage(f, 12, east, contact=f.hub(0))
  assert_eq(f.hp, 26.0)
  assert_false(f.active_station(2))
  g.damage(f, 12, f.facing)
  assert_eq(f.hp, 16.0)
  assert_true(f.active_station(2))
  for _ in 0..<10 {
    g.ai(1.0 / 60)
  }
  assert_eq(g.shots.length(), 3)
  assert_eq(g.foes.length(), 3)
  g.damage(f, 16, east)
  assert_true(g.rec.won[28] && g.arena < 0 && g.foes.all(a => a.hp <= 0))
}

///|
test "parking at the entrance and continuously firing cannot defeat Overseer" {
  let g = fixture()
  for part in [Drive, Jacket, Flower, Dock, Band] {
    g.collect(part)
  }
  g.rebuild()
  g.p = halls[28].p.sub(east.mul(17))
  g.room = 28
  g.yaw = Pi / 2
  g.held[12] = true
  for _ in 0..<3600 {
    g.frames(1)
    if g.mode != Play || g.rec.won[28] {
      break
    }
  }
  assert_true(g.mode == Death && !g.rec.won[28])
}

///|
test "each orange gate needs a run-up and has space to reach full speed" {
  for i, e in roads {
    if e.gate != Shutter {
      continue
    }
    let g = fixture()
    g.collect(Drive)
    g.collect(Phoenix)
    g.foes.clear()
    g.room = e.a
    g.p = e.door().sub(e.axis.mul(12))
    g.yaw = e.axis.yaw()
    g.held[0] = true
    g.held[4] = true
    g.frames(150)
    assert_false(g.open(i))
    g.p = halls[e.a].p.sub(e.axis.mul(11.5))
    g.frames(170)
    assert_true(g.open(i))
  }
}

///|
test "a shallow slide against a wall cannot charge Phoenix in place" {
  let g = fixture()
  g.collect(Drive)
  g.collect(Phoenix)
  g.room = 118
  g.p = halls[118].p.add(v(-25.99, 0, 13))
  g.yaw = -Pi / 2 + 0.01
  g.held[0] = true
  g.held[4] = true
  g.frames(137)
  assert_true(g.p.z > halls[118].p.z + 13)
  assert_false(g.boost)
  assert_eq(g.speed, 10.0)
}
