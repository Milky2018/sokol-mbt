///|
fn flux(blue : Bool) -> Int32 {
  if blue {
    0x60dfff
  } else {
    0xffb645
  }
}

///|
fn Mesh::induction_bay(m : Mesh, g : Game, line : Induction) -> Unit {
  let p = halls[line.room].p
  let on = g.rec.won[line.room]
  let a = roads[line.room + 22].axis
  m.tube(p, 6.17, 0.094, Ink)
  m.ring(p.up(0.19), 5.81, 0.22, if on { Mint } else { Ready })
  for k in 0..<4 {
    let d = cardinal(k)
    let c = if on { Mint } else { flux(k % 2 == 0) }
    let base = p.add(d.add(d.right()).mul(17))
    m.line(base, base.up(15), 2.81, Ink)
    for j in 0..<14 {
      let y = 0.81 + 0.99 * j.to_double()
      m.line(base.up(y), base.up(y + 0.66), 3.42, 0xb76945)
      m.line(base.up(y + 0.69), base.up(y + 0.81), 2.93, c)
    }
    let peak = base.up(14.95)
    m.line(peak, peak.add(d.right().mul(-34)), 0.69, Brass)
    m.line(peak.up(1), peak.add(d.right().mul(-34)).up(1), 0.22, c)
    for i in 0..<7 {
      let q = base.add(d.right().mul(-i.to_double() * 1.57)).up(0.06)
      m.box(q, 0.42, 0.051, 0.22, c, f=d)
    }
  }
  if !on {
    for s in [-1.0, 1.0] {
      if s > 0 && !line.sockets.any(n => n < 0) {
        continue
      }
      let q = p.add(a.right().mul(s * 9))
      m.tube(q, 2.4, 0.15, Slate)
      m.armature(q.up(1.93), flux(s < 0), g.clock * s)
    }
  }
}

///|
fn Mesh::armature(m : Mesh, p : V, c : Int32, time : Double) -> Unit {
  m.line(p.up(-0.94), p.up(0.94), 1.4, Ink)
  m.line(p.up(-0.43), p.up(0.43), 1.5, c)
  m.ring(p.up(0.98), 1.16, 0.19, Brass)
  m.tube(p.up(1.08), 0.77, 0.1, c)
  for j in 0..<3 {
    let d = dir(j.to_double() * Pi * 2 / 3 + time)
    m.box(p.add(d.mul(1.34)), 0.33, 1.11, 0.36, Slate, f=d)
  }
}

///|
fn Mesh::induction_floor(m : Mesh, g : Game, t : Tow) -> Unit {
  let line = t.line
  let p = halls[g.room].p
  let active = t.finish == 0
  let call = if active { line.sockets[t.index] } else { 13 }
  let goal = line.spot(call)
  let color = if active { flux(call > 0) } else { Mint }
  m.box(p.up(-3.6), 86, 1, 86, 0x172132)
  for side in [-1.0, 1.0] {
    let d = dir(g.yaw).right().mul(side)
    for i in 0..<6 {
      let q = p.add(d.mul(26 + i.to_double() * 2.14)).up(-1)
      m.line(
        q.sub(dir(g.yaw).mul(41)),
        q.add(dir(g.yaw).mul(41)),
        0.87,
        if i % 3 == 0 {
          0x623b33
        } else {
          Slate
        },
      )
      for j in -3..<=3 {
        m.box(
          q.add(dir(g.yaw).mul(j.to_double() * 10)),
          1,
          0.88,
          0.47,
          Brass,
          f=dir(g.yaw),
        )
      }
    }
  }
  m.box(p.up(-1.24), 23.76, 1.16, 23.76, Ink)
  for d in 0..<4 {
    let a = cardinal(d)
    m.box(p.add(a.mul(23)).up(0.16), 23.67, 0.47, 0.65, Slate, f=a)
    for j in -9..<=9 {
      let q = p.add(a.mul(23)).add(a.right().mul(j.to_double() * 2.4))
      m.box(
        q.up(0.71),
        0.85,
        0.105,
        0.21,
        if j % 2 == 0 {
          Brass
        } else {
          Ink
        },
        f=a,
      )
    }
  }
  for j in 1..<=25 {
    let q = line.spot(j)
    m.box(
      q.up(-0.073),
      4.42,
      0.122,
      4.42,
      if j % 2 == 0 {
        0x344753
      } else {
        0x3c5262
      },
    )
    m.ring(q.up(0.12), 3.01, 0.054, 0x6c828e)
    m.tube(q.up(0.1), 0.32, 0.06, Brass)
  }
  for j, n in line.poles {
    let q = line.spot(n)
    let power = t.field(j)
    let col = if power >= 0 { Red } else { 0x854130 }
    let y = if power >= 0 { 1.94 } else { 0.21 }
    m.line(q.up(0.1), q.up(y), 2.45, Ink)
    m.ring(q.up(y), 2.19, 0.25, col)
    for k in [-1.0, 1.0] {
      m.box(q.up(y + 0.09), 0.174, 0.104, 1.54, col, f=dir(k * Pi / 4))
    }
    for k in 0..<10 {
      let d = dir(k.to_double() * Pi / 5)
      m.box(q.add(d.mul(3.93)).up(0.21), 0.68, 0.12, 0.16, col, f=d)
    }
  }
  for j in 0..<t.index {
    let q = line.spot(line.sockets[j])
    m.ring(q.up(0.19), 1.45, 0.11, Mint)
    if j > 0 {
      m.line(
        line.spot(line.sockets[j - 1]).up(0.14),
        q.up(0.14),
        0.056,
        0x6baa99,
      )
    }
    if j == t.index - 1 && t.flash > 0 {
      m.ring(q.up(0.26), 5.4 - t.flash * 6, 0.14, Mint)
    }
  }
  m.tube(goal.up(0.23), 3.96, 0.1, Ink)
  m.ring(goal.up(0.36), 3.53, 0.22, color)
  for j in 0..<8 {
    let d = dir(j.to_double() * Pi / 4 + 0.64 * t.time)
    m.box(goal.add(d.mul(2.86)).up(0.43), 0.62, 0.084, 0.29, color, f=d)
  }
  for i, core in t.cores {
    let c = flux(i == 0)
    let q = core.p.up(3.05)
    let d = core.p.sub(g.p)
    if core.coupled {
      m.line(q, g.p.up(2.32), 0.12, c)
      m.ring(core.p.up(0.49), 1.96, 0.17, c)
    } else if d.len() < 13 {
      m.ring(core.p.up(0.49), 2.14, 0.086, White)
    }
    if (call > 0) == (i == 0) && active {
      let delta = goal.sub(core.p)
      for j in 1..<(delta.len() / 1.48).to_int() {
        m.tube(
          core.p.add(delta.unit().mul(j.to_double() * 1.48)).up(0.58),
          0.19,
          0.06,
          c,
        )
      }
    }
    if i == 1 && core.p.near(t.cores[0].p, 2.8) {
      m.ring(q.up(1.32), 1.88, 0.29, c)
    } else {
      m.armature(q, c, t.time * 1.74)
    }
  }
}

///|
fn Mesh::tow_hud(m : Mesh, g : Game, t : Tow) -> Unit {
  let line = t.line
  let k = if t.finish > 0 || line.sockets[t.index] > 0 { 0 } else { 1 }
  let c = flux(k == 0)
  m.panel(0, 0, 1280, 63, Ink)
  m.engrave(43, 23, line.name, 16, Brass)
  m.text(
    640,
    23,
    if t.finish > 0 {
      "POWER RESTORED"
    } else if k == 0 {
      "BLUE CORE"
    } else {
      "AMBER CORE"
    },
    2.4,
    if t.finish > 0 {
      Mint
    } else {
      c
    },
    center=true,
  )
  m.text(
    981,
    24,
    "SOCKETS  " +
    t.index.to_string() +
    " / " +
    line.sockets.length().to_string(),
    2.12,
    White,
  )
  m.panel(24, 252, 246, 203, Ink, alpha=0.96)
  m.text(48, 277, "HOLD TO TOW", 2.4, White)
  for j, core in t.cores {
    let y = 337.0 + 52 * j.to_double()
    let lit = core.coupled
    m.panel(45, y - 19, 42, 38, if lit { flux(j == 0) } else { Slate })
    m.key_hint(66, y, g.settings.keys[12 + j])
    m.text(
      103,
      y - 8,
      if j == 0 {
        "BLUE"
      } else {
        "AMBER"
      },
      2.25,
      flux(j == 0),
    )
  }
  m.panel(1010, 252, 246, 203, Ink, alpha=0.96)
  m.text(1033, 277, "FIELD", 2.25, Brass)
  let core = t.cores[k]
  m.text(
    1033,
    322,
    if core.coupled {
      "LINKED"
    } else if core.p.near(g.p, 13) {
      "IN RANGE"
    } else {
      "MOVE CLOSER"
    },
    2.32,
    c,
  )
  let d = core.p.sub(g.p).len()
  m.panel(1034, 365, 190, 6, Slate)
  m.panel(1034, 365, 190 * (1.0 - d / 18).max(0), 6, c)
  if !line.poles.is_empty() {
    m.text(
      1033,
      405,
      if t.jam > 0 {
        "DEFLECTED"
      } else {
        "RED REPELS"
      },
      2.23,
      Red,
    )
  }
  m.panel(0, 658, 1280, 62, Ink)
  m.key_hint(60, 688, g.settings.keys[5])
  m.text(96, 681, "EXIT", 2, White)
  m.text(
    640,
    681,
    if line.room == 195 {
      "HOLD BOTH BUTTONS TO TOW BOTH CORES"
    } else {
      "DRAG THE CORE TO THE MATCHING RING"
    },
    2.17,
    White,
    center=true,
  )
  m.key_hint(1010, 688, g.settings.keys[4])
  m.text(1058, 681, "BOOST", 2, White)
}
