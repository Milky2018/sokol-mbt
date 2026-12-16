///|
/// Ports are numbered clockwise from twelve o'clock. Positive requests
/// take steam, negative requests take coolant.
priv struct Exchange {
  room : Int32
  calls : Array[Int32]
  feed : Double
  sweep : Double
  vents : Int32
  rpm : Double
}

///|
let stations : ReadOnlyArray[Exchange] = [
  {
    room: 139,
    calls: [7, 8, -3, -4, 1, -5],
    feed: 0,
    sweep: 0,
    vents: 0,
    rpm: 0,
  },
  {
    room: 140,
    calls: [-1, 5, 6, -2, -3, 4, -8, 7],
    feed: 2,
    sweep: 0,
    vents: 1,
    rpm: 4,
  },
  {
    room: 146,
    calls: [8, -4, 6, 2, -1, -5, 3, -7, 8],
    feed: 1,
    sweep: 0.16,
    vents: 0,
    rpm: 0,
  },
  {
    room: 147,
    calls: [-6, -8, 2, -1, 5, 3, -4, 7, -3, 6],
    feed: 4,
    sweep: 0,
    vents: 2,
    rpm: -5,
  },
  {
    room: 152,
    calls: [5, 7, -3, -1, 4, -2, 8, 6, -4, 2],
    feed: 3,
    sweep: 0.23,
    vents: 1,
    rpm: 6,
  },
  {
    room: 153,
    calls: [-2, 6, -3, -5, 7, 1, -4, 8, -6, 3, 5],
    feed: 6,
    sweep: -0.2,
    vents: 2,
    rpm: 4.5,
  },
  {
    room: 156,
    calls: [1, 3, 5, -2, -8, -6, 4, -7, 8, -3, 6, 2],
    feed: 5,
    sweep: 0.28,
    vents: 3,
    rpm: -5.5,
  },
  {
    room: 157,
    calls: [7, -3, 5, 1, -4, 8, -6, 2, 4, -8, -2, 6, -5, 1],
    feed: 0,
    sweep: -0.32,
    vents: 3,
    rpm: 6.5,
  },
]

///|
fn exchange_in(i : Int32) -> Exchange? {
  for e in stations {
    if e.room == i {
      return Some(e)
    }
  }
  None
}

///|
priv struct Run {
  e : Exchange
  mut t : Double
  mut index : Int32
  mut load : Int32
  mut flash : Double
  mut leak : Double
  mut finish : Double
}

///|
fn Run::demand(r : Run) -> Int32 {
  if r.index == r.e.calls.length() {
    0
  } else {
    r.e.calls[r.index]
  }
}

///|
fn Run::radial(r : Run, a : Double, distance : Double) -> V {
  halls[r.e.room].p.add(dir(roads[r.e.room + 21].axis.yaw() + a).mul(distance))
}

///|
fn Run::source(r : Run, hot : Bool) -> V {
  r.radial(r.e.feed * Pi / 4 - Pi / 2, if hot { 9.8 } else { -9.8 })
}

///|
fn Run::port(r : Run, j : Int32) -> V {
  if j == 0 {
    return halls[r.e.room].p
  }
  let a = (j.abs() - 1).to_double() * Pi / 4
  r.radial(a + r.e.sweep * @math.sin(r.t * 0.86), 20.6)
}

///|
fn Run::vent(r : Run, j : Int32) -> V {
  r.radial(
    (j.to_double() / r.e.vents.to_double() + r.e.rpm * r.t / 60) * Pi * 2,
    14.9,
  )
}

///|
fn Game::enter_exchange(g : Game, e : Exchange) -> Unit {
  if !g.p.near(halls[e.room].p, 6) {
    return
  }
  g.run = Some({ e, t: 0, index: 0, load: 0, flash: 0, leak: 0, finish: 0, })
  g.held.fill(false)
  g.ads = false
  g.beam.clear()
  g.speed = 10
  g.boost = false
  g.last_velocity = zero
  g.yaw = roads[e.room + 21].axis.yaw()
  g.sound(4)
}

///|
fn Game::exchange_step(g : Game, r : Run, dt : Double) -> Unit {
  if r.finish > 0 {
    r.finish -= dt
    if r.finish <= 0 {
      g.run = None
      g.yaw = roads[g.room + 22].axis.yaw()
      g.held.fill(false)
    }
    return
  }
  r.t += dt
  r.flash = (r.flash - dt).max(0)
  r.leak = (r.leak - dt).max(0)
  // The insulated reservoir slows cooling. Boosting can still warm
  // a cold load, so release the throttle on long return runs.
  if r.load != 0 {
    g.delay = dt
  }
  g.drive(dt)
  if r.load != 0 && !g.boost {
    g.heat = (g.heat - 6 * dt).max(0)
    if g.heat <= 30 {
      g.hot = false
    }
  }
  let call = r.demand()
  if call != 0 {
    for hot in [true, false] {
      if !g.p.near(r.source(hot), 4.32) {
        continue
      }
      let load = if hot { 1 } else { -1 }
      if r.load != load {
        g.sound(if hot { 12 } else { 15 })
      }
      r.load = load
      r.leak = 0
      g.heat = if hot { 100 } else { 0 }
      g.hot = hot
    }
    let mut loss = (r.load == 1 && g.heat < 50) ||
      (r.load == -1 && g.heat >= 50)
    for j in 0..<r.e.vents {
      if g.speed < 20 && g.p.near(r.vent(j), 3.52) {
        loss = true
      }
    }
    if r.load != 0 && loss {
      g.sound(9)
      r.load = 0
      r.leak = 1.4
    }
    if call * r.load <= 0 {
      return
    }
  }
  if !g.p.near(r.port(call), 4.6) {
    return
  }
  if call == 0 {
    r.finish = 1.24
    g.boost = false
    g.speed = 10
    g.last_velocity = zero
    g.rec.won[g.room] = true
    g.dirty = true
    g.sound(6)
  } else {
    g.sound(11 + r.index % 6)
    r.index += 1
    r.flash = 0.46
    if r.demand() * call <= 0 {
      r.load = 0
    }
  }
}
