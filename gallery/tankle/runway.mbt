///|
/// A hanging station sign faces an approaching driver. Its letters use the
/// same single-line alphabet as the instrument panels.
fn Mesh::gantry_sign(
  m : Mesh,
  p : V,
  f : V,
  label : String,
  col : Int32,
) -> Unit {
  // Withdraw the whole sign when the hull passes under it, before
  // foreground clipping can separate the lettering from its board.
  let cover = ramp(p.sub(m.eye).dot(f), 3, 6) *
    ramp(p.sub(m.focus).dot(f), 1, 4) *
    (1.0 - ramp(p.sub(m.eye).len(), 64, 88))
  if cover <= 0 {
    return
  }
  let m = m.fade(cover)
  let right = f.right()
  let w = label.length().to_double() * 0.64
  m.box(p, w + 0.79, 1.21, 0.21, Ink, f~)
  m.box(p.up(-1.16), w + 0.76, 0.083, 0.25, col, f~)
  for s in [-1.0, 1.0] {
    m.box(p.up(1.55).add(right.mul(s * w)), 0.1, 0.57, 0.12, Brass, f~)
  }
  for j, ch in label {
    let shape = engraving(ch)
    let mut step = 0
    let mut last : V? = None
    while step < shape.length() {
      if shape[step] == 32 {
        last = None
        step += 1
        continue
      }
      let x = (shape[step].to_int() - 48).to_double() * 0.15
      let y = (shape[step + 1].to_int() - 48).to_double() * 0.15
      let point = p
        .sub(f.mul(0.27))
        .add(right.mul(j.to_double() * 1.28 - w + 0.18 + x))
        .up(0.65 - y)
      if last is Some(prev) {
        m.line(prev, point, 0.086, col)
      }
      last = Some(point)
      step += 2
    }
  }
}

///|
fn Mesh::test_badge(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let (axis, label, col) = match i {
    24 => (north.mul(-1), "INTAKE", Blue)
    25 => (north.mul(-1), "LOAD LINE", Ready)
    26 => (north, "ASCENT", Ready)
    28 => (east, "OVERSEER", Red)
    29 => (north, "PHOENIX", 0xfd9f57)
    30 => (east.mul(-1), "HIVE B", Mint)
    31 => (east.mul(-1), "LIFT", Mint)
    53 => (north, "DECKS", Blue)
    57 => (north.mul(-1), "BAND", Ready)
    95 => (east, "ARENA", Ready)
    96 => (north.mul(-1), "TILT 01", Ready)
    98 => (east, "TILT 02", Ready)
    101 => (east, "TILT 03", Ready)
    105 => (east.mul(-1), "TILT 04", Ready)
    97 | 100 | 103 =>
      (bank_axis(i), "FLOW 0" + ((i - 97) / 3 + 1).to_string(), Blue)
    99 | 102 => (east, "IMPACT", Red)
    104 => (east.mul(-1), "DYNAMO", Mint)
    112 => (east, "RETURN", Mint)
    _ => return
  }
  m.gantry_sign(p.add(axis.mul(h.radius - 1.46)).up(9.38), axis, label, col)
  if i == 30 {
    m.gantry_sign(
      p.add(north.mul(h.radius - 1.46)).up(9.38),
      north,
      "DECKS",
      Blue,
    )
  }
  if i is (97 | 100 | 103 | 24 | 25) {
    for s in [-1.0, 1.0] {
      let q = p
        .add(axis.mul(h.radius - 2.56))
        .add(axis.right().mul(s * (h.radius - 4.78)))
      m.tube(q.up(8), 1.17, 8, 0x294557)
      m.tube(q.up(15.8), 1.66, 0.53, Brass)
      for j in 0..<5 {
        m.tube(q.up(4.1 + 2.29 * j.to_double()), 1.25, 0.18, 0x72acb1)
      }
      let elbow = q.up(14.5)
      let center = p.add(axis.mul(h.radius - 2.56)).up(14.5)
      m.line(elbow, center, 0.61, 0x467189)
      m.impeller(
        q.sub(axis.mul(1.04)).up(8.48),
        axis.mul(-1),
        2.03,
        g.time * 1.48 * s,
      )
    }
  } else if rig(i) is Some(_) {
    for s in [-1.0, 1.0] {
      let q = p
        .add(axis.mul(h.radius - 1.8))
        .add(axis.right().mul(13 * s))
        .up(6.37)
      m.line(q, q.sub(axis.mul(0.72)), 3.33, Ink)
      m.line(q.sub(axis.mul(0.73)), q.sub(axis.mul(0.89)), 3.08, 0xd1b581)
      let dial = q.sub(axis.mul(1.04))
      m.line(dial, dial.sub(axis.mul(0.1)), 2.83, 0x264356)
      for j in -5..<=5 {
        let t = j.to_double() * 0.4
        let n = axis.right().mul(@math.sin(t)).up(@math.cos(t))
        m.line(dial.add(n.mul(2.2)), dial.add(n.mul(2.61)), 0.067, White)
      }
      let t = if g.table is Some(c) && c.rig.room == i {
        if s < 0 {
          c.slope.x
        } else {
          c.slope.z
        }
      } else {
        @math.sin(g.time * 0.87 + s) * 0.35
      }
      let a = dial.sub(axis.mul(0.24))
      m.line(
        a,
        a
        .add(axis.right().mul(@math.sin(t * 1.7) * 2.32))
        .up(@math.cos(t * 1.7) * 2.32),
        0.113,
        Red,
      )
      m.line(a, a.sub(axis.mul(0.18)), 0.32, Brass)
    }
  } else if i is (28 | 99 | 102 | 104) {
    for s in [-1.0, 1.0] {
      let rail = p.add(axis.right().mul(s * (h.radius - 1.29)))
      for j in -2..<=2 {
        if i is (28 | 99 | 102) && s < 0 && j.abs() < 2 {
          continue
        }
        let q = rail.add(axis.mul(j.to_double() * 3.82))
        m.box(q.up(6.4), 0.36, 6.34, 0.36, 0x8d4836, f=axis)
        m.box(
          q.up(6.4).sub(axis.right().mul(s * 0.4)),
          0.07,
          4.9,
          0.14,
          col,
          f=axis,
        )
        m.line(q.up(12), q.add(axis.right().mul(-s * 3.96)).up(14), 0.21, Slate)
      }
      let beam = rail.sub(axis.right().mul(3.96 * s)).up(14)
      m.box(beam, 0.8, 0.41, 8.25, Slate, f=axis)
      m.box(beam.up(-0.46), 0.27, 0.12, 7.6, 0xffdf9b, f=axis)
    }
  }
}

///|
fn Mesh::prototype(m : Mesh, p : V, a : V, part : Part) -> Unit {
  let r = a.right()
  if part == Band {
    m.line(p.up(-0.84), p.up(0.84), 1.13, Ink)
    for j in -1..<=1 {
      m.ring(p.up(j.to_double() * 0.69), 1.11, 0.17, Brass)
    }
    for j in 0..<8 {
      let d = dir(a.yaw() + j.to_double() * Pi / 4)
      m.box(p.add(d.mul(1.16)), 0.34, 0.42, 0.16, 0xd67b34, f=d)
    }
    m.tube(p.up(0.93), 0.58, 0.12, Ready)
    return
  }
  if part == Nose {
    for j in -2..<=2 {
      let q = p
        .add(a.mul(j.to_double() * 0.67))
        .up(if j.abs() == 2 { -0.34 } else { 0.0 })
      m.box(q, 0.96, 0.23, 0.33, Brass, f=a)
      m.box(q.up(0.26), 0.79, 0.04, 0.18, Ink, f=a)
      for s in [-0.75, 0.75] {
        m.tube(q.add(r.mul(s)).up(0.29), 0.103, 0.085, White)
      }
    }
    return
  }
  m.box(p, 0.97, 0.38, 0.72, Ink, f=a)
  for s in [-1.0, 1.0] {
    let q = p.add(r.mul(0.85 * s))
    m.shell(q, 0.71, 0.72, 1.62, 0xc95a2e, a)
    for j in [-0.83, -0.47, 0.84] {
      let b = q.add(a.mul(j))
      m.line(b, b.add(a.mul(0.16)), 0.73, Brass)
    }
    let jet = q.sub(a.mul(1.49))
    m.line(jet, jet.add(a.mul(0.52)), 0.71, Ink)
    m.line(jet.sub(a.mul(0.05)), jet, 0.5, 0xffdf9b)
    m.line(jet.sub(a.mul(0.08)), jet, 0.28, Ready)
    m.box(q.up(0.95).add(r.mul(s * 0.29)), 0.12, 0.53, 0.64, 0xdc7238, f=a)
  }
}

///|
fn Mesh::runway(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if i == 29 {
    let q = h.pickup()
    let c = if g.has(Phoenix) { Mint } else { Ready }
    m.ring(q.up(0.11), 3.66, 0.14, c)
    for s in [-1.0, 1.0] {
      let a = p.add(v(5.6 * s, 0, 17.5))
      m.tube(a.up(6.3), 0.66, 6.3, Slate)
      m.impeller(a.up(5.9).sub(north), north.mul(-1), 3.3, s * g.time * 1.2)
      m.line(a.up(10), q.add(v(2.67 * s, 7.5, 1)), 0.13, Brass)
      m.line(q.add(v(2.67 * s, 7.5, 1)), q.add(v(2.67 * s, 5.1, 1)), 0.11, Ink)
      m.line(q.add(v(2.67 * s, 5.1, 1)), q.add(v(2.67 * s, 4.66, 1)), 0.23, c)
    }
  }
  if i == 31 {
    let d = v(-1, 0, 1).unit()
    m.waymarks(p.add(d.mul(5.46)), d, Mint)
  }
  if i == 53 || i == 112 {
    let f = if i == 112 {
      east
    } else if g.has(Nose) {
      north.mul(-1)
    } else {
      north
    }
    m.waymarks(
      p.add(f.mul(13)),
      f,
      if i == 112 || g.has(Nose) {
        Mint
      } else {
        Blue
      },
    )
  }
  let (d, gate) = match i {
    29 => (east.mul(-1), 35)
    30 => (north, 63)
    13 => (east, 38)
    _ => return
  }
  if i == 30 {
    m.waymarks(p.add(north.mul(14)), north, Blue)
  }
  if g.open(gate) || !g.has(Phoenix) {
    return
  }
  let start = p.sub(d.mul(11.5))
  for j in -3..<=3 {
    let x = j.to_double() * 1.15
    m.box(
      start.add(d.right().mul(x)).up(0.116),
      0.55,
      0.038,
      0.67,
      if j % 2 == 0 {
        Ink
      } else {
        White
      },
      f=d,
    )
    m.box(
      start.add(d.right().mul(x)).add(d.mul(1.34)).up(0.116),
      0.55,
      0.038,
      0.67,
      if j % 2 == 0 {
        White
      } else {
        Ink
      },
      f=d,
    )
  }
  for s in [-1.0, 1.0] {
    for j in 0..<13 {
      let a = start
        .add(d.right().mul(4.13 * s))
        .add(d.mul(2.24 * j.to_double()))
      m.box(
        a.up(0.106),
        0.11,
        0.031,
        0.95,
        if (g.time * 11).to_int() % 6 == j % 6 {
          Ready
        } else {
          0xb6632a
        },
        f=d,
      )
    }
  }
  m.waymarks(p.sub(d.mul(5.25)), d, Ready)
}

///|
fn Mesh::speed_panel(m : Mesh, g : Game) -> Unit {
  let gate = match g.room {
    29 => 35
    30 => 63
    13 => 38
    _ => return
  }
  if !g.has(Phoenix) || g.open(gate) {
    return
  }
  let branch = g.room == 30
  m.panel(26, 173, 262, 155, Ink, alpha=0.9)
  m.engrave(
    43,
    194,
    if branch {
      "ARMOR TRIAL"
    } else {
      "PHOENIX RUN"
    },
    14,
    if branch {
      Blue
    } else {
      Brass
    },
  )
  m.key_hint(77, 255, g.settings.keys[4])
  m.engrave(127, 247, "HOLD", 13, White)
  m.panel(45, 297, 214, 9, Slate)
  m.panel(
    45,
    297,
    214 * (g.speed - 10) / 22,
    9,
    if g.speed >= 31.99 {
      Mint
    } else {
      Ready
    },
  )
}
