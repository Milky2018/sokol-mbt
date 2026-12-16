///|
const IntakeCos : Double = 0.55

///|
const IntakeRadius : Double = 5

///|
fn Mesh::intake(m : Mesh, f : Enemy) -> Unit {
  // The outer fan pulls inwards. Only its inner arc hurts on closure.
  let half = @math.acos(IntakeCos)
  let p = f.p.up(0.22)
  let a = f.facing.yaw()
  let edge = if f.warn > 0 { Ready } else { Blue }
  for side in [-1.0, 1.0] {
    let d = dir(a + side * half)
    m.line(p.add(d.mul(f.radius)), p.add(d.mul(f.reach)), 0.052, edge)
  }
  let mut last = dir(a - half)
  for j in 1..<=24 {
    let d = dir(a + half * (j.to_double() / 12 - 1))
    m.line(p.add(last.mul(f.reach)), p.add(d.mul(f.reach)), 0.06, edge)
    m.line(
      p.add(last.mul(IntakeRadius)),
      p.add(d.mul(IntakeRadius)),
      if f.attack > 0 && f.attack < 0.55 {
        0.19
      } else {
        0.074
      },
      Red,
    )
    last = d
  }
  if f.attack <= 0 {
    return
  }
  let t = f.attack * 1.6
  for j in -3..<=3 {
    let d = dir(a + half * j.to_double() / 3.6)
    for k in 0..<3 {
      let tip = p.add(d.mul(2.65 + 2.55 * (k.to_double() + t - t.floor())))
      for s in [-1.0, 1.0] {
        m.line(
          tip,
          tip.add(d.mul(0.58)).add(d.right().mul(0.28 * s)),
          0.078,
          Blue,
        )
      }
    }
  }
}

///|
fn Mesh::rosette(m : Mesh, p : V, r : Double) -> Unit {
  for i in 0..<14 {
    let j = i.to_double()
    let d = dir(2.39996 * j + p.x * 1.25 + p.z)
    let length = r * (0.94 + 0.155 * @math.sin(j * 4.17))
    let f = d.up(0.033 * j + 0.012 * j * j).unit()
    let across = d.right()
    let normal = f.cross(across)
    let color = match i % 5 {
      0 => 0x3b9064
      1 => 0x9ab33b
      2 => 0x407748
      3 => 0xaec75e
      _ => 0x609a45
    }
    m.instance(
      LeafMesh,
      p,
      across.mul(length * 0.176),
      normal.mul(length),
      f.mul(length),
      color,
    )
  }
}

///|
fn Mesh::lilies(m : Mesh, p : V, t : Double) -> Unit {
  for j in 0..<4 {
    let anchor = p.add(
      v(
        if j < 2 {
          7.43
        } else {
          -7.43
        },
        0.119,
        if j % 2 == 0 {
          8.04
        } else {
          -8.04
        },
      ),
    )
    for k in 0..<5 {
      let a = k.to_double() + j.to_double() * 3.53
      let q = anchor
        .add(dir(a * 2.38).mul(1.25))
        .up(0.018 * @math.sin(t * 3 + a))
      m.tube(
        q,
        0.52 + 0.26 * @math.sin(a * 3.1),
        0.026,
        if k % 2 == 0 {
          0x779346
        } else {
          0x528153
        },
      )
      if k == 2 {
        for n in 0..<7 {
          let d = dir(n.to_double() * Pi * 2 / 7)
          m.instance(
            LeafMesh,
            q.up(0.059),
            d.right().mul(0.122),
            vertical.mul(0.34),
            d.mul(0.47),
            0xffadc2,
          )
        }
        m.tube(q.up(0.19), 0.136, 0.085, Brass)
      }
    }
  }
}

///|
fn Mesh::conservatory(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let r = h.radius
  let rib = 0x347e76
  let trim = 0xb67a4b
  for s in [-1.0, 1.0] {
    let edge = p.add(east.mul((r - 1.24) * s))
    m.box(edge.up(8.07), 0.38, 0.37, r, 0x305758)
    m.box(edge.up(8.47), 0.45, 0.09, r, trim)
    for z in [-1.0, 1.0] {
      for k in 0..<3 {
        let root = edge.add(
          v(0, 0, z * (7.92 + (r - 8.52) * k.to_double() * 0.5)),
        )
        let knee = root.up(8.18)
        let view = root.sub(m.eye)
        if view.dot(m.forward) > 0 &&
          view.dot(m.forward) < m.focus.sub(m.eye).len() - 1 &&
          view.dot(m.right).abs() < 3.7 &&
          m.eye.y < p.y + 14 {
          continue
        }
        let shoulder = knee.add(v(-6.81 * s, 6.23, 0))
        let apex = v(p.x, p.y + 16.1, root.z)
        m.tube(root.up(1.92), 0.72, 1.92, 0x254b50)
        m.tube(root.up(4), 0.75, 0.18, trim)
        m.line(root.up(4), knee, 0.39, rib)
        m.line(knee, shoulder, 0.29, rib)
        m.line(shoulder, apex, 0.25, rib)
        m.line(knee.up(-2.42), knee.add(v(-3.11 * s, 2.82, 0)), 0.163, 0xb79765)
        if k == 0 {
          m.line(knee, apex.up(-1.62), 0.098, 0x947c51)
          m.line(apex, apex.up(-1.62), 0.1, trim)
          let basket = knee.add(v(-2.31 * s, -2.46, 0))
          m.line(basket, knee.add(v(-2.31 * s, 2.15, 0)), 0.042, Brass)
          m.tube(basket, 0.8, 0.42, 0xa76134)
          m.rosette(basket.up(0.43), 1.74)
          for n in 0..<5 {
            let a = basket.add(dir(n.to_double() * 1.26).mul(0.76)).up(0.32)
            let b = a.up(-1.75 - 1.22 * @math.sin(n.to_double() * 1.7))
            m.line(a, b, 0.061, 0x486a47)
            m.rosette(b, 0.41)
          }
        }
        if k < 2 {
          let v0 = north.mul(z * (r - 8.52) * 0.5)
          m.line(shoulder, shoulder.add(v0), 0.18, trim)
          let pane = knee.add(v(-4.9 * s, 4.46, 0))
          if k == 1 || (i % 2 == 0 && s * z > 0) {
            // Roof panels must follow the camera cutaway, unlike road surfaces.
            let slope = pane.sub(knee)
            m.instance(
              BoxMesh,
              knee.add(slope.add(v0).mul(0.5)),
              v0.mul(0.5),
              slope.cross(v0).unit().mul(0.047),
              slope.mul(0.5),
              0x508580,
            )
          }
        }
      }
      let garden = edge.add(v(-1.51 * s, 0, z * 12.7))
      m.box(garden.up(0.53), 1.33, 0.53, 4.24, 0x735441)
      m.box(garden.up(1.09), 1.47, 0.083, 4.36, trim)
      for dz in [-2.91, 0.0, 2.91] {
        let q = garden.add(v(0, 1.17, dz))
        m.rosette(q, 1.65 + 0.81 * @math.sin(q.z))
        for n in 0..<3 {
          let f = dir(q.x + q.z + n.to_double() * 2.1)
          let tip = q.add(f.mul(0.64)).up(1.41 + n.to_double() * 0.47)
          m.line(q, tip, 0.046, 0x688441)
          m.shell(
            tip.up(0.17),
            0.136,
            0.37,
            0.14,
            if n == 0 {
              0xffcf73
            } else {
              0xd37353
            },
            f,
          )
        }
      }
    }
  }
  m.box(p.up(16.08), 0.39, 0.34, r, 0x305758)
  if i == 19 {
    let berth = h.pickup()
    for x in [-4.2, 4.2] {
      let q = berth.add(east.mul(x))
      m.box(q, 0.41, 0.15, 6.44, Slate)
      m.box(
        q.up(0.17),
        0.31,
        0.06,
        6.06,
        if g.has(FloatKit) {
          Mint
        } else {
          Brass
        },
      )
    }
    m.waymarks(berth.add(north.mul(6.13)), north, Mint)
  }
  if i == 18 {
    m.waymarks(
      p.sub(east.mul(12)),
      east.mul(-1),
      if g.open(21) {
        Mint
      } else {
        Brass
      },
    )
  }
  if i == 20 && !g.open(30) {
    m.waymarks(p.add(north.mul(14)), north, Ready)
    m.lotus(p.add(v(-4.1, 0, 16.43)), g.clock, false)
  }
  if i == 23 && g.rec.won[92] {
    m.waymarks(p.add(north.mul(14)), north, Mint)
  }
  if i == 22 {
    m.waymarks(p.add(east.mul(13)), east, Mint)
  }
}

///|
fn Mesh::garden_part(m : Mesh, p : V, f : V, a : Part) -> Unit {
  if a == Filter {
    m.tube(p, 1.05, 1.11, 0x246e78)
    for i in 0..<12 {
      let d = dir(f.yaw() + i.to_double() * Pi / 6)
      m.box(p.add(d.mul(1.045)), 0.091, 0.87, 0.091, 0x89d6c5, f=d)
    }
    for y in [-1.05, 1.05] {
      m.tube(p.up(y), 1.23, 0.119, Brass)
    }
    m.tube(p.up(1.22), 0.81, 0.091, Mint)
    return
  }
  m.shell(p, 1.37, 1.31, 0.47, 0x235664, f)
  for sign in [-1.0, 1.0] {
    let q = p.add(f.mul(sign * 0.51))
    m.box(q, 1.05, 0.24, 0.082, Mint, f~)
    m.box(q, 0.24, 1.02, 0.086, Mint, f~)
    m.box(p.add(f.right().mul(sign * 1.36)), 0.124, 0.97, 0.38, Brass, f~)
  }
}

///|
fn Mesh::reservoir(m : Mesh, g : Game, p : V) -> Unit {
  let t = g.canopy
  let u = t * t * (3 - 2 * t)
  let tree = p.add(v(16, 0, 2))
  m.tube(tree.up(0.07), 7.9, 0.07, 0x22787c)
  m.ring(tree.up(0.19), 7.95, 0.18, Brass)
  m.tube(tree.up(3.72), 2.76, 3.72, 0x1d5158)
  for j in 0..<5 {
    let y = 1.0 + j.to_double() * 1.41
    let on = t * 5 > j.to_double()
    m.tube(tree.up(y), 3.18, 0.32, 0xb27841)
    m.tube(tree.up(y + 0.38), 2.93, 0.12, if on { Mint } else { Ink })
  }
  for n in 0..<2 {
    let tilt = 1.37 - u * (if n == 0 { 1.49 } else { 0.91 })
    for j in 0..<12 {
      let d = dir((j.to_double() + n.to_double() * 0.5) * Pi / 6)
      let along = d.mul(@math.cos(tilt)).up(@math.sin(tilt))
      let root = tree.add(d.mul(1.57)).up(7.11 + n.to_double() * 1.37)
      let up = along.cross(d.right())
      let r = if n == 0 { 9.17 } else { 6.92 }
      m.instance(
        LeafMesh,
        root,
        d.right().mul(2.43),
        up.mul(r),
        along.mul(r),
        if n == 0 {
          0x48a46a
        } else {
          0xed7a64
        },
      )
      let joint = root.add(along.mul(r * 0.56)).add(up.mul(r * 0.439))
      m.line(root, joint, 0.138, Brass)
      m.line(joint, root.add(along.mul(r)).add(up.mul(r * 0.35)), 0.092, Brass)
      if n == 0 && u > 0.1 {
        let a = tree.up(6.02).add(d.mul(3.03))
        let b = tree.up(5.8).add(d.mul(5.46))
        let c = tree.up(0.28).add(d.mul(7.07))
        m.line(a, b, 0.33 * u, 0x6fccc6)
        m.line(b, c, 0.32 * u, 0x6fc2bc)
        let phase = g.time * 1.61 + j.to_double() * 0.38
        let drop = b.add(c.sub(b).mul(phase - phase.floor())).add(d.mul(0.32))
        m.line(drop, drop.up(0.54), 0.071 * u, 0xcafff4)
        m.ring(c, 0.89 * (phase - phase.floor()), 0.069, 0xc4efe6)
      }
    }
  }
  for x in [-10.0, 0.0, 10.0] {
    m.rosette(p.add(v(x, 0, 18.3)), 5.4)
  }
  m.tube(tree.up(8), 1.26, 2.21, Brass)
  m.tube(tree.up(10.31), 1.02, 0.24, if t == 1 { Mint } else { Ready })
}

///|
fn tender(t : Double) -> V {
  halls[21].p.add(
    v(-6 + 19 * t, ((t - 0.68) * 5.1).clamp(min=0, max=1.32), -13),
  )
}

///|
fn Mesh::boathouse(m : Mesh, g : Game) -> Unit {
  let a = tender(0)
  let b = tender(0.68)
  let c = tender(1)
  m.stripe(a.sub(east.mul(2.31)).up(0.07), b.up(0.07), north, 2.52, 0x268581)
  m.stripe(b, c.sub(east.mul(1.22)), north, 2.54, Slate)
  m.box(c.up(-0.61), 2.52, 0.64, 2.57, 0x6c5041)
  for s in [-1.0, 1.0] {
    let post = c.add(v(2.31, 0, 2.55 * s))
    m.tube(post, 0.431, 3.8, Slate)
    m.tube(
      post.up(3.84),
      0.49,
      0.23,
      if g.rec.switches[7] {
        Mint
      } else {
        Brass
      },
    )
    let off = north.mul(s * 2.39).up(0.16)
    m.line(a.add(off), b.add(off), 0.117, Brass)
    m.line(b.add(off), c.add(off), 0.117, Brass)
  }
  m.carrier(tender(g.ferry), g.ferry > 0, east)
}

///|
fn Mesh::nursery(m : Mesh, g : Game, p : V) -> Unit {
  let amount = g.rec.bloom / 2
  m.tube(p.up(0.41), 2.87, 0.41, 0x95603e)
  m.ring(p.up(0.83), 2.81, 0.15, Brass)
  m.tube(p.up(0.88 + amount * 0.35), 2.68, 0.053, 0x22787c)
  let tap = switch_pos(5)
  for j in 0..<2 {
    let q = switch_pos(3 + j)
    let hinge = q.up(5.31)
    let u = g.gutters[j]
    let s = if j == 0 { 1.0 } else { -1.0 }
    let angle = 0.78 * (1 - u) - 0.611
    let f = v(s * @math.cos(angle), 0, @math.sin(angle))
    let end = hinge.add(f.mul(10.91)).up(-1.75)
    m.line(q, hinge, 0.37, 0x244859)
    m.line(tap.up(6.82), hinge.up(1.5), 0.31, 0xa97949)
    m.line(hinge.up(1.5), hinge.up(0.74), 0.35, Brass)
    m.stripe(hinge, end, f.right(), 0.45, 0x326167)
    for side in [-0.48, 0.48] {
      let d = f.right().mul(side).up(0.23)
      m.line(hinge.add(d), end.add(d), 0.19, 0xb07840)
    }
    if g.rec.switches[5] {
      m.line(hinge.up(0.75), hinge, 0.126, 0x6ae9e4)
      m.line(hinge.up(0.14), end.up(0.14), 0.16, 0x43c4c4)
      m.line(end, end.up(-4.22), 0.101, 0x48b9c1)
      for n in 0..<4 {
        let t = g.clock * 1.11 + n.to_double() * 0.25
        let a = end.up(-4.08 * (t - t.floor()))
        m.line(a, a.up(0.38), 0.134, 0xc2f6ec)
      }
    }
  }
  m.line(tap, tap.up(6.82), 0.35, Slate)
  if amount > 0 {
    let head = p.up(1.21 + amount * 3.9)
    m.line(p, head, 0.29, 0x418765)
    for j in 0..<5 {
      let f = dir(j.to_double() * Pi * 0.4)
      let stem = p.up(1.22 + j.to_double() * 0.39 * amount)
      m.instance(
        LeafMesh,
        stem,
        f.right().mul(0.95 * amount),
        vertical.mul(3.51 * amount),
        f.mul(4.18 * amount),
        0x80c252,
      )
    }
    for j in 0..<8 {
      let f = dir(j.to_double() * Pi / 4)
      m.instance(
        LeafMesh,
        head,
        f.right().mul(0.87 * amount),
        vertical.mul(2.11 * amount),
        f.mul(2.29 * amount),
        0xff8692,
      )
    }
    m.tube(head.up(0.32), 0.65, 0.24, if amount == 1 { Ready } else { Brass })
  }
}
