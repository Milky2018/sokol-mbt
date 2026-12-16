///|
fn platen(k : Int32, t : Double) -> V {
  let speed = [0.0, 0.31, -0.38, 0.49, -0.55][k]
  let distance = [18.0, 16, 12, 17, 14][k]
  return halls[104].p.add(dir(-Pi / 2 + t * speed).mul(distance))
}

///|
fn Mesh::carousel(m : Mesh, g : Game, h : Hall) -> Unit {
  let p = h.p
  m.ring(p.up(0.13), 2.3, 0.13, Mint)
  for k in [12.0, 14.0, 16.0, 17.0, 18.0] {
    m.ring(p.up(0.09), k, 0.038, Slate)
  }
  if g.rec.won[104] {
    return
  }
  let target = platen(g.plates, g.time)
  let axis = target.sub(p).unit()
  m.stripe(p.up(0.12), target.up(0.12), axis.right(), 0.43, Ink)
  m.tube(target.up(0.36), 3.09, 0.38, Slate)
  m.tube(target.up(0.78), 2.86, 0.12, Brass)
  m.ring(target.up(0.92), 2.46, 0.24, Ready)
  m.ring(target.up(0.93), 1.27, 0.13, Ink)
  for j in 0..<8 {
    let d = dir(j.to_double() * Pi / 4 + g.time)
    let a = target.add(d.mul(2.96)).up(0.72)
    m.box(a, 0.41, 0.23, 0.21, White, f=d)
  }
  for k in 1..<=6 {
    let q = platen(g.plates, g.time + 0.15 * k.to_double())
    m.tube(q.up(1), 0.14, 0.1, Mint)
    if k == 6 {
      m.ring(q.up(1.07), 0.75, 0.071, Mint)
    }
  }
}

///|
fn Game::test_exit(g : Game, i : Int32) -> V {
  match i {
    24 | 96 => north.mul(-1)
    25 => if g.open(31) { east } else { north.mul(-1) }
    26 | 28 | 99 | 102 => north
    29 | 30 | 103 | 104 | 105 => east.mul(-1)
    _ => east
  }
}

///|
fn Mesh::facility(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  if i is (96..<=105) {
    if rig(i) is Some(r) {
      m.bench(g, r)
    } else if i is (97 | 100 | 103) {
      m.hydraulics(g, i)
    } else if i == 104 {
      m.carousel(g, h)
    }
  }
  if (i is (24..<=26 | 28..<=30) || (i is (96..<=105) && g.rec.won[i])) &&
    (i != 28 || g.rec.won[i]) {
    let a = g.test_exit(i)
    m.waymarks(p.add(a.mul(h.radius - 4.77)), a, Mint)
  }
  m.test_badge(g, i, h)
  // Load frames bear the roof monitors. Rubber bumpers and enamel panels
  // follow the perimeter, leaving both exit lanes clear.
  for n in 0..<4 {
    let d = dir(n.to_double() * Pi / 2)
    let span = h.radius
    let wall = p.add(d.mul(span - 0.85))
    let cover = m.wall_coverage(wall, d, span)
    if cover <= 0 {
      continue
    }
    let m = m.fade(cover)
    for s in [-1.0, 1.0] {
      let side = d.right().mul(s)
      let rail = wall.add(side.mul(span - 2.8))
      m.box(rail.up(6), 1.04, 6, 0.85, 0x315365, f=d)
      m.box(rail.up(5.98).sub(d.mul(0.87)), 0.15, 5.5, 0.11, 0xf0a045, f=d)
      let a = wall.add(side.mul((span + 5) / 2))
      let w = (span - 11) / 2
      m.box(a.up(5.94), w, 2.41, 0.45, 0xe3dac4, f=d)
      m.box(a.up(5.95).sub(d.mul(0.4)), w - 0.38, 1.53, 0.11, 0x37505a, f=d)
      for j in -1..<=1 {
        m.box(
          a.up(5.95).sub(d.mul(0.57)).add(side.mul(j.to_double() * w * 0.48)),
          0.073,
          1.56,
          0.08,
          Ink,
          f=d,
        )
      }
      m.box(a.up(3.82).sub(d.mul(0.53)), w - 0.52, 0.082, 0.14, 0xffe0a1, f=d)
      for j in 0..<(w * 0.81).to_int() {
        let q = wall.add(side.mul(8.65 + j.to_double() * 2.23)).sub(d.mul(0.41))
        m.box(q.up(1.36), 1.02, 1.32, 0.48, Ink, f=d)
        m.box(q.up(1.57).sub(d.mul(0.52)), 0.81, 0.66, 0.09, 0x41505a, f=d)
        m.box(q.up(2.47).sub(d.mul(0.53)), 0.81, 0.1, 0.09, Brass, f=d)
      }
    }
    if i != 27 {
      m.box(wall.up(11.72), span - 1, 0.57, 0.83, 0x395161, f=d)
      m.box(wall.up(11.07), span - 3, 0.11, 0.35, 0xffe0a1, f=d)
    }
  }
}

///|
fn Mesh::proving_hud(m : Mesh, g : Game) -> Unit {
  if g.rec.won[g.room] {
    return
  }
  if g.room is (106..<=111) {
    let b = decks[g.room - 106]
    if g.p.near(b.point(b.n / 2), 5.5) {
      m.panel(458, 559, 364, 56, Ink, alpha=0.94)
      m.key_hint(495, 587, g.settings.keys[5])
      m.engrave(533, 578, "ARM CRASH DECK", 14, Blue)
    } else {
      m.panel(448, 42, 384, 51, Ink, alpha=0.87)
      m.engrave(473, 60, "ENTER THE BLUE RING", 14, White)
    }
  } else if rig(g.room) is Some(r) {
    if g.p.near(r.station(), 4.1) {
      m.panel(452, 559, 376, 56, Ink, alpha=0.94)
      m.key_hint(491, 587, g.settings.keys[5])
      m.engrave(530, 578, "START TILT BENCH", 14, Ready)
    } else {
      m.panel(437, 42, 406, 51, Ink, alpha=0.87)
      m.engrave(459, 60, "ENTER THE GOLD CIRCLE", 14, Ready)
    }
  } else if g.pump is Some(p) {
    m.pressure_hud(g, p)
  } else if g.room == 104 {
    m.panel(23, 119, 247, 182, Ink, alpha=0.94)
    m.engrave(44, 143, "LOAD TEST", 15, White)
    for j in 0..<5 {
      m.circle(
        55 + j.to_double() * 38,
        190,
        9,
        1,
        if j < g.plates {
          Mint
        } else {
          Brass
        },
      )
    }
    m.engrave(44, 220, "USE MORTAR", 11, Ready)
    m.engrave(44, 251, "LEAD THE PLATE", 11, Mint)
  } else if g.room == 25 && !g.open(31) {
    m.panel(422, 42, 436, 84, Ink, alpha=0.89)
    m.engrave(449, 60, "CERTIFY THE LOAD LINE", 15, White)
    for k in 96..<=105 {
      m.circle(
        469 + (k - 96).to_double() * 38,
        105,
        8,
        1,
        if g.rec.won[k] {
          Mint
        } else {
          Brass
        },
      )
    }
  }
}
