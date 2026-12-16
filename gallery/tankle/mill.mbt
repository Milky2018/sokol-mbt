///|
fn Mesh::seal(m : Mesh, p : V, f : V, c : Int32) -> Unit {
  let out = f.mul(-1)
  let cap = p.add(out.mul(0.24))
  m.line(p, cap, 1.72, Ink)
  m.line(cap, cap.add(out.mul(0.05)), 1.51, 0xa55b32)
  m.line(cap, cap.add(out.mul(0.08)), 1.28, 0x192a31)
  let a = cap.add(out.mul(0.13))
  m.line(a.sub(f.right().mul(1.26)), a, 0.18, c)
  m.line(a, a.up(1.26), 0.18, c)
  m.line(a, a.add(out.mul(0.14)), 0.36, c)
}

///|
fn Mesh::waymarks(m : Mesh, p : V, dir : V, c : Int32) -> Unit {
  for j in -1..<=1 {
    let a = p.up(0.115).add(dir.mul(j.to_double() * 1.57))
    for s in [-1.0, 1.0] {
      m.line(a.add(dir.right().mul(1.38 * s)), a.add(dir.mul(0.87)), 0.091, c)
    }
  }
}

///|
fn Mesh::mill_entry(m : Mesh, g : Game, p : V) -> Unit {
  let on = g.rec.won[69] || g.rec.power[2] > 0
  let a = if on { east } else { north.mul(-1) }
  let q = p.add(a.mul(10))
  m.waymarks(p.add(a.mul(2)), a, if on { Mint } else { Ready })
  m.waymarks(q, a, if on { Mint } else { Ready })
  let elbow = p.add(v(3, 0.095, -3))
  let c = if on { Mint } else { 0xf6ab56 }
  m.line(elbow, p.add(v(3, 0.095, -18)), 0.093, c)
  m.line(elbow, p.add(v(18, 0.095, -3)), 0.093, c)
  for s in [-1.0, 1.0] {
    let end = p.add(v(s * 5.4, 0, -16))
    m.tube(end.up(1.1), 0.31, 1.1, Slate)
    m.tube(end.up(2.4), 0.22, 0.37, c)
  }
}

///|
fn Mesh::ingot(m : Mesh, b : Block) -> Unit {
  let p = b.p
  let dir = b.rail_direction()
  m.box(p.up(-0.91), 1.86, 0.4, 1.86, Ink)
  m.box(p.up(-0.46), 1.82, 0.09, 1.82, Brass)
  m.shell(p.up(0.32), 1.55, 0.9, 1.52, 0xbd4a23, dir)
  for s in [-1.0, 1.0] {
    let rim = p.add(dir.right().mul(1.12 * s))
    m.box(rim, 0.13, 1.28, 1.64, 0x5b4636, f=dir)
    m.box(rim.up(1.29), 0.091, 0.06, 1.62, 0xff833c, f=dir)
    m.line(
      p.add(dir.right().mul(0.85 * s)).up(1.28),
      p.add(dir).up(1.28),
      0.12,
      Ready,
    )
  }
  let plate = p.sub(dir.mul(1.74))
  m.box(plate, 1.34, 0.72, 0.11, Ink, f=dir)
  for j in -1..<=1 {
    let a = plate.add(dir.right().mul(j.to_double() * 0.8)).sub(dir.mul(0.14))
    m.line(a.up(-0.35), a.up(0.35), 0.1, Ready)
  }
  m.waymarks(p.up(-1.29).sub(dir.mul(5)), dir, Ready)
}

///|
fn Mesh::rail_yard(m : Mesh, g : Game, p : V) -> Unit {
  for j in 1..<rail_path.length() {
    let a = p.add(rail_path[j - 1])
    let b = p.add(rail_path[j])
    let d = b.sub(a)
    let f = d.unit()
    let mid = a.add(d.mul(0.5))
    m.box(mid.up(0.058), 1.73, 0.044, d.len() / 2, Ink, f~)
    for sign in [-1.0, 1.0] {
      let off = f.right().mul(sign * 1.28).up(0.137)
      m.line(a.add(off), b.add(off), 0.097, 0x92714d)
    }
    m.waymarks(mid.up(0.125), f, if g.rec.won[66] { Mint } else { Brass })
    m.tube(b.up(0.11), 2.1, 0.091, Slate)
    m.ring(b.up(0.24), 1.71, 0.13, Brass)
  }
  m.ring(p.up(0.28), 2.38, 0.19, if g.rec.won[66] { Mint } else { Ready })
  if g.rec.won[66] {
    m.waymarks(p.add(north.mul(16)), north, Mint)
  }
}

///|
fn Mesh::channels(m : Mesh, g : Game, line : Casting) -> Unit {
  let tiles = g.rec.valves.unwrap()
  let (lit, on) = line.flow(tiles)
  let focus = g.near_valve(line)
  for j in 0..<line.cells.length() {
    let p = line.point(j)
    let c = if on && lit[j] >= 0 {
      Mint
    } else if lit[j] >= 0 {
      0xff833c
    } else {
      0x92a7b0
    }
    let u = if g.spinning == line.first + j {
      (1.0 - (g.clock - g.last_turn) / 0.18).max(0)
    } else {
      0.0
    }
    let angle = -Pi * 0.5 * u * u
    let mask = tiles[line.first + j]
    m.tube(p.up(0.067), 4.62, 0.055, 0x223339)
    m.ring(
      p.up(0.15),
      4.19,
      0.23,
      if on {
        Mint
      } else if focus == j {
        Ready
      } else {
        0xa47644
      },
    )
    for i in 0..<12 {
      let a = dir(i.to_double() * Pi / 6 + angle)
      m.tube(p.add(a.mul(3.98)).up(0.16), 0.11, 0.042, 0xb9a275)
    }
    for port in 0..<4 {
      if (mask & (1 << port)) == 0 {
        continue
      }
      let axis = dir(port.to_double() * Pi / 2 + angle)
      let q = p.add(axis.mul(2.41))
      m.box(q.up(0.152), 0.88, 0.064, 2.42, Ink, f=axis)
      m.box(q.up(0.228), 0.53, 0.039, 2.42, c, f=axis)
      if lit[j] >= 0 {
        let t = g.time * 1.32
        let distance = if lit[j] == port {
          1.0 - (t - t.floor())
        } else {
          t - t.floor()
        }
        m.box(
          p.add(axis.mul(4.78 * distance)).up(0.28),
          0.41,
          0.017,
          0.12,
          0xffdf9b,
          f=axis,
        )
      }
    }
    m.tube(p.up(0.21), 1.32, 0.09, Slate)
    m.ring(p.up(0.32), 0.91, 0.17, c)
    m.tube(p.up(0.34), 0.52, 0.052, Brass)
  }
  for inlet in [true, false] {
    let p = line.point(if inlet { 0 } else { line.cells.length() - 1 })
    let f = cardinal(if inlet { line.inlet } else { line.outlet })
    let a = p.add(f.mul(5)).up(0.126)
    let b = halls[line.room].p.add(f.mul(halls[line.room].radius)).up(0.126)
    let c = if on { Mint } else if inlet { 0xff833c } else { 0x8b979e }
    m.stripe(a, b, f.right(), 0.86, Ink)
    m.stripe(a.up(0.021), b.up(0.021), f.right(), 0.49, c)
    m.waymarks(b.sub(f.mul(3)).up(0.096), if inlet { f.mul(-1) } else { f }, c)
  }
}

///|
fn Mesh::mill(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let running = if i == 61 { g.rec.won[69] } else { g.rec.won[i] }
  let hot = if running { Mint } else { 0xff833c }
  let r = h.radius - 1.4
  for j in 0..<4 {
    let f = cardinal(j)
    let side = f.right()
    let wall = p.add(f.mul(r))
    let cover = m.wall_coverage(wall, f, r)
    if cover <= 0 {
      continue
    }
    let m = m.fade(cover)
    let mut door = -1
    for index, e in roads {
      if (e.a == i || e.b == i) && halls[e.other(i)].p.sub(p).dot(f) > 60 {
        door = index
        break
      }
    }
    for sign in [-1.0, 1.0] {
      let edge = wall.add(side.mul(sign * (r + 6) / 2))
      let w = (r - 6) / 2
      m.box(edge.up(5.6), w, 5.56, 0.41, 0x203642, f~)
      for k in 0..<5 {
        let q = edge
          .add(side.mul(w * (k.to_double() - 2) * 0.38))
          .sub(f.mul(0.36))
        m.tube(
          q.up(5.62),
          0.61,
          5.51,
          if k % 2 == 0 {
            0x773e31
          } else {
            0x435357
          },
        )
        for y in [1.62, 7.94] {
          m.tube(q.up(y), 0.71, 0.16, 0xb37a4a)
        }
        if k % 2 == 1 {
          m.box(q.up(4.69).sub(f.mul(0.66)), 0.09, 1.93, 0.055, hot, f~)
        }
      }
      let a = edge.up(8.99).sub(f.mul(0.91))
      m.box(a, w, 0.36, 1.03, Slate, f~)
      m.box(a.sub(f.mul(1.06)), w * 0.84, 0.08, 0.083, 0xffdf9b, f~)
      for k in -2..<=2 {
        let q = a.add(side.mul(w * 0.45 * k.to_double())).sub(f)
        m.line(q, q.up(1.44), 0.072, Ink)
      }
      m.line(
        a.sub(f).up(1.44).sub(side.mul(w)),
        a.sub(f).up(1.44).add(side.mul(w)),
        0.084,
        Brass,
      )
    }
    if door < 0 {
      m.box(wall.up(5.52), 6.32, 5.54, 0.57, 0x43352f, f~)
      if (j + i) % 2 == 0 {
        m.flywheel(wall.up(5.61).sub(f.mul(0.69)), f.mul(-1), g.clock * 0.39)
      } else {
        m.impeller(
          wall.up(5.61).sub(f.mul(0.63)),
          f.mul(-1),
          3.81,
          -g.clock * 0.84,
        )
      }
    } else {
      m.box(wall.up(9.42), 6.32, 1.52, 0.59, Ink, f~)
      for s in [-1.0, 1.0] {
        m.box(
          wall.add(side.mul(s * 4.26)).up(9.23).sub(f.mul(0.61)),
          1.23,
          0.107,
          0.09,
          hot,
          f~,
        )
      }
      if roads[door].gate == Channel {
        m.seal(
          wall.up(9.41).sub(f.mul(0.63)),
          f,
          if g.open(door) {
            Mint
          } else {
            Ready
          },
        )
      }
    }
  }
  for line in castings {
    if i == line.room {
      m.channels(g, line)
    }
  }
  match i {
    61 => {
      m.ladle(p, g.clock, running)
      let f = if running {
        north
      } else if g.open(77) {
        east
      } else {
        north.mul(-1)
      }
      for n in [-11.0, 0.0, 11.0] {
        m.waymarks(p.add(f.mul(n)), f, if g.rec.won[69] { Mint } else { Ready })
      }
    }
    62 =>
      if g.rec.won[69] {
        m.waymarks(p.add(v(-17, 0, 0)), east.mul(-1), Ready)
        m.waymarks(p.add(v(-8, 0, 9)), east.mul(-1), Ready)
      }
    66 => m.rail_yard(g, p)
    63 => {
      m.waymarks(p.add(v(-15, 0, 0)), east, Ready)
      m.waymarks(p.add(v(1, 0, 2)), north, Ready)
      m.waymarks(p.add(v(1, 0, 17)), north, Mint)
    }
    68 => m.slag_floor(p, g.time)
    _ => ()
  }
}

///|
fn Mesh::mill_hud(m : Mesh, g : Game) -> Unit {
  if g.room == 66 && !g.rec.won[66] {
    for b in g.blocks {
      if b.mat != Ingot || b.hp <= 0 {
        continue
      }
      let d = b.p.sub(g.p)
      let a = b.rail_direction()
      let aligned = d.dot(a) > 3 && d.dot(a.right()).abs() < 2.9
      let n = if aligned { a } else { d.sub(a.mul(5)).flat().unit() }
      let f = dir(g.yaw)
      let rel = v(n.dot(f.right()), -n.dot(f), 0)
      let p = v(719, 93, 0)
      m.panel(525, 64, 230, 52, Ink, alpha=0.9)
      m.engrave(544, 84, if aligned { "PUSH" } else { "LINE UP" }, 12, Brass)
      m.stroke(p.sub(rel.mul(5)), p.add(rel.mul(19)), 2, Ready)
      for s in [-1.0, 1.0] {
        m.stroke(
          p.add(v(-s * rel.y * 9, s * rel.x * 9, 0)).add(rel.mul(9)),
          p.add(rel.mul(19)),
          2,
          Ready,
        )
      }
    }
  }
  for line in castings {
    if line.room != g.room || g.rec.won[g.room] {
      continue
    }
    let a = g.rec.valves.unwrap()
    let focus = g.near_valve(line)
    let (lit, _) = line.flow(a)
    let center = halls[g.room].p
    if !g.p.near(center, 26) {
      continue
    }
    let origin = v(142, 153, 0)
    let facing = dir(g.yaw)
    fn loc(p : V) -> V {
      let d = p.sub(center)
      origin.add(v(d.dot(facing.right()) * 4.28, -d.dot(facing) * 4.28, 0))
    }
    m.panel(26, 24, 232, 266, Ink, alpha=0.91)
    m.panel(26, 24, 45, 3, Brass)
    m.engrave(43, 40, "CASTING LINE", 11, White)
    for inlet in [true, false] {
      let index = if inlet { 0 } else { line.cells.length() - 1 }
      let f = cardinal(if inlet { line.inlet } else { line.outlet })
      let p = line.point(index)
      let q = loc(p.add(f.mul(8.8)))
      let c = if inlet { 0xff833c } else { Mint }
      m.stroke(loc(p.add(f.mul(5))), q, 3, c)
      m.circle(q.x, q.y, 5, 1, c)
    }
    for i in 0..<line.cells.length() {
      let center = line.point(i)
      let p = loc(center)
      let color = if lit[i] >= 0 { 0xff833c } else { 0x90a3ae }
      m.circle(p.x, p.y, 17, 1, if i == focus { Ready } else { 0x435463 })
      for k in 0..<4 {
        if (a[line.first + i] & (1 << k)) != 0 {
          m.stroke(p, loc(center.add(cardinal(k).mul(4.84))), 3.15, color)
        }
      }
      m.circle(p.x, p.y, 4.5, 1, color)
    }
    let p = loc(g.p)
    for s in [-1.0, 1.0] {
      m.stroke(p.add(v(0, -9, 0)), p.add(v(s * 5, 6, 0)), 2.4, White)
    }
    let k = key_name(g.settings.keys[5])
    m.engrave(
      44,
      260,
      if focus < 0 {
        "DRIVE TO A RING"
      } else {
        k + "   TURN 90"
      },
      10,
      if focus < 0 {
        White
      } else {
        Ready
      },
    )
  }
}

///|
fn Mesh::die(m : Mesh, b : Block) -> Unit {
  let p = b.p
  let ground = v(p.x, halls[63].p.y, p.z)
  let c = if b.phase >= 2.45 { Red } else { Mint }
  let w = b.size.x
  let l = b.size.z
  m.box(p, w, b.size.y, l, 0x83412d)
  m.box(p.up(-0.82), w + 0.07, 0.18, l + 0.08, 0x302c2e)
  m.box(p.up(-0.55), w + 0.09, 0.076, l + 0.1, c)
  for sign in [-1.0, 1.0] {
    let off = v(0, 0, sign * l * 0.53)
    let head = ground.add(off).up(12.4)
    m.line(p.add(off), head, 0.61, 0x9a8d71)
    m.tube(head, 1.12, 1.53, Slate)
    let a = ground.add(v(sign * w, 0.1, 0))
    m.box(a, 0.12, 0.08, l, c)
    m.box(ground.add(v(0, 0.1, sign * l)), w, 0.08, 0.12, c)
    for i in -3..<=3 {
      m.box(
        a.add(v(0, 0.09, i.to_double() * l * 0.26)),
        0.48,
        0.075,
        0.095,
        Brass,
        f=dir(0.53),
      )
    }
  }
  if b.phase >= 2.45 && b.phase < 3.92 {
    let fill = ((b.phase - 2.45) * 0.86).min(1)
    m.box(ground.up(0.087), w * fill, 0.041, l, Red)
  }
}

///|
fn Mesh::slag_floor(m : Mesh, p : V, t : Double) -> Unit {
  for s in [-1.0, 1.0] {
    let x = 8.0 * s
    let middle = 10.0 * s * @math.sin(t * 0.58)
    let bed = p.add(v(x, 0.06, 0))
    m.box(bed, 3.91, 0.045, 21, 0x412a25)
    for j in -20..<=20 {
      let u = v(x, 0.14, j.to_double())
      let hot = slag(u, t)
      m.box(
        p.add(u),
        3.8,
        0.044,
        0.41,
        if hot {
          if j % 3 == 0 {
            0xff833c
          } else {
            0xab381c
          }
        } else {
          0x426e70
        },
      )
      if hot && j % 2 == 0 {
        let n = t * 0.81 + j.to_double() * 0.37
        let f = n - n.floor()
        let ember = p
          .add(u)
          .add(east.mul(s * 3.1 * @math.sin(j.to_double() * 36)))
          .up(f * 2)
        m.line(ember, ember.up(0.13), 0.044, 0xfd9f57)
      }
    }
    for k in [-1.0, 1.0] {
      m.box(bed.add(v(0, 0.115, middle + 4.53 * k)), 3.89, 0.082, 0.14, Mint)
    }
  }
}
