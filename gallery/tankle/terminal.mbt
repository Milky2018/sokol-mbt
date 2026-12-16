///|
fn Mesh::crate_part(m : Mesh, p : V, f : V, a : Part) -> Unit {
  let side = f.right()
  if a == Mortar {
    m.tube(p.up(-0.69), 1.16, 0.18, Slate)
    m.ring(p.up(-0.46), 1.01, 0.11, Ready)
    for s in [-1.0, 1.0] {
      let arm = p.add(side.mul(0.74 * s))
      m.line(arm.up(-0.6), arm.up(0.39), 0.21, 0xe87421)
      m.line(arm, arm.add(side.mul(s * 0.32)), 0.39, Brass)
    }
    let d = f.up(1.21).unit()
    m.line(p.sub(d.mul(0.93)), p.add(d.mul(1.14)), 0.67, 0xd48232)
    m.line(p.add(d.mul(0.78)), p.add(d.mul(1.31)), 0.79, Slate)
    m.line(p.add(d.mul(1.31)), p.add(d.mul(1.34)), 0.51, Ready)
  } else {
    for sign in [-1.0, 1.0] {
      let edge = p.add(side.mul(sign * 0.59))
      m.shell(edge, 0.52, 1.16, 0.96, 0xe79644, f)
      for j in -1..<=1 {
        m.box(edge.up(j.to_double() * 0.57), 0.59, 0.14, 1, Ink, f~)
      }
    }
    m.line(p.sub(f.mul(1.2)), p.add(f.mul(1.2)), 0.27, Mint)
  }
}

///|
fn Mesh::sort_floor(m : Mesh, g : Game, p : V) -> Unit {
  let lit = if g.rec.won[15] { Mint } else { 0xee8738 }
  m.tube(p.up(0.026), 5.64, 0.04, Slate)
  for r in [4.43, 5.34, 18.97] {
    m.ring(p.up(0.09), r, 0.065, Brass)
  }
  for j in 0..<48 {
    let d = dir(j.to_double() * Pi / 24)
    m.box(
      p.add(d.mul(4.98)).up(0.099),
      0.18,
      0.025,
      0.29,
      if j % 3 == 0 {
        lit
      } else {
        Ink
      },
      f=d,
    )
    if j % 2 == 0 {
      m.box(p.add(d.mul(18.33)).up(0.061), 0.104, 0.036, 0.52, Brass, f=d)
    }
  }
  for x in [-6.77, -5.26] {
    m.box(p.add(v(x, 0.053, 0)), 0.21, 0.053, 14.36, Ink)
    m.box(p.add(v(x, 0.115, 0)), 0.093, 0.026, 14.31, Blue)
  }
  for sign in [-1.0, 1.0] {
    m.waymarks(p.add(v(-6, 0, 11.2 * sign)), north.mul(sign), Blue)
    let rear = p.add(v(15 * sign, 0, 25.9))
    m.box(rear.up(6.3), 5.11, 6.3, 1.26, 0x1b3541)
    m.flywheel(
      rear.add(v(0, 6.24, -1.24)),
      north.mul(-1),
      if g.rec.won[15] {
        0.0
      } else {
        sign * g.clock
      },
    )
    for offset in [-4.44, 4.44] {
      let b = rear.add(v(offset, 0, -1.44))
      m.box(b.up(6.93), 0.61, 6.93, 0.84, 0x984533)
      for y in [2.28, 4.12, 8.34, 10.18] {
        m.box(b.add(v(0, y, -0.85)), 0.34, 0.43, 0.098, lit)
      }
    }
    m.box(rear.up(12.91), 5.51, 0.63, 2.44, Slate)
  }
  let wall = p.add(v(25.36, 0, 0))
  m.box(wall.up(6.13), 1.23, 6.13, 24.81, 0x294451)
  for j in -3..<=3 {
    let q = wall.add(v(-1.33, 7.61, j.to_double() * 6.84))
    m.box(q, 0.48, 4.09, 3.17, Ink)
    m.impeller(
      q.add(v(-0.53, 0, 0)),
      east.mul(-1),
      2.57,
      if g.rec.won[15] {
        0
      } else {
        g.clock * 1.76
      },
    )
    m.box(q.add(v(-0.74, -3.51, 0)), 0.18, 0.145, 2.24, lit)
    m.box(q.add(v(-0.74, 3.51, 0)), 0.19, 0.145, 2.24, Brass)
  }
  if g.rec.won[15] {
    m.waymarks(p.add(v(0, 0, -13)), north.mul(-1), Mint)
  }
}

///|
fn Mesh::freight_terminal(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if i == 15 {
    m.sort_floor(g, p)
    return
  }
  if i == 14 {
    for s in [-1.0, 1.0] {
      m.box(p.add(v(10.91 * s, 4.44, 0)), 0.09, 0.12, 14.82, 0xbf883c)
      for z in [-9.0, 9.0] {
        let q = p.add(v(17 * s, 0, z))
        let alive = g.foes.any(f => {
          f.home == 14 && f.hp > 0 && f.p.flat().near(q.flat(), 1)
        })
        let c = if alive { 0xe98d3b } else { Mint }
        m.ring(q.up(3.88), 2.44, 0.089, c)
        let b = q.add(v(s * 7.18, 0, 0))
        m.box(b.up(5.33), 1.2, 5.33, 3.85, 0x19404c)
        m.impeller(
          b.add(v(-s * 1.26, 6.2, 0)),
          east.mul(-s),
          2.76,
          if alive {
            s * g.clock
          } else {
            0
          },
        )
        m.box(b.add(v(-s * 1.54, 9.83, 0)), 0.21, 0.23, 2.94, c)
        for j in -2..<=2 {
          m.box(
            p.add(v(10.9 * s, 2.63, z + j.to_double() * 0.88)),
            0.12,
            1.27,
            0.201,
            if j == 0 {
              c
            } else {
              0x9a5735
            },
          )
        }
      }
    }
    let way = if !g.has(Mortar) {
      east
    } else if g.has(Jacket) {
      north.mul(-1)
    } else {
      north
    }
    m.waymarks(
      p.add(way.mul(6)),
      way,
      if g.open(66) || !g.has(Mortar) {
        Mint
      } else {
        Brass
      },
    )
    return
  }
  if i == 13 || i == 17 {
    let lift = roads[19].lift_center().flat().up(p.y)
    if g.open(19) {
      for sign in [-1.0, 1.0] {
        m.box(lift.add(v(5.2 * sign, 0.08, 0)), 0.17, 0.07, 5.37, Brass)
        m.box(lift.add(v(0, 0.08, 5.2 * sign)), 5.07, 0.07, 0.17, Brass)
      }
    }
    let f = if i == 17 {
      lift.sub(p).unit()
    } else if g.has(Mortar) {
      east.mul(-1)
    } else {
      north
    }
    m.waymarks(p.add(f.mul(5.36)), f, Mint)
    for x in [-12.0, 12.0] {
      let q = p.add(v(x, 0, 1.1 - h.radius))
      m.box(q.up(5.6), 5, 5.6, 1.08, 0x31555a)
      m.flywheel(q.add(v(0, 6.22, 1.17)), north, g.clock * 0.53)
      m.box(q.up(11.31), 5.33, 0.46, 1.27, 0x915438)
    }
    return
  }
  let exit = if i == 16 { east.mul(-1) } else { north.mul(-1) }
  let color = if i == 56 || g.open(18) { Mint } else { Ready }
  let q = h.pickup()
  m.ring(q.up(0.074), 3.74, 0.16, color)
  m.waymarks(p.add(exit.mul(6)), exit, color)
  for z in [-12.0, 0.0, 12.0] {
    let bay = p.add(v(h.radius - 0.8, 0, z))
    m.box(bay.up(5.14), 1.32, 5.14, 4.65, 0x2d5059)
    m.impeller(bay.add(v(-1.42, 5.32, 0)), east.mul(-1), 3.16, g.clock * 0.61)
    for y in [1.16, 9.28] {
      m.box(bay.add(v(-1.63, y, 0)), 0.19, 0.13, 3.65, 0xffcc84)
    }
  }
  if i == 16 {
    let pad = p.add(v(-13, 0.14, 0))
    m.ring(pad, 3.45, 0.13, color)
    for z in [-3.0, 3.0] {
      m.box(p.add(v(-6.8, 0.052, z)), 4.61, 0.052, 0.097, Brass)
    }
  }
}

///|
fn Mesh::terminal_panel(m : Mesh, g : Game) -> Unit {
  if g.room == 14 && !g.open(66) {
    m.panel(515, 34, 250, 54, Ink, alpha=0.88)
    m.engrave(529, 56, "RELAY", 12, White)
    let left = g.foes.filter(f => f.home == 14 && f.hp > 0).length()
    for j in 0..<4 {
      m.panel(
        626 + j.to_double() * 34,
        51,
        23,
        18,
        if j < 4 - left {
          Mint
        } else {
          Brass
        },
      )
    }
  }
  if g.room == 16 && g.has(Mortar) && !g.open(18) {
    m.panel(423, 598, 434, 52, Ink, alpha=0.89)
    if g.ads && g.slot == 2 {
      m.engrave(452, 618, "MOVE MOUSE TO PLACE THE ARC", 12, White)
    } else {
      m.key_hint(456, 624, g.settings.keys[8])
      m.key_hint(505, 624, g.settings.keys[13])
      m.engrave(544, 618, "AIM AT THE GOLD TRAY", 12, White)
    }
  }
}
