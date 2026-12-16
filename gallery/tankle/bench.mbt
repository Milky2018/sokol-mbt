///|
fn Mesh::bench(m : Mesh, g : Game, r : Rig) -> Unit {
  let h = halls[r.room]
  let center = h.p
  let on = g.rec.won[r.room]
  if !on {
    let station = r.station().up(0.17)
    m.ring(station, 3.6, 0.19, Ready)
    m.ring(station, 2.9, 0.12, Brass)
    m.waymarks(station, r.forward, Ready)
  }
  guard g.table is Some(t) && t.rig.room == r.room else {
    let color = if on { Mint } else { Brass }
    m.box(center.up(0.04), 17.5, 0.044, 17.5, Ink)
    m.box(center.up(0.09), 16.7, 0.025, 16.7, 0x496069)
    for k in -4..<=4 {
      let x = k.to_double() * 3.8
      m.box(center.add(v(x, 0.123, 0)), 0.026, 0.01, 16.6, Slate)
      m.box(center.add(v(0, 0.123, x)), 16.6, 0.01, 0.026, Slate)
    }
    for p in r.sockets {
      let a = center.add(r.forward.mul(p.z)).add(r.forward.right().mul(p.x))
      m.ring(a.up(0.15), 1.27, 0.056, color)
    }
    return
  }
  let rise = (t.age * 2.4).min(1)
  let p = center.up(3.47 * rise + 0.12)
  let slope = if g.settings.reduced { zero } else { t.slope.mul(0.108 * rise) }
  let up = vertical
    .add(r.forward.mul(slope.z))
    .add(r.forward.right().mul(slope.x))
    .unit()
  let x = up.cross(r.forward).unit()
  let z = x.cross(up)
  let b = { ..m, pose: Some({ pivot: p, x, y: up, z, }), }
  for a in [-1.0, 1.0] {
    for c in [-1.0, 1.0] {
      let end = b.pose.unwrap().point(p.add(v(a * 16.4, -0.22, c * 16.4)))
      m.tube(
        v(end.x, (end.y + center.y) / 2, end.z),
        0.73,
        (end.y - center.y).max(0.01) / 2,
        Brass,
      )
    }
  }
  b.box(p.up(-0.47), 17.65, 0.44, 17.65, Ink)
  for i in -4..<=4 {
    for j in -4..<=4 {
      let q = p.add(v(i.to_double() * 3.8, 0, j.to_double() * 3.8))
      b.box(
        q,
        1.879,
        0.046,
        1.879,
        if (i + j) % 2 == 0 {
          0x54737a
        } else {
          0x5a7c80
        },
      )
    }
  }
  for a in [north, east] {
    for s in [-1.0, 1.0] {
      let q = p.add(a.mul(s * 17.49))
      b.box(q.up(0.56), 17.76, 0.85, 0.4, 0x273b42, f=a)
      b.box(q.up(1.41), 17.76, 0.073, 0.32, Brass, f=a)
      for j in -8..<=8 {
        b.box(
          q.add(a.right().mul(j.to_double() * 2)).up(1.51),
          0.12,
          0.034,
          0.3,
          White,
          f=a,
        )
      }
    }
  }
  for wall in r.walls {
    let q = p.add(wall)
    b.box(q.up(0.78), 1.89, 0.74, 1.89, Ink)
    b.box(q.up(1.56), 1.82, 0.16, 1.82, 0xd5ccb4)
    b.box(q.up(1.73), 1.46, 0.03, 1.46, 0xb4ac98)
    for k in [-1.36, 1.36] {
      b.tube(q.add(v(k, 1.77, k)), 0.156, 0.057, Slate)
    }
  }
  for q in r.drains {
    let a = p.add(q)
    b.tube(a.up(0.077), 1.56, 0.053, Ink)
    b.ring(a.up(0.16), 1.49, 0.13, Red)
    for s in [-1.0, 1.0] {
      let d = v(0.62, 0, s * 0.62)
      b.line(a.up(0.17).add(d), a.up(0.17).sub(d), 0.087, Red)
    }
  }
  for j, q in r.sockets {
    let a = p.add(q)
    let c = if t.lit > j { Mint } else if t.lit == j { Ready } else { Brass }
    b.tube(a.up(0.06), 1.66, 0.089, Ink)
    b.ring(a.up(0.14), 1.42, 0.16, c)
    b.tube(a.up(0.17), 0.65, 0.066, c)
    if j == t.lit {
      b.ring(a.up(0.21), 1.96 + @math.sin(g.clock * 4) * 0.27, 0.089, Ready)
      for k in 0..<4 {
        let d = dir(k.to_double() * Pi / 2 + g.clock)
        let tip = a.up(0.21).add(d.mul(1.01))
        b.line(tip, tip.add(d.mul(0.39)), 0.088, Ready)
      }
    }
  }
  let radius = BallRadius * (1 - t.fall * 1.2)
  let pole = t.pole
  let a = p.add(t.p).up(radius + 0.2)
  b.shell(a, radius, radius, radius, 0xff8a28, north)
  let cross = pole
    .cross(if pole.y.abs() < 0.8 { vertical } else { north })
    .unit()
  b.instance(
    BandMesh,
    a,
    cross.mul(radius * 1.23),
    pole.mul(0.094),
    cross.cross(pole).mul(radius * 1.23),
    White,
  )
  for s in [-1.0, 1.0] {
    b.line(
      a.add(pole.mul(s * 0.85 * radius)),
      a.add(pole.mul(s * radius)),
      radius * 0.29,
      Ink,
    )
  }
  if g.held[4] {
    b.ring(a, 1.23, 0.095, Blue)
  }
}

///|
fn Mesh::tilt_hud(m : Mesh, g : Game, t : Tilt) -> Unit {
  m.panel(27, 188, 234, 333, Ink, alpha=0.94)
  m.panel(27, 188, 97, 4, Brass)
  m.engrave(46, 211, "TILT BENCH", 17, White)
  for j in 0..<t.rig.sockets.length() {
    m.circle(
      55 + j.to_double() * 29,
      265,
      9,
      1,
      if j < t.lit {
        Mint
      } else if j == t.lit {
        Ready
      } else {
        Slate
      },
    )
  }
  if t.finish > 0 {
    m.engrave(46, 303, "TEST PASSED", 14, Mint)
  } else {
    m.engrave(
      46,
      297,
      if t.fall > 0 {
        "RECOVERING"
      } else {
        "ROLL TO GOLD"
      },
      12,
      if t.fall > 0 {
        Red
      } else {
        Ready
      },
    )
    for j in 0..<4 {
      m.key_hint(62 + j.to_double() * 49, 359, g.settings.keys[j])
    }
    m.key_hint(79, 422, g.settings.keys[4])
    m.engrave(129, 415, "BRAKE", 12, Blue)
    m.key_hint(62, 480, g.settings.keys[5])
    m.engrave(97, 473, "LEAVE", 12, White)
  }
  m.panel(1028, 254, 174, 227, Ink, alpha=0.84)
  let dial = v(1115, 356, 0)
  m.circle(dial.x, dial.y, 64, 1, Ink)
  m.circle(dial.x, dial.y, 60, 1, Brass)
  let pin = dial.add(v(t.slope.x * 49, -t.slope.z * 49, 0))
  m.stroke(dial, pin, 4, White)
  m.circle(pin.x, pin.y, 10, 1, Ready)
  m.engrave(1089, 446, "TILT", 12, White)
}
