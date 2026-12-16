///|
fn heat_color(k : Int32) -> Int32 {
  if k > 0 {
    0xff8245
  } else if k < 0 {
    0x56deff
  } else {
    Mint
  }
}

///|
fn Mesh::exchange_floor(m : Mesh, g : Game, r : Run) -> Unit {
  let p = halls[r.e.room].p
  let call = r.demand()
  let ready = call * r.load > 0 || call == 0
  let target = r.port(call)
  let next = if ready { target } else { r.source(call > 0) }
  let c = heat_color(call)
  m.tube(p, 25.61, 0.09, 0x182332)
  for rad in [5.0, 14.9, 20.6, 24.98] {
    m.ring(p.up(0.19), rad, 0.13, if rad > 24 { Brass } else { 0x647378 })
  }
  for k in 0..<48 {
    let a = dir(k.to_double() * Pi / 24)
    let major = k % 6 == 0
    let q = p.add(a.mul(25.64))
    m.box(q.up(0.31), 1.42, 0.41, 0.52, Slate, f=a)
    m.box(q.up(0.78), 1.19, 0.09, 0.18, if major { Ready } else { Brass }, f=a)
    m.box(
      q.sub(a.mul(1.78)).up(0.19),
      0.11,
      0.07,
      if major {
        0.99
      } else {
        0.38
      },
      White,
      f=a,
    )
  }
  for k in 1..<=8 {
    let q = r.port(k)
    let active = k == call.abs()
    let color = if active { c } else { 0x596c80 }
    m.tube(q.up(0.07), 4.16, 0.18, Ink)
    m.tube(
      q.up(0.21),
      3.36,
      0.082,
      if active {
        tint(c, 0.45)
      } else {
        0x304050
      },
    )
    m.ring(q.up(0.37), 3.77, if active { 0.36 } else { 0.16 }, color)
    for j in 0..<6 {
      let a = dir(j.to_double() * Pi / 3 + r.t * 0.48)
      m.box(q.add(a.mul(2.67)).up(0.33), 0.54, 0.073, 0.22, color, f=a)
    }
  }
  for hot in [true, false] {
    let q = r.source(hot)
    let col = heat_color(if hot { 1 } else { -1 })
    let axis = q.sub(p).unit()
    m.tube(q.up(0.18), 4.3, 0.12, Ink)
    m.ring(q.up(0.38), 3.93, 0.21, col)
    m.tube(q.up(0.26), 3.41, 0.09, tint(col, 0.48))
    if hot {
      for j in -3..<=3 {
        let z = j.to_double()
        m.box(
          q.add(axis.mul(z * 0.8)).up(0.39),
          2.9 - z.abs() * 0.29,
          0.067,
          0.17,
          col,
          f=axis,
        )
      }
    } else {
      for j in 0..<3 {
        let a = dir(j.to_double() * Pi / 3)
        m.box(q.up(0.41), 0.19, 0.07, 3.15, col, f=a)
        for sign in [-1.0, 1.0] {
          m.box(q.add(a.mul(2.23 * sign)).up(0.41), 0.66, 0.07, 0.16, col, f=a)
        }
      }
    }
  }
  for j in 0..<r.e.vents {
    let q = r.vent(j)
    let a = q.sub(p).unit()
    m.tube(q.up(0.23), 3.15, 0.19, Ink)
    m.ring(q.up(0.49), 3.26, 0.22, Rose)
    for k in 0..<7 {
      let f = dir(k.to_double() * Pi * 2 / 7 - r.t * 3)
      m.box(q.add(f.mul(1.82)).up(0.47), 0.39, 0.15, 0.89, 0xdb5283, f~)
      let t = r.t * 1.7 + k.to_double() / 7
      let u = t - t.floor()
      let w = (1.0 - u) * 0.41
      let plume = q.add(f.mul(1.2)).up(0.94 + u * 3.3)
      m.box(plume, w, w, w, if k % 2 == 0 { Rose } else { White })
    }
    let trail = a.right().mul(if r.e.rpm > 0 { -1 } else { 1 })
    for k in 0..<3 {
      m.box(
        q.add(trail.mul(3.9 + 0.8 * k.to_double())).up(0.22),
        0.73 - 0.18 * k.to_double(),
        0.08,
        0.21,
        Rose,
        f=trail,
      )
    }
  }
  let pulse = if g.settings.reduced { 0.0 } else { @math.sin(r.t * 5) * 0.28 }
  for k in 0..<4 {
    let a = dir(Pi / 2 * k.to_double() + 0.36)
    let t = next.add(a.mul(4.83 + pulse)).up(0.51)
    for s in [-1.0, 1.0] {
      m.line(t, t.add(a.mul(0.84)).add(a.right().mul(s * 0.75)), 0.19, White)
    }
  }
  if r.load != 0 {
    m.ring(g.p.up(0.57), 3.32, 0.18, heat_color(r.load))
  }
  if r.flash > 0 {
    m.ring(
      r.port(r.e.calls[r.index - 1]).up(0.71),
      5.66 - r.flash * 5,
      0.34 * r.flash,
      Mint,
    )
  }
  if call == 0 {
    m.ring(p.up(0.45), 4.45, 0.23, Mint)
  }
}

///|
fn Mesh::exchange_hud(m : Mesh, g : Game, r : Run) -> Unit {
  let call = r.demand()
  let c = heat_color(call)
  let ready = call * r.load > 0
  let cursor = m.clip(g.p)
  let x = 640.0 + 640 * cursor.x / cursor.z
  let y = 360.0 - 360 * cursor.y / cursor.z
  m.circle(x, y, 5, 1, Ink)
  m.circle(x, y, 3.3, 1, White)
  if r.flash > 0 {
    m.circle(x, y, 12 + (0.46 - r.flash) * 43, 1, Mint)
  }
  m.panel(30, 102, 260, 501, Ink, alpha=0.94)
  m.panel(30, 102, 108, 5, c)
  m.engrave(54, 137, "EXCHANGE", 17, White)
  m.text(
    55,
    197,
    "VALVES   " + r.index.to_string() + " / " + r.e.calls.length().to_string(),
    2.02,
    White,
  )
  for j, k in r.e.calls {
    let x = 58.0 + (j % 7).to_double() * 31
    let y = 239.0 + (j / 7).to_double() * 23
    m.panel(x, y, 20, 10, if j < r.index { Mint } else { heat_color(k) })
    if j == r.index {
      m.panel(x, y + 12, 20, 3, White)
    }
  }
  let action = if r.finish > 0 {
    "LINE STABLE"
  } else if call == 0 {
    "RETURN TO HUB"
  } else if ready {
    "DRIVE TO RING"
  } else if call > 0 {
    "LOAD STEAM"
  } else {
    "LOAD COOLANT"
  }
  m.text(55, 315, action, 2.44, c)
  if call != 0 {
    m.text(
      55,
      357,
      if ready {
        "OUTER VALVE"
      } else if call > 0 {
        "INNER GRATE"
      } else {
        "INNER SNOWFLAKE"
      },
      2.05,
      White,
    )
    m.text(
      55,
      416,
      if call > 0 {
        "HEAT 50 OR MORE"
      } else {
        "HEAT BELOW 50"
      },
      2.0,
      c,
    )
  }
  m.text(55, 491, "HEAT   " + g.heat.to_int().to_string(), 2.3, White)
  m.panel(55, 535, 208, 12, Slate)
  m.panel(
    55,
    535,
    2.08 * g.heat,
    12,
    heat_color(if g.heat >= 50 { 1 } else { -1 }),
  )
  m.panel(158, 531, 2, 20, White)
  m.panel(990, 102, 260, 501, Ink, alpha=0.94)
  m.engrave(1017, 137, "DRIVE", 17, White)
  for k in 0..<4 {
    m.key_hint(1030 + 45 * k.to_double(), 213, g.settings.keys[k])
  }
  m.key_hint(1034, 279, g.settings.keys[4])
  m.text(1082, 272, "BOOST", 2.25, Ready)
  m.text(1018, 329, "BOOST ADDS HEAT", 2.01, White)
  if r.e.vents > 0 {
    m.text(1018, 391, "PINK VENTS", 2.18, Rose)
    m.text(1018, 425, "DODGE OR CROSS", 2.01, White)
    m.text(1018, 454, "AT 20 OR MORE", 2.01, White)
    m.text(
      1018,
      487,
      "SPEED   " + g.speed.to_int().to_string(),
      2.14,
      if g.speed >= 20 {
        Mint
      } else {
        Ready
      },
    )
  }
  m.key_hint(1034, 556, g.settings.keys[5])
  m.text(1082, 549, "LEAVE", 2.1, White)
  if r.leak > 0 {
    m.panel(477, 25, 326, 45, Ink)
    m.text(640, 39, "RELOAD AT SOURCE", 2.46, Rose, center=true)
  }
}
