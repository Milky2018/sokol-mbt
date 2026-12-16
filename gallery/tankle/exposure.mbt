///|
/// Each scan records one guide star. Cooling the laser or slipping off the
/// star stops the exposure without erasing light already collected.
fn field_size(i : Int32) -> Int32 {
  if i == 115 {
    4
  } else {
    6
  }
}

///|
fn star_position(i : Int32, j : Int32, time : Double) -> V {
  let f = if i == 115 { east } else { north.mul(-1) }
  let (x, y) : (Double, Double) = [
      (-11.0, 5.0),
      (-5.0, 10.0),
      (3.0, 5.0),
      (12.0, 8.0),
      (6.0, 13.0),
      (-12.0, 14.0),
    ][j]
  let phase = time * (if i == 115 { 0.71 } else { 1.06 }) + j.to_double() * 2.7
  let r : Double = if i == 115 { if j == 0 { 0 } else { 2.45 } } else { 3.35 }
  halls[i].p
  .add(f.mul(20.5))
  .add(f.right().mul(x + r * @math.cos(phase)))
  .up(y + 0.6 * r * @math.sin(phase))
}

///|
fn Game::expose(g : Game, dt : Double) -> Unit {
  g.exposure += dt
  if g.exposure >= 1.25 - 0.000001 {
    g.sound(11 + g.scans)
    g.scans += 1
    g.exposure = 0
    if g.scans == field_size(g.room) {
      g.rec.won[g.room] = true
      g.dirty = true
      g.sound(6)
    }
  }
}

///|
fn Mesh::star_field(m : Mesh, g : Game, i : Int32) -> Unit {
  let p = halls[i].p
  let f = if i == 115 { east } else { north.mul(-1) }
  let side = f.right()
  let screen = p.add(f.mul(22.6))
  let n = field_size(i)
  let exposed = if g.rec.won[i] { n } else if g.room == i { g.scans } else { 0 }
  m.box(screen.up(9.7), 20, 9.7, 0.58, 0x111930, f~)
  for j in -5..<=5 {
    m.box(
      screen.add(side.mul(3.6 * j.to_double())).up(9.7).sub(f.mul(0.61)),
      0.027,
      9.51,
      0.04,
      0x314066,
      f~,
    )
  }
  for j in 1..<=5 {
    m.box(
      screen.up(3.3 * j.to_double()).sub(f.mul(0.61)),
      19.7,
      0.027,
      0.04,
      0x314066,
      f~,
    )
  }
  for s in [-1.0, 1.0] {
    let end = screen.add(side.mul(s * 20))
    m.box(end.up(9.5), 0.59, 9.5, 0.86, Brass, f~)
    m.line(end.up(18.7), end.up(18.7).sub(f.mul(1.41)), 1.22, Slate)
  }
  m.box(screen.up(19.52), 20.63, 0.43, 0.92, Slate, f~)
  m.gantry_sign(screen.up(19.29).sub(f.mul(1.1)), f, "SIDEREAL", White)
  for j in 0..<112 {
    let x = (j * 1471 % 377).to_double() * 0.1 - 18.76
    let y = (j * j * 109 % 171).to_double() * 0.1 + 1.05
    let q = screen.add(side.mul(x)).up(y).sub(f.mul(0.72))
    let size = 0.043 + 0.032 * @math.sin(g.clock + j.to_double())
    m.box(q, size, size, 0.04, White, f~)
  }
  for j in 0..<n {
    let star = star_position(i, j, g.time)
    let c = if j < exposed {
      Mint
    } else if j == exposed {
      Rose
    } else {
      0x7381ac
    }
    if j > 0 && j < exposed {
      m.line(star_position(i, j - 1, g.time), star, 0.093, Mint)
    }
    let dial = star.add(f.mul(0.46))
    m.line(dial, dial.add(f.mul(0.37)), 1.68, Ink)
    m.line(dial, dial.sub(f.mul(0.12)), 1.43, c)
    m.line(dial, dial.sub(f.mul(0.21)), 1.21, Ink)
    m.line(dial, dial.sub(f.mul(0.32)), 0.81, c)
    if j == exposed {
      for k in 0..<8 {
        let angle = Pi * k.to_double() / 4 + g.time * 0.84
        let d = side.mul(@math.cos(angle)).up(@math.sin(angle))
        m.line(star.add(d.mul(1.7)), star.add(d.mul(2.18)), 0.096, Ready)
      }
    }
  }
  m.ring(p.up(0.093), 4, 0.081, Brass)
  m.waymarks(p.sub(f.mul(8)), f, Rose)
}
