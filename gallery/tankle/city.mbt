///|
const Brass = 0xf4bb62

///|
const Mint = 0x69fbc1

///|
const Slate = 0x364854

///|
const Ink = 0x17222b

///|
const Blue = 0x439fff

///|
const Ready = 0xffdb56

///|
const Red = 0xff5b39

///|
let finishes : ReadOnlyArray[Int32] = [
  0x866050, 0x647887, 0x498884, 0xd2c8a6, 0x9d9bb3, 0x97634f, 0x654443,
]

///|
fn Gate::color(gate : Gate) -> Int32 {
  match gate {
    Grip => Blue
    Shutter => 0xff782b
    Thermal => 0xb32f29
    Receiver => 0xff86cf
    Tray | Impact | Back | Channel | Foundry => Ready
    _ => 0xb4a78a
  }
}

///|
fn Mesh::stripe(
  m : Mesh,
  a : V,
  b : V,
  side : V,
  width : Double,
  col : Int32,
) -> Unit {
  let x = side.mul(width)
  m.quad(a.add(x), a.sub(x), b.sub(x), b.add(x), col)
}

///|
fn Mesh::button(m : Mesh, p : V, f : V, c : Int32) -> Unit {
  m.box(p, 1.6, 1.6, 0.34, Ink, f~)
  for k in 0..<3 {
    let r = 1.35 - k.to_double() * 0.43
    m.box(
      p.sub(f.mul(0.38 + 0.06 * k.to_double())),
      r,
      r,
      0.05,
      if k == 1 {
        Ink
      } else {
        c
      },
      f~,
    )
  }
}

///|
fn Mesh::road(m : Mesh, g : Game, i : Int32, e : Road) -> Unit {
  if e.bed == Lift {
    if !g.open(i) {
      return
    }
    let a = e.lift_center()
    let p = v(a.x, g.lift_y(i), a.z)
    m.box(p.up(-0.36), 5, 0.37, 5, 0x94714a)
    m.ring(p.up(0.035), 3.1, 0.25, Brass)
    if i == 52 {
      let landed = p.y == e.start.y || p.y == e.end.y
      for k in 0..<4 {
        let f = cardinal(k)
        m.box(
          p.add(f.mul(4.7)).up(0.07),
          4.5,
          0.09,
          0.12,
          if landed {
            Mint
          } else {
            Ready
          },
          f~,
        )
      }
    }
    for x in [-4.8, 4.8] {
      for z in [-4.8, 4.8] {
        // Leave the diagonal boarding lane clear on the impact floor.
        if e.a is (27 | 43) && x * z < 0 {
          continue
        }
        let mid = (e.start.y + e.end.y) / 2
        m.box(
          v(p.x + x, mid, p.z + z),
          0.2,
          (e.start.y - e.end.y).abs() / 2 + 3,
          0.2,
          Slate,
        )
        m.box(p.add(v(x, 0.7, z)), 0.28, 0.7, 0.28, Brass)
      }
    }
    return
  }
  let f = e.axis
  let side = f.right()
  let cooled = i == 50 && g.open(50)
  let color = match e.bed {
    Water => 0x268581
    Heat => if cooled { 0x416a65 } else { 0x92362e }
    Belt | Reverse => 0x29323a
    _ => 0x66737a
  }
  let trim = 1.0 - ramp(e.point(0.5).sub(m.eye).len(), 105, 155)
  m.stripe(e.start, e.end, side, 6, color)
  for sign in [-1.0, 1.0] {
    let offset = side.mul(5.9 * sign)
    let a = e.start.add(offset)
    let b = e.end.add(offset)
    m.quad(a.up(-1.6), a.up(0.8), b.up(0.8), b.up(-1.6), Slate)
    m.stripe(a.up(0.81), b.up(0.81), side, 0.18, 0xc6ada0)
    if trim <= 0 {
      continue
    }
    let m = m.fade(trim)
    m.stripe(
      a.sub(side.mul(sign)).up(0.03),
      b.sub(side.mul(sign)).up(0.03),
      side,
      0.09,
      Brass,
    )
    for j in 0..<=4 {
      let p = e.point(j.to_double() / 4).add(offset)
      m.box(p.up(0.5), 0.32, 0.9, 0.32, Ink)
      m.box(p.up(1.45), 0.24, 0.09, 0.24, 0xffe0a1)
    }
  }
  if trim <= 0 {
    return
  }
  let m = m.fade(trim)
  if e.bed == Water {
    m.current(e, g)
  } else if e.bed != Dry {
    for k in 0..<16 {
      let t = e.bed == Reverse
      let u = (
          k.to_double() +
          (if e.bed == Heat {
            0.0
          } else {
            g.time * (if t { -5.5 } else { 5.5 })
          })
        ) /
        16
      let p = e.point(u - u.floor()).up(0.05)
      m.box(
        p,
        4.5,
        0.025,
        0.16,
        match e.bed {
          Heat =>
            if cooled {
              0x79a392
            } else if k % 2 == 0 {
              0xff833c
            } else {
              0xcc4632
            }
          _ => if k % 4 == 0 { Brass } else { 0x53626b }
        },
        f~,
      )
    }
  }
  let d = e.door()
  if e.gate is (Tray | Impact | Grip | Receiver | Battery) {
    let cable = side.mul(4.7).up(0.08)
    let end = e.point(g.rec.power[i])
    m.stripe(e.start.add(cable), e.end.add(cable), side, 0.14, Ready)
    if g.rec.power[i] > 0 {
      m.stripe(
        e.start.add(cable).up(0.025),
        end.add(cable).up(0.025),
        side,
        0.16,
        Mint,
      )
    }
  }
  if !g.open(i) {
    let cover = m.wall_coverage(d, f, 6)
    if cover <= 0 {
      return
    }
    let m = m.fade(cover)
    let col = if g.arena >= 0 && (e.a == g.arena || e.b == g.arena) {
      Red
    } else {
      e.gate.color()
    }
    let h = if e.gate == Tray && (e.a != 47 || g.primed()) { 1.2 } else { 3.5 }
    let drop = if e.a == 47 && e.gate == Tray { g.rec.power[i] } else { 0.0 }
    let d = d.up(-2.93 * drop * drop)
    m.box(d.up(h), 6, h, 0.55, Slate, f~)
    for j in -3..<=3 {
      let p = d.add(side.mul(j.to_double() * 1.66)).up(h)
      m.box(p, 0.71, h * 0.88, 0.62, tint(col, 0.6), f~)
      m.box(p.up(h * 0.64), 0.71, 0.13, 0.66, col, f~)
    }
    match e.gate {
      Impact | Back => m.button(d.up(1.9).sub(f.mul(0.76)), f, Ready)
      Foundry =>
        if g.rec.won[69] {
          m.button(d.up(1.9).sub(f.mul(0.76)), f, Ready)
        } else {
          m.seal(d.up(3.2).sub(f.mul(0.84)), f, 0x9f5734)
        }
      Channel | Proof => m.seal(d.up(3.2).sub(f.mul(0.84)), f, Ready)
      Sluice =>
        for j, b in basins {
          let a = d.up(3.3).add(side.mul((j.to_double() - 2) * 2.15))
          m.line(a, a.sub(f.mul(0.91)), 0.96, Ink)
          m.line(
            a.sub(f.mul(0.88)),
            a.sub(f.mul(1.14)),
            0.62,
            if g.rec.won[b.room] {
              Mint
            } else {
              Brass
            },
          )
        }
      Grip => {
        let p = d.up(1.8).sub(f.mul(0.85))
        m.box(p, 1.6, 0.32, 0.4, Blue, f~)
        for s in [-1.3, 1.3] {
          m.box(p.add(side.mul(s)).up(0.8), 0.32, 1, 0.4, Blue, f~)
        }
      }
      Tray =>
        if e.a == 47 && !g.primed() {
          m.seal(d.up(3.2).sub(f.mul(0.84)), f, Rose)
        } else {
          if e.a == 47 {
            for sign in [-1.0, 1.0] {
              let q = e.door().add(side.mul(sign * 4.8))
              m.line(q.up(2.21 - 2.93 * drop * drop), q.up(10), 0.094, Brass)
              m.line(q.up(9.9), q.up(10.42), 0.51, Ink)
              m.line(q.up(10.4), q.up(10.69), 0.53, Ready)
            }
          }
          m.tube(d.up(2.4), 3, 0.2, Brass)
          m.ring(d.up(2.65), 2.1, 0.55, Ready)
        }
      _ => ()
    }
  } else if e.gate != Open {
    for s in [-5.65, 5.65] {
      m.box(d.add(side.mul(s)).up(2.5), 0.23, 2.5, 0.3, Mint)
    }
  }
}

///|
fn Mesh::hive(m : Mesh, p : V, time : Double, active : Bool) -> Unit {
  m.ring(p.up(0.09), 5, 0.11, Mint)
  m.tube(p.up(0.055), 3.5, 0.05, Slate)
  m.ring(p.up(0.12), 2.95, 0.08, Brass)
  let lane = if p == halls[39].p || p == halls[46].p {
    east.sub(north).unit()
  } else if p == halls[8].p ||
    p == halls[85].p ||
    p == halls[119].p ||
    p == halls[129].p ||
    p == halls[142].p {
    east
  } else {
    north
  }
  for s in [-1.0, 1.0] {
    let side = lane.right().mul(s)
    let a = p.add(side.mul(4))
    if m.eye.near(a.up(1.5), 3.3) {
      continue
    }
    m.box(a.up(1.5), 0.55, 1.5, 1.2, Ink, f=lane)
    m.box(a.up(2), 0.62, 0.22, 1.25, Mint, f=lane)
    let tip = p
      .add(side.mul(if active { 1.65 } else { 2.9 }))
      .up(3.8 + 0.25 * @math.sin(time * 3))
    m.line(a.up(3), tip, 0.26, Brass)
    m.line(tip, tip.up(-0.7), 0.17, Mint)
  }
  if active {
    m.ring(p.up(1.6 + @math.sin(time * 5)), 2.4, 0.05, Mint)
  }
}

///|
priv struct Lot {
  floor : Double
  span : Double
  portals : Array[Bool]
  lifts : Array[Int32]
}

///|
/// Floor supports and door openings are shared by every level of detail.
let lots : Array[Lot] = Array::makei(halls.length(), i => {
  let h = halls[i]
  let mut floor = -90.0
  let mut span = h.radius - 3
  for lower in halls {
    if lower.p.y < h.p.y && lower.p.y > floor && lower.p.flat() == h.p.flat() {
      floor = lower.p.y
      span = h.radius.max(lower.radius) + 1.64
    }
  }
  let lifts = []
  let portals = Array::make(4, false)
  for j, e in roads {
    if e.a != i && e.b != i {
      continue
    }
    if e.bed == Lift {
      lifts.push(j)
    } else {
      let axis = halls[e.other(i)].p.sub(h.p).flat().unit()
      for k in 0..<4 {
        if axis.dot(cardinal(k)) > 0.99 {
          portals[k] = true
        }
      }
    }
  }
  { floor, span, portals, lifts, }
})

///|
/// A wall only opens when it separates the focus and the camera. Fade before
/// the camera touches the wall and keep distant parallel walls intact.
fn Mesh::wall_coverage(m : Mesh, wall : V, f : V, span : Double) -> Double {
  let eye = m.eye.sub(wall).dot(f)
  let focus = m.focus.sub(wall).dot(f)
  let clear = ramp(eye, 0.9, 4.2) * ramp(focus, -1, 1) +
    ramp(-eye, 0.9, 4.2) * ramp(-focus, -1, 1)
  let distance = wall.sub(m.focus).len()
  clear.max(ramp(distance, span + 10, span + 18))
}

///|
fn Mesh::roof_coverage(m : Mesh, h : Hall, height : Double) -> Double {
  let y = h.p.y + height
  let d = m.focus.sub(h.p).flat().len()
  let inside = 1.0 - ramp(d, h.radius, h.radius + 10)
  1 - inside * ramp(m.eye.y - y, -2, 0) * (1.0 - ramp(m.focus.y - y, 0, 4))
}

///|
fn Mesh::hall(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let r = h.radius
  let c = finishes[h.region]
  let lot = lots[i]
  let detail = 1.0 - ramp(p.sub(m.eye).len(), 80, 122)
  let base = if h.region == 2 {
    0x56847f
  } else if h.region >= 5 {
    0x5c5556
  } else {
    0x67747a
  }
  let shaft = i == 16 || lot.lifts.any(j => g.open(j))
  if shaft {
    m.box(p.add(v(0, -0.7, (6 - r) / 2)), r, 0.7, (r + 6) / 2, base)
    m.box(p.add(v(0, -0.7, (16 + r) / 2)), r, 0.7, (r - 16) / 2, base)
    m.box(p.add(v((-16 - r) / 2, -0.7, 11)), (r - 16) / 2, 0.7, 5, base)
    m.box(p.add(v((r - 6) / 2, -0.7, 11)), (r + 6) / 2, 0.7, 5, base)
  } else {
    m.box(p.up(-0.8), r, 0.8, r, base)
  }
  let floor = lot.floor
  let span = lot.span
  if floor < p.y {
    let height = (p.y - floor) / 2
    for x in [-1.0, 1.0] {
      for z in [-1.0, 1.0] {
        let foot = p.add(v(x * span, 0, z * span))
        m.box(foot.up(-height), 1.44, height, 1.44, Slate)
        if floor > -90 {
          let brace = p.add(v(x * (r - 2), -1, z * (r - 2)))
          m.line(foot.up(-4.83), brace, 1.14, c)
          m.box(foot.up(-height * 2 + 1.2), 1.85, 1.2, 1.85, c)
        }
        m.box(foot.up(-2.8), 1.83, 1.4, 1.83, c)
      }
    }
  }
  if detail > 0 {
    m.fade(detail).installation(g, i, h)
  }
  if h.roof > 0 && !shaft {
    let cover = m.roof_coverage(h, h.roof)
    if cover > 0 {
      m.fade(cover).box(p.up(h.roof + 0.3), r, 0.3, r, 0x596368)
    }
  }
  if h.region == 6 {
    m.furnace_roof(g, i, h)
  }
  for k in 0..<4 {
    let f = cardinal(k)
    let side = f.right()
    let wall = p.add(f.mul(r))
    let portal = lot.portals[k]
    let cover = m.wall_coverage(wall, f, r)
    let overhead = h.region == 6 && g.ads && g.slot == 2
    let hgt = if h.roof > 0 {
      h.roof
    } else if h.region == 2 || i is (106..<=111) {
      2.2
    } else {
      7.0
    }
    if cover > 0 {
      let m = m.fade(cover)
      let trim = 1.0 - ramp(wall.sub(m.eye).len(), 54, 92)
      if h.region == 6 && !overhead {
        m.refractory(g, i, wall, f, portal)
      }
      if h.region == 4 && trim > 0 {
        m.fade(trim).arcade(wall, f, r, portal)
      }
      if h.region == 0 && i < 61 && h.roof > 0 && trim > 0 {
        let outside = if portal {
          ramp(m.eye.sub(wall).dot(f), -1, 1)
        } else {
          0.0
        }
        if outside > 0 {
          m.fade(trim * outside).facade(wall, f, r, g.clock)
        }
        if outside < 1 {
          m.fade(trim * (1 - outside)).foundry_wall(h, f, portal, g.clock)
        }
      }
      for sign in [-1.0, 1.0] {
        let span = if portal { 6.0 } else { 0.0 }
        let b = wall.add(side.mul(sign * (r + span) / 2))
        let w = (r - span) / 2
        m.box(b.up(hgt / 2), w, hgt / 2, 0.55, c, f~)
        m.box(b.up(0.7), w, 0.7, 0.82, Slate, f~)
        m.box(b.up(hgt - 0.4), w, 0.45, 0.85, Ink, f~)
        if detail <= 0 {
          continue
        }
        let m = m.fade(detail)
        let post = wall.add(side.mul(sign * (if portal { 6.4 } else { r - 1 })))
        m.box(post.up(hgt / 2), 0.6, hgt / 2, 1, Slate, f~)
        m.box(
          post.up(3.5),
          0.32,
          1.15,
          1.07,
          if portal {
            0xffdf9b
          } else {
            c
          },
          f~,
        )
        if hgt >= 6 {
          for z in [2.8, 4.8] {
            m.box(b.up(z), w, 0.1, 0.65, tint(c, 0.66), f~)
          }
        }
      }
      if portal && hgt > 8 && !overhead {
        m.box(wall.up((hgt + 8) / 2), 6, (hgt - 8) / 2, 0.7, Slate, f~)
      }
    }
    if h.region == 5 {
      m.condenser(
        p.add(f.mul(r - 3)).add(side.mul(r - 3)),
        f,
        if h.roof > 0 {
          7.8
        } else {
          14.5
        },
        g.time,
      )
    }
    if detail <= 0 {
      continue
    }
    let m = m.fade(detail)
    if portal {
      for s in [-4.5, 4.5] {
        m.box(
          wall.add(side.mul(s)).sub(f.mul(5)).up(0.04),
          0.08,
          0.025,
          5,
          Brass,
          f~,
        )
      }
    }
    let corner = p.add(f.mul(r - 3)).add(side.mul(r - 3))
    if h.region == 6 {
      m.tube(corner.up(5), 2.3, 5, 0x4c3931)
      for y in [0.7, 4.9, 8.9] {
        m.tube(corner.up(y), 2.48, 0.24, 0x8b6542)
      }
    } else if h.region == 2 {
      m.rosette(corner, 2.14 + k.to_double() * 0.29)
    } else {
      m.box(corner.up(2.8), 1.3, 2.8, 1.3, Slate)
      m.box(corner.up(5.7), 1.4, 0.22, 1.4, Brass)
    }
  }
  if detail <= 0 {
    return
  }
  let m = m.fade(detail)
  if !shaft {
    for k in -2..<=2 {
      let t = k.to_double() * 6.0
      m.box(p.add(v(t, 0.01, 0)), 0.035, 0.01, r, 0x495860)
      m.box(p.add(v(0, 0.01, t)), r, 0.01, 0.035, 0x495860)
    }
  }
  if i is (40..<=43) || (h.region == 6 && hot_plate(i)) {
    m.grille(p, g.time, i == 42 && g.open(50))
  } else if hot_plate(i) {
    m.box(p.add(v(9.5, 0.03, 7)), 4.5, 0.04, 5, 0xb84b2b)
    for j in 0..<7 {
      m.box(
        p.add(v(9.5, 0.1, 3 + j.to_double() * 1.3)),
        4.5,
        0.03,
        0.25,
        0xff833c,
      )
    }
  }
  if i is (20 | 21 | 23 | 83 | 86 | 90) {
    m.box(p.up(0.02), 9, 0.06, 10, 0x22787c)
    m.lilies(p, g.time)
  }
  if h.hive || i == 51 {
    m.hive(p, g.clock, (g.repair > 0 && g.room == i) || g.dock > 0)
  }
  if h.prize is Some(a) && !g.has(a) && (a != Flower || g.rec.bloom >= 2) {
    let q = h.pickup()
    m.tube(q.up(0.3), 2.2, 0.3, Slate)
    m.ring(q.up(0.64), 1.8, 0.19, Brass)
    if a == Magnet && (g.rec.trolley < 26 || g.delivery > 0) {
      return
    }
    let floating = q.up(2 + 0.27 * @math.sin(g.clock * 3))
    if a == Loop {
      m.jacket(floating, dir(g.clock))
    } else if a == Drive {
      m.drive_unit(floating, dir(g.clock))
    } else if a == Magnet {
      m.horseshoe(floating, dir(g.clock))
    } else if a == FloatKit {
      m.float_kit(floating, dir(g.clock))
    } else if a is (Filter | Flower | Dock) {
      m.garden_part(floating, dir(g.clock), a)
    } else if a is (Phoenix | Band | Nose) {
      m.prototype(floating, dir(g.clock), a)
    } else if a == Mortar || a == Jacket {
      m.crate_part(floating, dir(g.clock), a)
    } else if a is (Laser | Lens | Iris) {
      m.lens_part(floating, dir(g.clock), a)
    } else {
      m.box(floating, 1, 1, 1, Brass, f=dir(g.clock))
    }
    if a != Magnet {
      m.line(q.up(3), q.up(6), 0.06, Ready)
    }
  }
  if i is (36 | 37 | 49) {
    for j in 0..<(if i == 37 { 2 } else { 1 }) {
      let (pos, n) = mirror(i, j, g.rec.mirror)
      m.looking_glass(pos, n, g.p.near(p, 39))
    }
    if i == 49 && !g.feed_ready() {
      m.box(receiver(i), 1.6, 2.8, 3, Slate)
      for j in 0..<4 {
        m.box(
          receiver(i).add(v(-1.62, j.to_double() - 1.5, 0)),
          0.08,
          0.16,
          3,
          Brass,
        )
      }
    } else if i != 37 {
      m.button(
        receiver(i),
        east,
        if g.rec.power[if i == 36 { 43 } else { 59 }] > 0 {
          Mint
        } else {
          0xff84cb
        },
      )
    }
  }
}
