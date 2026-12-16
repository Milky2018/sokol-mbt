///|
/// A pair of articulated jaws tuck underneath the roller during a wind-up.
/// The larger scrap compactor wears additional ribs around its drum.
fn Mesh::roller(m : Mesh, f : Enemy, body : Int32, time : Double) -> Unit {
  let a = f.facing
  let side = a.right()
  let r = f.radius
  let load = if f.warn > 0 { 1.0 - f.warn / f.warning } else { 0.0 }
  let leap = if f.attack > 0 { 1.0 } else { 0.0 }
  let c = f
    .center()
    .up(0.064 * @math.sin(time * 4.2) - load * 0.38 + leap * 0.12)
  let glow = if f.warn > 0 { Ready } else { Red }
  let hub = f.p.up(r * 0.45)
  m.line(
    hub.sub(side.mul(r * 0.81)),
    hub.add(side.mul(r * 0.81)),
    r * 0.45,
    Ink,
  )
  m.shell(c, r * 0.79, r * 0.54, r * 0.76, body, a)
  if f.k == Ram {
    let back = c.sub(a.mul(1.6))
    m.shell(back.up(1.28), 2.42, 1.53, 1.72, 0x673b32, a)
    for i in -2..<=2 {
      let rib = back.up(2.64).add(side.mul(i.to_double() * 0.83))
      m.box(rib, 0.24, 0.29, 1.27, 0x323f47, f=a)
      m.box(rib.up(0.31), 0.10, 0.049, 0.91, glow, f=a)
    }
  }
  let face = c.add(a.mul(r * 0.62))
  m.shell(face, r * 0.64, r * 0.28, r * 0.24, 0x191d22, a)
  m.line(face, face.add(a.mul(r * 0.29)), r * 0.19, 0xc49866)
  m.line(face, face.add(a.mul(r * 0.32)), r * 0.132, glow)
  for s in [-1.0, 1.0] {
    let edge = side.mul(r * s)
    let tip = hub.add(edge.mul(0.82))
    m.line(tip, tip.add(edge.mul(0.16)), r * 0.425, 0x414955)
    m.line(tip, tip.add(edge.mul(0.19)), r * 0.31, body)
    m.line(tip, tip.add(edge.mul(0.21)), r * 0.17, Ink)
    m.line(tip, tip.add(edge.mul(0.24)), r * 0.08, Brass)
    let joint = c.add(edge.mul(0.72)).add(a.mul(r * 0.27))
    let jaw = joint
      .add(a.mul(r * (0.81 - 0.37 * load + 0.25 * leap)))
      .up(r * (-0.27 + 0.24 * load))
    m.line(joint, jaw, r * 0.12, Slate)
    m.line(joint, joint.add(edge.mul(0.22)), r * 0.20, 0xb99365)
    m.shell(jaw, r * 0.17, r * 0.34, r * 0.19, 0xe79c44, a)
    m.box(jaw.add(a.mul(r * 0.192)), r * 0.08, r * 0.17, 0.025, glow, f=a)
    let fin = c.add(edge.mul(0.49)).up(r * 0.41)
    m.line(fin, fin.sub(a.mul(r * 0.44)).up(r * 0.36), 0.082, Ink)
    m.tube(fin.sub(a.mul(r * 0.44)).up(r * 0.36), 0.128, 0.113, glow)
    if f.k == Ram {
      for i in 0..<5 {
        let rad = vertical
          .mul(@math.cos(i.to_double() * 1.2566))
          .add(a.mul(@math.sin(i.to_double() * 1.2566)))
        let bolt = tip.add(rad.mul(0.86))
        m.line(bolt, bolt.add(edge.mul(0.22)), 0.14, Brass)
      }
      let stack = c.add(edge.mul(0.61)).sub(a.mul(1.62))
      m.tube(stack.up(2.04), 0.58, 1.93, 0x364149)
      m.tube(stack.up(3.71), 0.67, 0.26, 0xb67942)
      m.tube(stack.up(4.0), 0.59, 0.072, glow)
      let horn = c.add(edge.mul(0.55)).up(1.05).add(a.mul(1.3))
      let mid = horn.add(edge.mul(0.37)).up(1.25)
      let curve = mid.add(a.mul(1.32)).up(0.86)
      let tip = curve.sub(edge.mul(0.32)).up(0.72)
      m.line(horn, mid, 0.65, 0xba7136)
      m.line(mid, curve, 0.51, Brass)
      m.line(curve, tip, 0.34, 0xf0cc89)
      m.line(tip, tip.sub(edge.mul(0.25)).up(-0.2), 0.19, glow)
      m.line(jaw.up(0.79), jaw.up(1.69).add(a.mul(0.66)), 0.33, 0xf0cc89)
    }
  }
}

///|
/// The stationary watch unit unfolds its eyelids before the pulse.
fn Mesh::watch(m : Mesh, f : Enemy, body : Int32) -> Unit {
  let a = f.facing
  let p = f.p
  let load = if f.warn > 0 { 1.0 - f.warn / f.warning } else { 0.0 }
  m.tube(p.up(0.18), 1.34, 0.17, Ink)
  m.tube(p.up(0.42), 1.13, 0.074, 0xc28446)
  m.tube(p.up(0.72), 0.76, 0.36, 0x536268)
  for j in 0..<6 {
    let arm = dir(j.to_double() * Pi / 3)
    m.box(p.add(arm.mul(1.07)).up(0.38), 0.14, 0.31, 0.31, 0x48444a, f=arm)
  }
  let c = f.center().up(0.28 + load * 0.22)
  m.shell(c, 1.14, 0.71, 0.88, body, a)
  for s in [-1.0, 1.0] {
    let u = c.add(a.right().mul(s * 1.02))
    m.line(u, u.add(a.right().mul(s * 0.19)), 0.47, Ink)
    m.line(u, u.add(a.right().mul(s * 0.225)), 0.27, Brass)
    m.shell(
      c.up(s * (0.46 + 0.19 * load)).add(a.mul(0.54)),
      0.91,
      0.21,
      0.52,
      0xce6337,
      a,
    )
  }
  let eye = c.add(a.mul(0.8))
  m.line(eye, eye.add(a.mul(0.31)), 0.49, Ink)
  m.line(eye, eye.add(a.mul(0.35)), 0.365, 0xaca082)
  m.line(eye, eye.add(a.mul(0.39)), 0.25, if f.warn > 0 { Ready } else { Red })
}

///|
fn Mesh::warning(m : Mesh, f : Enemy, g : Game) -> Unit {
  let progress = 1.0 - f.warn / f.warning
  let locked = if f.k == Sniper { f.warn <= 0.8 } else { progress > 0.74 }
  let c = if locked { Ready } else { Red }
  m.ring(f.p.up(0.17), f.radius + 0.28, 0.07 + progress * 0.15, c)
  if f.k == Keeper {
    m.keeper_warning(g, f, c)
  } else if f.k == Guardian {
    m.guardian_warning(f, g, c)
  } else if f.charge() {
    let a = f.facing
    let end = g.obstruction(f.center(), f.target).unwrap_or(f.target)
    let n = (end.sub(f.p).flat().len() / 2).to_int()
    for i in 1..<=n {
      let p = f.p.up(0.21).add(a.mul(i.to_double() * 2))
      for s in [-1.0, 1.0] {
        m.line(
          p.add(a.right().mul(s * 0.68)),
          p.add(a.mul(0.6)),
          0.071,
          if i.to_double() <= progress * n.to_double() {
            Ready
          } else {
            Red
          },
        )
      }
    }
  } else if f.k == Dredger {
    return
  } else if f.lob() {
    m.ring(f.target.up(-0.79), 3, 0.15, Red)
    m.ring(f.target.up(-0.79), 3 * (1 - progress), 0.077, Ready)
  } else {
    m.line(
      f.center(),
      g.obstruction(f.center(), f.target).unwrap_or(f.target),
      0.042 + 0.027 * progress,
      c,
    )
  }
}
