///|
#derive(Eq)
priv enum Cycle {
  Seek
  Cross
  Rain
  Sweep
  Fan
}

///|
fn Enemy::cycle(f : Enemy) -> Cycle {
  if f.armored() {
    if f.pattern % 4 == 0 {
      return Rain
    }
    if f.sides[1] <= 0 || (f.sides[0] > 0 && f.pattern % 2 == 0) {
      Seek
    } else {
      Cross
    }
  } else {
    match f.pattern % 4 {
      1 => Cross
      2 => Fan
      3 => Sweep
      _ => Rain
    }
  }
}

///|
/// Both the warning and discharge read the same locked positions.
fn Enemy::volley(f : Enemy) -> Array[(V, V)] {
  let side = f.facing.right()
  let eye = f.center()
  let points = []
  match f.cycle() {
    Seek | Cross => {
      let seeking = f.cycle() == Seek
      let source = if f.armored() {
        eye.add(east.mul(if seeking { -2.85 } else { 2.85 }))
      } else {
        eye
      }
      for sign in [-1.0, 1.0] {
        let from = source.add(side.mul(sign * 0.81))
        for i in 0..<(if seeking { 1 } else { 3 }) {
          let dest = f.target.add(
            side.mul(sign * (i.to_double() * 2.72 + 0.62)),
          )
          points.push((from, from.add(dest.sub(from).unit().mul(56))))
        }
      }
    }
    Rain =>
      for j in -2..<=2 {
        let a = if f.sides[1] <= 0 && f.armored() { f.facing } else { side }
        points.push((eye, f.target.up(-1).add(a.mul(j.to_double() * 3.78))))
      }
    Fan =>
      for j in -3..<=3 {
        let d = f.target.sub(eye)
        let ray = d.add(side.mul(d.len() * j.to_double() * 0.205)).unit()
        points.push((eye, eye.add(ray.mul(56))))
      }
    Sweep => ()
  }
  points
}

///|
fn Game::keeper_attack(g : Game, f : Enemy, id : Int32) -> Unit {
  let cycle = f.cycle()
  if cycle == Sweep {
    f.attack = 1.8
    return
  }
  for j, (from, to) in f.volley() {
    if cycle == Rain {
      g.launch(from, to, 0.96 + j.to_double() * 0.18, 10, 10, id)
    } else {
      let seeking = cycle == Seek
      g.launch(
        from,
        to,
        if seeking {
          4.6
        } else if cycle == Fan {
          3.2
        } else {
          2.24
        },
        0,
        if seeking {
          10
        } else {
          5
        },
        id,
        seeking~,
      )
    }
  }
  if cycle == Fan && f.hp < 0.4 * f.maxhp {
    g.launch(f.center(), f.target.up(-1), 1.56, 10, 10, id)
  }
}

///|
fn Mesh::keeper_warning(m : Mesh, g : Game, f : Enemy, c : Int32) -> Unit {
  let cycle = f.cycle()
  if cycle == Sweep {
    for j in -5..<=5 {
      let a = dir(f.facing.yaw() + 0.144 * j.to_double())
      m.line(f.p.up(0.27).add(a.mul(4)), f.p.up(0.27).add(a.mul(16)), 0.082, c)
    }
    return
  }
  for (from, to) in f.volley() {
    if cycle == Rain {
      m.ring(to.up(0.23), 2.02, 0.17, c)
    } else {
      let end = g.obstruction(from, to).unwrap_or(to)
      let a = from.up(f.p.y - from.y + 0.24)
      let b = end.up(f.p.y - end.y + 0.24)
      let color = if cycle == Seek { Rose } else { c }
      m.line(a, b, 0.082, color)
      m.ring(arc(a, b, 1 - f.warn / f.warning, 0), 0.47, 0.1, color)
    }
  }
}

///|
fn Game::feed_current(g : Game, q : V) -> V {
  if g.arena != 50 {
    return zero
  }
  let d = q.sub(halls[50].p)
  if (d.x.abs() - 7).abs() > 2.54 || d.z.abs() > 20 {
    return zero
  }
  for f in g.foes {
    if f.k == Keeper && f.sides[if d.x < 0 { 0 } else { 1 }] > 0 {
      return north.mul(if d.x < 0 { 3.2 } else { -3.2 })
    }
  }
  zero
}

///|
fn Mesh::feed_belts(m : Mesh, g : Game, p : V) -> Unit {
  for f in g.foes {
    if f.k != Keeper || f.hp <= 0 {
      continue
    }
    for i, hp in f.sides {
      let sign = if i == 0 { -1.0 } else { 1.0 }
      let q = p.add(east.mul(sign * 7))
      let u = if hp > 0 && g.arena == 50 { g.time * 3.2 / 2 } else { 0.0 }
      m.box(q, 2.64, 0.075, 20, Ink)
      for j in 0..<20 {
        let a = q.add(
          north.mul((20 - 2 * (j.to_double() + u - u.floor())) * sign),
        )
        m.box(a.up(0.11), 2.41, 0.048, 0.65, Slate)
        for s in [-1.0, 1.0] {
          m.box(
            a.add(east.mul(s * 1.98)).up(0.18),
            0.21,
            0.036,
            0.38,
            if hp > 0 {
              Ready
            } else {
              Ink
            },
          )
        }
      }
    }
  }
  if g.rec.won[50] {
    let phase = (1.0 - g.retract / 2.4).clamp(min=0, max=1)
    let lift = 16.2 * phase * phase * (3 - 2 * phase)
    m.line(p.up(lift), p.up(23.8), 2.42, Ink)
    for j in 0..<7 {
      let q = p.up(lift + 0.47 + j.to_double() * 0.86)
      m.ring(q, 2.73, 0.28, if j == 1 && g.retract > 0 { Ready } else { Brass })
    }
    m.ring(p.up(0.21), 3.5, 0.23, Mint)
    if g.retract > 0 {
      for j in 0..<14 {
        let a = dir(j.to_double() * Pi / 7)
        let q = p.add(a.mul(3.1 + phase * 5.4))
        let y = phase * (1 - phase) * (5 + (j % 4).to_double() * 2)
        m.box(
          q.up(y + 0.14),
          0.14,
          0.12,
          0.26,
          if j % 3 == 0 {
            Ready
          } else {
            Brass
          },
          f=a,
        )
      }
    }
    m.waymarks(p.sub(north.mul(7)), north.mul(-1), Mint)
    m.pipe_gate(halls[50], north.mul(-1), "BERTH", Mint)
  }
}

///|
fn Mesh::keeper(m : Mesh, g : Game, f : Enemy) -> Unit {
  let p = f.p
  let core = if f.flash > 0 {
    0xffe0a1
  } else if f.armored() {
    0xff833c
  } else {
    Mint
  }
  let spin = if g.settings.reduced {
    0.0
  } else {
    g.clock * (if f.armored() { 0.41 } else { 0.97 })
  }
  m.line(p, p.up(22), 2.26, Ink)
  m.line(p.up(0.82), p.up(5.84), 2.38, core)
  for j in 0..<12 {
    let y = 6.6 + j.to_double() * 1.23
    m.line(p.up(y), p.up(y + 0.76), 2.52, 0x755049)
    m.line(p.up(y + 0.15), p.up(y + 0.23), 2.56, core)
  }
  for j in 0..<16 {
    let a = dir(j.to_double() * Pi / 8 + spin)
    let b = p.add(a.mul(2.68))
    m.box(
      b.up(3.15),
      if f.armored() {
        0.46
      } else {
        0.18
      },
      2.28,
      0.17,
      Slate,
      f=a,
    )
    m.box(b.up(6.4), 0.44, 0.72, 1.02, Brass, f=a)
    if j % 2 == 0 {
      m.line(b.up(7.23), b.add(a.mul(2.38)).up(10.18), 0.34, Ink)
      m.line(
        b.add(a.mul(2.38)).up(10.18),
        b.add(a.mul(2.38)).up(10.66),
        0.48,
        Ready,
      )
    }
  }
  for y in [0.42, 4.9, 5.74, 10.49] {
    let r = if y > 7 { 5.14 } else { 3.08 }
    m.ring(p.up(y), r, 0.31, Brass)
    m.ring(p.up(y + 0.27), r, 0.11, core)
  }
  for i, hp in f.sides {
    if hp <= 0 {
      continue
    }
    let a = east.mul(if i == 0 { -1 } else { 1 })
    let q = p.add(a.mul(2.97))
    let color = if i == 0 { Rose } else { Ready }
    m.line(q, q.up(6.88), 1.28, 0x823d34)
    for j in 0..<5 {
      let y = j.to_double() * 1.26 + 0.37
      m.line(q.up(y), q.up(y + 0.65), 1.45, Ink)
      m.line(q.up(y + 0.11), q.up(y + 0.27), 1.5, color)
    }
    let roof = q.add(a.mul(4.03)).up(11)
    m.line(q.up(6.8), roof, 0.75, Brass)
    m.line(roof, roof.up(11), 0.74, Slate)
  }
  let front = f.center().add(f.facing.mul(3.25))
  m.line(front, front.add(f.facing.mul(0.61)), 0.86, Ink)
  m.line(
    front.add(f.facing.mul(0.6)),
    front.add(f.facing.mul(0.72)),
    0.61,
    if f.warn > 0 {
      Red
    } else {
      core
    },
  )
}

///|
fn Mesh::keeper_hud(m : Mesh, f : Enemy) -> Unit {
  m.panel(363, 56, 554, 40, Ink, alpha=0.94)
  m.text(382, 69, "KEEPER", 2.11, White)
  if f.armored() {
    for i, hp in f.sides {
      let x = 492.0 + 214 * (1 - i).to_double()
      m.panel(x, 71, 183, 9, Slate)
      if hp > 0 {
        m.panel(x, 71, 183 * hp / 6.75, 9, if i == 0 { Rose } else { Ready })
      }
    }
  } else {
    m.text(706, 69, "CORE EXPOSED", 2.11, Mint)
  }
  if f.warn > 0 || f.vent > 0.6 {
    let label = if f.vent > 0.6 {
      "VENT / BACK AWAY"
    } else {
      match f.cycle() {
        Seek => "TRACKING"
        Cross => "CROSSFIRE"
        Rain => "BARRAGE"
        Sweep => "HEAT SWEEP"
        Fan => "FAN"
      }
    }
    m.panel(512, 100, 256, 34, Ink, alpha=0.94)
    m.text(640, 110, label, 2.08, Ready, center=true)
  }
}
