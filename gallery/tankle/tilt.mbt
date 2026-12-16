///|
/// Local coordinates always face away from the operator's station.
priv struct Rig {
  room : Int32
  forward : V
  walls : Array[V]
  drains : Array[V]
  sockets : Array[V]
  start : V
}

///|
fn rig_layout(room : Int32, forward : V, rows : Array[String]) -> Rig {
  let walls = []
  let drains = []
  let mut start = zero
  let sockets = []
  for j, row in rows {
    for i, ch in row {
      let q = v((i - 4).to_double() * 3.8, 0, (4 - j).to_double() * 3.8)
      match ch {
        '#' => walls.push(q)
        '!' => drains.push(q)
        'o' => start = q
        '.' => ()
        _ => {
          let n = ch.to_int() - '1'.to_int()
          while sockets.length() <= n {
            sockets.push(zero)
          }
          sockets[n] = q
        }
      }
    }
  }
  { room, forward, walls, drains, sockets, start, }
}

///|
let test_rigs : ReadOnlyArray[Rig] = [
  rig_layout(96, north.mul(-1), [
    ".........", ".3.....4.", "...######", "...#.....", ".2.....1.", ".####....",
    ".....#...", "...#.#...", "....o....",
  ]),
  rig_layout(98, east, [
    ".........", ".3.#.4.5.", "...#..#..", "##.##.###", "...#.....", ".#...#..2",
    ".#####.#.", ".1..o..#.", ".......#.",
  ]),
  rig_layout(101, east, [
    "....4..3.", ".!#..##..", ".###.!.#.", "5..#.#...", ".#.#.###.", ".#.2...#.",
    ".####!.#.", "6..#...1.", "...!o....",
  ]),
  rig_layout(105, east.mul(-1), [
    "4..#..5..", ".!.#.###.", ".#...#.!.", ".###.#.6.", "..3#!#.#.", "##.#...#.",
    "1..###.#.", ".#.!...#7", ".#..o#2..",
  ]),
]

///|
fn rig(room : Int32) -> Rig? {
  for r in test_rigs {
    if r.room == room {
      return Some(r)
    }
  }
  None
}

///|
fn Rig::station(r : Rig) -> V {
  halls[r.room].p.sub(r.forward.mul(21.5))
}

///|
priv struct Tilt {
  rig : Rig
  mut p : V
  mut velocity : V
  mut slope : V
  mut pole : V
  mut lit : Int32
  mut fall : Double
  mut age : Double
  mut finish : Double
  mut ping : Double
}

///|
fn Game::begin_table(g : Game, r : Rig) -> Unit {
  if !g.p.near(r.station(), 4.1) {
    return
  }
  g.table = Some({
    rig: r,
    p: r.start,
    velocity: zero,
    slope: zero,
    pole: vertical,
    lit: 0,
    fall: 0,
    age: 0,
    finish: 0,
    ping: 0,
  })
  g.ads = false
  g.boost = false
  g.beam.clear()
  g.held.fill(false)
  g.sound(4)
}

///|
fn Game::leave_table(g : Game) -> Unit {
  g.table = None
  g.held.fill(false)
  g.last_velocity = zero
  g.sound(4)
}

///|
const BallRadius : Double = 1.06

///|
fn Tilt::rebound(t : Tilt, n : V, overlap : Double) -> Double {
  t.p = t.p.add(n.mul(overlap))
  let speed = (-t.velocity.dot(n)).max(0)
  t.velocity = t.velocity.add(n.mul(1.34 * speed))
  speed
}

///|
fn Tilt::move_ball(t : Tilt, dt : Double) -> Double {
  let old = t.p
  t.p = t.p.add(t.velocity.mul(dt))
  let mut hit = 0.0
  for axis in [north, east] {
    let d = t.p.dot(axis)
    let clip = d.abs() + BallRadius - 17.1
    if clip > 0 {
      hit = hit.max(t.rebound(if d > 0 { axis.mul(-1) } else { axis }, clip))
    }
  }
  // Contact with the closest point on a block preserves glancing motion
  // and lets the ball roll around corners without catching on a seam.
  for wall in t.rig.walls {
    let delta = t.p.sub(wall)
    let d = delta.sub(
      v(delta.x.clamp(min=-1.9, max=1.9), 0, delta.z.clamp(min=-1.9, max=1.9)),
    )
    if d.len() < BallRadius {
      hit = hit.max(t.rebound(d.unit(), BallRadius - d.len()))
    }
  }
  let travel = t.p.sub(old)
  if travel.len() > 0.00001 {
    let n = vertical.cross(travel).unit()
    let a = travel.len() / BallRadius
    let c = @math.cos(a)
    t.pole = t.pole
      .mul(c)
      .add(n.cross(t.pole).mul(@math.sin(a)))
      .add(n.mul(n.dot(t.pole) * (1 - c)))
      .unit()
  }
  hit
}

///|
fn Game::tilt(g : Game, t : Tilt, dt : Double) -> Unit {
  t.age += dt
  if t.finish > 0 {
    t.finish -= dt
    if t.finish <= 0 {
      g.leave_table()
    }
    return
  }
  if t.fall > 0 {
    t.fall -= dt
    if t.fall <= 0 {
      t.p = if t.lit == 0 { t.rig.start } else { t.rig.sockets[t.lit - 1] }
      t.velocity = zero
      t.slope = zero
      g.sound(4)
    }
    return
  }
  fn axis(a : Int32, b : Int32) -> Double {
    if g.held[a] == g.held[b] {
      0
    } else if g.held[a] {
      1
    } else {
      -1
    }
  }
  let wish = v(axis(3, 1), 0, axis(0, 2)).unit()
  let brake = g.held[4]
  let goal = if brake { zero } else { wish }
  t.slope = t.slope.add(goal.sub(t.slope).mul(1 - @math.exp(-11 * dt)))
  // Rolling inertia with viscous drag. The magnetic brake damps motion
  // even before the platform has finished returning to level.
  let drag = if brake { 12.0 } else { 1.22 }
  t.velocity = t.velocity.add(t.slope.mul(18.5 * dt)).mul(@math.exp(-drag * dt))
  t.ping -= dt
  if t.move_ball(dt) > 3 && t.ping <= 0 {
    g.sound(17)
    t.ping = 0.1
  }
  if t.rig.drains.any(q => q.near(t.p, 1.43)) {
    t.fall = 0.67
    g.sound(9)
    return
  }
  if t.p.near(t.rig.sockets[t.lit], 1.78) {
    t.lit += 1
    g.sound(11 + (t.lit - 1) % 6)
    if t.lit == t.rig.sockets.length() {
      g.rec.won[t.rig.room] = true
      g.dirty = true
      t.finish = 1.35
      g.sound(6)
    }
  }
}
