///|
let shell_colors : ReadOnlyArray[Int32] = [0xffb953, 0x71d5ff, Rose]

///|
fn Mesh::berths(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let exit = roads[i + 23].axis
  let open = g.open(i + 23)
  m.pipe_gate(
    h,
    exit,
    if h.hive {
      "SERVICE"
    } else if hot_plate(i) {
      "WATCH"
    } else if i == 197 {
      "RELICS"
    } else if i == 198 {
      "SUPPLY"
    } else if i > 184 {
      "INDUCTION"
    } else if i > 172 {
      "ORGAN"
    } else {
      "COUPLING"
    },
    if open {
      Mint
    } else {
      Ready
    },
  )
  if open {
    m.waymarks(p.add(exit.mul(7.5)), exit, Mint)
  }
  if i == 197 {
    for sign in [-1.0, 1.0] {
      let f = east.mul(sign)
      for k in -3..<=3 {
        let q = p.add(f.mul(11)).add(north.mul(k.to_double() * 7.1))
        let lit = g.rec.won[198] || (g.room == 197 && g.p.z >= q.z)
        let c = if lit { Mint } else { Brass }
        m.box(q, 4.85, 0.17, 3.2, Slate)
        m.box(q.up(0.23), 4.25, 0.13, 2.83, Ink)
        m.carrier(q.up(0.39), lit, f.mul(-1))
        for s in [-1.0, 1.0] {
          let a = q.add(north.mul(s * 2.4))
          m.box(a.up(0.97), 2.7, 0.53, 0.27, Brass)
          m.line(a.up(1.42), a.up(7.87), 0.18, Slate)
          m.line(a.up(6.54), a.up(6.8), 0.32, c)
          m.line(a.up(7.87), a.add(f.mul(17)).up(7.87), 0.52, Slate)
        }
        m.line(q.up(2.23), q.up(5.44), 0.78, Brass)
        m.line(q.up(4.65), q.up(4.96), 0.83, c)
        m.line(q.up(5.44), q.add(f.mul(17)).up(5.44), 0.78, Brass)
        m.box(q.sub(f.mul(4.63)).up(0.24), 0.14, 0.14, 2.98, c)
      }
    }
  }
  if induction(i) is Some(line) {
    m.induction_bay(g, line)
  }
  if song_in(i) is Some(piece) {
    m.pipe_organ(g, piece)
  }
  guard garage_in(i) is Some(b) else { return }
  let won = g.rec.won[i]
  let f = roads[i + 22].axis
  let color = if won { Mint } else { Rose }
  m.tube(p, 6.3, 0.08, Ink)
  m.ring(p.up(0.18), 5.85, 0.21, color)
  m.ring(p.up(0.15), 4.82, 0.12, Brass)
  for side in [-1.0, 1.0] {
    let a = f.right().mul(side)
    for delta in [-1.0, 1.0] {
      let q = p.add(a.mul(17)).add(f.mul(delta * 16))
      m.box(q, 4.91, 0.18, 6.53, Slate, f~)
      m.box(q.up(0.11), 3.21, 0.18, 5.37, Ink, f~)
      for s in [-1.0, 1.0] {
        let rail = q.add(a.mul(3.61 * s))
        m.box(rail.up(0.74), 0.25, 0.46, 5.43, Brass, f~)
        for j in [-1.0, 1.0] {
          let leg = rail.add(f.mul(j * 4.4))
          m.box(leg.up(3.3), 0.34, 3.3, 0.42, Slate, f~)
          m.box(leg.up(5.86), 0.38, 0.24, 0.46, color, f~)
          m.box(leg.up(6.73), 0.3, 0.42, 4.91, Ink, f~)
        }
      }
      let berth = side < 0 || (delta < 0 && b.gears.length() == 3)
      if berth {
        m.carrier(q.up(0.28), won, a.mul(-1))
        m.tube(q.up(2.26), 1.32, 0.25, Brass)
        m.tube(q.up(2.54), 0.91, 0.17, Ink)
        m.line(q.up(2.78), q.up(6.91), 0.42, 0xb27b55)
        m.line(q.up(6.91), q.add(a.mul(10)).up(6.91), 0.45, Brass)
      }
      for j in -2..<=2 {
        m.box(
          q.add(f.mul(5.84)).add(a.mul(j.to_double() * 1.35)).up(0.29),
          0.41,
          0.11,
          0.24,
          color,
          f~,
        )
      }
    }
  }
}

///|
fn Mesh::carriage_floor(m : Mesh, g : Game, t : Convoy) -> Unit {
  let b = t.b
  let center = halls[b.room].p
  let f = roads[b.room + 22].axis
  let right = f.right()
  let count = b.gears.length()
  let width = if count == 3 { 17.4 } else { 23.2 }
  let span = if count == 3 { 19.1 } else { 27.2 }
  let u = width / b.n.to_double()
  let state = t.history.last().unwrap()
  let mut factor = 1
  m.box(center.up(-2.32), 42, 0.53, 31, 0x101722, f~)
  for k in -11..<=11 {
    let rail = center.add(right.mul(k.to_double() * 3))
    m.box(rail.up(-1.8), 0.37, 0.35, 22, 0x4a4241, f~)
  }
  for sign in [-1.0, 1.0] {
    let q = center.add(f.mul(sign * (width / 2 + 1.41)))
    m.line(q.sub(right.mul(32)), q.add(right.mul(32)), 0.43, 0x9e5137)
    for i in -6..<=6 {
      let j = q.add(right.mul(i.to_double() * 4.66))
      m.line(j.sub(right.mul(0.3)), j.add(right.mul(0.3)), 0.58, Brass)
      m.line(j.sub(right.mul(0.12)), j.add(right.mul(0.12)), 0.59, Ink)
    }
  }
  for i, gear in b.gears {
    let p = center.add(
      right.mul((i.to_double() - (count - 1).to_double() / 2) * span),
    )
    let c = shell_colors[i]
    let goal = b.target / factor % (b.n * b.n)
    let pos = state / factor % (b.n * b.n)
    let past = t.prev / factor % (b.n * b.n)
    factor *= b.n * b.n
    let docked = pos == goal && t.motion == 1
    m.box(p.up(-0.27), width / 2 + 0.52, 0.37, width / 2 + 0.52, Ink, f~)
    for k in 0..<4 {
      let a = cardinal(k)
      m.box(
        p.add(a.mul(width / 2 + 0.31)).up(0.24),
        width / 2 + 0.42,
        0.16,
        0.144,
        if docked {
          Mint
        } else {
          Brass
        },
        f=a,
      )
    }
    fn point(j : Int32) -> V {
      p
      .add(right.mul((j % b.n).to_double() * u + u / 2 - width / 2))
      .add(f.mul(width / 2 - u / 2 - (j / b.n).to_double() * u))
    }
    for j, wall in b.walls[i] {
      let q = point(j)
      if wall {
        m.box(q.up(0.55), u * 0.468, 0.48, u * 0.468, 0x382c2b, f~)
        m.box(q.up(1.07), u * 0.38, 0.05, u * 0.38, 0x854d40, f~)
        for s in [-1.0, 1.0] {
          let d = f.add(right.mul(s)).mul(u * 0.28)
          m.line(q.sub(d).up(1.13), q.add(d).up(1.13), 0.094, 0xd08b5d)
        }
      } else {
        m.box(
          q.up(0.16),
          u / 2 - 0.07,
          0.084,
          u / 2 - 0.07,
          if (j / b.n + j % b.n) % 2 == 0 {
            0x405567
          } else {
            0x344654
          },
          f~,
        )
        m.tube(q.up(0.25), 0.126, 0.03, 0x739494)
      }
    }
    let spot = point(goal)
    let lamp = if docked { Mint } else { c }
    m.tube(spot.up(0.25), u * 0.49, 0.064, Ink)
    m.ring(spot.up(0.39), u * 0.387, 0.129, lamp)
    let pulse = if g.settings.reduced {
      0.0
    } else {
      u * 0.028 * @math.sin(g.clock * 4)
    }
    for k in 0..<4 {
      let a = cardinal(k)
      m.box(
        spot.add(a.mul(u * 0.46 + pulse)).up(0.53),
        u * 0.18,
        0.16,
        0.12,
        lamp,
        f=a,
      )
    }
    let s = t.motion
    let q = arc(point(past), point(pos), s * s * (3 - 2 * s), 0)
    let axis = dir(f.yaw() - gear.to_double() * Pi / 2)
    m.box(q.up(0.67), u * 0.26, 0.35, u * 0.32, c, f=axis)
    for sign in [-1.0, 1.0] {
      let track = q.add(axis.right().mul(sign * u * 0.295))
      m.box(track.up(0.62), u * 0.076, 0.29, u * 0.35, Ink, f=axis)
      for j in -2..<=2 {
        m.box(
          track.add(axis.mul(u * j.to_double() * 0.13)).up(0.91),
          u * 0.069,
          0.026,
          0.052,
          0x90969a,
          f=axis,
        )
      }
    }
    m.tube(q.up(1.07), u * 0.196, 0.12, Ink)
    m.tube(q.up(1.24), u * 0.11, 0.09, if docked { Mint } else { White })
    m.box(
      q.add(axis.mul(u * 0.27)).up(1.06),
      u * 0.14,
      0.06,
      0.083,
      White,
      f=axis,
    )
  }
}

///|
fn Mesh::carriage_hud(m : Mesh, g : Game, t : Convoy) -> Unit {
  let b = t.b
  let wide = b.gears.length() == 2
  m.panel(0, 0, 1280, 72, Ink, alpha=0.95)
  m.engrave(53, 24, "LINKED DRIVES", 16, Brass)
  m.text(
    648,
    28,
    if t.finish > 0 {
      "ALL CHASSIS DOCKED"
    } else {
      "PARK ALL CHASSIS TOGETHER"
    },
    2.38,
    White,
    center=true,
  )
  m.text(
    1035,
    28,
    "MOVES  " + (t.history.length() - 1).to_string(),
    2.22,
    White,
  )
  let mut factor = 1
  let state = t.history.last().unwrap()
  for i, gear in b.gears {
    let goal = b.target / factor % (b.n * b.n)
    let pos = state / factor % (b.n * b.n)
    factor *= b.n * b.n
    let parked = goal == pos && t.motion == 1
    let c = if parked { Mint } else { shell_colors[i] }
    let x = 640.0 +
      (i.to_double() - (b.gears.length() - 1).to_double() / 2) *
      (if wide { 548 } else { 386 })
    let y = if wide { 90.0 } else { 133.0 }
    m.panel(x - 166, y - 17, 332, 35, Ink)
    m.text(
      x - 152,
      y - 7,
      if parked {
        "DOCKED"
      } else {
        "UNIT " + (i + 1).to_string()
      },
      2,
      c,
    )
    for k in 0..<4 {
      let x0 = x - 30 + k.to_double() * 53
      m.key_hint(x0 - 9, y, g.settings.keys[k])
      let a = dir((k + gear).to_double() * Pi / 2)
      let v0 = v(-a.x, -a.z, 0)
      let q = v(x0 + 11, y, 0)
      let end = q.add(v0.mul(7))
      m.stroke(q.sub(v0.mul(6)), end, 2.4, c)
      for sign in [-1.0, 1.0] {
        m.stroke(
          end,
          end.sub(v0.mul(5)).add(v(-v0.y, v0.x, 0).mul(sign * 5)),
          2.3,
          c,
        )
      }
    }
  }
  m.panel(0, 628, 1280, 92, Ink, alpha=0.96)
  m.text(
    45,
    663,
    if t.alarm > 0 {
      "BLOCKED"
    } else {
      "WALLS STOP ONE UNIT"
    },
    2.0,
    if t.alarm > 0 {
      Red
    } else {
      White
    },
  )
  for j, (k, label) in [(4, "UNDO"), (5, "EXIT / RESET"), (10, "GUIDE")] {
    let x = 361.0 + j.to_double() * 187
    m.key_hint(x, 671, g.settings.keys[k])
    m.text(x + 39, 663, label, 2.0, White)
  }
  if t.hints is Some(hints) && t.finish == 0 {
    if hints.is_empty() {
      m.text(911, 663, "REWIND ONE STEP", 2, Ready)
    } else {
      m.text(892, 663, "NEXT", 2, Brass)
      for j in 0..<hints.length().min(6) {
        let x = 972.0 + j.to_double() * 46
        m.panel(x - 17, 655, 34, 32, if j == 0 { 0x926036 } else { Slate })
        m.key_hint(x, 671, g.settings.keys[hints[hints.length() - 1 - j]])
      }
    }
  }
}
