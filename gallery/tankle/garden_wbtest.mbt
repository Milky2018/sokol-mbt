///|
test "garden controls are exposed to the center of each bank" {
  let g = fixture()
  g.foes.clear()
  for j in [3, 4, 5, 7, 9] {
    let p = switch_pos(j)
    assert_false(g.blocks.any(b => b.hit(p, 1.75)))
    g.p = halls[switches[j].0].p
    g.yaw = p.sub(g.p).yaw()
    g.ads = true
    g.held[12] = true
    g.frames(5)
    g.held[12] = false
    g.frames(if j == 7 { 275 } else { 60 })
    assert_true(g.rec.switches[j])
  }
}

///|
test "each dredger can move into the middle of its pool on the first tick" {
  let g = fixture()
  for f in g.foes {
    if f.k == Dredger {
      let delta = halls[f.home].p.sub(f.p)
      assert_true(delta.len() < 8 && water_bed(f.home, delta))
      assert_true(g.walk(f, delta.unit().mul(f.speed / 60)))
    }
  }
}

///|
test "pontoons deploy in motion, drift with the flow and fold on exit" {
  let g = fixture()
  g.foes.clear()
  g.collect(Drive)
  let e = roads[22]
  g.p = e.start.sub(north.mul(1.2))
  g.room = 19
  g.held[0] = true
  g.held[4] = true
  g.frames(12)
  assert_false(g.afloat)
  g.collect(FloatKit)
  g.frames(8)
  assert_true(
    g.afloat && !g.boost && g.float_extension > 0 && g.float_extension < 1,
  )
  let t = g.travel
  g.frames(23)
  assert_eq(g.float_extension, 1.0)
  assert_true(!g.wake.is_empty())
  g.held[0] = false
  let before = g.p
  g.frames(30)
  assert_true(g.p.near(before.add(north.mul(1.75)), 0.0001))
  assert_eq(g.travel, t)
  g.rec.switches[9] = true
  let after = g.p
  g.frames(10)
  assert_true(g.p.near(after.add(north.mul(0.2)), 0.0001))
  g.held[2] = true
  g.frames(88)
  g.held[2] = false
  g.frames(60)
  assert_true(!g.afloat && g.wake.is_empty() && g.float_extension == 0)
}

///|
test "a moving trough ignores a second hit and can be turned back after it settles" {
  let g = fixture()
  g.foes.clear()
  g.room = 22
  g.p = halls[22].p
  g.ads = true
  g.yaw = switch_pos(3).sub(g.p).yaw()
  g.held[12] = true
  g.frames(31)
  g.held[12] = false
  g.frames(40)
  assert_true(g.rec.switches[3] && g.gutters[0] == 1)
  g.held[12] = true
  g.frames(5)
  g.held[12] = false
  g.frames(50)
  assert_true(!g.rec.switches[3] && g.gutters[0] == 0)
}

///|
test "the flower needs uninterrupted flow and locks the troughs at full bloom" {
  let g = fixture()
  for i in [3, 4, 5] {
    assert_true(g.impact(switch_pos(i), false, g.p))
  }
  g.frames(90)
  assert_true(g.rec.bloom > 0 && g.rec.bloom < 2)
  assert_true(g.impact(switch_pos(4), false, g.p))
  g.frames(80)
  assert_eq(g.rec.bloom, 0.0)
  assert_true(g.impact(switch_pos(4), false, g.p))
  g.frames(160)
  assert_eq(g.rec.bloom, 2.0)
  assert_false(g.impact(switch_pos(4), false, g.p))
  assert_true(g.rec.switches[4])
}

///|
test "the tender waits until the player clears the crossing before registering arrival" {
  let g = fixture()
  g.foes.clear()
  g.room = 21
  g.p = tender(0.52)
  assert_true(g.impact(switch_pos(7), false, g.p))
  g.frames(310)
  assert_true(g.ferry > 0.1 && g.ferry < 0.52 && !g.rec.switches[7])
  let stopped = g.ferry
  g.frames(60)
  assert_eq(g.ferry, stopped)
  g.p = halls[21].p
  g.frames(260)
  assert_true(g.ferry == 1 && g.rec.switches[7])
}

///|
test "all reachable stops in each lock admit a solution, even with no buds lit" {
  // Search by number of steering inputs. Track every resting position
  // separately so we can try again starting there with an empty mask.
  for n, b in basins {
    let stops = [3]
    let full = (1 << b.buds.length()) - 1
    let mut k = 0
    while k < stops.length() {
      let queue = [(stops[k], 0, 0)]
      let visited = Array::make(49 * (full + 1), false)
      let mut moves = -1
      let mut head = 0
      while head < queue.length() {
        let (cell, lit, depth) = queue[head]
        head += 1
        for dir in 0..<4 {
          let mut p = cell
          let mut mask = lit
          while true {
            let q = b.next(p, dir)
            if p == q {
              break
            }
            p = q
            mask = b.bloom(mask, p)
          }
          if mask == full {
            if moves < 0 {
              moves = depth + 1
            }
          } else if !visited[mask * 49 + p] {
            visited[mask * 49 + p] = true
            if !stops.contains(p) {
              stops.push(p)
            }
            queue.push((p, mask, depth + 1))
          }
        }
      }
      assert_true(moves > 0)
      if k == 0 {
        assert_eq(moves, [4, 7, 10, 14, 18][n])
      }
      k += 1
    }
  }
}

///|
test "lock steering buffers one turn, freezes on the map and releases on exit" {
  let g = fixture()
  let b = basins[0]
  g.foes.clear()
  g.collect(FloatKit)
  g.p = b.point(3)
  g.room = b.room
  fn tap(i : Int32) -> Unit {
    g.input(g.settings.keys[i], true)
    g.input(g.settings.keys[i], false)
  }
  tap(5)
  tap(3)
  g.frames(5)
  tap(1)
  tap(0)
  let here = g.p
  tap(11)
  g.frames(60)
  assert_true(g.mode == MapView && g.p == here)
  tap(11)
  g.frames(140)
  assert_true(g.p.near(b.point(13), 0.001))
  assert_true(g.drift is Some({ flowers: 5, pending: -1, .. }))
  tap(5)
  assert_true(g.drift is None && !g.rec.won[g.room])
}

///|
test "both sluice exits are gated on the garden side, with previously visited areas preserved" {
  let g = fixture()
  g.collect(FloatKit)
  assert_false(g.open(30) || g.open(102) || g.open(103))
  for f in g.foes {
    if f.home == 86 {
      g.damage(f, 1000, north, red=true)
    }
  }
  assert_true(g.open(102) && !g.open(103))
  g.p = roads[102].end
  assert_true(g.advance(east.mul(6)))
  g.frames(2)
  assert_true(g.open(103) && !g.open(30))
  g.rec.seen[25] = true
  assert_true(g.open(30))
}

///|
test "dredger pulls inside the fan and only the closing bite damages the hull" {
  let g = fixture()
  g.foes.clear()
  g.collect(FloatKit)
  let f = enemy(86, Dredger, 0)
  g.foes.push(f)
  g.room = 86
  f.p = halls[86].p
  f.facing = north
  f.attack = 1
  let health = g.hp
  for q in [east.mul(4), north.mul(11.1)] {
    let out = f.p.add(q)
    g.p = out
    g.ai(1.0 / 60)
    assert_true(g.p == out)
  }
  g.p = f.p.add(north.mul(8))
  g.ai(1.0 / 60)
  assert_true(g.p.near(f.p.add(north.mul(7.96)), 0.0001))
  g.p = f.p.add(north.mul(4.5))
  f.attack = 0.03
  g.ai(1.0 / 60)
  assert_eq(g.hp, health)
  g.ai(1.0 / 60)
  assert_eq(g.hp, health - 5)
}
