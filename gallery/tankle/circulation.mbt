///|
/// The vessel is jacketed in porcelain. The ribs and sight glass sit
/// outside the jacket, facing into the room along its diagonal.
fn Mesh::condenser(m : Mesh, p : V, a : V, h : Double, t : Double) -> Unit {
  let offset = p.sub(m.eye).flat()
  let view = m.focus.sub(m.eye).flat()
  let depth = offset.dot(view.unit())
  if m.eye.y < p.y + h + 1 &&
    m.eye.y > p.y &&
    depth < view.len() &&
    (
      offset.len() < 5.4 ||
      (depth > 0 && offset.dot(view.unit().right()).abs() < 4.2)
    ) {
    return
  }
  let axis = a.add(a.right()).unit().mul(-1)
  let r = axis.right()
  m.tube(p.up(h * 0.5), 2.48, h * 0.5, 0xa04d32)
  m.tube(p.up(h * 0.55), 2.53, h * 0.28, 0xd1d4ca)
  for y in [0.6, h * 0.23, h * 0.81, h - 0.44] {
    m.tube(p.up(y), 2.79, 0.294, 0x322b27)
    m.tube(p.up(y), 2.83, 0.14, Brass)
  }
  m.tube(p.up(h), 1.94, 0.48, 0x693d32)
  m.tube(p.up(h + 0.42), 1.28, 0.28, Ink)
  let trim = 1.0 - ramp(p.sub(m.eye).len(), 46, 70)
  if trim <= 0 {
    return
  }
  let m = m.fade(trim)
  for j in 0..<12 {
    let d = dir(axis.yaw() + (j.to_double() + 0.5) * Pi / 6)
    m.line(
      p.add(d.mul(2.53)).up(1),
      p.add(d.mul(2.53)).up(h - 0.5),
      0.084,
      0xb57244,
    )
  }
  let strip = p.add(axis.mul(2.56))
  m.box(strip.up(h * 0.53), 0.66, h * 0.23, 0.21, Ink, f=axis)
  for j in 0..<9 {
    let n = j.to_double()
    let lit = n < 5.0 + 1.8 * @math.sin(t + p.x)
    m.box(
      strip.add(axis.mul(0.23)).up(h * (0.35 + n * 0.044)),
      0.33,
      h * 0.015,
      0.06,
      if lit {
        Mint
      } else {
        Slate
      },
      f=axis,
    )
  }
  for sign in [-1.0, 1.0] {
    let bend = strip.add(r.mul(sign * 1.34))
    let edge = bend.add(axis.mul(0.18))
    m.line(edge.up(0.1), edge.up(h * 0.89), 0.23, 0x965f3e)
    m.line(
      edge.up(h * 0.89),
      bend.sub(axis.mul(2)).up(h * 0.89),
      0.23,
      0xb86837,
    )
    for y in [1.2, h * 0.64] {
      m.line(edge.up(y), edge.up(y + 0.18), 0.33, Brass)
    }
  }
}

///|
fn Mesh::jacket(m : Mesh, p : V, f : V) -> Unit {
  m.tube(p, 0.86, 0.89, Slate)
  m.tube(p, 0.9, 0.64, 0xdacdbd)
  for j in -2..<=2 {
    m.ring(p.up(j.to_double() * 0.31), 0.98, 0.103, 0xc16b39)
  }
  for s in [-1.0, 1.0] {
    let q = p.add(f.mul(s * 1.13))
    m.line(q.up(-0.73), q.up(0.73), 0.19, Mint)
    for k in [-1.0, 1.0] {
      m.line(q.up(k * 0.73), p.up(k * 0.73), 0.22, Brass)
    }
  }
}

///|
fn Mesh::pipe_gate(
  m : Mesh,
  h : Hall,
  a : V,
  label : String,
  c : Int32,
) -> Unit {
  let q = h.p.add(a.mul(h.radius - 1.25))
  let r = a.right()
  let y = if h.roof > 0 { 6.75 } else { 8.41 }
  for s in [-1.0, 1.0] {
    let base = q.add(r.mul(s * 7.05))
    let bend = base.up(y)
    m.line(base, bend, 0.75, 0xaa613e)
    m.line(bend, q.up(y), 0.74, 0xaf6f43)
    for z in [1.03, 5.78] {
      m.tube(base.up(z), 0.94, 0.25, Brass)
      m.tube(base.up(z), 0.96, 0.082, Ink)
    }
    m.line(base.up(2.22), base.up(4.89), 0.77, 0xdecab8)
    m.box(base.up(3.51).sub(a.mul(0.77)), 0.15, 1.07, 0.085, c, f=a)
  }
  m.gantry_sign(q.up(y).sub(a.mul(0.96)), a, label, c)
  m.waymarks(q.sub(a.mul(5.4)), a, c)
}

///|
fn Mesh::cooling_works(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let south = north.mul(-1)
  let west = east.mul(-1)
  match i {
    39 => {
      m.pipe_gate(h, south, "COOLANT", Mint)
      m.pipe_gate(h, north, "FURNACE", if g.open(51) { Mint } else { Red })
      m.pipe_gate(h, west, "RETURN", if g.open(50) { Mint } else { Ready })
      m.waymarks(p.add(south.mul(7.6)), south, Mint)
    }
    40 => m.pipe_gate(h, west, "SEPARATOR", Mint)
    41 => m.pipe_gate(h, north, "JACKET", Mint)
    42 => m.pipe_gate(h, east, "THERMAL", if g.open(50) { Mint } else { Red })
    _ =>
      if g.open(52) {
        m.waymarks(p, v(-1, 0, 1).unit(), Mint)
      } else {
        m.pipe_gate(h, east, "PUMPS", Mint)
      }
  }
  if i == 40 {
    return
  }
  for side in [-1.0, 1.0] {
    if i == 43 && side < 0 {
      continue
    }
    let base = p.add(east.mul(side * (h.radius - 3)))
    for j in 0..<3 {
      let x = base.add(east.mul(side * (j.to_double() - 1) * 1.46))
      let y = if i == 43 { 10.62 } else { 12.4 }
      let start = x.sub(north.mul(h.radius - 3)).up(y)
      let end = x.add(north.mul(h.radius - 3)).up(y)
      m.line(start, end, 0.58, if j == 1 { 0xd2c7b3 } else { 0xae5733 })
      for k in 1..<6 {
        let q = arc(start, end, k.to_double() / 6, 0)
        m.line(q.sub(north.mul(0.21)), q.add(north.mul(0.21)), 0.72, Ink)
        m.line(q.sub(north.mul(0.12)), q.add(north.mul(0.12)), 0.76, Brass)
      }
    }
  }
}

///|
fn Mesh::grille(m : Mesh, p : V, t : Double, cooled : Bool) -> Unit {
  let center = p.add(v(9.5, 0.045, 7))
  m.box(center, 4.5, 0.041, 5, Ink)
  for j in 0..<12 {
    let q = center.add(north.mul((j.to_double() - 5.5) * 0.815)).up(0.077)
    let pulse = 0.8 + 0.2 * @math.sin(t * 4 - j.to_double() * 0.55)
    let color = if cooled {
      0x497970
    } else if j % 2 == 0 {
      0xff833c
    } else {
      tint(0xe84c2d, pulse)
    }
    m.box(q, 4.4, 0.025, 0.25, color)
    if !cooled {
      let phase = t * 0.73 + j.to_double() * 0.36
      let u = phase - phase.floor()
      let ember = q
        .up(u * 2.7)
        .add(east.mul(4 * @math.sin(phase.floor() + j.to_double() * 21)))
      m.line(ember, ember.up(0.14), 0.057 * (1 - u), 0xfd9f57)
    }
  }
  for side in [-1.0, 1.0] {
    for k in 0..<3 {
      let q = center.add(east.mul(side * (1.29 + k.to_double() * 1.44)))
      m.box(q.up(0.13), 0.11, 0.08, 5, 0x5d4945)
    }
  }
}

///|
fn Mesh::thermal_hint(m : Mesh, g : Game) -> Unit {
  for i in [50, 51] {
    if g.open(i) || !g.p.near(roads[i].door(), 22) {
      continue
    }
    m.panel(402, 194, 476, 65, Ink, alpha=0.91)
    if !g.has(Loop) {
      m.engrave(433, 214, "FIND THE COOLING JACKET", 14, Mint)
    } else if !g.hot {
      m.engrave(454, 212, "HEAT TO RED ON GRATE", 14, Ready)
      m.panel(408, 248, 464, 5, Slate)
      m.panel(408, 248, 464 * g.heat / 100, 5, Red)
    } else {
      m.engrave(464, 213, "DRIVE THROUGH SEAL", 14, Red)
    }
    return
  }
}
