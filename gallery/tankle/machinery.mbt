///|
#derive(Eq)
priv enum Material {
  Steel
  Wood
  Vessel
  Cargo
  Pillar
  Ingot
  Stamp
  Shuttle
  Train
  Slide
  Reef
}

///|
priv struct Block {
  mut p : V
  size : V
  mat : Material
  mut hp : Double
  mut fuse : Double
  mut phase : Double
}

///|
fn Block::hit(b : Block, p : V, pad : Double) -> Bool {
  let d = p.sub(b.p)
  b.hp > 0 &&
  d.x.abs() < b.size.x + pad &&
  d.z.abs() < b.size.z + pad &&
  d.y.abs() < b.size.y + pad
}

///|
const PressOffset : Double = 9.5

///|
fn Game::build_hall(g : Game, i : Int32) -> Unit {
  let h = halls[i]
  fn block(
    x : Double,
    z : Double,
    w : Double,
    height : Double,
    l : Double,
    mat : Material,
  ) -> Unit {
    g.blocks.push({
      p: h.p.add(v(x, height, z)),
      size: v(w, height, l),
      mat,
      hp: 2,
      fuse: 0,
      phase: 0,
    })
  }
  let crane = i is (1 | 9 | 27)
  if lock(i) is Some(b) {
    for k in b.rocks {
      let d = b.point(k).sub(h.p)
      block(d.x, d.z, 2.37, 1.42, 2.37, Reef)
    }
  }
  // The express cage passes straight through this intermediate floor.
  if i == 16 {
    for s in [-5.23, 5.23] {
      block(-11 + s, 11, 0.23, 7, 5.2, Steel)
      block(-11, 11 + s, 5.2, 7, 0.23, Steel)
    }
  }
  if i is (73 | 77) {
    for j in -1..<=1 {
      let phase = j.to_double() * (if i == 73 { 1.17 } else { 2.52 })
      block(
        j.to_double() * 12,
        15.4 * @math.sin(phase),
        2.24,
        2.28,
        if i == 73 {
          5.2
        } else {
          7.2
        },
        Train,
      )
      g.blocks[g.blocks.length() - 1].phase = phase
    }
  }
  let yard = yard_index(i)
  if yard >= 0 {
    for j in 1..<g.rec.loads.unwrap()[yard].length() {
      if j == 5 {
        continue
      }
      let a = bay_offset(j)
      let rack = a.add(a.unit().mul(6.85))
      block(rack.x, rack.z, 2.21, 0.36, 2.21, Steel)
    }
  }
  if i is (9 | 10 | 12) {
    for x in [-12.0, 12.0] {
      for z in [-15.8, 15.8] {
        block(x, z, 4.21, 0.89, 1.84, Steel)
      }
    }
  }
  if i == 11 {
    block(-13, 0, 1.96, 1.55, 1.96, Shuttle)
    g.blocks[g.blocks.length() - 1].p = g.rec.shuttle_pos(g.rec.trolley)
  }
  if i == 63 {
    for j in 0..<3 {
      let z = j.to_double() * 12 - 12
      block(-7, z, 2.9, 1.16, 5.76, Stamp)
      g.blocks[g.blocks.length() - 1].phase = j.to_double() * 1.68
    }
    for j in 0..<2 {
      block(1 + j.to_double() * 12, 10, 1.9, 1.16, 3.1, Stamp)
      g.blocks[g.blocks.length() - 1].phase = 2.4 + j.to_double() * 2.6
    }
    block(7, 10, 3.5, 2.48, 3.1, Steel)
    block(-16, 10, 5.7, 2.48, 3.1, Steel)
  }
  if i == 66 && !g.rec.won[66] {
    block(rail_path[0].x, rail_path[0].z, 1.86, 1.34, 1.86, Ingot)
  }
  if h.foes.length() > 0 {
    if i == 37 {
      for side in [-1.0, 1.0] {
        block(side * 17, -6, 2, 1.85, 2, Steel)
      }
    } else if i == 44 {
      // Leave the west side of the landing clear as far as the exit.
      block(8, -7, 1.6, 2.22, 4.7, Steel)
      block(-10, -10, 2.26, 1.47, 2.26, Wood)
      block(12, 11, 0.9, 1.4, 0.9, Vessel)
    } else if i == 41 {
      // A free turning lane to the north and an armoured inner approach.
      block(8, -10, 1.6, 2.35, 5.9, Steel)
      block(-11, -8, 2.4, 1.72, 2.4, Wood)
      block(-15, 4, 0.9, 1.4, 0.9, Vessel)
      block(14, 13, 2.32, 2.03, 3.75, Steel)
    } else if i == 14 {
      for x in [-12.0, 12.0] {
        block(x, 0, 1, 2.5, 15, Steel)
      }
      for x in [-17.0, 17.0] {
        for z in [-9.0, 9.0] {
          block(x, z, 2.73, 1.9, 2.75, Steel)
        }
      }
    } else {
      block(
        if i == 18 {
          -14
        } else {
          -10
        },
        if i == 27 {
          1
        } else {
          7
        },
        2,
        2,
        2,
        Steel,
      )
      block(
        if i == 21 {
          16
        } else {
          10
        },
        if crane {
          -11
        } else {
          -7
        },
        2,
        1.7,
        2,
        Steel,
      )
      if !h.boss() {
        block(-8, if crane { -10 } else { -8 }, 1.6, 1.6, 1.6, Wood)
        block(8, 9, 0.9, 1.4, 0.9, Vessel)
      }
    }
  }
  if i is (1 | 2 | 7) {
    for x in [-14.0, 14.0] {
      block(x, PressOffset, 1.5, 6, 2.8, Pillar)
    }
  }
  if crane {
    block(0, -5, 2, 1.8, 1.5, Cargo)
  }
  if i == 15 {
    block(-6, g.rec.shield, 1, 2, 4, Slide)
  }
}

///|
fn Road::door(e : Road) -> V {
  e.point(if e.gate == Shutter { 0.96 } else if e.a == 18 { 0.12 } else { 0.5 })
}

///|
fn Game::primed(g : Game) -> Bool {
  g.rec.won[198] || g.rec.power[56] > 0 || g.rec.won[50]
}

///|
fn Game::feed_ready(g : Game) -> Bool {
  for i, e in roads {
    if e.a == 47 && e.gate == Tray {
      return g.rec.power[i] >= 1
    }
  }
  false
}

///|
fn Road::lift_center(e : Road) -> V {
  e.start.add(v(-11, 0, 11))
}

///|
fn Game::lift_y(g : Game, i : Int32) -> Double {
  let e = roads[i]
  let travel = (e.end.y - e.start.y).abs() / 11
  let cycle = travel + 3
  let t = g.lifts[i]
  let f = if t < cycle {
    (t - 3).max(0) / travel
  } else {
    1 - (t - cycle - 3).max(0) / travel
  }
  e.start.y + (e.end.y - e.start.y) * f
}

///|
fn Game::machinery(g : Game, dt : Double) -> Unit {
  if g.delivery > 0 {
    g.delivery = (g.delivery - dt).max(0)
    if g.delivery == 0 {
      g.sound(4, at=halls[12].pickup())
    }
  }
  for i, e in roads {
    if g.rec.power[i] > 0 && g.rec.power[i] < 1 {
      g.rec.power[i] = (g.rec.power[i] + dt / 1.4).min(1)
      if g.rec.power[i] == 1 {
        g.dirty = true
        g.sound(4)
      }
    }
    if e.bed != Lift || !g.open(i) {
      continue
    }
    let d = g.p.sub(e.lift_center())
    let y = g.lift_y(i)
    let r = d.x.abs().max(d.z.abs())
    let on = (g.p.y - y).abs() < 0.1
    if on && r > 4 && r < 6 {
      continue
    }
    let period = 6.0 + 2.0 * (e.end.y - e.start.y).abs() / 11
    g.lifts[i] += dt
    if g.lifts[i] >= period {
      g.lifts[i] -= period
    }
    let next = g.lift_y(i)
    if on && r <= 4 {
      g.p = v(g.p.x, next, g.p.z)
      if next == e.start.y || next == e.end.y {
        g.room = if next == e.start.y { e.a } else { e.b }
        if y != next {
          g.sound(4)
        }
      }
    }
  }
  for b in g.blocks {
    if b.mat == Train {
      g.cross_traffic(b, dt)
    }
    if b.mat == Shuttle {
      g.dispatch(b, dt)
    }
    if b.mat == Stamp {
      g.stamp(b, dt)
    }
    if b.mat == Cargo {
      let origin = (b.p.x / 64).round() * 64
      let phase = b.phase + dt * 0.67
      let x = origin + 9.6 * @math.sin(phase)
      let old = b.p
      b.p = v(x, b.p.y, b.p.z)
      if b.hit(g.p.up(1), 2.2) ||
        g.foes.any(f => f.hp > 0 && b.hit(f.center(), f.radius)) {
        b.p = old
      } else {
        b.phase = phase
      }
    }
    if b.fuse > 0 {
      b.fuse -= dt
      if b.fuse <= 0 {
        b.hp = 0
        g.blast(b.p, 5.5, 3, 8, -1)
      }
    }
  }
  let s = g.rec.switches
  if g.ferry > 0 && g.ferry < 1 {
    let next = (g.ferry + dt * 0.24).min(1)
    let q = tender(next)
    if !q.flat().near(g.p.flat(), 3.8) || (q.y - g.p.y).abs() > 4 {
      g.ferry = next
      if next == 1 {
        s[7] = true
        g.dirty = true
        g.sound(5, at=q)
      }
    }
  }
  for j in 0..<2 {
    let step = if s[3 + j] { dt * 2.18 } else { -dt * 2.18 }
    g.gutters[j] = (g.gutters[j] + step).clamp(min=0, max=1)
  }
  if g.rec.bloom >= 2 {
    return
  }
  if g.gutters[0] == 1 && g.gutters[1] == 1 && s[5] {
    g.rec.bloom = (g.rec.bloom + dt).min(2)
    if g.rec.bloom == 2 {
      g.dirty = true
      g.sound(6)
    }
  } else {
    g.rec.bloom = (g.rec.bloom - 1.2 * dt).max(0)
  }
}

///|
let switches : ReadOnlyArray[(Int32, Double, Double)] = [
  (11, -6, 10),
  (11, 6, 10),
  (11, 0, -14),
  (22, -10, 7),
  (22, 10, 7),
  (22, 0, 12),
  (134, 0, 12),
  (21, 10, -7),
  (36, -8, 8),
  (18, -8, 6),
]

///|
fn switch_pos(index : Int32) -> V {
  let (room, x, z) = switches[index]
  halls[room].p.add(v(x, 1.7, z))
}

///|
fn Game::support(g : Game, p : V) -> (Double, Bed, Int32)? {
  for i, e in roads {
    if e.bed == Lift {
      if g.open(i) {
        let d = p.sub(e.lift_center())
        if d.x.abs().max(d.z.abs()) < 5 &&
          p.y >= e.start.y.min(e.end.y) - 1 &&
          p.y <= e.start.y.max(e.end.y) + 1 {
          let y = g.lift_y(i)
          if (p.y - y).abs() < 0.4 {
            return Some((y, Lift, g.room))
          }
          // A shaft only cuts its two connected landings.
          if (p.y - e.start.y).abs() < 1 || (p.y - e.end.y).abs() < 1 {
            return None
          }
        }
      }
      continue
    }
    let d = p.sub(e.start)
    let u = d.dot(e.axis)
    if u < -1 || u > e.length + 1 || d.dot(e.axis.right()).abs() > 5.1 {
      continue
    }
    let y = e.point((u / e.length).clamp(min=0, max=1)).y
    if (p.y - y).abs() > 0.8 {
      continue
    }
    if !g.open(i) && p.sub(e.door()).dot(e.axis).abs() < 1.7 {
      return None
    }
    if e.bed == Water && !g.has(FloatKit) {
      return None
    }
    return Some((y, if i == 50 && g.open(50) { Dry } else { e.bed }, g.room))
  }
  for i, h in halls {
    if h.inside(p, margin=1) && (h.p.y - p.y).abs() < 0.5 {
      if g.arena >= 0 && i != g.arena {
        return None
      }
      let d = p.sub(h.p)
      if water_bed(i, d) {
        if !g.has(FloatKit) {
          return None
        }
        return Some((h.p.y, Water, i))
      }
      let heat = (i == 68 && slag(d, g.time)) ||
        (
          hot_plate(i) &&
          !(i == 42 && g.open(50)) &&
          d.x > 5 &&
          d.x < 14 &&
          d.z > 2 &&
          d.z < 12
        )
      return Some((h.p.y, if heat { Heat } else { Dry }, i))
    }
  }
  None
}

///|
fn Game::advance(g : Game, d : V) -> Bool {
  let p = g.p.add(d)
  if g.tow is Some(t) && !t.line.in_bounds(p) {
    return false
  }
  if g.run is Some(_) && !p.near(halls[g.room].p, 24.1) {
    return false
  }
  for i, e in roads {
    if e.bed == Lift || g.open(i) || !e.door().near(p, 7) {
      continue
    }
    if p.sub(e.door()).dot(e.axis).abs() < 1.8 {
      if (e.gate == Shutter && g.speed >= 31.99 && g.has(Phoenix)) ||
        (e.gate == Thermal && g.hot && g.has(Loop)) {
        g.power(i)
        g.spark(e.door(), 0xffac43, 3)
      }
    }
  }
  guard g.support(p) is Some((y, _, room)) else { return false }
  let q = v(p.x, y, p.z)
  if room is (97 | 100 | 103) {
    for j in 0..<3 {
      if q.near(cylinder(room, j), 4.2) {
        return false
      }
    }
  }
  if room == 93 && q.near(halls[93].p.add(v(16, 0, 2)), 5.1) {
    return false
  }
  for b in g.blocks {
    if b.hit(q.up(1), 2.15) {
      if b.mat == Ingot && g.shunt(b, d) {
        continue
      }
      if g.speed >= 13 && b.mat == Wood {
        b.hp = 0
        continue
      }
      if g.speed >= 13 && b.mat == Vessel && b.fuse == 0 {
        b.fuse = 0.8
      }
      return false
    }
  }
  for f in g.foes {
    if f.hp > 0 && f.p.near(q, f.radius + 1.1) && q.sub(f.p).dot(d) < 0 {
      if f.contact <= 0 && (!f.boss || g.arena == f.home) {
        g.ram(f)
      }
      if f.hp > 0 {
        return false
      }
    }
  }
  g.p = q
  if g.room == g.rec.anchor && room != g.room {
    g.retry_yaw = Some(halls[room].p.sub(halls[g.room].p).flat().yaw())
  }
  g.room = room
  true
}

///|
fn Game::drive(g : Game, dt : Double) -> Unit {
  let f = dir(g.yaw)
  fn axis(a : Int32, b : Int32) -> Double {
    if g.held[a] == g.held[b] {
      0
    } else if g.held[a] {
      1
    } else {
      -1
    }
  }
  let wish = f.mul(axis(0, 2)).add(f.right().mul(axis(3, 1))).unit()
  let moving = wish != zero
  if moving {
    g.heading = wish.yaw()
  }
  let bed = match g.support(g.p) {
    Some((_, b, _)) => b
    None => Dry
  }
  g.afloat = bed == Water
  g.boost = moving &&
    g.held[4] &&
    g.has(Drive) &&
    !g.afloat &&
    (!g.hot || g.has(Loop))
  let limit : Double = if g.has(Phoenix) { 32 } else { 16 }
  g.speed = if !moving || g.afloat {
    10
  } else if g.boost {
    (g.speed + 12 * dt).min(limit)
  } else {
    (g.speed - 17.1 * dt).max(10)
  }
  let mut velocity = wish.mul(if g.afloat { 11.5 } else { g.speed })
  if bed == Water && g.room is (81 | 88 | 91) {
    let d = g.p.sub(halls[g.room].p)
    if water_bed(g.room, d) {
      velocity = velocity.add(g.stream(g.room, d))
    }
  }
  if bed is (Belt | Reverse | Water) {
    for e in roads {
      if e.bed != bed {
        continue
      }
      let d = g.p.sub(e.start)
      let u = d.dot(e.axis)
      if u >= 0 &&
        u <= e.length &&
        d.dot(e.axis.right()).abs() < 6 &&
        (e.point(u / e.length).y - g.p.y).abs() < 1 {
        let force = match bed {
          Belt => e.axis.mul(10.15)
          Reverse => e.axis.mul(-10.15)
          _ => e.flow(g)
        }
        velocity = velocity.add(force)
      }
    }
  }
  if g.arena == 50 {
    velocity = velocity.add(g.feed_current(g.p))
  }
  if g.hurt > 0.42 {
    velocity = velocity.add(g.impulse)
  }
  let step = velocity.mul(dt)
  let before = g.p
  if step.x != 0 {
    ignore(g.advance(v(step.x, 0, 0)))
  }
  if step.z != 0 {
    ignore(g.advance(v(0, 0, step.z)))
  }
  // Allow a glancing slide through a bend, but cut thrust if the hull
  // keeps pressing into a wall. Belts and water have their own drift.
  let moved = g.p.sub(before)
  g.stalled = if moving && bed == Dry && moved.dot(wish) < g.speed * dt * 0.04 {
    g.stalled + dt
  } else {
    0
  }
  if moving && (g.p.near(before, 0.0001) || g.stalled >= 0.4) {
    g.speed = 10
    g.boost = false
  }
  let delta = g.heading - g.hull_yaw
  let turn = @math.atan2(@math.sin(delta), @math.cos(delta))
  let rotation = turn.clamp(min=-10 * dt, max=10 * dt)
  g.hull_yaw += rotation
  let forward = dir(g.hull_yaw)
  if !g.afloat {
    g.travel += moved.dot(forward)
    g.track_turn += rotation
  }
  if g.has(FloatKit) {
    g.float_step(dt, moved)
  }
  let measured = moved.mul(1 / dt)
  let change = measured.sub(g.last_velocity)
  g.last_velocity = measured
  let damping = @math.exp(-8 * dt)
  g.body_pitch = (g.body_pitch * damping + change.dot(forward) * 0.006).clamp(
    min=-0.082,
    max=0.082,
  )
  g.body_roll = (g.body_roll * damping - change.dot(forward.right()) * 0.005).clamp(
    min=-0.064,
    max=0.064,
  )
  if g.boost {
    g.add_heat(15 * dt)
  }
  if bed == Heat {
    g.add_heat(28 * dt)
  }
  if !g.boost && g.delay <= 0 && bed != Heat {
    g.heat = (g.heat - dt * (if g.has(Filter) { 62.5 } else { 50 })).max(0)
    if g.heat <= 30 {
      g.hot = false
    }
  }
}

///|
fn Game::add_heat(g : Game, n : Double) -> Unit {
  g.heat = (g.heat + n).min(100)
  if g.heat >= 100 && !g.hot {
    g.hot = true
    g.sound(7)
  }
}
