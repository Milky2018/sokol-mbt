///|
const Rose = 0xff84cb

///|
fn Mesh::relay_floor(m : Mesh, g : Game, b : Relay) -> Unit {
  let h = halls[b.room]
  let a = b.axis
  let side = a.right()
  let done = g.rec.won[b.room]
  let active = g.optics is Some(o) && o.b.room == b.room
  let w = 18.0 / b.n.to_double()
  let start = b.point(b.n / 2)
  if !done && !active {
    m.ring(start.up(0.22), 3.28, 0.16, Rose)
    m.ring(start.up(0.22), 2.54 + 0.45 * @math.sin(g.clock * 3), 0.085, White)
  }
  let cover = if active {
    1.0
  } else {
    1.0 - ramp(h.p.sub(m.eye).len(), 55, 80)
  }
  if cover <= 0 {
    return
  }
  let m = m.fade(cover)
  m.box(h.p.up(0.022), 18.28, 0.046, 18.28, Ink)
  for j, wall in b.walls {
    let p = b.point(j)
    m.box(
      p.up(0.081),
      w - 0.073,
      0.04,
      w - 0.073,
      if wall {
        0x364052
      } else if (j % b.n + j / b.n) % 2 == 0 {
        0x526779
      } else {
        0x607589
      },
    )
    m.tube(p.up(0.136), 0.124, 0.032, if done { Mint } else { 0xa6c1d5 })
    if wall && active {
      m.box(p.up(0.91), w - 0.27, 0.88, w - 0.27, Ink)
      m.box(p.up(1.84), w * 0.77, 0.14, w * 0.77, 0x343e51)
      for k in [-1.0, 1.0] {
        m.line(
          p.up(2.01).add(v(-w * 0.53, 0, k * w * 0.53)),
          p.up(2.01).add(v(w * 0.53, 0, -k * w * 0.53)),
          0.096,
          0x916367,
        )
      }
    }
  }
  guard g.optics is Some(o) && active else { return }
  let beam = b.trace(o.mirrors)
  if o.guide && o.finish == 0 {
    for i, j in b.guide {
      let at = b.point(j).up(0.26)
      let axis = if b.slope[i] == 1 {
        a.add(side).unit()
      } else {
        side.sub(a).unit()
      }
      m.ring(at, w * 0.91, 0.12, Ready)
      for k in -2..<=2 {
        let offset = k.to_double() * w * 0.33
        m.line(
          at.add(axis.mul(offset - w * 0.1)),
          at.add(axis.mul(offset + w * 0.1)),
          0.11,
          Ready,
        )
      }
    }
  }
  let light = if beam.connected { Mint } else { 0xff6e99 }
  let source = b.port(2 * b.n + b.feed)
  let receiver = b.port(b.outlet)
  for p in [source, receiver] {
    let c = if p == source {
      light
    } else if beam.connected {
      Mint
    } else {
      Ready
    }
    m.tube(p.up(0.62), 1.79, 0.62, Ink)
    m.ring(p.up(1.25), 1.42, 0.22, c)
    m.tube(p.up(1.29), 0.66, 0.14, c)
    if p == receiver {
      m.ring(p.up(1.28), 2.26 + 0.24 * @math.sin(g.clock * 4), 0.098, c)
    }
  }
  for i, j in o.mirrors {
    let mut p = b.point(j)
    if i == o.moving {
      p = p.add(g.p.sub(b.point(o.cell)))
    }
    let diagonal = if b.slope[i] == 1 {
      side.add(a).unit()
    } else {
      side.sub(a).unit()
    }
    let c = if beam.lit[i] && o.step == 1 { Mint } else { Blue }
    m.box(p.up(0.42), w * 0.84, 0.3, w * 0.84, 0x152838)
    m.ring(p.up(0.75), w * 0.77, 0.13, c)
    m.box(p.up(1.38), 0.26, 0.63, w * 0.93, 0xcde7f4, f=diagonal)
    m.box(p.up(2.09), 0.16, 0.091, w, c, f=diagonal)
    for sign in [-1.0, 1.0] {
      let end = p.add(diagonal.mul(w * sign * 0.98))
      m.tube(end.up(1.21), 0.29, 1, Brass)
    }
  }
  if o.step < 1 && o.moving >= 0 {
    return
  }
  for j in 1..<beam.points.length() {
    let u = beam.points[j - 1].up(2.26)
    let v = beam.points[j].up(2.26)
    m.line(u, v, 0.127, light)
    let dist = v.sub(u)
    let pulses = (dist.len() / 4).to_int().max(1)
    for k in 0..<pulses {
      let t = g.clock * 1.82
      let p = u.add(
        dist.mul((k.to_double() + t - t.floor()) / pulses.to_double()),
      )
      m.tube(p, 0.21, 0.19, 0xffefc9)
    }
  }
}

///|
fn Mesh::relay_hud(m : Mesh, g : Game, o : Optics) -> Unit {
  let b = o.b
  let beam = b.trace(o.mirrors)
  m.panel(24, 144, 281, 420, Ink, alpha=0.94)
  m.engrave(47, 175, "LIGHT RELAY", 17, White)
  m.engrave(47, 232, "PUSH THE MIRRORS", 11, White)
  m.engrave(47, 262, "LIGHT EVERY RING", 11, Mint)
  m.engrave(47, 292, "EXIT AT GOLD", 11, Ready)
  for i, on in beam.lit {
    m.circle(63 + 43 * i.to_double(), 343, 12, 3, if on { Mint } else { Blue })
  }
  if o.finish > 0 {
    m.engrave(47, 391, "LINK ESTABLISHED", 11, Mint)
  } else if o.alarm > 0 {
    m.engrave(47, 391, "BLOCKED", 12, Red)
  } else {
    for i in 0..<4 {
      m.key_hint(62 + i.to_double() * 54, 394, g.settings.keys[i])
    }
  }
  m.key_hint(78, 459, g.settings.keys[4])
  m.engrave(136, 453, "UNDO", 12, White)
  m.key_hint(79, 514, g.settings.keys[5])
  m.engrave(136, 508, "RESET", 12, White)
  m.panel(1000, 280, 240, 192, Ink, alpha=0.9)
  m.key_hint(1040, 435, g.settings.keys[10])
  m.engrave(
    1074,
    429,
    if o.guide {
      "HIDE GUIDE"
    } else {
      "SHOW GUIDE"
    },
    12,
    Ready,
  )
  m.engrave(1023, 300, "STEPS", 13, White)
  m.engrave(1023, 354, o.history.length().to_string(), 24, Brass)
}
