///|
/// The sweep angle, reach, contact tests and warning strip all use the same pose.
fn Enemy::arm_pose(f : Enemy, progress : Double) -> (V, Double) {
  let thrust = f.pattern % 6 == 5
  let sign = if f.pattern % 6 == 1 { 1.0 } else { -1.0 }
  let angle = if thrust { 0.0 } else { sign * (progress - 0.5) * 2.46 }
  let travel = if thrust {
    @math.sin(progress * Pi)
  } else {
    (progress * 6).min(1).min((1 - progress) * 6)
  }
  (
    dir(f.facing.yaw() + angle),
    4.75 + travel * (if thrust { 17.0 } else { 14.6 }),
  )
}

///|
fn Enemy::drop_point(f : Enemy, j : Int32) -> V {
  let side = f.facing.right()
  let k = (j - 2).to_double()
  let offset = match f.pattern % 6 {
    2 => side.mul(k * 4.6)
    4 => f.facing.mul(k * 4.5)
    _ =>
      side
      .mul([-8.0, 8.0, -4.0, 4.0, 0.0][j])
      .add(f.facing.mul(if j < 2 { 2.0 } else { -1.0 }))
  }
  let delta = f.target.sub(f.p).flat().add(offset)
  f.p.add(
    v(delta.x.clamp(min=-22, max=22), 0.1, delta.z.clamp(min=-22, max=22)),
  )
}

///|
fn Game::sort(g : Game, f : Enemy, id : Int32, dt : Double) -> Unit {
  if f.jam > 0 {
    f.jam = (f.jam - dt).max(0)
    if f.jam == 0 {
      f.attack = 0
      f.delay = 0.56
      g.sound(4, at=f.p)
    }
    return
  }
  if f.attack > 0 {
    f.attack = (f.attack - dt).max(0)
    let (axis, reach) = f.arm_pose(1.0 - f.attack)
    let center = f.center()
    let stop = halls[15].p.add(v(-6, 2, g.rec.shield))
    let delta = g.p.sub(f.p).flat()
    let along = delta.dot(axis).clamp(min=2, max=reach)
    let threatened = delta.near(axis.mul(along), 2.52)
    for j in 12..<=(reach * 4).to_int() {
      let dist = j.to_double() / 4
      let tip = center.add(axis.mul(dist))
      let d = tip.sub(stop)
      if d.x.abs() < 1.51 && d.z.abs() < 4.58 {
        f.jam = 2.0
        f.snag = dist
        g.spark(tip, Mint, 3.64)
        g.sound(3, at=tip)
        g.sound(6, at=tip)
        return
      }
      if threatened && dist >= along - 0.26 && f.contact <= 0 {
        g.hurt_tank(10, tip)
        f.contact = 1
      }
    }
    if f.attack == 0 {
      f.delay = f.recovery
    }
    return
  }
  if f.warn > 0 {
    f.warn = (f.warn - dt).max(0)
    if f.warn == 0 {
      if f.pattern % 2 == 0 {
        for j in 0..<5 {
          g.launch(
            f.center().up(3.73),
            f.drop_point(j),
            1.03 + j.to_double() * 0.17,
            10,
            10,
            id,
          )
        }
        f.delay = 1.86
        g.sound(2, at=f.p)
      } else {
        f.attack = 1
        g.sound(4, at=f.p)
      }
    }
    return
  }
  f.delay = (f.delay - dt).max(0)
  let aim = g.p.sub(f.p).flat().unit()
  let error_ = @math.atan2(aim.dot(f.facing.right()), aim.dot(f.facing))
  f.facing = dir(f.facing.yaw() + error_.clamp(min=-dt * 1.31, max=dt * 1.31))
  if f.delay == 0 && error_.abs() < 0.21 {
    f.pattern += 1
    f.target = g.p
    f.warn = if f.hp <= 10 { 1.08 } else { f.warning }
    g.sound(1, at=f.p)
  }
}

///|
fn Mesh::sorter_hud(m : Mesh, f : Enemy) -> Unit {
  let name = if f.jam > 0 {
    "DRIVE EXPOSED"
  } else if f.warn <= 0 && f.attack <= 0 {
    "THE SORTER"
  } else {
    match f.pattern % 6 {
      1 => "LEFT SWEEP"
      2 => "CROSS ROW"
      3 => "RIGHT SWEEP"
      4 => "LONG ROW"
      5 => "EXTEND"
      _ => "PINCH"
    }
  }
  m.panel(530, 62, 220, 34, Ink, alpha=0.87)
  m.engrave(
    545,
    73,
    name,
    12,
    if f.jam > 0 {
      Mint
    } else if f.warn > 0 {
      Ready
    } else {
      White
    },
  )
  if f.jam > 0 {
    m.panel(367, 42, 273 * f.jam, 3, Mint)
  }
}

///|
fn Mesh::sorter(m : Mesh, f : Enemy, g : Game, body : Int32) -> Unit {
  let p = f.p
  let axis = f.facing
  let side = axis.right()
  let c = f.center()
  let glow = if f.jam > 0 { Mint } else if f.warn > 0 { Ready } else { Red }
  m.tube(p.up(0.44), 4.16, 0.43, Ink)
  m.tube(p.up(0.96), 3.72, 0.21, 0xb97836)
  for j in 0..<16 {
    let d = dir(j.to_double() * Pi / 8)
    m.box(p.up(0.89).add(d.mul(3.81)), 0.47, 0.38, 0.34, Slate, f=d)
  }
  m.tube(c.up(0.93), 3.27, 1.87, body)
  m.tube(c.up(2.84), 3.69, 0.23, Ink)
  m.tube(c.up(3.14), 3.44, 0.096, if f.jam > 0 { Mint } else { Brass })
  m.shell(c.up(4.27), 2.76, 1.07, 2.64, 0xc95b2d, axis)
  m.shell(c.up(5.32), 2.36, 0.33, 2.21, Slate, axis)
  for j in -2..<=2 {
    m.box(
      c.up(5.64).add(axis.mul(j.to_double() * 0.56)),
      1.61,
      0.13,
      0.151,
      Ink,
      f=axis,
    )
  }
  let lens = c.add(axis.mul(2.58)).up(4.22)
  m.box(lens, 2.18, 0.61, 0.33, Ink, f=axis)
  m.box(lens.add(axis.mul(0.36)), 1.64, 0.18, 0.076, glow, f=axis)
  for sign in [-1.0, 1.0] {
    let a = c.add(side.mul(sign * 2.41))
    m.tube(a.up(3.67), 0.51, 2.73, Slate)
    let hinge = a.add(side.mul(sign * 0.72)).up(3.42)
    let ram = hinge.sub(axis.mul(1.92)).up(1.82)
    m.line(hinge, ram, 0.87, 0xb35b31)
    m.line(ram, ram.add(side.mul(sign * 0.32)), 0.69, Brass)
    m.line(hinge, hinge.add(side.mul(sign * 0.37)), 0.58, Ink)
    for j in 0..<3 {
      m.box(a.up(4.86 + j.to_double() * 0.51), 0.68, 0.11, 0.76, Ink, f=axis)
    }
    m.tube(a.up(6.44), 0.59, 0.18, Brass)
    m.tube(a.up(6.73), 0.44, 0.12, glow)
    let slide = a
      .add(axis.mul(1.78))
      .add(side.mul(sign * (if f.jam > 0 { 1.75 } else { 0.0 })))
    m.shell(slide.up(0.98), 1.16, 1.83, 1.05, 0x35465a, axis)
    for y in [0.0, 0.67, 1.34, 2.01] {
      m.box(
        slide.add(axis.mul(1.04)).up(y),
        0.81,
        0.14,
        0.098,
        if f.jam > 0 {
          Mint
        } else {
          Brass
        },
        f=axis,
      )
    }
  }
  m.impeller(c.sub(axis.mul(2.7)).up(0.88), axis.mul(-1), 1.84, g.clock)
  if f.jam > 0 {
    m.ring(p.up(0.19), 4.64, 0.19, Mint)
  }
  if f.vent > 0 {
    m.ring(p.up(0.24), 6, 0.18, Red)
  }
  if f.warn > 0 {
    if f.pattern % 2 == 0 {
      for j in 0..<5 {
        let q = f.drop_point(j)
        m.ring(q.up(0.13), 3.1, 0.14, Red)
        m.ring(q.up(0.18), 0.59 + j.to_double() * 0.43, 0.13, Ready)
      }
    } else {
      let steps = if f.pattern % 6 == 5 { 1 } else { 24 }
      for j in 0..<steps {
        let (ray, _) = f.arm_pose((j.to_double() + 0.5) / steps.to_double())
        let end = p.add(ray.mul(if steps == 1 { 21.7 } else { 19.35 })).up(0.2)
        let col = if j.to_double() / steps.to_double() < 1 - f.warn / f.warning {
          Ready
        } else {
          Red
        }
        m.box(
          end,
          if steps == 1 {
            1.67
          } else {
            0.83
          },
          0.072,
          0.29,
          col,
          f=ray,
        )
        if j % 4 == 0 {
          m.line(end, p.add(ray.mul(4.6)).up(0.18), 0.097, col)
        }
      }
    }
  }
  let (ray, r) = if f.attack > 0 {
    f.arm_pose(1.0 - f.attack)
  } else if f.warn > 0 && f.pattern % 2 == 1 {
    f.arm_pose(0)
  } else {
    (axis, 4.75)
  }
  let reach = if f.jam > 0 { f.snag } else { r }
  let joint = c.add(ray.mul(2.85))
  let tip = c.add(ray.mul(reach))
  m.line(joint, tip, 0.61, 0x875234)
  for sign in [-1.0, 1.0] {
    let delta = ray.right().mul(sign * 0.47).up(0.5)
    m.line(joint.add(delta), tip.add(delta), 0.21, Brass)
  }
  m.box(tip, 1.26, 1.56, 0.73, 0x914328, f=ray)
  for y in [-1.09, 0.0, 1.09] {
    m.box(tip.up(y), 1.33, 0.146, 0.78, if y == 0 { glow } else { Ink }, f=ray)
  }
}
