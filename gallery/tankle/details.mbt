///|
/// Small service chassis recur at the repair bay and in the abandoned berths.
fn Mesh::carrier(
  m : Mesh,
  p : V,
  lit : Bool,
  f : V,
  travel~ : Double = 0,
) -> Unit {
  m.box(p.up(0.65), 1.7, 0.42, 2.1, Slate, f~)
  m.box(p.up(1.3), 1.43, 0.42, 1.8, 0xb78047, f~)
  m.box(p.up(1.76), 1.22, 0.09, 1.58, Ink, f~)
  let metal = if lit { 0xffc775 } else { 0xb58b62 }
  let close = p.near(m.eye, 28)
  if close {
    for j in -3..<=3 {
      m.box(
        p.add(f.mul(j.to_double() * 0.416)).up(1.87),
        1.07,
        0.048,
        0.128,
        Slate,
        f~,
      )
    }
    m.box(p.add(f.mul(1.78)).up(1.33), 1.23, 0.37, 0.16, Ink, f~)
    for j in -2..<=2 {
      m.box(
        p.add(f.mul(2.14)).add(f.right().mul(j.to_double() * 0.36)).up(0.61),
        0.083,
        0.24,
        0.043,
        Slate,
        f~,
      )
    }
    let lamp = p.sub(f.mul(1.32)).add(f.right().mul(-1.02))
    m.line(lamp.up(1.82), lamp.up(2.62), 0.067, Brass)
    m.line(lamp.up(2.58), lamp.up(2.86), 0.148, if lit { Ready } else { Ink })
  }
  for sign in [-1.0, 1.0] {
    let s = f.right().mul(sign)
    if close {
      let track = p.add(s.mul(1.86))
      for j in -2..<=2 {
        let q = track.add(f.mul(j.to_double() * 0.79)).up(0.52)
        m.line(q.sub(s.mul(0.15)), q, 0.371, Slate)
        m.line(q, q.add(s.mul(0.063)), 0.204, metal)
        let pin = q
          .add(f.mul(0.126 * @math.sin(travel / 0.378)))
          .up(0.126 * @math.cos(travel / 0.378))
        m.line(pin.add(s.mul(0.066)), pin.add(s.mul(0.08)), 0.054, Ink)
      }
      m.box(track.sub(s.mul(0.34)).up(0.99), 0.42, 0.091, 2.09, metal, f~)
      for j in -3..<=3 {
        m.box(
          p.add(s.mul(1.45)).add(f.mul(j.to_double() * 0.34)).up(1.36),
          0.047,
          0.174,
          0.082,
          Ink,
          f~,
        )
      }
      m.box(p.add(s.mul(1.26)).up(1.84), 0.08, 0.17, 1.73, metal, f~)
    }
    m.box(p.add(s.mul(1.46)).up(0.51), 0.37, 0.55, 2.2, Ink, f~)
    m.box(
      p.add(s.mul(0.65)).add(f.mul(1.84)).up(1.27),
      0.36,
      0.16,
      0.161,
      if lit {
        Mint
      } else {
        Ink
      },
      f~,
    )
  }
}

///|
fn Mesh::installation(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let t = g.clock
  if i is (13 | 29 | 30 | 31 | 53 | 112) {
    m.runway(g, i, h)
  }
  if i is (106..<=111) {
    m.deck_floor(g, i)
    return
  }
  if h.region == 3 {
    m.facility(g, i, h)
  }
  if i is (34 | 54) {
    m.optical_junction(g, i, h)
  }
  if h.region == 4 {
    m.observatory(g, i, h)
  }
  match i {
    158..<=198 => m.berths(g, i, h)
    47 => {
      m.pipe_gate(h, north, "BERTHS", if g.primed() { Mint } else { Rose })
      m.waymarks(
        p.add(if g.primed() { east.mul(-9) } else { north.mul(9) }),
        if g.primed() {
          east.mul(-1)
        } else {
          north
        },
        if g.primed() {
          Ready
        } else {
          Rose
        },
      )
    }
    48 => m.waymarks(p.sub(north.mul(8)), north.mul(-1), Rose)
    49 =>
      if g.feed_ready() {
        let on = g.open(59)
        for j in 0..<5 {
          let q = p.add(north.mul(j.to_double() * 2.5 - 9))
          m.box(q.up(0.076), 0.078, 0.07, 0.92, if on { Mint } else { Rose })
        }
        m.ring(p.up(0.12), 3.7, 0.18, if on { Mint } else { Rose })
        if on {
          m.waymarks(p.add(east.mul(8)), east, Mint)
        }
      }
    135..<=157 => m.cooling_line(g, i, h)
    96..<=105 => ()
    61..<=69 => m.mill(g, i, h)
    0 => {
      m.service_floor(p)
      let distance = if g.mode is (Ending | Complete) ||
        (g.mode == Pause && g.prior == Ending) {
        (g.sequence - 21).clamp(min=0, max=3) * 1.4
      } else {
        0.0
      }
      m.carrier(
        p.add(v(-9.0 + distance, 0, 4)),
        distance > 0,
        v(1, 0, 0),
        travel=distance,
      )
      for x in [-13.0, 13.0] {
        for j in 0..<4 {
          let q = p.add(v(x, 0, -8 + j.to_double() * 4))
          m.box(q.up(0.07), 1.1, 0.07, 1.83, Slate)
          for z in [-1.1, 1.1] {
            m.box(q.add(v(0, 0.16, z)), 0.62, 0.07, 0.15, Brass)
          }
        }
      }
    }
    1 | 2 | 7 => {
      if i == 2 {
        m.mill_entry(g, p)
      }
      if i == 7 {
        m.gallery_windows(p, t)
      }
      let p = p.add(north.mul(PressOffset))
      m.box(p.up(12), 15.6, 1, 3, Slate)
      m.box(p.up(10.6 + 0.6 * @math.sin(t)), 7, 0.8, 2.6, 0x8a6250)
      m.box(p.up(9.6 + 0.6 * @math.sin(t)), 7, 0.18, 2.6, 0xfd9f57)
    }
    3 => m.separator(p, t, g.rec.won[3])
    4 => m.cradle(p, g.has(Drive), t)
    5 => m.induction(g, p)
    6 => m.return_tower(p, t)
    8 => m.exchange(p, t)
    11 => m.sidings(g, p)
    9 | 10 | 12 => m.workshop(g, i, h)
    70..<=79 => m.quay(g, i, h)
    13..<=17 | 56 => m.freight_terminal(g, i, h)
    80..<=94 => m.terrace(g, i, h)
    18..<=23 | 60 => {
      m.conservatory(g, i, h)
      if i == 21 {
        m.boathouse(g)
      }
      if i == 22 {
        m.nursery(g, p)
      }
    }
    95 => {
      m.waymarks(p.add(v(-5.1, 0, 5.1)), east.sub(north).unit(), Mint)
      m.waymarks(p.add(east.mul(14)), east, Ready)
      for s in [-1.0, 1.0] {
        let wall = p.add(north.mul(s * 19.5))
        m.box(wall.up(3.9), 17, 3.8, 0.52, Slate)
        for j in -2..<=2 {
          let a = wall
            .add(east.mul(6.5 * j.to_double()))
            .sub(north.mul(s * 0.6))
          m.box(a.up(4.1), 3, 2.5, 0.13, 0x52747e)
          m.box(a.up(6.95), 2.56, 0.083, 0.21, White)
          m.box(a.up(3.18), 3.1, 0.087, 0.21, Ink)
        }
        let edge = p.add(north.mul(4.7 * s))
        m.line(
          edge.add(east.mul(4)).up(0.07),
          edge.add(east.mul(20)).up(0.07),
          0.062,
          Brass,
        )
      }
    }
    24..<=31 | 53 | 57 => {
      if i == 27 {
        m.waymarks(p.add(v(-3, 0, 4)), north.sub(east).unit(), Mint)
      }
      for s in [-1.0, 1.0] {
        for j in -3..<=3 {
          if i == 27 && s > 0 && j is (-3 | -2) {
            continue
          }
          let q = p.add(v(j.to_double() * 4.5, 0.06, s * 7))
          m.box(q, 1.3, 0.035, 0.14, 0xeed9aa)
        }
        if i != 29 && i != 31 {
          m.box(p.add(v(s * 11, 5, s * 15)), 4, 2.4, 1.2, Slate)
          m.box(p.add(v(s * 11, 5.6, s * 15)), 3.6, 0.85, 1.25, 0x60959e)
        }
      }
    }
    32..<=38 | 54 | 58 =>
      for s in [-1.0, 1.0] {
        let q = p.add(v(s * 14, 0, -14))
        m.tube(q.up(4.2), 1.2, 4.2, 0xb4a292)
        for j in 0..<4 {
          m.ring(q.up(7 + j.to_double() * 0.8), 2.5, 0.18, Brass)
        }
      }
    39..<=43 => m.cooling_works(g, i, h)
    44..<=46 | 52 | 55 => {
      if i == 45 {
        m.waymarks(p.sub(east.mul(8)), east.mul(-1), Mint)
      }
      if i == 46 {
        let exit = if g.open(59) { north.mul(-1) } else { north }
        m.waymarks(p.add(exit.mul(9)), exit, Mint)
        m.pipe_gate(h, exit, if g.open(59) { "KEEPER" } else { "SUPPLY" }, Mint)
      }
      for sign in [-1.0, 1.0] {
        if i is (44 | 52) && sign < 0 {
          continue
        }
        let q = p.add(v(sign * 11, 0, 9))
        m.carrier(q, false, dir(Pi))
        m.line(q.up(1.7), q.up(6), 0.31, 0x91694a)
        m.line(q.up(6), q.add(v(0, 6, 8)), 0.31, 0x91694a)
      }
    }
    50 | 51 => {
      if i == 50 {
        m.feed_belts(g, p)
      }
      for sign in [-1.0, 1.0] {
        for j in -2..<=2 {
          let q = p.add(v(sign * (h.radius - 2), 0, j.to_double() * 7))
          m.box(q.up(9), 1.8, 9, 2, Slate)
          m.box(q.up(9), 1.83, 7, 0.31, if g.rec.won[50] { Brass } else { Red })
          m.line(q.up(18), q.add(v(-sign * 9, 22, 0)), 1.3, Ink)
        }
      }
      if i == 51 {
        let progress = (g.dock / 2).min(1)
        let engaged = progress >= 1
        let travel = if engaged {
          0.52 + 0.48 * (g.sequence / 0.82).min(1)
        } else {
          0.52 * progress
        }
        for s in [-1.0, 1.0] {
          let q = p.add(v(s * (5 - 2.6 * travel), 0, 0))
          m.box(q.up(1.4), 0.55, 1.4, 2.5, 0xb0844d)
          m.box(
            q.up(2.85),
            0.6,
            0.1,
            2.4,
            if progress > 0 {
              Mint
            } else {
              Ready
            },
          )
        }
        m.tube(p.add(v(0, 8, -12.5)), 6, 8, Slate)
        for j in 0..<10 {
          let active = progress >= 1 && g.sequence > 2 + j.to_double() * 0.31
          m.tube(
            p.add(v(0, 1 + j.to_double() * 1.5, -12.5)),
            6.2,
            0.28,
            if active {
              0xff833c
            } else {
              0x834332
            },
          )
        }
        if progress >= 1 {
          for s in [-1.0, 1.0] {
            let a = p.add(v(2.7 * s, 0.22, 0))
            m.line(a, a.add(v(0, 0, -(g.sequence * 4.8).min(8))), 0.14, Ready)
          }
          if g.sequence > 5 {
            m.ring(p.up(0.12), (g.sequence - 5) * 5, 0.28, Mint)
          }
        }
      }
    }
    _ => ()
  }
}
