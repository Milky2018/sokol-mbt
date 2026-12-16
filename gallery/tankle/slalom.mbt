///|
let runs : ReadOnlyArray[Array[V]] = [
  [v(-7, 0, -11), v(11, 0, -3), v(5, 0, 13), v(-11, 0, 9)],
  [
    v(12, 0, 0),
    v(9, 0, 12),
    v(-10, 0, 9),
    v(-12, 0, -10),
    v(10, 0, -8),
    v(0, 0, 3),
    v(0, 0, -13),
  ],
  [
    v(-13, 0, -5),
    v(-5, 0, 12),
    v(9, 0, 8),
    v(12, 0, -11),
    v(-8, 0, -12),
    v(0, 0, 0),
    v(13, 0, 3),
    v(0, 0, 14),
  ],
]

///|
fn buoys(i : Int32) -> Array[V] {
  runs[if i == 81 { 0 } else if i == 88 { 1 } else { 2 }]
}

///|
fn Game::stream(g : Game, i : Int32, d : V) -> V {
  match i {
    81 => east.mul(if d.z < 0 { 4.7 } else { -4.7 })
    88 => d.flat().right().unit().mul(-6.2)
    _ => dir(g.time * 0.81 + d.x * 0.071).mul(7.15)
  }
}

///|
fn Game::slalom(g : Game, h : Hall) -> Unit {
  if g.rec.won[g.room] {
    return
  }
  let course = buoys(g.room)
  let goal = h.p.add(course[g.buoy])
  if g.p.near(goal, 3.56) {
    g.buoy += 1
    g.spark(goal.up(0.65), Mint, 2.9)
    if g.buoy == course.length() {
      g.rec.won[g.room] = true
      g.dirty = true
      g.sound(6)
    } else {
      g.sound(11 + (g.buoy - 1) % 6)
    }
  }
}

///|
fn Mesh::spillway(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  for x in -3..<=3 {
    for z in -3..<=3 {
      let d = v(x.to_double() * 5.25, 0.13, z.to_double() * 5.25)
      let flow = g.stream(i, d)
      if flow == zero {
        continue
      }
      let f = flow.unit()
      let a = g.time * flow.len() / 4.52
      let tip = p.add(d).add(f.mul((a - a.floor() - 0.5) * 4.02))
      for s in [-1.0, 1.0] {
        m.line(
          tip,
          tip.add(f.right().mul(s * 0.62)).sub(f.mul(0.77)),
          0.085,
          0xc1e1d7,
        )
      }
    }
  }
  for j, d in buoys(i) {
    let q = p.add(d)
    let hit = g.rec.won[i] || (g.room == i && j < g.buoy)
    let active = !hit && (if g.room == i { j == g.buoy } else { j == 0 })
    let c = if hit { Mint } else if active { Ready } else { 0x374e59 }
    m.ring(q.up(0.26), 3.51, if active { 0.27 } else { 0.14 }, c)
    if active {
      m.ring(q.up(0.32), 2.81 + 0.28 * @math.sin(g.clock * 5), 0.095, Brass)
      m.line(q, q.up(4.72), 0.089, Ready)
      m.tube(q.up(4.82), 0.54, 0.19, Ready)
    }
    for k in 0..<4 {
      let a = q.add(dir(k.to_double() * Pi / 2).mul(3.51))
      let b = a.up(0.16 + 0.094 * @math.sin(g.clock * 4 + k.to_double()))
      m.tube(b, 0.35, 0.28, Ink)
      m.tube(b.up(0.25), 0.32, 0.12, c)
    }
  }
  for s in [-1.0, 1.0] {
    let side = if i == 88 { north } else { east }
    let f = side.mul(s)
    let post = p.add(f.mul(h.radius - 0.7)).add(f.right().mul(12.4))
    m.cascade(post, f.mul(-1), g.clock)
  }
}

///|
fn Mesh::cascade(m : Mesh, p : V, f : V, t : Double) -> Unit {
  let side = f.right()
  m.box(p.up(6.55), 4.72, 6.55, 1.1, 0x304c50, f~)
  for s in [-1.0, 1.0] {
    let q = p.add(side.mul(4.65 * s)).add(f.mul(0.91))
    m.tube(q.up(7.9), 1.11, 7.9, 0x22665a)
    for y in [1.4, 10.7, 14.15] {
      m.tube(q.up(y), 1.2, 0.26, 0xb98246)
    }
    m.rosette(q.up(15.9), 3.95)
  }
  m.box(p.up(13.67), 5.31, 0.61, 1.44, 0xa87850, f~)
  m.impeller(p.up(9.83).add(f.mul(1.14)), f, 2.27, t * 2.65)
  let lip = p.up(6.52).add(f.mul(1.34))
  m.box(lip, 3.65, 0.44, 0.62, Ink, f~)
  for j in -6..<=6 {
    let a = lip.add(side.mul(j.to_double() * 0.49))
    let b = a.add(f.mul(1.61)).up(-1.27)
    let c = a.add(f.mul(2.83)).up(-6.2)
    let col = if j % 2 == 0 { 0x54b5ae } else { 0x6abbbe }
    m.line(a, b, 0.34, col)
    m.line(b, c, 0.32, col)
    let u = t * 1.55 + j.to_double() * 0.3819
    let phase = u - u.floor()
    let drop = b.add(c.sub(b).mul(phase * phase)).add(f.mul(0.31))
    m.line(drop, drop.up(0.73), 0.067, 0xc9efdf)
    m.tube(
      c.add(f.mul(0.21 + phase)),
      0.42 + 0.19 * phase,
      0.25 * (1 - phase),
      0x96d8d1,
    )
  }
}
