///|
/// Follow the light from the lens mezzanine back to the calibration gallery.
/// The turn starts past the crate and finishes inside the two floor rails.
fn Mesh::optical_junction(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let a = if i == 54 { north } else { east }
  let gate = p.add(a.mul(h.radius - 1.13))
  m.gantry_sign(gate.up(8.2), a, "OPTICS", Mint)
  for s in [-1.0, 1.0] {
    let post = gate.add(a.right().mul(s * 6.66))
    m.box(post.up(5.25), 0.74, 5.25, 0.51, 0xdedacd, f=a)
    m.box(post.up(5.22).sub(a.mul(0.54)), 0.42, 4.96, 0.12, Ink, f=a)
    for j in 0..<5 {
      m.box(
        post.up(1.5 + j.to_double() * 1.92).sub(a.mul(0.71)),
        0.15,
        0.68,
        0.07,
        Mint,
        f=a,
      )
    }
  }
  m.box(gate.up(10.26), 7.42, 0.27, 0.86, Brass, f=a)
  m.waymarks(gate.sub(a.mul(4)), a, Mint)
  if i == 54 || g.has(Laser) {
    return
  }
  let south = north.mul(-1)
  let branch = p.add(south.mul(h.radius - 1.25))
  if !g.has(Lens) {
    m.gantry_sign(branch.up(7.92), south, "ARMOR", Blue)
    m.waymarks(branch.add(north.mul(4)), south, Blue)
  }
  let bend = p.add(v(6, 0.11, -6))
  for side in [-1.0, 1.0] {
    let r = 6.0 + side * 1.91
    let start = bend.sub(east.mul(r))
    m.line(start, start.sub(north.mul(17)), 0.083, Mint)
    let mut prev = start
    for j in 1..<=14 {
      let turn = j.to_double() * Pi / 28
      let pos = bend.add(v(-@math.cos(turn) * r, 0, @math.sin(turn) * r))
      m.line(prev, pos, 0.094, Mint)
      prev = pos
    }
    m.line(prev, prev.add(east.mul(17)), 0.083, Mint)
  }
  m.waymarks(p.add(v(1.75, 0, -1.75)), north.add(east).unit(), Mint)
}

///|
fn Mesh::looking_glass(m : Mesh, p : V, n : V, live : Bool) -> Unit {
  let right = n.right()
  for s in [-1.0, 1.0] {
    let end = p.add(right.mul(s * 4.64))
    m.box(end, 0.16, 2.68, 0.24, Brass, f=n)
    m.box(p.up(s * 2.53), 4.55, 0.14, 0.25, Brass, f=n)
    m.box(end.up(0.07), 0.18, 1.2, 0.28, White, f=n)
  }
  let finish = if live {
    let index = m.mirrors.length()
    let normal = if m.eye.sub(p).dot(n) < 0 { n.mul(-1) } else { n }
    m.mirrors.push((p, normal))
    Glass(index)
  } else {
    Paint
  }
  m.instance(
    PanelMesh,
    p,
    right.mul(4.5),
    n,
    vertical.mul(2.4),
    0xc0e5ec,
    finish~,
  )
}

///|
/// The pink rear glass matches the collector seen through the earlier mirror.
fn Mesh::guardian(m : Mesh, f : Enemy, g : Game) -> Unit {
  let p = f.p
  let c = f.center()
  let a = f.facing
  let r = a.right()
  let enamel = if f.flash > 0 { White } else { 0xd7dadc }
  let iris = if f.warn > 0 { Ready } else { Red }
  m.tube(p.up(0.38), 3.37, 0.36, Ink)
  m.ring(p.up(0.72), 3.23, 0.15, Brass)
  m.tube(c.up(0.28), 2.7, 1.57, Slate)
  m.tube(c.up(1.91), 2.39, 0.31, enamel)
  let axis = a.mul(-1)
  let back = c.add(axis.mul(2.26))
  for
    (offset, size, col) in [
      (0.52, 1.97, Brass),
      (0.63, 1.79, Ink),
      (0.74, 1.51, 0xff84cb),
      (0.84, 1.09, Ink),
      (0.92, 0.87, 0xff84cb),
    ] {
    m.line(back, back.add(axis.mul(offset)), size, col)
  }
  let face = c.add(a.mul(2.87))
  m.line(c, face, 1.95, enamel)
  m.line(face, face.add(a.mul(0.26)), 1.53, Brass)
  m.line(face, face.add(a.mul(0.31)), 1.38, Ink)
  m.line(face, face.add(a.mul(0.35)), 0.85, iris)
  m.line(face, face.add(a.mul(0.41)), 0.51, Ink)
  for sign in [-1.0, 1.0] {
    let arm = c.add(r.mul(sign * 2.81))
    let tilt = dir(a.yaw() + sign * 0.48)
    m.line(c, arm, 0.98, Ink)
    for j in 0..<4 {
      let point = arm.up(j.to_double() * 0.91 - 0.88).add(a.mul(0.8))
      m.box(point, 1.06, 0.41, 0.57, enamel, f=tilt)
      m.box(point.add(tilt.mul(0.59)), 0.76, 0.058, 0.05, Slate, f=tilt)
    }
    m.box(arm.up(2.41), 0.38, 0.79, 0.38, Brass, f=a)
    m.box(arm.up(3.31), 0.39, 0.11, 0.39, iris, f=a)
  }
  let crown = c.up(2.78)
  m.tube(crown, 1.26, 0.57, Ink)
  m.ring(crown.up(0.61), 1.24, 0.11, Brass)
  for i in 0..<10 {
    let radial = dir(i.to_double() * Pi / 5 + g.time * 0.88)
    m.box(crown.add(radial.mul(1.51)), 0.28, 0.45, 0.25, enamel, f=radial)
  }
}

///|
fn Mesh::observatory(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if i is (38 | 58 | 125..<=134) {
    m.archive_room(g, i, h)
    return
  }
  if i == 37 {
    m.orrery(p, g.time, g.rec.won[i])
  }
  if relay_in(i) is Some(b) {
    m.relay_floor(g, b)
  }
  if i is (115 | 121) {
    m.star_field(g, i)
  }
  if g.optics is Some(_) {
    return
  }
  let a = match i {
    32 | 35 | 37 => if i == 35 { north } else { east }
    33 =>
      if g.open(44) {
        north
      } else if g.open(43) {
        east
      } else {
        north.mul(-1)
      }
    36 => if g.rec.won[124] { east.mul(-1) } else { east }
    113..<=124 => roads[i + 20].axis
    _ => return
  }
  let label = match i {
    32 => "ORRERY"
    33 =>
      if g.open(44) {
        "GUARDIAN"
      } else if g.open(43) {
        "RELAY"
      } else {
        "OPTICS"
      }
    35 => "MIRROR"
    36 => if g.rec.won[124] { "RETURN" } else { "RELAY" }
    37 => "DESCENT"
    117 | 123 => "PATROL"
    119 => "TRANSIT"
    115 | 121 => "TRACKING"
    124 => "RETURN"
    _ => "RELAY " + (i - 112).to_string()
  }
  let open = match i {
    36 => g.open(43)
    37 => g.rec.won[37]
    113..<=124 => i == 119 || g.rec.won[i]
    _ => true
  }
  let gate = p.add(a.mul(h.radius - 1.36))
  let c = if open { Mint } else { Rose }
  m.gantry_sign(gate.up(if i == 33 { 6.47 } else { 8.1 }), a, label, c)
  if open {
    m.waymarks(gate.sub(a.mul(4.25)), a, Mint)
  }
  if i == 36 && !g.rec.won[124] {
    m.gantry_sign(p.sub(east.mul(20.7)).up(8.1), east.mul(-1), "HIVE C", Blue)
  }
  if i >= 113 {
    for s in [-1.0, 1.0] {
      let q = gate.add(a.right().mul(s * 7.24))
      m.box(q.up(5.24), 0.83, 5.24, 0.65, 0xe2dccc, f=a)
      m.box(q.sub(a.mul(0.71)).up(5.24), 0.25, 4.29, 0.083, c, f=a)
    }
    m.box(gate.up(10.37), 8.1, 0.46, 0.67, Ink, f=a)
  }
}

///|
fn Mesh::observatory_hud(m : Mesh, g : Game) -> Unit {
  let i = g.room
  if g.rec.won[i] {
    return
  }
  if chart_in(i) is Some(_) || (i == 134 && !g.rec.switches[6]) {
    m.archive_hint(g)
  }
  if relay_in(i) is Some(b) {
    m.panel(422, 49, 436, 52, Ink, alpha=0.88)
    if g.p.near(b.point(b.n / 2), 6) {
      m.key_hint(472, 75, g.settings.keys[5])
      m.engrave(518, 68, "POWER THE RELAY", 14, Rose)
    } else {
      m.engrave(483, 68, "ENTER THE PINK RING", 14, White)
    }
  }
  if i is (115 | 121) {
    m.panel(30, 134, 263, 214, Ink, alpha=0.89)
    m.engrave(52, 159, "STAR TRACKER", 14, White)
    for j in 0..<field_size(i) {
      m.circle(
        63 + j.to_double() * 37,
        218,
        11,
        3,
        if j < g.scans {
          Mint
        } else if j == g.scans {
          Rose
        } else {
          Slate
        },
      )
    }
    m.panel(52, 257, 143, 8, Slate)
    m.panel(52, 257, 143 * g.exposure / 1.25, 8, Mint)
    m.text(
      235,
      254,
      (g.exposure * 80).to_int().to_string() + "%",
      2,
      White,
      center=true,
    )
    m.engrave(
      52,
      292,
      if g.slot != 3 {
        "SELECT LASER"
      } else {
        "HOLD BEAM ON PINK"
      },
      11,
      Rose,
    )
  }
}

///|
fn Mesh::lens_part(m : Mesh, p : V, a : V, part : Part) -> Unit {
  let r = a.right()
  let color = if part == Laser {
    Rose
  } else if part == Lens {
    Blue
  } else {
    Mint
  }
  let size = if part == Laser { 0.59 } else { 1.15 }
  let depth = if part == Laser { 1.36 } else { 0.35 }
  let front = p.add(a.mul(depth))
  m.line(p.sub(a.mul(depth)), front, size, 0xe9e1c9)
  for s in [-1.0, 1.0] {
    let end = p.add(a.mul(depth * s))
    let axis = a.mul(s)
    m.line(end, end.add(axis.mul(0.1)), size * 1.07, Brass)
    m.line(end, end.add(axis.mul(0.14)), size * 0.89, Ink)
    m.line(end, end.add(axis.mul(0.2)), size * 0.69, color)
    m.line(end, end.add(axis.mul(0.22)), size * 0.41, 0x384672)
    if part == Laser {
      let wing = p.add(r.mul(s * 0.63))
      m.box(wing, 0.23, 0.33, 1.08, Ink, f=a)
      m.box(wing.add(r.mul(0.22 * s)), 0.04, 0.12, 0.8, color, f=a)
    }
  }
  if part == Iris {
    for i in 0..<8 {
      let turn = i.to_double() * Pi / 4
      let d = r.mul(@math.sin(turn)).up(@math.cos(turn))
      m.line(p.add(d.mul(0.95)), p.add(d.mul(1.52)), 0.16, Brass)
    }
  }
}

///|
fn Mesh::arcade(m : Mesh, wall : V, f : V, r : Double, portal : Bool) -> Unit {
  let span = if portal { 6.68 } else { 0.0 }
  let pitch = (r - span) / 4
  for s in [-1.0, 1.0] {
    let right = f.right().mul(s)
    for j in 0..<4 {
      let q = wall
        .add(right.mul(span + pitch * (j.to_double() + 0.5)))
        .sub(f.mul(0.69))
      m.box(q.up(4.02), pitch * 0.46, 2.39, 0.088, 0x23324d, f~)
      m.box(q.up(4.02), pitch * 0.39, 2.11, 0.12, 0x3a5570, f~)
      let rib = q.sub(right.mul(pitch * 0.46))
      m.box(rib.up(3.36), 0.14, 3.29, 0.21, 0xe0d9c9, f~)
      m.box(rib.up(5.89), 0.25, 0.29, 0.25, Brass, f~)
      m.box(q.up(4.19), 0.067, 1.52, 0.14, Brass, f~)
      m.box(
        q.up(4.19),
        0.26,
        0.26,
        0.17,
        if j % 2 == 0 {
          0xffe0a1
        } else {
          Brass
        },
        f~,
      )
      m.box(q.up(1.52), pitch / 2, 0.055, 0.15, Brass, f~)
    }
  }
}

///|
/// Equatorial rings turn around a fixed polar shaft outside the north parapet.
fn Mesh::orrery(m : Mesh, p : V, t : Double, lit : Bool) -> Unit {
  let base = p.add(north.mul(30))
  let c = base.up(13)
  let color = if lit { Mint } else { Rose }
  m.tube(base.up(-2), 3.3, 10, Ink)
  m.tube(base.up(7.5), 3.61, 0.32, Brass)
  m.line(c.up(-7), c.up(8), 0.25, Brass)
  m.tube(c, 1.16, 1.57, color)
  for k in 0..<3 {
    let radius = 4.0 + 1.55 * k.to_double()
    let a = dir(t * 0.11 + k.to_double() * 1.33)
    let b = a.right().mul(0.41).up(0.91)
    let n = b.cross(a)
    m.instance(BandMesh, c, a.mul(radius), n.mul(0.18), b.mul(radius), Brass)
    let angle = t * (0.47 - k.to_double() * 0.1) + k.to_double() * 3
    let q = c
      .add(a.mul(@math.sin(angle) * radius))
      .add(b.mul(@math.cos(angle) * radius))
    m.line(q.sub(n.mul(0.5)), q.add(n.mul(0.5)), 0.72, 0xe0d9c9)
    m.line(q.sub(n.mul(0.17)), q.add(n.mul(0.17)), 0.82, color)
  }
  m.ring(p.up(0.081), 6.04, 0.042, Brass)
  m.ring(p.up(0.081), 15.42, 0.042, Brass)
  for j in 0..<60 {
    let a = dir(j.to_double() * Pi / 30)
    let long = j % 5 == 0
    m.box(
      p.add(a.mul(15.95)).up(0.088),
      if long {
        0.12
      } else {
        0.055
      },
      0.032,
      if long {
        0.47
      } else {
        0.22
      },
      if long {
        0xe0d9c9
      } else {
        Brass
      },
      f=a,
    )
  }
}
