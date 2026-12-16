///|
fn Mesh::shell(
  m : Mesh,
  p : V,
  w : Double,
  h : Double,
  l : Double,
  col : Int32,
  f : V,
) -> Unit {
  m.instance(ShellMesh, p, f.right().mul(w), vertical.mul(h), f.mul(l), col)
}

///|
/// Parameterize one closed belt by arc length. Links stay evenly spaced on
/// both straight runs and on the two semicircular returns.
fn track_link(s : Double) -> (Double, Double, Double) {
  let r = 0.51
  let run = 3.24
  let loop_length : Double = 2 * run + 2 * Pi * r
  let t = s - (s / loop_length).floor() * loop_length
  if t < run {
    return (t - 1.62, r, 0)
  }
  if t < run + Pi * r {
    let a = (t - run) / r
    return (1.62 + r * @math.sin(a), r * @math.cos(a), a)
  }
  if t < 2 * run + Pi * r {
    return (1.62 - (t - run - Pi * r), -r, Pi)
  }
  let a = (t - 2 * run - Pi * r) / r + Pi
  (-1.62 + r * @math.sin(a), r * @math.cos(a), a)
}

///|
fn Mesh::belt(
  m : Mesh,
  g : Game,
  base : V,
  f : V,
  s : Double,
  hull : Int32,
) -> Unit {
  let side = f.right().mul(s)
  let center = base.up(0.45)
  let travel = g.travel - s * g.track_turn * 1.47
  for j in -2..<=2 {
    let axle = center.add(f.mul(j.to_double() * 0.81))
    let face = axle.add(side.mul(0.41))
    let r = if j.abs() == 2 { 0.455 } else { 0.40 }
    m.line(axle.sub(side.mul(0.4)), face, r, 0x191d21)
    m.line(face, face.add(side.mul(0.04)), r * 0.81, 0x535a5d)
    m.line(face, face.add(side.mul(0.07)), r * 0.63, Ink)
    m.line(face, face.add(side.mul(0.105)), r * 0.32, hull)
    for k in 0..<5 {
      let angle = travel / r + k.to_double() * Pi * 0.4
      let nut = face
        .add(f.mul(@math.sin(angle) * r * 0.48))
        .up(@math.cos(angle) * r * 0.48)
      m.line(nut, nut.add(side.mul(0.099)), 0.032, 0xa89979)
    }
  }
  let pitch = (6.48 + Pi * 1.02) / 32
  for j in 0..<32 {
    let (z, h, a) = track_link(travel + j.to_double() * pitch)
    let normal = vertical.mul(@math.cos(a)).add(f.mul(@math.sin(a)))
    let tangent = f.mul(@math.cos(a)).up(-@math.sin(a))
    let link = center.add(f.mul(z)).up(h)
    m.instance(
      BoxMesh,
      link,
      side.mul(0.44),
      normal.mul(0.064),
      tangent.mul(0.143),
      0x242931,
    )
    m.instance(
      BoxMesh,
      link.add(normal.mul(0.072)),
      side.mul(0.39),
      normal.mul(0.024),
      tangent.mul(0.058),
      0x4a4b46,
    )
    m.instance(
      BoxMesh,
      link.add(side.mul(0.457)),
      side.mul(0.031),
      normal.mul(0.049),
      tangent.mul(0.093),
      0x706856,
    )
  }
}

///|
fn Mesh::engine_deck(m : Mesh, g : Game, p : V, f : V, hull : Int32) -> Unit {
  let tilt = if g.settings.reduced { 0.0 } else { g.body_pitch }
  let bank = if g.settings.reduced { 0.0 } else { g.body_roll }
  let side = f.right().up(bank).unit()
  let along = f.up(tilt).unit()
  let up = along.cross(side).unit()
  let deck = p.up(1.1)
  let nose = p.add(f.mul(1.94)).up(0.72)
  m.box(nose, 0.55, 0.2, 0.051, 0x13191d, f~)
  for j in -4..<=4 {
    let b = nose.add(f.right().mul(j.to_double() * 0.116)).add(f.mul(0.063))
    m.box(b, 0.021, 0.16, 0.032, Slate, f~)
  }
  m.instance(
    ShellMesh,
    deck,
    side.mul(1.47),
    up.mul(0.36),
    along.mul(1.97),
    hull,
  )
  m.instance(
    CasingMesh,
    deck.sub(along.mul(1.94)),
    side.mul(1),
    up.mul(0.25),
    along.mul(0.12),
    Ink,
  )
  for j in -3..<=3 {
    let a = deck.add(side.mul(j.to_double() * 0.21)).sub(along.mul(2.075))
    m.instance(
      BoxMesh,
      a,
      side.mul(0.043),
      up.mul(0.2),
      along.mul(0.06),
      0x697276,
    )
  }
  for s in [-1.0, 1.0] {
    let shoulder = deck.add(side.mul(s * 1.5))
    m.instance(
      ShellMesh,
      shoulder.up(0.16),
      side.mul(0.51),
      up.mul(0.16),
      along.mul(1.83),
      hull,
    )
    for j in 0..<6 {
      let slit = shoulder
        .add(up.mul(0.327))
        .sub(along.mul(0.25 + j.to_double() * 0.16))
      m.instance(
        BoxMesh,
        slit,
        side.mul(0.28),
        up.mul(0.017),
        along.mul(0.045),
        0x242d32,
      )
    }
    for j in 0..<3 {
      let a = shoulder
        .add(along.mul(0.22 + j.to_double() * 0.36))
        .add(up.mul(0.329))
      m.instance(
        BoxMesh,
        a,
        side.mul(0.31),
        up.mul(0.014),
        along.mul(0.083),
        if j == 0 {
          0xefe2c2
        } else {
          0x353637
        },
      )
    }
    let end = deck.add(side.mul(s * 0.9)).sub(along.mul(1.81))
    m.line(end, end.sub(along.mul(0.43)), 0.17, 0x62666a)
    m.line(end, end.sub(along.mul(0.45)), 0.116, 0x111821)
  }
}

///|
fn Mesh::cab(m : Mesh, p : V, gun : V, hull : Int32, light : Int32) -> Unit {
  let side = gun.right()
  m.tube(p.up(1.48), 1.18, 0.14, 0x273038)
  m.tube(p.up(1.59), 1.07, 0.06, 0xaa7340)
  m.shell(p.up(2.09), 1.10, 0.56, 1.06, hull, gun)
  m.shell(p.up(2.21).add(gun.mul(0.85)), 0.94, 0.29, 0.35, 0x151e24, gun)
  m.tube(p.up(2.65), 0.54, 0.055, Slate)
  m.tube(p.up(2.735), 0.45, 0.046, 0xe09a37)
  for sign in [-1.0, 1.0] {
    let a = p.add(side.mul(0.46 * sign)).add(gun.mul(1.18)).up(2.24)
    m.line(a, a.add(gun.mul(0.084)), 0.205, 0x605a4e)
    m.line(a, a.add(gun.mul(0.115)), 0.147, light)
    let hinge = p.add(side.mul(sign)).up(2.1)
    m.line(hinge, hinge.add(side.mul(sign * 0.165)), 0.29, Slate)
    m.line(hinge, hinge.add(side.mul(sign * 0.191)), 0.21, 0xa56c30)
    let rear = p.add(side.mul(0.64 * sign)).sub(gun.mul(0.91)).up(2.16)
    m.box(rear, 0.14, 0.27, 0.14, 0x45423b, f=gun)
    m.box(rear.sub(gun.mul(0.15)), 0.065, 0.18, 0.027, hull, f=gun)
  }
  let rail = p.up(2.805)
  m.line(rail.sub(side.mul(0.23)), rail.add(side.mul(0.23)), 0.049, Ink)
  for j in -1..<=1 {
    m.box(
      p.up(2.08 + j.to_double() * 0.12).sub(gun.mul(1.06)),
      0.33,
      0.027,
      0.018,
      0x342f2a,
      f=gun,
    )
  }
}
