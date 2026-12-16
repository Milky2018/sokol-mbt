///|
/// Each crest stays in the water where it was made, even as the hull turns.
priv struct Wake {
  p : V
  axis : V
  mut age : Double
}

///|
fn Game::float_step(g : Game, dt : Double, moved : V) -> Unit {
  for w in g.wake {
    w.age += dt
  }
  g.wake.retain(w => w.age < 0.91)
  g.afloat = g.support(g.p) is Some((_, Water, _))
  if g.afloat {
    g.boost = false
    g.speed = 10
    g.float_extension = (g.float_extension + dt * 2.6).min(1)
    if moved.flat().len() > dt * 1.8 &&
      (g.wake.is_empty() || g.wake.last().unwrap().age >= 0.069) {
      g.wake.push({ p: g.p, axis: moved.flat().unit(), age: 0, })
    }
  } else {
    g.float_extension = (g.float_extension - dt * 2.25).max(0)
  }
}

///|
fn Mesh::foam(m : Mesh, w : Wake) -> Unit {
  let u = w.age / 0.91
  for s in [-1.0, 1.0] {
    let side = w.axis.right().mul(s)
    let a = w.p.add(side.mul(2.26 + u * 1.63)).up(0.116)
    let b = a.sub(w.axis.mul(0.86 + 0.44 * u)).add(side.mul(0.32))
    m.line(a, b, 0.096 * (1 - u), 0xb0e4da)
    m.line(
      a.sub(side.mul(0.63)),
      b.sub(side.mul(0.86)),
      0.069 * (1 - u),
      0x60bab0,
    )
  }
}

///|
fn Mesh::pontoon(
  m : Mesh,
  base : V,
  f : V,
  sign : Double,
  extension : Double,
) -> Unit {
  let side = f.right().mul(sign)
  let u = extension * extension * (3 - 2 * extension)
  let hinge = base.add(side.mul(0.42)).up(1.09)
  let a = u * 1.24 - 0.19
  let arm = side.mul(@math.cos(a)).up(-@math.sin(a))
  let center = hinge.add(arm.mul(0.55 + 0.43 * u)).add(side.mul(u * 0.53))
  for z in [-1.22, 1.22] {
    let start = hinge.add(f.mul(z))
    let joint = center.add(f.mul(z))
    m.line(start, joint, 0.145, Brass)
    m.line(start.sub(f.mul(0.15)), start.add(f.mul(0.15)), 0.217, Ink)
  }
  let r = 0.235 + 0.196 * u
  m.shell(center, r, r, 2.11, 0x31989d, f)
  for z in [-1.77, -0.74, 0.74, 1.77] {
    m.shell(center.add(f.mul(z)), r + 0.021, r + 0.021, 0.115, 0xf1d9a6, f)
  }
  m.box(center.up(r), 0.074, 0.046, 1.58, Slate, f~)
  m.box(center.sub(f.mul(2.12)), 0.15, 0.083, 0.048, Mint, f~)
}

///|
fn Mesh::float_kit(m : Mesh, p : V, f : V) -> Unit {
  for s in [-1.0, 1.0] {
    let leg = p.add(f.right().mul(s * 0.81))
    m.shell(leg, 0.41, 0.51, 1.64, 0x259594, f)
    for z in [-0.92, 0.92] {
      m.shell(leg.add(f.mul(z)), 0.43, 0.53, 0.16, Brass, f)
      m.line(p.add(f.mul(z)), leg.add(f.mul(z)), 0.15, Slate)
    }
    m.box(leg.add(f.mul(1.64)), 0.16, 0.19, 0.068, Mint, f~)
  }
}

///|
fn Road::flow(e : Road, g : Game) -> V {
  match e.a {
    19 => e.axis.mul(if g.rec.switches[9] { 1.2 } else { 3.5 })
    20 =>
      if e.b == 21 {
        e.axis.right().mul(4.1)
      } else if e.b == 22 {
        e.axis.mul(-2.3)
      } else {
        e.axis.mul(3.1)
      }
    81 | 88 | 91 => e.axis.right().mul(4.4)
    22 => e.axis.mul(3.6)
    _ => e.axis.mul(2.4)
  }
}

///|
/// Drifting fragments use the same current as the hull, including crossflow.
fn Mesh::current(m : Mesh, e : Road, g : Game) -> Unit {
  let flow = e.flow(g)
  let cross = flow.dot(e.axis).abs() < 0.01
  let length = if cross { 10.4 } else { e.length }
  let origin = e.point(0.5)
  let f = flow.unit()
  let side = f.right()
  for j in 0..<19 {
    let phase = g.time * flow.len() / length + j.to_double() * 0.618
    let t = phase - phase.floor()
    let lateral = @math.sin(j.to_double() * 17.97) *
      (if cross { e.length * 0.43 } else { 4.15 })
    let p = origin
      .add(f.mul((t - 0.5) * length))
      .add(side.mul(lateral))
      .up(0.073)
    let r = 0.27 + 0.13 * @math.cos(j.to_double())
    if j % 3 == 0 {
      m.shell(
        p,
        0.157,
        0.035,
        r,
        if j % 2 == 0 {
          0xf1b546
        } else {
          0x82ad58
        },
        dir(phase * 1.43),
      )
    }
    m.line(p.sub(f.mul(0.45)), p.sub(f.mul(0.58 + r * 1.8)), 0.037, 0x9ad7c9)
  }
  for s in [-1.0, 1.0] {
    for k in [-1.0, 0.0, 1.0] {
      let q = e
        .point(0.5)
        .add(e.axis.right().mul(s * 5.92))
        .add(e.axis.mul(e.length * k * 0.31))
      if cross && s < 0 {
        m.box(q.up(0.51), 1.21, 0.77, 0.54, 0x315158, f~)
        m.impeller(q.add(f.mul(0.57)).up(0.59), f, 0.67, g.clock * 3.5)
      } else {
        m.box(q.up(0.91), 0.56, 0.068, 0.84, 0x335557, f~)
        let mark = q.up(1.02)
        for sign in [-1.0, 1.0] {
          m.line(
            mark.add(side.mul(sign * 0.31)),
            mark.add(f.mul(0.37)),
            0.078,
            Mint,
          )
        }
      }
    }
  }
}
