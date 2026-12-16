///|
priv struct Manifold {
  room : Int32
  capacity : Array[Int32]
  amount : Array[Int32]
  demand : Array[Int32]
  mut from : Int32
  mut into : Int32
  mut flow : Double
  mut remaining : Int32
  mut latched : Bool
}

///|
fn Manifold::new(room : Int32) -> Manifold {
  let (capacity, demand) = match room {
    97 => ([6, 4, 2], [2, 2, 2])
    100 => ([8, 5, 3], [4, 4, 0])
    _ => ([12, 7, 5], [6, 6, 0])
  }
  {
    room,
    capacity,
    amount: [capacity[0], 0, 0],
    demand,
    from: -1,
    into: -1,
    flow: 0,
    remaining: 0,
    latched: false,
  }
}

///|
fn bank_axis(i : Int32) -> V {
  if i == 97 {
    north.mul(-1)
  } else {
    north
  }
}

///|
fn cylinder(i : Int32, j : Int32) -> V {
  let a = bank_axis(i)
  halls[i].p
  .add(a.mul(if j == 1 { 8 } else { 6 }))
  .add(a.right().mul((j - 1).to_double() * 9))
}

///|
fn Manifold::aimed(p : Manifold, g : Game) -> Int32 {
  let f = dir(g.yaw)
  let mut best = 17.0
  let mut result = -1
  for j in 0..<3 {
    let d = cylinder(p.room, j).sub(g.p)
    if d.len() < best && d.dot(f) > 0 && d.dot(f.right()).abs() < 2.67 {
      best = d.len()
      result = j
    }
  }
  result
}

///|
fn Manifold::select(p : Manifold, j : Int32) -> Bool {
  if p.remaining > 0 || j < 0 {
    return false
  }
  if p.from < 0 {
    if p.amount[j] == 0 {
      return false
    }
    p.from = j
  } else if p.from == j {
    p.from = -1
  } else {
    p.remaining = p.amount[p.from].min(p.capacity[j] - p.amount[j])
    if p.remaining == 0 {
      return false
    }
    p.into = j
    p.flow = 0
  }
  true
}

///|
fn Game::pressure_step(g : Game, dt : Double) -> Unit {
  if !(g.room is (97 | 100 | 103)) {
    g.pump = None
    return
  }
  if g.pump is None {
    g.pump = Some(Manifold::new(g.room))
  }
  let p = g.pump.unwrap()
  if !g.held[12] {
    p.latched = false
  }
  if p.remaining == 0 {
    return
  }
  p.flow += dt * 5
  if p.flow >= 1 {
    p.flow -= 1
    p.amount[p.from] -= 1
    p.amount[p.into] += 1
    p.remaining -= 1
    g.sound(17)
    if p.remaining == 0 {
      p.flow = 0
      p.from = -1
      p.into = -1
      if p.amount == p.demand {
        g.rec.won[p.room] = true
        g.dirty = true
        g.sound(6)
      }
    }
  }
}

///|
fn Mesh::hydraulics(m : Mesh, g : Game, i : Int32) -> Unit {
  let p = if g.pump is Some(t) && t.room == i { t } else { Manifold::new(i) }
  let done = g.rec.won[i]
  let f = bank_axis(i)
  let base = halls[i].p.sub(f.mul(6))
  m.ring(base.up(0.12), 3.3, 0.13, if done { Mint } else { Blue })
  if !done {
    m.waymarks(base, f, Blue)
  }
  for j in 0..<3 {
    let pos = cylinder(i, j)
    let fill = if done {
      p.demand[j].to_double()
    } else if j == p.from {
      p.amount[j].to_double() - p.flow
    } else if j == p.into {
      p.amount[j].to_double() + p.flow
    } else {
      p.amount[j].to_double()
    }
    let color = if done {
      Mint
    } else if j == p.from {
      Ready
    } else if j == p.into {
      Blue
    } else {
      0x398dbe
    }
    m.tube(pos.up(0.52), 2.52, 0.53, Slate)
    m.tube(pos.up(1.38), 2.19, 0.35, Ink)
    m.ring(pos.up(1.42), 2.21, 0.16, color)
    let height = 1.8 + p.capacity[j].to_double() * 0.69
    m.tube(pos.up(height + 0.24), 2.13, 0.28, Slate)
    m.ring(pos.up(height + 0.53), 1.86, 0.11, Brass)
    for k in 0..<6 {
      let d = dir(k.to_double() * Pi / 3)
      let q = pos.add(d.mul(2.03))
      m.line(q.up(1), q.up(height + 0.61), 0.104, 0xa3b9b8)
      m.tube(q.up(height + 0.61), 0.19, 0.12, Brass)
    }
    m.tube(pos.up(1.77 + fill * 0.345), 1.76, 0.01 + fill * 0.345, color)
    m.tube(pos.up(1.8 + fill * 0.69), 1.96, 0.16, 0xcc8944)
    for k in 0..<=p.capacity[j] {
      m.ring(
        pos.up(1.8 + k.to_double() * 0.69),
        2.06,
        if k == p.demand[j] {
          0.128
        } else {
          0.039
        },
        if k == p.demand[j] {
          Mint
        } else {
          Slate
        },
      )
    }
    let a = pos.up(0.11)
    m.line(a, base, 0.072, if done { Mint } else { 0x385366 })
    if g.room == i && !done {
      let q = m.clip(pos.up(height + 1.53))
      if q.z > 1 {
        let x = 640.0 + 640.0 * q.x / q.z
        let y = 360.0 - 360.0 * q.y / q.z
        let c = if j == p.from {
          Ready
        } else if p.aimed(g) == j {
          Blue
        } else {
          White
        }
        m.panel(x - 53, y - 20, 106, 40, Ink, alpha=0.92)
        m.text(
          x,
          y - 8,
          ["A", "B", "C"][j] +
          " " +
          p.amount[j].to_string() +
          "/" +
          p.capacity[j].to_string(),
          2,
          c,
          center=true,
        )
      }
    }
  }
  if p.remaining > 0 {
    let a = cylinder(i, p.from).up(1.41)
    let b = cylinder(i, p.into).up(1.41)
    m.line(a, b, 0.091, Blue)
    m.tube(a.add(b.sub(a).mul(p.flow)), 0.35, 0.34, Ready)
  }
}

///|
fn Mesh::pressure_hud(m : Mesh, g : Game, p : Manifold) -> Unit {
  let aim = p.aimed(g)
  m.panel(24, 130, 252, 328, Ink, alpha=0.92)
  m.panel(24, 130, 87, 4, Blue)
  m.engrave(44, 153, "PRESSURE", 16, White)
  m.engrave(91, 201, "LOAD", 10, White)
  m.engrave(198, 201, "GOAL", 10, Mint)
  for j in 0..<3 {
    let y = 231.0 + j.to_double() * 36
    let c = if p.from == j { Ready } else if aim == j { Blue } else { White }
    m.text(48, y, ["A", "B", "C"][j], 2, c)
    m.text(
      89,
      y,
      p.amount[j].to_string() + "/" + p.capacity[j].to_string(),
      2,
      c,
    )
    m.text(208, y, p.demand[j].to_string(), 2, Mint)
  }
  m.engrave(
    45,
    347,
    if g.slot != 1 {
      "SELECT MAGNET"
    } else if p.remaining > 0 {
      "PUMPING"
    } else if p.from < 0 {
      "PICK SOURCE"
    } else {
      "PICK RECEIVER"
    },
    11,
    Ready,
  )
  m.engrave(45, 377, "EMPTY OR FILL", 10, White)
  m.key_hint(58, 419, g.settings.keys[5])
  m.engrave(95, 412, "RESET", 12, White)
}
