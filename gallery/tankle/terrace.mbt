///|
fn water_bed(i : Int32, d : V) -> Bool {
  match i {
    20 | 21 | 23 | 83 | 86 | 90 => d.x.abs() < 9 && d.z.abs() < 10
    80 | 82 | 84 | 89 | 92 => d.x.abs().max(d.z.abs()) < 20.65
    81 | 88 | 91 => d.x.abs().max(d.z.abs()) < 19
    93 => d.near(v(16, 0, 2), 7.9)
    94 => (d.x.abs() - 12).abs() < 4.7 && (d.z + 15).abs() < 5.4
    _ => false
  }
}

///|
fn garden_way(g : Game, i : Int32) -> V {
  match i {
    80 | 91 => north
    81 | 82 | 83 => east.mul(-1)
    84 | 87 | 88 | 89 | 93 => north.mul(-1)
    85 => if g.rec.won[92] { east } else { east.mul(-1) }
    _ => east
  }
}

///|
fn Mesh::reef(m : Mesh, p : V) -> Unit {
  m.shell(p, 2.38, 1.47, 2.38, 0x243e4a, north)
  m.shell(p.up(1.4), 2.17, 0.21, 2.17, 0x5b7577, north)
  for s in [-1.0, 1.0] {
    m.line(
      p.add(v(s * 1.58, 1.67, -1.58)),
      p.add(v(-s * 1.58, 1.67, 1.58)),
      0.115,
      Ink,
    )
  }
  m.tube(p.up(1.77), 0.47, 0.144, 0xbc8651)
}

///|
fn Mesh::lotus(m : Mesh, p : V, t : Double, on : Bool) -> Unit {
  let c = if on { Mint } else { Ready }
  m.tube(p.up(0.1), 1.87, 0.079, 0x28694e)
  m.ring(p.up(0.21), 2.02, 0.093, c)
  let a = p.up(0.18 + 0.06 * @math.sin(t * 2.46 + p.x))
  for j in 0..<9 {
    let d = dir(j.to_double() * Pi * 2 / 9)
    let axis = d.up(if on { 0.27 } else { 1.13 }).unit()
    m.instance(
      LeafMesh,
      a,
      d.right().mul(0.58),
      axis.cross(d.right()).mul(1.62),
      axis.mul(1.95),
      if on {
        0xddffda
      } else if j % 2 == 0 {
        0xff6645
      } else {
        0xee3984
      },
    )
  }
  m.tube(a.up(if on { 0.46 } else { 1.39 }), 0.55, 0.125, c)
}

///|
fn Mesh::lock_pool(m : Mesh, g : Game, b : Basin) -> Unit {
  let p = halls[b.room].p
  m.box(p.up(0.02), 20.65, 0.06, 20.65, 0x22787c)
  for j in -3..<=3 {
    for side in [east, north] {
      let q = p.add(side.mul(j.to_double() * 5.9)).up(0.093)
      m.line(
        q.sub(side.right().mul(20.58)),
        q.add(side.right().mul(20.58)),
        0.043,
        0x62aaa5,
      )
    }
  }
  for j in 0..<4 {
    let f = dir(j.to_double() * Pi / 2)
    let rim = p.add(f.mul(20.7))
    m.box(rim.up(0.15), 20.72, 0.14, 0.16, 0xbe8454, f~)
    for k in -3..<=3 {
      let pump = rim.add(f.right().mul(k.to_double() * 5.9))
      m.box(pump.up(0.23), 1.42, 0.22, 0.28, Slate, f~)
      for n in -1..<=1 {
        m.box(
          pump.up(0.45).add(f.right().mul(n.to_double() * 0.59)),
          0.139,
          0.05,
          0.23,
          Mint,
          f~,
        )
      }
    }
  }
  let solved = g.rec.won[b.room]
  for j, k in b.buds {
    let on = solved || (g.drift is Some(d) && (d.flowers & (1 << j)) != 0)
    m.lotus(b.point(k), g.clock, on)
  }
  if !solved && g.drift is None {
    m.ring(b.point(3).up(0.172), 2.58, 0.18, Ready)
    m.ring(
      b.point(3).up(0.14),
      3.31 + 0.32 * @math.sin(g.time * 3),
      0.092,
      Ready,
    )
    m.waymarks(b.point(3).sub(b.forward.mul(5.6)), b.forward, Ready)
  }
  if g.drift is Some(d) && d.direction < 0 && d.finish <= 0 {
    for
      action, f in [
        b.forward,
        b.forward.right().mul(-1),
        b.forward.mul(-1),
        b.forward.right(),
      ] {
      if b.next(d.target, action) != d.target {
        let tip = b.point(d.target).add(f.mul(4.27)).up(0.43)
        for s in [-1.0, 1.0] {
          m.line(
            tip,
            tip.sub(f.mul(0.93)).add(f.right().mul(s * 0.81)),
            0.13,
            White,
          )
        }
      }
    }
  }
}

///|
fn Mesh::drift_hud(m : Mesh, g : Game, d : Drift) -> Unit {
  let b = d.board
  m.panel(27, 212, 231, 281, Ink, alpha=0.93)
  m.panel(27, 212, 71, 4, Brass)
  m.engrave(49, 238, "TIDE LOCK", 16, White)
  for j in 0..<b.buds.length() {
    let c = if (d.flowers & (1 << j)) != 0 { Mint } else { Brass }
    m.circle(58 + j.to_double() * 27, 284, 8, 1, c)
    if c == Mint {
      m.panel(55 + j.to_double() * 27, 281, 6, 6, c)
    }
  }
  if d.finish > 0 {
    m.engrave(49, 348, "CHANNEL OPEN", 13, Mint)
  } else {
    m.engrave(49, 315, "GLIDE OVER ALL", 11, White)
    m.engrave(49, 337, "PINK FLOWERS", 11, White)
    for j in 0..<4 {
      m.key_hint(64 + j.to_double() * 44, 396, g.settings.keys[j])
    }
    m.key_hint(64, 458, g.settings.keys[5])
    m.engrave(95, 451, "LEAVE", 12, Brass)
  }
}

///|
fn Mesh::garden_hud(m : Mesh, g : Game) -> Unit {
  if g.room is (81 | 88 | 91) && !g.rec.won[g.room] {
    let course = buoys(g.room)
    m.panel(25, 152, 222, 119, Ink, alpha=0.92)
    m.engrave(42, 170, "SLALOM", 16, White)
    m.engrave(42, 202, "FOLLOW THE GOLD", 10, Ready)
    for j in 0..<course.length() {
      m.circle(
        51 + j.to_double() * 22,
        239,
        7,
        1,
        if g.buoy > j {
          Mint
        } else if g.buoy == j {
          Ready
        } else {
          Slate
        },
      )
    }
  }
  if lock(g.room) is Some(b) && !g.rec.won[g.room] {
    if g.p.near(b.point(3), 5.7) {
      m.panel(499, 563, 282, 54, Ink, alpha=0.92)
      m.key_hint(532, 590, g.settings.keys[5])
      m.engrave(564, 582, "START CURRENT", 13, Ready)
    } else {
      m.panel(454, 45, 372, 49, Ink, alpha=0.85)
      m.engrave(479, 63, "ENTER THE GOLD CIRCLE", 13, Ready)
    }
  }
}

///|
fn Mesh::terrace(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if lock(i) is Some(b) {
    m.lock_pool(g, b)
  } else if i == 93 {
    m.reservoir(g, p)
  } else if i == 94 {
    for s in [-1.0, 1.0] {
      let q = p.add(v(12 * s, 0, -h.radius + 1))
      m.cascade(q, north, g.clock)
      m.box(q.add(v(0, 0.04, 7)), 4.7, 0.05, 5.4, 0x22787c)
      for x in [-4.75, 4.75] {
        m.box(q.add(v(x, 0.12, 7)), 0.14, 0.16, 5.4, Brass)
      }
    }
  } else if i is (81 | 88 | 91) {
    m.box(p.up(0.02), 19, 0.06, 19, 0x22787c)
    m.spillway(g, i, h)
  } else {
    m.conservatory(g, i, h)
  }
  if g.rec.won[i] || i is (85 | 93 | 94) {
    let f = garden_way(g, i)
    m.waymarks(p.add(f.mul(h.radius - 4.2)), f, Mint)
  }
  for sign in [-1.0, 1.0] {
    for z in [-1.0, 1.0] {
      let root = p.add(v(sign * (h.radius - 2.3), 0, z * (h.radius - 2.3)))
      m.tube(root.up(4.5), 1.31, 4.5, 0x265054)
      for y in [1.3, 7.85, 9.16] {
        m.tube(root.up(y), 1.52, 0.27, 0xb57539)
      }
      m.rosette(root.up(9.51), 3.8)
      m.box(
        root.up(6.52),
        1.29,
        0.16,
        1.26,
        if g.rec.won[i] {
          Mint
        } else {
          Ready
        },
      )
    }
  }
}
