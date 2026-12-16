///|
fn Mesh::chart_hud(m : Mesh, g : Game, c : Chart) -> Unit {
  let plate = c.plate
  let n = plate.n
  let w = (508.0 / n.to_double()).min(82)
  let span = w * n.to_double()
  let x0 = 716.0 - span / 2
  let y0 = 413.0 - span / 2
  let done = c.finish > 0
  m.panel(0, 0, 1280, 720, 0x071126, alpha=0.89)
  m.panel(31, 43, 284, 630, 0x172737)
  m.panel(31, 43, 92, 5, Brass)
  m.engrave(52, 74, "STAR ARCHIVE", 16, White)
  m.text(
    54,
    124,
    "PLATE   /   " + n.to_string() + " X " + n.to_string(),
    2,
    Rose,
  )
  m.text(54, 180, "NUMBERS SHOW", 2.3, White)
  m.text(54, 207, "GROUPS OF LIGHTS", 2.3, White)
  m.text(54, 252, "LEAVE A GAP", 2.3, White)
  m.text(54, 279, "BETWEEN GROUPS", 2.3, White)
  m.text(54, 334, "2  1", 2.5, Brass)
  for i in 0..<5 {
    m.panel(
      145 + i.to_double() * 28,
      330,
      24,
      24,
      if i is (0 | 1 | 3) {
        Rose
      } else {
        Slate
      },
    )
  }
  for j, k in [0, 1, 2, 3] {
    m.key_hint(66 + j.to_double() * 36, 408, g.settings.keys[k])
  }
  m.text(201, 401, "MOVE", 2, White)
  for
    j, (k, label) in [
      (12, "PAINT"),
      (13, "MARK EMPTY"),
      (10, "CHECK"),
      (5, "RESET / EXIT"),
    ] {
    let y = 458.0 + j.to_double() * 54
    m.key_hint(70, y, g.settings.keys[k])
    m.text(113, y - 7, label, 2, if k == 12 { Rose } else { White })
  }
  let row = c.index() / n
  let col = c.index() % n
  m.panel(x0 - 3, y0 - 3, span + 6, span + 6, Ink)
  let mut complete = 0
  for j, hint in plate.clues {
    let met = chart_runs(c.cells, n, j) == hint
    if met {
      complete += 1
    }
    let tint = if met {
      Mint
    } else if j == row || j == n + col {
      Brass
    } else {
      White
    }
    let pos = ((j % n).to_double() + 0.5) * w
    for k, num in hint {
      let dist = (hint.length() - k).to_double()
      let x = if j < n { x0 - dist * 38 + 5 } else { x0 + pos }
      let y = if j < n { y0 + pos } else { y0 - dist * 29 + 2 }
      m.text(x, y - 9, num.to_string(), 2.67, tint, center=true)
    }
  }
  for i, cell in c.cells {
    let a = i % n
    let b = i / n
    let x = x0 + w * a.to_double()
    let y = y0 + w * b.to_double()
    let active = !done && i == c.index()
    let invalid = c.check > 0 &&
      cell != 0 &&
      (cell == 1) != (plate.image[i] == 1)
    let base = if cell == 1 {
      if done {
        Mint
      } else {
        Rose
      }
    } else if !done && (a == col || b == row) {
      0x465970
    } else {
      0x23334b
    }
    if active {
      m.panel(x, y, w, w, Ready)
    }
    let gap = if active { 5.0 } else { 1.7 }
    m.panel(
      x + gap,
      y + gap,
      w - gap * 2,
      w - gap * 2,
      if invalid {
        Red
      } else {
        base
      },
    )
    if cell < 0 && !done {
      for s in [-1.0, 1.0] {
        m.stroke(
          v(x + w * 0.5 - w * 0.2 * s, y + w * 0.3, 0),
          v(x + w * 0.5 + w * 0.2 * s, y + w * 0.7, 0),
          3,
          White,
        )
      }
    }
  }
  for i in 1..<n {
    if i % 5 == 0 {
      let p = w * i.to_double()
      m.panel(x0 + p - 1, y0, 2, span, 0x8094aa)
      m.panel(x0, y0 + p - 1, span, 2, 0x8094aa)
    }
  }
  m.text(1126, 242, "LINES", 2.5, White, center=true)
  m.text(
    1126,
    294,
    complete.to_string() + " / " + (2 * n).to_string(),
    3,
    Mint,
    center=true,
  )
  m.panel(1048, 349, 156, 6, Slate)
  m.panel(1048, 349, 156 * complete.to_double() / (2 * n).to_double(), 6, Mint)
  if done {
    m.text(1126, 423, plate.title, 2.6, Mint, center=true)
  } else if c.check > 0 {
    m.text(1126, 423, "ERRORS IN RED", 2.2, Red, center=true)
  } else if c.tool >= 0 && g.held[c.tool] {
    m.text(
      1126,
      423,
      match c.ink {
        1 => "PAINT"
        -1 => "MARK"
        _ => "ERASE"
      },
      2.6,
      Ready,
      center=true,
    )
  } else {
    m.text(1126, 423, "HOLD TO DRAG", 2, Brass, center=true)
    m.text(1126, 474, "START ON THE", 2, White, center=true)
    m.text(1126, 497, "SAME COLOR", 2, White, center=true)
    m.text(1126, 520, "TO ERASE", 2, White, center=true)
  }
}

///|
fn Mesh::dish(m : Mesh, g : Game, p : V) -> Unit {
  let t = g.signal
  let live = g.rec.switches[6]
  let u = if live { 1.0 } else { (t / 2.1).min(1) }
  let tilt = 0.25 + u * u * (3 - 2 * u) * 0.83
  let f = v(0, @math.sin(tilt), -@math.cos(tilt))
  let y = v(0, @math.cos(tilt), @math.sin(tilt))
  let base = p.add(north.mul(17))
  let c = base.up(12)
  let signal = if live { Mint } else { Rose }
  m.tube(base.up(0.8), 5, 0.8, Ink)
  m.tube(base.up(3.2), 3.4, 1.76, 0xd2ced4)
  for h in [1.72, 4.51] {
    m.tube(base.up(h), 3.6, 0.22, Ink)
    m.ring(base.up(h + 0.23), 3.41, 0.071, Brass)
  }
  for i in 0..<24 {
    let a = dir(i.to_double() * Pi / 12)
    m.box(
      base.up(3.17).add(a.mul(3.4)),
      0.11,
      0.95,
      0.065,
      if i % 4 == 0 {
        signal
      } else {
        Slate
      },
      f=a,
    )
  }
  for s in [-1.0, 1.0] {
    let a = east.mul(3.65 * s)
    m.line(base.up(2).add(a), c.add(a).sub(f.mul(2)), 0.79, Slate)
    let joint = c.add(a).sub(f.mul(2))
    m.line(c.sub(f.mul(2)), joint, 0.74, Brass)
    m.line(joint, joint.add(a.mul(0.12)), 1.14, Slate)
    m.line(joint, joint.add(a.mul(0.16)), 0.82, Brass)
    m.line(joint, joint.add(a.mul(0.2)), 0.54, Ink)
  }
  m.line(c.sub(f.mul(3)), c, 2, Ink)
  let tip = c.add(f.mul(5.16))
  for j in 0..<24 {
    let angle = j.to_double() * Pi / 12
    let r = east.mul(@math.sin(angle)).add(y.mul(@math.cos(angle)))
    let tangent = r.cross(f)
    m.instance(
      DishPanel,
      c,
      tangent,
      f,
      r,
      if j % 3 == 0 {
        0x97a8be
      } else {
        0xe7e4de
      },
    )
    let rim = c.add(r.mul(8)).add(f.mul(2.69))
    if j % 6 == 0 {
      m.line(rim, tip, 0.079, Brass)
    }
    m.line(
      rim.sub(tangent.mul(1.06)),
      rim.add(tangent.mul(1.06)),
      0.16,
      if j % 3 == 0 {
        signal
      } else {
        Ink
      },
    )
  }
  m.line(tip.sub(f.mul(0.61)), tip, 0.67, Ink)
  m.line(tip, tip.add(f.mul(0.32)), 0.48, signal)
  if t >= 2.3 && t < 4.1 {
    let dist = (t - 2.3) * 35
    if t < 3.1 {
      m.line(tip, tip.add(f.mul(dist)), 0.17, 0xfff3a1)
    }
    for j in 0..<4 {
      let z = dist - j.to_double() * 4.2
      if z > 0 {
        let r = 1.6 + z * 0.32
        m.instance(
          BandMesh,
          tip.add(f.mul(z)),
          east.mul(r),
          f.mul(0.12),
          y.mul(r),
          Mint,
        )
      }
    }
  }
}

///|
fn Mesh::archive_room(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if i == 38 {
    let shaft = p.add(v(-11, 0, 11))
    let travel = (p.y - g.lift_y(46)) / 32
    let arriving = g.lifts[46] > 6.0 + 32.0 / 11
    let status = if travel == 0 {
      Mint
    } else if arriving {
      Ready
    } else {
      Rose
    }
    for offset in [-4.7, 4.7] {
      let post = shaft.add(v(offset, 0, 5.27))
      m.box(post.up(4.24), 0.36, 4.24, 0.45, Ink)
      for j in 0..<9 {
        let height = 7.32 - j.to_double() * 0.73
        let lit = (travel * 8).round().to_int() == j
        m.box(
          post.up(height),
          0.46,
          0.19,
          0.53,
          if lit {
            status
          } else {
            Slate
          },
        )
      }
    }
    for s in [-1.0, 1.0] {
      m.box(shaft.add(v(5.02 * s, 0.093, 0)), 0.079, 0.065, 5.02, status)
      m.box(shaft.add(v(0, 0.093, 5.02 * s)), 5.02, 0.065, 0.079, status)
    }
    m.gantry_sign(
      shaft.up(8.61),
      if m.eye.x < shaft.x {
        east
      } else {
        east.mul(-1)
      },
      "DOWN",
      Mint,
    )
    m.waymarks(p.add(v(-5, 0, 5)), shaft.sub(p).flat().unit(), Mint)
    m.gantry_sign(p.add(north.mul(17)).up(8), north, "STAR TOWER", Blue)
    m.waymarks(p.add(north.mul(10)), north, Blue)
    if g.rec.switches[6] {
      m.gantry_sign(p.add(east.mul(17)).up(8), east, "IRIS", Mint)
    }
    return
  }
  if i == 58 {
    m.gantry_sign(p.sub(east.mul(17)).up(8), east.mul(-1), "DESCENT", Mint)
    m.waymarks(p.sub(east.mul(10)), east.mul(-1), Mint)
    return
  }
  if i == 134 {
    m.dish(g, p)
  }
  let j = i + 21
  let a = roads[j].axis
  let next = p.add(a.mul(h.radius - 1.4))
  let name = match i {
    127 | 131 => "PATROL"
    129 => "ARCHIVE"
    133 => "DISH"
    134 => "IRIS"
    _ => "ASCENT"
  }
  let open = g.open(j)
  m.gantry_sign(next.up(8), a, name, if open { Mint } else { Rose })
  if open {
    m.waymarks(next.sub(a.mul(4)), a, Mint)
  }
  guard chart_in(i) is Some(b) else { return }
  let f = roads[j - 1].axis
  let color = if open { Mint } else { Rose }
  m.tube(p.up(0.046), 5.4, 0.031, Ink)
  m.ring(p.up(0.12), 5.3, 0.12, color)
  m.ring(p.up(0.12), 4.68, 0.051, Brass)
  let board = p.add(f.mul(13)).up(12.5)
  m.box(board, 6.2, 6.2, 0.47, Ink, f~)
  for sign in [-1.0, 1.0] {
    let foot = board.add(f.right().mul(6.29 * sign))
    m.box(foot.up(-3.26), 0.2, 9.42, 0.32, Brass, f~)
    m.box(foot.up(-1.88), 0.22, 2.4, 0.41, color, f~)
  }
  let cell = 11.0 / b.n.to_double()
  let corner = board.sub(f.mul(0.51)).sub(f.right().mul(5.5)).up(5.5)
  for k, bit in b.image {
    let u = ((k % b.n).to_double() + 0.5) * cell
    let t = ((k / b.n).to_double() + 0.5) * cell
    let q = corner.add(f.right().mul(u)).up(-t)
    m.box(
      q,
      cell * 0.41,
      cell * 0.41,
      0.088,
      if open && bit == 1 {
        Mint
      } else if !open && (k / b.n == b.n / 2 || k % b.n == b.n / 2) {
        Rose
      } else {
        Slate
      },
      f~,
    )
  }
}

///|
fn Mesh::archive_hint(m : Mesh, g : Game) -> Unit {
  let near = g.p.near(halls[g.room].p, 6)
  m.panel(390, 42, 500, 66, Ink, alpha=0.91)
  if g.room == 134 {
    m.key_hint(431, 75, g.settings.keys[6])
    m.engrave(478, 67, "HIT THE GOLD SWITCH", 14, Brass)
  } else if near {
    m.key_hint(431, 75, g.settings.keys[5])
    m.engrave(478, 67, "DEVELOP THE PLATE", 14, Rose)
  } else {
    m.engrave(469, 67, "ENTER THE PINK RING", 14, White)
  }
}
