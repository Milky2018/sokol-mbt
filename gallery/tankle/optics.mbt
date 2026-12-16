///|
/// Rows start at the approach, columns run left to right. Each diagonal
/// reflects a cardinal ray. A rises to the right, B falls to the right.
priv struct Relay {
  room : Int32
  axis : V
  n : Int32
  feed : Int32
  outlet : Int32
  walls : Array[Bool]
  mirrors : Array[Int32]
  slope : Array[Int32]
  guide : Array[Int32]
}

///|
fn relay(
  room : Int32,
  feed : Int32,
  outlet : Int32,
  guide : Array[Int32],
  rows : Array[String],
) -> Relay {
  let walls = []
  let mirrors = []
  let slope = []
  for line in rows {
    for ch in line {
      if ch == 'A' || ch == 'B' {
        mirrors.push(walls.length())
        slope.push(if ch == 'A' { 1 } else { 3 })
      }
      walls.push(ch == '#')
    }
  }
  {
    room,
    axis: roads[132 + room - 113].axis,
    n: rows.length(),
    feed,
    outlet,
    walls,
    mirrors,
    slope,
    guide,
  }
}

///|
let relays : ReadOnlyArray[Relay] = [
  relay(113, 2, 8, [13], ["..S..", ".....", ".A..#", "....#", "....."]),
  relay(114, 1, 4, [5, 20], ["..S..", ".#.#.", ".A...", "..#A.", "....."]),
  relay(116, 4, 13, [25, 7], [
    "...S.#", "......", "#.#B..", "#.....", "...#A.", "......",
  ]),
  relay(118, 2, 9, [22, 16, 21], [
    "...S#.", "......", "....B#", "..A.B.", "..#.#.", "#.....",
  ]),
  relay(120, 2, 7, [16, 30, 28], [
    "...S...", "#......", "..A..#.", "...#.#.", "..B#B..", "..#....", ".#....#",
  ]),
  relay(122, 3, 5, [36, 23, 29, 30], [
    "...S#..", "#..A...", "#.#.#..", "..A#.#.", "...B...", "....B..", "###.#..",
  ]),
  relay(124, 1, 0, [6, 23, 5, 18], [
    "...S..", "..A.#.", "..##..", ".B....", "#.BA.#", "...#..",
  ]),
]

///|
fn Relay::point(b : Relay, j : Int32) -> V {
  let step = 36.0 / b.n.to_double()
  let mid = (b.n - 1).to_double() / 2
  halls[b.room].p
  .add(b.axis.mul(((j / b.n).to_double() - mid) * step))
  .add(b.axis.right().mul(((j % b.n).to_double() - mid) * step))
}

///|
fn Relay::next(b : Relay, j : Int32, d : Int32) -> Int32 {
  match d {
    0 => if j % b.n == b.n - 1 { -1 } else { j + 1 }
    1 => if j + b.n >= b.n * b.n { -1 } else { j + b.n }
    2 => if j % b.n == 0 { -1 } else { j - 1 }
    _ => if j < b.n { -1 } else { j - b.n }
  }
}

///|
fn Relay::port(b : Relay, code : Int32) -> V {
  let offset = 36.0 * ((code % b.n).to_double() + 0.5) / b.n.to_double() - 18
  let (x, z) : (Double, Double) = match code / b.n {
    0 => (19.5, offset)
    1 => (offset, 19.5)
    2 => (-19.5, offset)
    _ => (offset, -19.5)
  }
  halls[b.room].p.add(b.axis.right().mul(x)).add(b.axis.mul(z))
}

///|
priv struct LightPath {
  points : Array[V]
  lit : Array[Bool]
  connected : Bool
}

///|
/// A beam entering a reversible optical network from outside cannot enter
/// a cycle. Retracing each reflection would lead to two different sources.
fn Relay::trace(b : Relay, mirrors : Array[Int32]) -> LightPath {
  let points = [b.port(2 * b.n + b.feed)]
  let lit = Array::make(mirrors.length(), false)
  let mut cell = b.feed * b.n
  let mut d = 0
  while !b.walls[cell] {
    if mirrors.search(cell) is Some(i) {
      lit[i] = true
      d = d ^ b.slope[i]
      points.push(b.point(cell))
    }
    let next = b.next(cell, d)
    if next < 0 {
      let exit = d * b.n + (if d % 2 == 0 { cell / b.n } else { cell % b.n })
      points.push(b.port(exit))
      return { points, lit, connected: exit == b.outlet && lit.all(x => x), }
    }
    cell = next
  }
  points.push(b.point(cell))
  { points, lit, connected: false, }
}

///|
priv struct Optics {
  b : Relay
  mirrors : Array[Int32]
  history : Array[(Int32, Int32)]
  mut cell : Int32
  mut prev : V
  mut moving : Int32
  mut step : Double
  mut queue : Int32
  mut finish : Double
  mut alarm : Double
  mut guide : Bool
}

///|
fn Game::enter_relay(g : Game, b : Relay) -> Unit {
  let cell = b.n / 2
  if !g.p.near(b.point(cell), 6) || !g.has(Laser) {
    return
  }
  g.optics = Some({
    b,
    mirrors: b.mirrors.copy(),
    history: [],
    cell,
    prev: g.p,
    moving: -1,
    step: 0,
    queue: -1,
    finish: 0,
    alarm: 0,
    guide: false,
  })
  g.held.fill(false)
  g.ads = false
  g.boost = false
  g.speed = 10
  g.beam.clear()
  g.last_velocity = zero
  g.select(3)
  g.sound(4)
}

///|
fn Optics::push(o : Optics, k : Int32) -> Bool {
  let b = o.b
  if k == 4 {
    guard o.history.pop() is Some((last, idx)) else { return false }
    if idx >= 0 {
      o.mirrors[idx] = o.cell
    }
    o.moving = idx
    o.cell = last
    return true
  }
  let d = if k == 3 { 0 } else { k + 1 }
  let next = b.next(o.cell, d)
  if next < 0 || b.walls[next] {
    return false
  }
  let idx = o.mirrors.search(next).unwrap_or(-1)
  if idx >= 0 {
    let dest = b.next(next, d)
    if dest < 0 || b.walls[dest] || o.mirrors.contains(dest) {
      return false
    }
    o.mirrors[idx] = dest
  }
  o.history.push((o.cell, idx))
  o.moving = idx
  o.cell = next
  true
}

///|
fn Game::relay_step(g : Game, o : Optics, dt : Double) -> Unit {
  let b = o.b
  o.alarm = (o.alarm - dt).max(0)
  if o.finish > 0 {
    o.finish -= dt
    if o.finish <= 0 {
      g.optics = None
      g.held.fill(false)
    }
    return
  }
  if o.step < 1 {
    let old = g.p
    o.step = (o.step + dt * (if o.moving < 0 { 3.6 } else { 2.35 })).min(1)
    let u = o.step * o.step * (3 - 2 * o.step)
    g.p = o.prev.mul(1 - u).add(b.point(o.cell).mul(u))
    g.last_velocity = g.p.sub(old).mul(1 / dt)
    g.travel += g.p.sub(old).len()
    let angle = g.heading - g.hull_yaw
    g.hull_yaw += @math.atan2(@math.sin(angle), @math.cos(angle)).clamp(
      min=-12 * dt,
      max=12 * dt,
    )
    if o.step == 1 {
      g.last_velocity = zero
      if o.moving >= 0 {
        let beam = b.trace(o.mirrors)
        if beam.connected {
          o.finish = 1.28
          g.rec.won[b.room] = true
          if b.room == 124 {
            g.power(44, remote=true)
          }
          g.dirty = true
          g.sound(6)
        } else {
          g.sound(11 + beam.lit.filter(x => x).length())
        }
      }
    }
    return
  }
  let mut k = o.queue
  o.queue = -1
  if k < 0 {
    for j in 0..<=4 {
      if g.held[j] {
        k = j
      }
    }
  }
  if k < 0 {
    return
  }
  if k == 5 {
    g.optics = None
    g.held.fill(false)
    g.p = b.point(b.n / 2)
    g.sound(4)
  } else if o.push(k) {
    o.prev = g.p
    o.step = 0
    g.heading = b.point(o.cell).sub(g.p).yaw()
    g.sound(17)
  } else if o.alarm <= 0 {
    o.alarm = 0.28
    g.sound(9)
  }
}

///|
fn relay_in(room : Int32) -> Relay? {
  for b in relays {
    if b.room == room {
      return Some(b)
    }
  }
  None
}
