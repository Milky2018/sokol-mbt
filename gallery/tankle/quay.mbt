///|
fn Game::cross_traffic(g : Game, b : Block, dt : Double) -> Unit {
  let middle = (b.p.z / 64).round() * 64
  let phase = b.phase + dt * (if b.size.z > 6 { 1.38 } else { 1.02 })
  let old = b.p
  b.p = v(old.x, old.y, middle + 15.4 * @math.sin(phase))
  if b.hit(g.p.up(1), 2.15) {
    let strike = (b.p.z - g.p.z).abs() < (old.z - g.p.z).abs()
    b.p = old
    if strike {
      g.hurt_tank(5, old)
      g.spark(g.p.up(0.85), Brass, 1.6)
      b.phase = Pi - b.phase
    }
  } else {
    b.phase = phase
  }
}

///|
fn Mesh::train(m : Mesh, b : Block) -> Unit {
  let p = b.p
  let r = b.size.z
  let f = if @math.cos(b.phase) > 0 { north } else { north.mul(-1) }
  m.box(p.up(-1.62), 2.22, 0.46, r, Ink)
  m.box(p.up(0.36), 2.09, 1.58, r - 0.22, 0xab522b)
  m.box(p.up(2.06), 2.23, 0.17, r, Slate)
  for s in [-1.0, 1.0] {
    let wall = p.add(east.mul(2.08 * s))
    for j in -6..<=6 {
      let post = wall.add(north.mul(j.to_double() * (r - 0.48) / 6))
      m.box(post.up(0.35), 0.12, 1.48, 0.14, 0x583d33)
    }
    m.box(wall.up(-1.03), 0.16, 0.12, r, Brass)
    m.box(wall.add(f.mul(r - 0.62)).up(0.32), 0.21, 1.32, 0.15, Red)
    let front = p.add(east.mul(s * 1.39)).add(f.mul(r))
    m.box(front, 0.51, 0.64, 0.24, Ink)
    m.box(front.add(f.mul(0.26)), 0.32, 0.31, 0.063, 0xffdf9b)
    for z in [-1.0, 1.0] {
      let axle = wall.add(north.mul(z * (r - 1.3))).up(-1.54)
      m.line(axle, axle.add(east.mul(s * 0.29)), 0.67, Slate)
      m.line(axle, axle.add(east.mul(s * 0.32)), 0.38, Brass)
    }
  }
  let nose = p.up(-2.1).add(f.mul(r))
  m.waymarks(nose.add(f.mul(3.71)), f, Red)
}

///|
fn Mesh::sorting_shed(m : Mesh, p : V) -> Unit {
  for j in -1..<=1 {
    let lane = p.add(east.mul(j.to_double() * 12))
    m.box(lane.up(0.058), 2.68, 0.054, 24, Ink)
    for s in [-1.0, 1.0] {
      m.box(lane.add(v(1.5 * s, 0.16, 0)), 0.13, 0.08, 24, 0x9caeaf)
      m.box(lane.add(v(3.56 * s, 0.085, 0)), 0.19, 0.059, 24, Brass)
      let stop = lane.add(north.mul(s * 22.4))
      m.box(stop.up(5.4), 3.96, 5.4, 0.62, 0x21313c)
      m.impeller(stop.up(6.1).sub(north.mul(s * 0.75)), north.mul(-s), 3.0, 0)
      for x in [-4.18, 4.18] {
        let post = stop.add(east.mul(x))
        m.box(post.up(6.75), 0.64, 6.75, 1.17, 0x8f4730)
        m.box(
          post.up(4.33).sub(north.mul(s * 1.25)),
          0.142,
          2.43,
          0.132,
          0xff833c,
        )
      }
      m.box(stop.up(11.8), 5.5, 0.72, 1.41, 0x99552e)
    }
    for n in -9..<=9 {
      m.box(
        lane.add(v(0, 0.136, n.to_double() * 2.61)),
        2.44,
        0.032,
        0.17,
        Slate,
      )
    }
  }
  for x in [-6.0, 6.0] {
    m.box(p.add(v(x, 12.34, 0)), 0.47, 0.59, 23, Slate)
    for z in [-16.0, 0.0, 16.0] {
      m.box(p.add(v(x, 11.66, z)), 0.26, 0.105, 4.12, 0xffdf9b)
      m.waymarks(
        p.add(v(x, 0, z)),
        if p == halls[73].p {
          east
        } else {
          east.mul(-1)
        },
        Mint,
      )
    }
  }
}

///|
fn Mesh::quay(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let yard = yard_index(i)
  if yard >= 0 {
    m.freight_yard(g, i, yard)
  }
  let f = match i {
    70 => if g.rec.won[79] || g.rec.won[15] { east } else { north }
    72 => if g.rec.won[79] { north.mul(-1) } else { east }
    73 | 74 => east
    75 => north
    79 => north.mul(-1)
    _ => east.mul(-1)
  }
  match i {
    73 | 77 => m.sorting_shed(p)
    75 | 78 => m.workshop(g, i, h)
    70 | 71 => {
      for s in [-1.0, 1.0] {
        for z in [-14.0, 14.0] {
          let post = p.add(v(14 * s, 0, z))
          m.tube(post.up(7.18), 1.49, 7.16, 0x234354)
          for y in [2.34, 10.58, 13.69] {
            m.tube(post.up(y), 1.73, 0.36, 0xb47742)
          }
          m.box(post.up(13.78).sub(east.mul(s * 7)), 7, 0.57, 0.89, 0x965139)
          m.box(post.up(13.09).sub(east.mul(s * 7)), 4.8, 0.096, 0.11, 0xffdf9b)
        }
        let bank = p.add(v(s * 12, 0, -18.51))
        m.box(bank.up(5.05), 5.45, 5, 0.99, Slate)
        m.flywheel(bank.add(north).up(5.67), north, g.clock * s * 0.36)
      }
      if i == 70 {
        for k in 0..<4 {
          let color = if g.rec.won[[72, 74, 76, 79][k]] { Mint } else { Brass }
          let x = k.to_double() * 2.84 - 4.26
          let a = p.add(v(18.22, 9.66, x))
          m.box(a, 0.66, 1.41, 1.41, Ink)
          m.box(a.sub(east.mul(0.72)), 0.13, 1.05, 1.05, color)
        }
      }
    }
    _ => ()
  }
  m.waymarks(
    p.add(f.mul(h.radius - 5)),
    f,
    if i == 70 || i == 71 || g.rec.won[i] || i is (73 | 77) {
      Mint
    } else {
      Brass
    },
  )
}
