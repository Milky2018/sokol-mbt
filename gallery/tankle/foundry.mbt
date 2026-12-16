///|
/// Annular teeth and spokes turn together on a fixed axle outside the traffic lane.
fn Mesh::flywheel(m : Mesh, center : V, f : V, angle : Double) -> Unit {
  let right = f.right()
  let hub = center.add(f.mul(0.5))
  m.line(center.sub(f.mul(0.3)), hub, 3.28, Ink)
  m.line(hub, hub.add(f.mul(0.15)), 3.07, 0x475356)
  m.line(hub, hub.add(f.mul(0.22)), 2.63, 0x15242d)
  for i in 0..<24 {
    let a = angle + i.to_double() * Pi / 12
    let radial = vertical.mul(@math.cos(a)).add(right.mul(@math.sin(a)))
    let tangent = radial.cross(f)
    m.instance(
      BoxMesh,
      hub.add(radial.mul(3.15)),
      tangent.mul(0.24),
      radial.mul(0.26),
      f.mul(0.22),
      0xa46939,
    )
    if i % 4 == 0 {
      m.instance(
        CasingMesh,
        hub.add(radial.mul(1.54)).add(f.mul(0.29)),
        tangent.mul(0.17),
        radial.mul(1.24),
        f.mul(0.18),
        0xbd874c,
      )
      let bolt = hub.add(radial.mul(0.72))
      m.line(bolt, bolt.add(f.mul(0.64)), 0.10, Brass)
    }
  }
  m.line(hub, hub.add(f.mul(0.53)), 0.94, Slate)
  m.line(hub, hub.add(f.mul(0.71)), 0.49, 0x975233)
}

///|
/// Cable bundles and the two bypass lines run continuously along the lintel.
fn Mesh::foundry_wall(
  m : Mesh,
  h : Hall,
  f : V,
  portal : Bool,
  time : Double,
) -> Unit {
  let along = f.right()
  let wall = h.p.add(f.mul(h.radius - 0.72))
  let inward = f.mul(-1)
  fn at(x : Double, y : Double, z : Double) -> V {
    wall.add(along.mul(x)).add(inward.mul(z)).up(y)
  }
  let r = h.radius
  for j in 0..<3 {
    let y = 12.2 + j.to_double() * 0.82
    m.line(
      at(-r, y, 0.55),
      at(r, y, 0.55),
      0.31,
      if j == 1 {
        0xc0743b
      } else {
        0x384a51
      },
    )
    for x in [-14.0, -6.0, 6.0, 14.0] {
      m.line(at(x - 0.12, y, 0.55), at(x + 0.12, y, 0.55), 0.4, 0x849090)
    }
  }
  for sign in [-1.0, 1.0] {
    let x = sign * 7.55
    let rail = sign * 15.6
    m.box(at(x, 7.1, 0.1), 0.55, 7.1, 0.55, Ink, f~)
    m.box(at(x, 6.2, 0.51), 0.35, 5.6, 0.25, 0xa24e28, f~)
    m.box(at(x, 1.1, 0.57), 0.58, 1.1, 0.47, Slate, f~)
    m.line(at(x, 8.2, 0.76), at(x - sign * 3, 11.2, 0.76), 0.27, 0x687272)
    for y in [2.25, 6.1, 8.4, 11.3] {
      m.box(at(x, y, 0.56), 0.61, 0.13, 0.4, Slate, f~)
      m.line(at(x, y, 0.92), at(x, y, 1.03), 0.09, Brass)
    }
    m.line(at(rail, 1, 0.73), at(rail, 12, 0.73), 0.43, 0x546069)
    for j in 0..<3 {
      m.tube(at(rail, 3.3 + j.to_double() * 3, 0.73), 0.56, 0.15, Ink)
    }
    if sign > 0 && portal {
      m.flywheel(at(sign * 11.6, 7, 0.34), inward, time * 0.19)
    } else if sign < 0 && portal {
      m.impeller(at(-11.6, 7, 0.26), inward, 2.75, -time * 0.68)
    } else {
      let mid = sign * 11.6
      m.box(at(mid, 6, 0.1), 2.47, 3.56, 0.25, 0x233038, f~)
      for j in 0..<12 {
        m.box(
          at(mid, 3.25 + j.to_double() * 0.49, 0.41),
          2.31,
          0.11,
          0.18,
          0x4c5455,
          f~,
        )
      }
      m.box(at(mid, 10.2, 0.47), 2.16, 0.24, 0.4, Ink, f~)
      m.box(at(mid, 10.11, 0.91), 1.82, 0.067, 0.07, 0xffdf9b, f~)
    }
    for j in 0..<9 {
      let u = j.to_double() / 8
      let a = at(sign * (7 + 7.8 * u), 11.6 - 4.0 * u * (1 - u) * 1.2, 1.6)
      let t = u + 0.125
      if j < 8 {
        m.line(
          a,
          at(sign * (7 + 7.8 * t), 11.6 - 4.0 * t * (1 - t) * 1.2, 1.6),
          0.061,
          0x111b23,
        )
      }
    }
  }
  if portal {
    m.box(at(0, 9.2, 0.3), 6.77, 1.19, 0.38, 0x242f34, f~)
    m.box(at(0, 8.18, 0.78), 6.56, 0.22, 0.13, 0xb77835, f~)
    for j in -8..<=8 {
      let x = j.to_double() * 0.73
      m.line(at(x - 0.2, 8.02, 0.91), at(x + 0.15, 8.38, 0.91), 0.14, Ink)
    }
    for x in [-3.9, 3.9] {
      m.box(at(x, 9.46, 0.72), 1.67, 0.42, 0.21, Ink, f~)
      m.box(at(x, 9.46, 0.95), 1.43, 0.09, 0.07, 0xffdf9b, f~)
    }
    // Paired downward chevrons echo the brass stripes leading to the belt.
    for y in [9.24, 9.83] {
      for s in [-1.0, 1.0] {
        m.line(at(s * 1.12, y + 0.39, 0.75), at(0, y, 0.75), 0.115, Brass)
      }
    }
  }
}

///|
fn Mesh::service_floor(m : Mesh, p : V) -> Unit {
  m.ring(p.up(0.026), 5.24, 0.52, Ink)
  m.ring(p.up(0.031), 5.79, 0.085, 0xce9840)
  for i in 0..<48 {
    let a = dir(i.to_double() * Pi / 24)
    m.box(
      p.add(a.mul(5.5)).up(0.048),
      0.11,
      0.025,
      0.2,
      if i % 3 == 0 {
        Brass
      } else {
        Slate
      },
      f=a,
    )
  }
  for s in [-1.0, 1.0] {
    for j in -4..<=4 {
      let q = p.add(v(s * 6.6, 0, j.to_double() * 4))
      m.box(q.up(0.04), 0.43, 0.035, 1.97, Ink)
      for n in 0..<11 {
        m.box(
          q.add(v(0, 0.072, n.to_double() * 0.36 - 1.8)),
          0.39,
          0.017,
          0.09,
          0x50606a,
        )
      }
    }
    for j in 0..<6 {
      let a = p.add(v(s * 3.3, 0.047, 7.8 + j.to_double() * 1.7))
      m.line(a, a.add(v(-s * 0.9, 0, 0.61)), 0.069, 0xb78744)
    }
    for j in [-11.0, 0.0, 11.0] {
      let q = p.add(v(0, 15.1, j))
      m.box(q, 18.6, 0.64, 0.5, Ink)
      m.box(q.up(-0.65), 18.6, 0.09, 0.92, 0x566266)
      m.box(q.add(v(5.5 * s, -0.95, 0)), 3.3, 0.13, 0.27, 0xffdf9b)
    }
  }
}

///|
fn Mesh::impeller(m : Mesh, p : V, f : V, r : Double, a : Double) -> Unit {
  let right = f.right()
  let hub = p.add(f.mul(r * 0.24))
  m.line(p.sub(f.mul(0.16)), p, r * 1.12, 0x384552)
  m.line(p, p.add(f.mul(0.055)), r * 1.04, 0x121b21)
  let across = right.mul(@math.cos(a)).up(@math.sin(a))
  let up = f.cross(across)
  m.instance(ImpellerMesh, hub, across.mul(r), up.mul(r), f.mul(r), 0x8e9996)
  m.line(p, hub.add(f.mul(r * 0.24)), r * 0.25, Ink)
  m.line(hub, hub.add(f.mul(r * 0.27)), r * 0.17, 0xcd8a3d)
  for j in 0..<6 {
    let angle = j.to_double() * Pi / 3
    let radial = right.mul(@math.cos(angle)).up(@math.sin(angle))
    let edge = hub.add(radial.mul(1.06 * r))
    m.line(edge, edge.sub(f.mul(0.27 * r)), r * 0.041, Brass)
  }
}

///|
/// The load, suspension and carriage share the collision body's transform.
fn Mesh::freight(m : Mesh, b : Block, g : Game) -> Unit {
  let p = b.p
  let size = b.size
  match b.mat {
    Reef => m.reef(p)
    Train => m.train(b)
    Shuttle => m.shuttle(g, p)
    Stamp => m.die(b)
    Ingot => m.ingot(b)
    Pillar => {
      m.box(p, 1.5, 6, 2.8, 0x305057)
      for s in [-1.0, 1.0] {
        m.tube(p.add(v(s * 0.89, 0, -2.83)), 0.26, 5.9, 0x5c7178)
      }
      for j in -2..<=2 {
        let y = j.to_double() * 2.52
        m.box(p.up(y), 1.63, 0.16, 3.13, 0xab6c39)
        m.box(p.up(y - 0.21), 1.62, 0.058, 3.11, Ink)
      }
    }
    Vessel => {
      m.tube(p, size.x, size.y, 0xb13022)
      for s in [-1.0, 1.0] {
        m.tube(p.up(s * 1.23), size.x + 0.07, 0.14, Slate)
        m.tube(p.up(s * 0.47), size.x + 0.021, 0.077, 0xf3d6a2)
      }
      m.tube(p.up(1.45), 0.61, 0.11, Ink)
      m.tube(p.up(1.62), 0.21, 0.15, Brass)
      m.tube(p, size.x + 0.05, 0.22, if b.fuse > 0 { Ready } else { Red })
    }
    Wood => {
      for j in -2..<=2 {
        m.box(
          p.up(j.to_double() * 0.64),
          size.x,
          0.305,
          size.z,
          if j % 2 == 0 {
            0xb47844
          } else {
            0x98623b
          },
        )
      }
      for s in [-1.0, 1.0] {
        let q = p.add(v(0, 0, 1.63 * s))
        m.line(
          q.add(v(-1.43, -1.43, 0)),
          q.add(v(1.43, 1.43, 0)),
          0.134,
          0xd49a58,
        )
        m.line(
          q.add(v(-1.43, 1.43, 0)),
          q.add(v(1.43, -1.43, 0)),
          0.134,
          0xd49a58,
        )
        for side in [-1.0, 1.0] {
          m.box(q.add(v(1.49 * side, 0, 0)), 0.13, 1.61, 0.14, 0x634933)
        }
      }
    }
    Cargo | Steel | Slide => {
      let trim = if b.mat == Slide {
        Blue
      } else if b.mat == Cargo {
        0xe38e3b
      } else {
        0x687a81
      }
      m.box(
        p,
        size.x,
        size.y,
        size.z,
        if b.mat == Cargo {
          0x87482d
        } else {
          0x344654
        },
      )
      for s in [-1.0, 1.0] {
        m.box(
          p.up((size.y - 0.18) * s),
          size.x + 0.04,
          0.13,
          size.z + 0.04,
          trim,
        )
        for j in -3..<=3 {
          let q = p.add(
            v(j.to_double() * size.x * 0.26, 0, (size.z + 0.032) * s),
          )
          m.box(q, 0.091, size.y - 0.36, 0.057, trim)
        }
        for z in [-1.0, 1.0] {
          let corner = p.add(v(s * (size.x - 0.12), 0, z * (size.z - 0.12)))
          m.box(corner, 0.21, size.y, 0.21, Ink)
          m.box(corner.up(size.y - 0.41), 0.23, 0.082, 0.23, Brass)
        }
      }
      if b.mat == Cargo {
        let rail = p.up(5.95)
        let center = v((rail.x / 64).round() * 64, rail.y, rail.z)
        let span = if center.near(halls[27].p, 18) { 24.0 } else { 19.0 }
        let width = span / 13
        for j in -6..<=6 {
          let joint = center.add(east.mul(j.to_double() * width * 2))
          m.box(joint, width, 0.27, 0.6, Ink)
          m.box(joint.up(0.2), width, 0.059, 0.64, Brass)
        }
        m.box(rail.up(-0.39), 1.64, 0.41, 0.72, 0xa5582d)
        for s in [-1.0, 1.0] {
          let beam = center.add(v((span - 0.65) * s, 0, 0))
          m.box(beam, 0.63, 0.63, 2.2, Slate)
          m.line(beam.up(1.2), beam.add(east.mul(-2 * s)), 0.21, 0x826349)
          let pulley = rail.add(v(s * 1.14, -0.32, 0))
          m.line(pulley, pulley.sub(north), 0.41, Slate)
          m.line(pulley.sub(north), pulley.sub(north.mul(1.09)), 0.19, Ready)
          for z in [-1.0, 1.0] {
            m.line(
              p.add(v(s * 1.86, size.y, z * 1.36)),
              pulley,
              0.061,
              0x95988c,
            )
          }
        }
      }
    }
  }
}

///|
/// The return wall is the face of a rotating scrap separator. Its iris
/// coasts down and the side beacons change colour when the arena unlocks.
fn Mesh::separator(m : Mesh, p : V, time : Double, stopped : Bool) -> Unit {
  let wall = p.add(east.mul(24.12))
  let hub = wall.up(11.7)
  let f = east.mul(-1)
  let glow = if stopped { Mint } else { 0xff833c }
  let turn = if stopped { 0.0 } else { time * 0.28 }
  m.line(hub, hub.add(f.mul(0.6)), 9.3, Ink)
  m.line(hub, hub.add(f.mul(0.72)), 8.96, 0x945332)
  m.line(hub, hub.add(f.mul(0.81)), 8.24, 0x24323b)
  m.line(hub, hub.add(f.mul(0.88)), 7.52, glow)
  m.line(hub, hub.add(f.mul(0.94)), 7.19, Ink)
  m.impeller(hub.add(f), f, 5.85, turn)
  for i in 0..<36 {
    let a = i.to_double() * Pi / 18
    let out = vertical.mul(@math.cos(a)).add(north.mul(@math.sin(a)))
    let tooth = hub.add(f.mul(0.95)).add(out.mul(8.4))
    m.instance(
      CasingMesh,
      tooth,
      f.mul(0.36),
      out.mul(0.63),
      out.cross(f).mul(0.41),
      0x43525a,
    )
    m.line(
      tooth.add(f.mul(0.38)),
      tooth.add(f.mul(0.51)),
      0.143,
      if i % 3 == 0 {
        glow
      } else {
        Brass
      },
    )
  }
  for sign in [-1.0, 1.0] {
    let edge = wall.add(north.mul(sign * 15.5))
    m.box(edge.up(10), 0.5, 10, 5.6, Ink)
    for j in 0..<4 {
      let shaft = edge
        .add(north.mul((j.to_double() - 1.5) * 2.3))
        .add(f.mul(0.74))
      m.tube(
        shaft.up(11.4),
        0.88,
        11.4,
        if j % 2 == 0 {
          0x80412b
        } else {
          0x475155
        },
      )
      for y in [2.0, 9.0, 14.0, 21.0] {
        m.tube(shaft.up(y), 1.04, 0.19, 0xba8446)
      }
      m.box(shaft.add(f.mul(0.94)).up(11.5), 0.1, 1.7, 0.075, glow)
    }
    for y in [6.4, 17.8] {
      let walk = edge.add(f.mul(1.4)).up(y)
      m.box(walk, 2, 0.28, 6, Slate)
      let rail = walk.add(f.mul(1.9))
      for j in -3..<=3 {
        m.box(
          rail.add(north.mul(j.to_double() * 2)).up(0.93),
          0.064,
          0.85,
          0.064,
          Ink,
        )
      }
      for h in [0.86, 1.73] {
        m.line(
          rail.add(north.mul(-6)).up(h),
          rail.add(north.mul(6)).up(h),
          0.073,
          Brass,
        )
      }
      m.box(rail.up(-0.26), 0.12, 0.09, 4.6, 0xffdf9b)
    }
    let beam = wall.add(north.mul(10 * sign))
    m.box(beam.up(12), 1.05, 12, 0.59, 0x252d32)
    m.box(beam.up(12).add(f.mul(1.12)), 0.17, 11.82, 0.22, 0xb56131)
    m.line(beam.up(15), beam.up(23).sub(north.mul(8 * sign)), 0.51, Slate)
  }
  m.ring(p.up(0.045), 13.2, 0.28, 0xb17237)
  m.ring(p.up(0.043), 14.1, 0.11, Ink)
  for j in 0..<48 {
    let a = dir(j.to_double() * Pi / 24)
    m.box(
      p.add(a.mul(13.8)).up(0.048),
      0.12,
      0.022,
      0.24,
      if j % 4 == 0 {
        Brass
      } else {
        Slate
      },
      f=a,
    )
  }
}

///|
/// The service cradle opens to the west. Three chevrons lead to the
/// reverse conveyor once the twin drive pods are attached.
fn Mesh::cradle(m : Mesh, p : V, unlocked : Bool, t : Double) -> Unit {
  let c = if unlocked { Mint } else { Ready }
  let wall = p.add(north.mul(18.25))
  m.box(wall.up(4.5), 8, 4.5, 0.52, 0x29404a)
  m.box(wall.up(5.3).sub(north.mul(0.53)), 7.6, 2.7, 0.27, Ink)
  for sign in [-1.0, 1.0] {
    let edge = wall.add(east.mul(9.8 * sign))
    m.box(edge.up(5.72), 1.0, 5.72, 1.25, 0x6b4836)
    m.tube(edge.up(7.6).sub(north.mul(1.31)), 0.49, 7.6, Slate)
    m.tube(edge.up(14.4).sub(north.mul(1.31)), 0.56, 0.14, c)
    m.impeller(
      edge.up(6).sub(north.mul(2.15)),
      north.mul(-1),
      1.89,
      sign * t * 1.5,
    )
    m.line(edge.up(11), wall.up(13), 0.29, 0x644130)
    m.box(p.add(v(sign * 4, 0.048, 8)), 0.12, 0.039, 7, Brass)
    let a = p.add(v(sign * 4, 0, 8))
    m.tube(a.up(0.36), 0.54, 0.36, Slate)
    m.tube(a.up(0.78), 0.42, 0.086, c)
    m.line(a.up(1), a.up(1.82).sub(east.mul(sign)), 0.18, 0xb68a47)
  }
  for j in -1..<=1 {
    let a = wall.add(v(j.to_double() * 3.6, 5.35, -0.96))
    for s in [-1.0, 1.0] {
      m.line(a.sub(east), a.add(v(1.12, s * 1.54, 0)), 0.29, c)
    }
  }
  m.box(wall.up(9), 10.7, 0.56, 1.6, Slate)
  m.box(wall.up(8.62).sub(north.mul(1.64)), 5.6, 0.12, 0.12, 0xffdf9b)
  m.ring(p.add(v(0, 0.08, 8)), 3.28, 0.17, c)
}

///|
fn Mesh::drive_unit(m : Mesh, p : V, a : V) -> Unit {
  m.shell(p, 0.96, 0.52, 0.64, 0x364850, a)
  for s in [-1.0, 1.0] {
    let unit = p.add(a.right().mul(s * 0.83))
    m.line(unit.sub(a.mul(1.21)), unit.add(a), 0.58, 0xc5782e)
    m.line(unit.sub(a.mul(1.32)), unit.sub(a.mul(0.91)), 0.63, Ink)
    m.line(unit.sub(a.mul(1.34)), unit.sub(a.mul(1.31)), 0.425, 0xffdf9b)
    m.line(unit.add(a.mul(0.54)), unit.add(a.mul(0.69)), 0.61, Ready)
    m.line(unit.add(a), unit.add(a.mul(1.15)), 0.38, Slate)
  }
}
