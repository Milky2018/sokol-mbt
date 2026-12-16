///|
/// The lock is a seven by seven pool. Numbering runs left to right from
/// the intake, so every lock uses the same steering relative to its camera.
priv struct Basin {
  room : Int32
  forward : V
  rocks : Array[Int32]
  buds : Array[Int32]
}

///|
let basins : ReadOnlyArray[Basin] = [
  { room: 80, forward: north, rocks: [8, 41, 29, 20], buds: [4, 16, 5], },
  {
    room: 82,
    forward: east.mul(-1),
    rocks: [17, 39, 0, 27, 18, 11],
    buds: [2, 4, 26, 14],
  },
  {
    room: 84,
    forward: east.mul(-1),
    rocks: [45, 35, 46, 2, 11, 43, 28, 9],
    buds: [24, 26, 14, 20, 33],
  },
  {
    room: 89,
    forward: north.mul(-1),
    rocks: [36, 7, 40, 31, 30, 38, 13, 16, 1, 15],
    buds: [23, 6, 32, 20, 44, 8],
  },
  {
    room: 92,
    forward: north,
    rocks: [46, 14, 31, 38, 24, 1, 19, 23, 29, 36, 34, 33],
    buds: [42, 7, 10, 0, 28, 47, 22],
  },
]

///|
fn lock(room : Int32) -> Basin? {
  for b in basins {
    if b.room == room {
      return Some(b)
    }
  }
  None
}

///|
fn Basin::point(b : Basin, i : Int32) -> V {
  halls[b.room].p
  .add(b.forward.mul((i / 7 - 3).to_double() * 5.9))
  .add(b.forward.right().mul((i % 7 - 3).to_double() * 5.9))
}

///|
fn Basin::next(b : Basin, i : Int32, action : Int32) -> Int32 {
  let j = match action {
    0 => i + 7
    1 => if i % 7 == 0 { i } else { i - 1 }
    2 => i - 7
    _ => if i % 7 == 6 { i } else { i + 1 }
  }
  if j < 0 || j >= 49 || b.rocks.contains(j) {
    i
  } else {
    j
  }
}

///|
fn Basin::bloom(b : Basin, mask : Int32, i : Int32) -> Int32 {
  for j, k in b.buds {
    if i == k {
      return mask | (1 << j)
    }
  }
  mask
}

///|
priv struct Drift {
  board : Basin
  mut target : Int32
  mut direction : Int32
  mut pending : Int32
  mut flowers : Int32
  mut finish : Double
}

///|
fn Game::launch_drift(g : Game, b : Basin) -> Unit {
  if !g.has(FloatKit) || !b.point(3).near(g.p, 5.7) {
    return
  }
  g.drift = Some({
    board: b,
    target: 3,
    direction: -1,
    pending: -1,
    flowers: 0,
    finish: 0,
  })
  g.held.fill(false)
  g.ads = false
  g.boost = false
  g.heading = b.forward.yaw()
  g.sound(4)
}

///|
fn Game::steer(g : Game, d : Drift, key : Int32) -> Unit {
  if d.finish > 0 {
    return
  }
  if key == g.settings.keys[5] {
    g.drift = None
    g.last_velocity = zero
    g.sound(4)
    return
  }
  for i in 0..<4 {
    if key == g.settings.keys[i] {
      d.pending = i
    }
  }
}

///|
fn Game::glide(g : Game, d : Drift, dt : Double) -> Unit {
  let b = d.board
  let old = g.p
  if d.finish > 0 {
    d.finish -= dt
    if d.finish <= 0 {
      g.drift = None
    }
  } else {
    let target = b.point(d.target)
    let delta = target.sub(old)
    let rate = dt * 14.4
    if delta.len() > rate {
      g.p = old.add(delta.unit().mul(rate))
    } else {
      g.p = target
      let mask = b.bloom(d.flowers, d.target)
      if mask != d.flowers {
        d.flowers = mask
        g.spark(target.up(0.66), Mint, 2.81)
        g.sound(11 + mask % 6)
      }
      if d.direction >= 0 {
        let next = b.next(d.target, d.direction)
        if next == d.target {
          d.direction = -1
          g.sound(4)
        } else {
          d.target = next
        }
      }
      if d.direction < 0 {
        if mask == (1 << b.buds.length()) - 1 {
          g.rec.won[g.room] = true
          g.dirty = true
          d.finish = 1.35
          g.sound(6)
        } else if d.pending >= 0 {
          let next = b.next(d.target, d.pending)
          if next != d.target {
            d.direction = d.pending
            d.target = next
            g.heading = b.point(next).sub(target).yaw()
          } else {
            g.sound(9)
          }
          d.pending = -1
        }
      }
    }
  }
  let turn = g.heading - g.hull_yaw
  g.hull_yaw += @math.atan2(@math.sin(turn), @math.cos(turn)).clamp(
    min=-dt * 8,
    max=dt * 8,
  )
  let moved = g.p.sub(old)
  g.last_velocity = moved.mul(1 / dt)
  g.float_step(dt, moved)
  g.heat = (g.heat - dt * 50).max(0)
  if g.heat <= 30 {
    g.hot = false
  }
}
