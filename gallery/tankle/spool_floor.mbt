///|
let enamels : ReadOnlyArray[Int32] = [
  0x55ddff,
  0xff8b40,
  Rose,
  0xb391ff,
  Mint,
  Ready,
  0xfc504b,
  0xbef342,
]

///|
fn Mesh::cooling_line(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let f = roads[i + 22].axis
  let open = g.open(i + 22)
  let label = if i == 157 {
    "RETURN"
  } else if h.hive {
    "SERVICE"
  } else if rack_in(i) is Some(_) {
    "SPOOL"
  } else if hot_plate(i) {
    "PATROL"
  } else {
    "EXCHANGE"
  }
  if g.run is None {
    m.pipe_gate(h, f, label, if open { Mint } else { Ready })
  }
  if exchange_in(i) is Some(_) {
    if g.run is Some(r) {
      m.exchange_floor(g, r)
    } else {
      m.ring(h.p.up(0.16), 5.8, 0.26, if open { Mint } else { Ready })
      for k in 0..<8 {
        let a = dir(k.to_double() * Pi / 4)
        m.ring(
          h.p.add(a.mul(20.6)).up(0.12),
          3.82,
          0.17,
          if open {
            Mint
          } else {
            Brass
          },
        )
      }
    }
  }
  if open {
    m.waymarks(h.p.add(f.mul(9)), f, Mint)
  }
  if rack_in(i) is Some(r) {
    if g.spool is Some(s) && s.rack.room == i {
      m.spool_floor(g, s)
    } else {
      let p = h.p
      let color = if open { Mint } else { enamels[0] }
      for k in 0..<4 {
        let a = cardinal(k)
        for sign in [-1.0, 1.0] {
          let base = p.add(a.right().mul(sign * 2.48))
          let start = base.add(a.mul(5.69)).up(0.06)
          let end = base.add(a.mul(19.92)).up(0.06)
          m.line(start, end, 0.22, Ink)
          m.line(start.up(0.11), end.up(0.11), 0.12, color)
          if !open {
            let t = g.clock * 0.66
            let dot = arc(end, start, t - t.floor(), 0)
            m.box(dot.up(0.21), 0.25, 0.08, 0.25, White)
          }
        }
        let corner = p.add(a.mul(14)).add(a.right().mul(14))
        m.tube(corner, 2.59, 0.18, Ink)
        m.ring(corner.up(0.25), 2.11, 0.18, Brass)
        m.tube(corner.up(0.17), 1.67, 0.11, enamels[k % r.lines.length()])
      }
      m.tube(p, 6.15, 0.09, Ink)
      m.ring(p.up(0.13), 5.83, 0.25, color)
      m.ring(p.up(0.13), 4.96, 0.07, Brass)
      if !open {
        for k in 0..<12 {
          let a = dir(k.to_double() * Pi / 6)
          let q = p.add(a.mul(5.57))
          m.tube(q.up(0.31), 0.42, 0.29, Slate)
          m.tube(q.up(0.64), 0.29, 0.08, color)
        }
      }
    }
  }
}

///|
fn Mesh::spool_floor(m : Mesh, g : Game, s : Spool) -> Unit {
  let r = s.rack
  let p = halls[r.room].p
  let u = 40.0 / r.n.to_double()
  m.box(p.up(0.25), 20.85, 0.21, 20.85, 0x091827)
  for k in 0..<4 {
    let a = cardinal(k)
    let q = p.add(a.mul(20.61))
    m.box(q.up(0.47), 20.91, 0.2, 0.28, Brass, f=a)
    for j in 0..<r.n {
      m.box(
        q.add(a.right().mul(u * (j.to_double() + 0.5) - 20)).up(0.62),
        0.43,
        0.08,
        0.25,
        Ink,
        f=a,
      )
    }
  }
  for j in 0..<(r.n * r.n) {
    let q = r.point(j).up(0.49)
    m.box(
      q,
      u / 2 - 0.095,
      0.12,
      u / 2 - 0.095,
      if (j / r.n + j % r.n) % 2 == 0 {
        0x243544
      } else {
        0x304252
      },
    )
    m.tube(q.up(0.13), 0.144, 0.03, 0x6e8385)
  }
  for i, path in s.paths {
    let c = enamels[i]
    let w = u * 0.124
    for j in 1..<path.length() {
      let from = r.point(path[j - 1]).up(0.91)
      let to = r.point(path[j]).up(0.91)
      let a = if j == 1 { arc(from, to, 0.29, 0) } else { from }
      let socket = r.lines[i].last() == Some(path[j])
      let b = if socket { arc(from, to, 0.71, 0) } else { to }
      m.line(a, b, w * 1.25, Ink)
      m.line(a.up(w * 0.53), b.up(w * 0.53), w, c)
      if !socket {
        m.tube(b, w * 1.27, w * 0.77, Ink)
        m.tube(b.up(w * 0.87), w, w * 0.65, c)
      }
      let phase = g.time * 1.2
      let t = phase - phase.floor()
      if s.complete(i) {
        m.line(
          arc(a, b, t * 0.8, 0).up(w * 1.64),
          arc(a, b, t * 0.8 + 0.2, 0).up(w * 1.64),
          w * 0.21,
          White,
        )
      }
    }
    for j in [path[0], r.lines[i].last().unwrap()] {
      let q = r.point(j)
      m.tube(q.up(1.04), u * 0.388, 0.47, Ink)
      m.tube(q.up(1.64), u * 0.34, 0.21, c)
      m.tube(q.up(1.91), u * 0.232, 0.09, 0x101622)
      if i == s.line && !s.complete(i) {
        m.ring(q.up(1.77), u * 0.421, 0.082, White)
      }
    }
  }
  if s.finish > 0 {
    return
  }
  if s.guide {
    let path = r.lines[s.line]
    for j in 1..<path.length() {
      let a = r.point(path[j - 1]).up(2.28)
      let b = r.point(path[j]).up(2.28)
      for k in [0.26, 0.5, 0.74] {
        m.tube(arc(a, b, k, 0), 0.16, 0.04, White)
      }
    }
  }
  let q = arc(s.prev, r.point(s.tip()), s.motion, if s.jump { 3.1 } else { 0 }).up(
    2.4,
  )
  let c = if s.alarm > 0 { Red } else { White }
  for k in 0..<4 {
    let a = cardinal(k)
    let z = q.add(a.mul(u * 0.44))
    m.box(z, u * 0.18, 0.17, 0.18, Ink, f=a)
    m.box(z.up(0.22), u * 0.164, 0.11, 0.102, c, f=a)
    let corner = z.add(a.right().mul(u * 0.44))
    m.tube(corner, 0.34, 0.16, Brass)
    m.tube(corner.up(0.16), 0.21, 0.09, Ink)
  }
}

///|
fn Mesh::spool_hud(m : Mesh, g : Game, s : Spool) -> Unit {
  let r = s.rack
  let total = r.n * r.n
  let c = enamels[s.line]
  for i, line in r.lines {
    for j in [line[0], line.last().unwrap()] {
      let q = m.clip(r.point(j).up(2))
      m.text(
        640 + 640 * q.x / q.z,
        352 - 360 * q.y / q.z,
        (i + 1).to_string(),
        2.46,
        White,
        center=true,
      )
    }
  }
  m.panel(25, 126, 258, 422, Ink, alpha=0.96)
  m.panel(25, 126, 78, 5, c)
  m.engrave(49, 155, "COOLANT", 19, White)
  m.text(51, 217, "JOIN EACH PAIR", 2.12, White)
  m.text(51, 248, "FILL EVERY TILE", 2.12, White)
  for i in 0..<r.lines.length() {
    let x = 75.0 + (i % 4).to_double() * 53
    let y = 319.0 + (i / 4).to_double() * 58
    if i == s.line {
      m.circle(x, y, 23, 1, White)
    }
    m.circle(x, y, 19, 1, enamels[i])
    if s.complete(i) {
      m.circle(x, y, 15, 1, enamels[i])
    }
    m.text(
      x,
      y - 9,
      (i + 1).to_string(),
      2.6,
      if s.complete(i) {
        enamels[i]
      } else {
        White
      },
      center=true,
    )
  }
  m.text(
    53,
    430,
    "LINES   " + s.joined().to_string() + " / " + r.lines.length().to_string(),
    2,
    White,
  )
  m.text(
    53,
    463,
    "TILES   " + s.filled().to_string() + " / " + total.to_string(),
    2,
    White,
  )
  m.panel(53, 504, 202, 7, Slate)
  m.panel(53, 504, 202 * s.filled().to_double() / total.to_double(), 7, c)
  m.panel(997, 126, 258, 422, Ink, alpha=0.96)
  m.engrave(1024, 157, "LINE 0" + (s.line + 1).to_string(), 18, c)
  for k in 0..<4 {
    m.key_hint(1030 + k.to_double() * 35, 238, g.settings.keys[k])
  }
  m.text(1164, 231, "LAY", 2.2, White)
  for
    j, (k, name) in [
      (4, "UNDO"),
      (12, "NEXT LINE"),
      (13, "PREVIOUS"),
      (10, if s.guide { "HIDE GUIDE" } else { "SHOW GUIDE" }),
      (5, "EXIT / RESET"),
    ] {
    let y = 297.0 + j.to_double() * 52
    m.key_hint(1039, y, g.settings.keys[k])
    m.text(1085, y - 7, name, 2, White)
  }
  if s.finish > 0 || (s.joined() == s.paths.length() && s.filled() < total) {
    m.panel(407, 330, 466, 60, Ink)
    m.text(
      640,
      350,
      if s.finish > 0 {
        "COOLANT FLOWING"
      } else {
        "UNWIND TO FILL EMPTY TILES"
      },
      2.58,
      if s.finish > 0 {
        Mint
      } else {
        Ready
      },
      center=true,
    )
  }
}
