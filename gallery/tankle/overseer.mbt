///|
/// The two side stations run offset cycles. Once both are gone the
/// central inspection head takes over with its own, faster rhythm.
priv struct Station {
  mut delay : Double
  mut warn : Double
  mut open : Double
  mut target : V
  mut phase : Int32
}

///|
fn station(delay : Double, phase : Int32) -> Station {
  { delay, warn: 0, open: 0, target: zero, phase, }
}

///|
fn Enemy::open_side(f : Enemy, i : Int32) -> Bool {
  f.sides[i] > 0 && f.stations[i].open > 0
}

///|
fn Enemy::active_station(f : Enemy, i : Int32) -> Bool {
  if i == 2 {
    !f.armored()
  } else {
    f.sides[i] > 0
  }
}

///|
fn Enemy::hub(f : Enemy, i : Int32) -> V {
  let p = f.center().add(f.facing.mul(1.57))
  if i == 2 {
    p.up(0.57)
  } else {
    p.add(f.facing.right().mul(if i == 0 { -2.59 } else { 2.59 }))
  }
}

///|
fn Enemy::marks(f : Enemy, i : Int32) -> Array[V] {
  let s = f.stations[i]
  let axis = s.target.sub(f.p).flat().unit()
  match s.phase % 4 {
    0 | 2 => {
      let d = s.target.up(1.2).sub(f.hub(i)).unit()
      let angle = if s.phase % 4 == 0 { 0.184 } else { 0.31 }
      let count = if i == 2 { 5 } else { 3 }
      Array::makei(count, j => {
        let delta = (j - count / 2).to_double() * angle
        f.hub(i).add(d.add(d.flat().right().mul(delta)).unit().mul(54))
      })
    }
    1 =>
      [
        s.target,
        s.target.add(axis.right().mul(5.45)),
        s.target.sub(axis.right().mul(5.45)),
      ]
    _ => [s.target, s.target.add(axis.mul(5.7)), s.target.sub(axis.mul(5.7))]
  }
}

///|
fn Game::inspect_floor(g : Game, f : Enemy, id : Int32, dt : Double) -> Unit {
  let delta = g.p.sub(f.p).yaw() - f.facing.yaw()
  let turn = @math.atan2(@math.sin(delta), @math.cos(delta))
  let speed = if f.armored() { 0.46 } else { 0.93 }
  f.facing = dir(f.facing.yaw() + turn.clamp(min=-speed * dt, max=speed * dt))
  for i, s in f.stations {
    if !f.active_station(i) {
      continue
    }
    s.open = (s.open - dt).max(0)
    if s.warn > 0 {
      s.warn = (s.warn - dt).max(0)
      if s.warn > 0.74 {
        s.target = g.p
      }
      if s.warn == 0 {
        let a = f.hub(i)
        for q in f.marks(i) {
          if s.phase % 2 == 0 {
            g.launch(a, q, 2.7, 0, 5, id)
          } else {
            g.launch(a, q, 1.18, 10, 10, id)
          }
        }
        g.spark(a, Ready, 1.35)
        g.sound(3, at=a)
        s.phase += 1
        s.open = 1.35
        s.delay = if i == 2 {
          0.97
        } else if f.sides[1 - i] <= 0 {
          1.66
        } else {
          2.52
        }
      }
    } else {
      s.delay -= dt
      if s.delay <= 0 {
        s.warn = if i == 2 { 1.05 } else { 1.23 }
        s.target = g.p
        g.sound(1, at=f.hub(i))
      }
    }
  }
}

///|
fn Mesh::overseer(m : Mesh, f : Enemy, g : Game) -> Unit {
  let p = f.p
  let a = f.facing
  let r = a.right()
  let c = f.center()
  let enamel = if f.flash > 0 { White } else { 0xb8c9d1 }
  let light = if f.armored() { 0xed752e } else { Mint }
  m.tube(p.up(0.29), 3.57, 0.28, Ink)
  m.ring(p.up(0.58), 3.11, 0.15, Brass)
  m.tube(p.up(0.91), 2.64, 0.59, Slate)
  for j in 0..<8 {
    let d = dir(j.to_double() * Pi / 4)
    let q = p.add(d.mul(2.78))
    m.box(q.up(0.81), 0.64, 0.39, 0.62, 0x985226, f=d)
    m.box(q.up(1.21), 0.53, 0.08, 0.53, Ink, f=d)
  }
  m.box(c, 2.21, 0.99, 1.73, Ink, f=a)
  for sign in [-1.0, 1.0] {
    let s = r.mul(sign)
    let foot = p.add(s.mul(2.82)).sub(a.mul(1.75))
    let shoulder = foot.up(3.69).add(a.mul(1.13))
    m.line(foot.up(0.81), shoulder, 0.39, Brass)
    m.line(shoulder, c.up(1.69), 0.47, Slate)
    m.box(shoulder, 0.69, 0.59, 0.74, enamel, f=a)
    for j in 0..<5 {
      let rib = c.add(s.mul(1.91)).up(j.to_double() * 0.42)
      m.box(rib, 0.4, 0.103, 1.44, Slate, f=a)
    }
  }
  let crown = p.up(4.71 + 0.16 * @math.sin(g.clock * 3))
  m.tube(c.up(1.73), 1.35, 0.93, Ink)
  m.tube(crown, 1.91, 0.51, enamel)
  m.ring(crown.up(0.46), 1.93, 0.109, Brass)
  m.tube(crown.up(0.76), 1.35, 0.27, Slate)
  for j in 0..<12 {
    let d = dir(j.to_double() * Pi / 6 + g.time)
    m.box(crown.add(d.mul(1.87)), 0.32, 0.18, 0.12, light, f=d)
  }
  let lens = f.hub(2)
  m.line(lens, lens.add(a.mul(0.6)), 1.29, Ink)
  m.line(lens.add(a.mul(0.55)), lens.add(a.mul(0.74)), 1.1, Brass)
  m.line(lens.add(a.mul(0.72)), lens.add(a.mul(0.78)), 0.89, light)
  m.line(lens.add(a.mul(0.74)), lens.add(a.mul(0.85)), 0.41, Ink)
  if f.armored() {
    for j in [-1.0, 0.0, 1.0] {
      m.box(lens.add(a.mul(0.98)).up(j * 0.75), 1.14, 0.29, 0.15, Slate, f=a)
    }
  }
  for i, s in f.stations {
    let hub = f.hub(i)
    if i != 2 {
      if f.sides[i] <= 0 {
        m.line(hub.sub(a), hub, 1.25, Ink)
        m.line(hub, hub.add(a.mul(0.1)), 0.85, 0x573126)
        for j in -2..<=2 {
          m.box(hub.up(j.to_double() * 0.38), 0.83, 0.11, 0.25, Slate, f=a)
        }
        continue
      }
      let recoil = (s.open - 1.04).max(0)
      let rotor = hub.sub(a.mul(recoil * 2))
      m.box(rotor.sub(a), 1.18, 1.73, 1.44, enamel, f=a)
      m.line(rotor.sub(a.mul(0.38)), rotor.add(a.mul(0.48)), 1.25, Ink)
      m.line(rotor.add(a.mul(0.45)), rotor.add(a.mul(0.58)), 1.03, Mint)
      for j in 0..<6 {
        let angle = j.to_double() * Pi / 3 + g.time * 3.5
        let pin = rotor
          .add(r.mul(@math.cos(angle) * 0.69))
          .up(@math.sin(angle) * 0.69)
        m.line(pin.add(a.mul(0.57)), pin.add(a.mul(0.68)), 0.14, Ink)
      }
      let lift = (s.open * 8).min(1)
      for sign in [-1.0, 1.0] {
        let jaw = rotor.add(a.mul(0.87)).up(sign * (0.67 + lift))
        m.box(jaw, 1.28, 0.646, 0.19, 0xc96a26, f=a)
        m.box(
          jaw.add(a.mul(0.22)),
          1.06,
          0.116,
          0.064,
          if s.warn > 0 {
            Ready
          } else {
            Ink
          },
          f=a,
        )
      }
    }
    if s.warn > 0 && f.active_station(i) {
      let color = if s.warn > 0.46 { Red } else { Ready }
      if s.phase % 2 == 0 {
        for q in f.marks(i) {
          let edge = g.obstruction(hub, q).unwrap_or(q)
          m.line(hub, edge, if g.ads { 0.022 } else { 0.051 }, color)
        }
      } else {
        for q in f.marks(i) {
          m.ring(q.up(0.19), 3.32, 0.15, color)
          m.ring(q.up(0.21), s.warn * 2.47, 0.11, Ready)
        }
      }
    }
  }
  if f.vent > 0 {
    m.ring(p.up(0.21), 6, 0.17, Red)
  }
}

///|
fn Mesh::overseer_hud(m : Mesh, f : Enemy) -> Unit {
  m.panel(363, 56, 554, 52, Ink, alpha=0.89)
  m.engrave(
    571,
    72,
    if f.armored() {
      "OVERSEER"
    } else {
      "OPEN CORE"
    },
    13,
    if f.armored() {
      White
    } else {
      Mint
    },
  )
  for i in 0..<2 {
    let x = if i == 1 { 380.0 } else { 744.0 }
    let s = f.stations[i]
    let color = if f.sides[i] <= 0 {
      Slate
    } else if s.open > 0 {
      Mint
    } else if s.warn > 0 {
      Ready
    } else {
      Brass
    }
    m.panel(x, 72, 156, 9, Slate)
    m.panel(x, 72, 156 * f.sides[i] / 10, 9, color)
    if f.open_side(i) {
      m.panel(x, 88, 156 * s.open / 1.35, 4, Mint)
    }
  }
}
