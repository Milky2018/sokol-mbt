///|
/// Sockets are numbered across the five rows of a bay, from 1 to 25.
/// The sign selects the matching winding on the tow head.
priv struct Induction {
  room : Int32
  name : String
  sockets : Array[Int32]
  poles : Array[Int32]
  period : Double
}

///|
let induction_lines : ReadOnlyArray[Induction] = [
  {
    room: 185,
    name: "COLD START",
    sockets: [2, 4, 24, 22, 12, 14, 3, 13],
    poles: [],
    period: 0,
  },
  {
    room: 186,
    name: "SPLIT WINDING",
    sockets: [1, 5, -25, -21, 3, 23, -15, -11, 7, 19, -13],
    poles: [],
    period: 0,
  },
  {
    room: 188,
    name: "BRASS KNOT",
    sockets: [21, 23, 25, 15, 5, 3, 1, 11, 16, 24, 20, 10, 4, 2, 12, 13],
    poles: [7, 9, 17, 19],
    period: 0,
  },
  {
    room: 190,
    name: "TWIN LOOPS",
    sockets: [2, -4, 16, -20, 22, -24, 18, -8, 10, -16, 5, -21, 3, -23, 13],
    poles: [7, 9, 17, 19],
    period: 0,
  },
  {
    room: 192,
    name: "ALTERNATOR",
    sockets: [15, 25, 1, 11, 5, 21, 3, 23, 10, 16, 6, 20, 2, 24, 13],
    poles: [8, 12, 14, 18],
    period: 3.8,
  },
  {
    room: 193,
    name: "NIGHT TRAIN",
    sockets: [1, 5, -25, -21, 19, -7, 13],
    poles: [2, 8, 12, 14, 18, 24],
    period: 4.5,
  },
  {
    room: 195,
    name: "THE CROSSING",
    sockets: [3, -3, 5, -5, 25, -25, 23, -23, 13],
    poles: [7, 9, 17, 19],
    period: 0,
  },
  {
    room: 198,
    name: "FIRST SPARK",
    sockets: [1, -25, 3, -23, 5, -21, 13, -13],
    poles: [8, 12, 14, 18],
    period: 3.1,
  },
]

///|
fn induction(room : Int32) -> Induction? {
  for line in induction_lines {
    if line.room == room {
      return Some(line)
    }
  }
  None
}

///|
fn Induction::spot(line : Induction, n : Int32) -> V {
  let a = roads[line.room + 22].axis
  let j = n.abs() - 1
  halls[line.room].p
  .add(a.right().mul((j % 5 - 2).to_double() * 9))
  .add(a.mul((2 - j / 5).to_double() * 9))
}

///|
fn Induction::in_bounds(line : Induction, p : V) -> Bool {
  let q = p.sub(halls[line.room].p)
  q.x.abs().max(q.z.abs()) < 22.1
}

///|
priv struct Core {
  mut p : V
  mut velocity : V
  mut coupled : Bool
}

///|
priv struct Tow {
  line : Induction
  cores : Array[Core]
  mut index : Int32
  mut time : Double
  mut flash : Double
  mut jam : Double
  mut finish : Double
}

///|
fn Tow::field(t : Tow, j : Int32) -> Double {
  if t.line.period == 0 {
    return 1
  }
  @math.sin((t.time / t.line.period + j.to_double() * 0.5) * Pi * 2)
}

///|
fn Game::start_tow(g : Game, line : Induction) -> Unit {
  let p = halls[g.room].p
  if !p.near(g.p, 6) {
    return
  }
  let cores = []
  for sign in [1, -1] {
    if sign < 0 && !line.sockets.any(n => n < 0) {
      continue
    }
    cores.push({
      p: line.spot(13 - sign * (if line.poles.contains(12) { 2 } else { 1 })),
      velocity: zero,
      coupled: false,
    })
  }
  g.tow = Some({ line, cores, index: 0, time: 0, flash: 0, jam: 0, finish: 0, })
  g.p = p
  g.held.fill(false)
  g.ads = false
  g.beam.clear()
  g.speed = 10
  g.boost = false
  g.last_velocity = zero
  g.yaw = roads[g.room + 22].axis.yaw()
  g.sound(4)
}

///|
fn Game::tow_step(g : Game, t : Tow, dt : Double) -> Unit {
  if t.finish > 0 {
    t.finish -= dt
    if t.finish <= 0 {
      g.tow = None
      g.held.fill(false)
      g.yaw = roads[g.room + 23].axis.yaw()
    }
    return
  }
  g.drive(dt)
  t.time += dt
  t.flash = (t.flash - dt).max(0)
  t.jam = (t.jam - dt).max(0)
  let line = t.line
  let call = line.sockets[t.index]
  for i, core in t.cores {
    let d = g.p.sub(core.p)
    let coupled = g.held[12 + i] &&
      d.len() < (if core.coupled { 18 } else { 13 })
    if coupled != core.coupled {
      core.coupled = coupled
      g.sound(if coupled { 19 } else { 20 }, at=core.p)
    }
    // Critically damped coupling, with a terminal speed below overdrive.
    let mut u = core.velocity
    if coupled {
      u = u.add(d.mul(25 * dt)).sub(u.mul(10 * dt))
      if u.len() > 14 {
        u = u.unit().mul(14)
      }
    } else {
      u = u.mul(@math.exp(-6 * dt))
    }
    let center = halls[line.room].p
    let q = core.p.add(u.mul(dt)).sub(center)
    core.p = center.add(
      v(q.x.clamp(min=-22, max=22), 0, q.z.clamp(min=-22, max=22)),
    )
    for j, n in line.poles {
      if t.field(j) < 0 {
        continue
      }
      let pole = line.spot(n)
      let offset = core.p.sub(pole)
      if offset.len() >= 4.2 {
        continue
      }
      let normal = if offset.len() < 0.001 { north } else { offset.unit() }
      core.p = pole.add(normal.mul(4.21))
      if u.dot(normal) < 0 {
        if t.jam == 0 && u.len() > 3 {
          g.sound(9, at=core.p)
          t.jam = 0.56
        }
        u = u.sub(normal.mul(1.45 * u.dot(normal)))
      }
    }
    core.velocity = u
  }
  let core = t.cores[if call > 0 { 0 } else { 1 }]
  if !core.p.near(line.spot(call), 3.62) {
    return
  }
  t.index += 1
  t.flash = 0.57
  if t.index < line.sockets.length() {
    g.sound(11 + t.index % 6, at=core.p)
  } else {
    t.finish = 1.24
    g.boost = false
    g.speed = 10
    g.last_velocity = zero
    g.rec.won[g.room] = true
    g.dirty = true
    g.sound(6)
  }
}
