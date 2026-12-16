///|
fn Mesh::horseshoe(m : Mesh, p : V, f : V) -> Unit {
  m.box(p.up(0.93), 1.32, 0.36, 0.46, 0x306eb2, f~)
  for s in [-1.0, 1.0] {
    let arm = p.add(f.right().mul(0.95 * s))
    m.box(arm, 0.38, 0.85, 0.46, 0x306eb2, f~)
    m.box(arm.up(-0.87), 0.39, 0.29, 0.47, 0x72d4ff, f~)
    m.box(arm.up(-0.51), 0.39, 0.08, 0.48, Ink, f~)
  }
}

///|
fn Mesh::shuttle(m : Mesh, g : Game, body : V) -> Unit {
  let p = if g.mode == Ending && g.rec.trolley >= 26 {
    body.add(east.mul((g.sequence - 9) * 4.3 - 26))
  } else {
    body
  }
  let col = if g.rec.trolley >= 26 {
    Mint
  } else if g.rec.switches[2] || g.rec.trolley > 0 {
    Brass
  } else {
    Ready
  }
  m.box(p.up(-0.78), 1.92, 0.38, 1.92, Slate)
  m.shell(p.up(0.41), 1.74, 1.07, 1.74, 0xb3622b, north)
  m.box(p.up(1.48), 1.47, 0.12, 1.47, Ink)
  for j in 0..<4 {
    let f = cardinal(j)
    let q = p.add(f.mul(1.72))
    m.box(q.up(0.14), 1.39, 0.69, 0.11, Ink, f~)
    for s in [-1.0, 1.0] {
      let hub = q.add(f.right().mul(1.12 * s)).up(-1)
      m.line(hub, hub.add(f.mul(0.29)), 0.39, Slate)
      m.line(hub, hub.add(f.mul(0.32)), 0.21, Brass)
      m.box(q.add(f.right().mul(1.07 * s)).up(0.18), 0.08, 0.58, 0.13, col, f~)
    }
    m.line(q.up(0.16), q.up(0.16).add(f.mul(0.23)), 0.61, col)
    m.line(q.up(0.16), q.up(0.16).add(f.mul(0.26)), 0.39, Ink)
    m.line(q.up(0.16), q.up(0.16).add(f.mul(0.29)), 0.24, col)
  }
  m.tube(p.up(1.68), 0.54, 0.11, col)
}

///|
fn Mesh::sidings(m : Mesh, g : Game, p : V) -> Unit {
  let s = g.rec.switches
  let docked = g.rec.trolley >= 26
  m.box(p.up(0.056), 15.5, 0.052, 2.02, Ink)
  for j in -12..<=12 {
    m.box(p.add(v(j.to_double() * 1.21, 0.129, 0)), 0.13, 0.064, 1.92, 0x624c3c)
  }
  for side in [-1.0, 1.0] {
    m.box(p.add(v(0, 0.21, side * 1.3)), 15.3, 0.075, 0.11, 0x98a8ad)
    let a = p.add(east.mul(side * 15.6))
    m.box(a.up(0.76), 0.37, 0.76, 2.25, 0x89452b)
    for k in -2..<=2 {
      m.box(
        a.add(north.mul(k.to_double() * 0.74)).up(1.56),
        0.41,
        0.12,
        0.17,
        if docked {
          Mint
        } else {
          Brass
        },
      )
    }
    let foot = p.add(east.mul(side * 16.6))
    for z in [-13.5, 13.5] {
      let pier = foot.add(north.mul(z))
      m.box(pier.up(7), 1.23, 7, 1.04, 0x28606c)
      for y in [2.0, 6.0, 12.0] {
        m.box(pier.up(y), 1.52, 0.23, 1.38, 0x92512f)
      }
      m.line(pier.up(8.5), pier.up(13.7).sub(east.mul(side * 5.5)), 0.44, Brass)
      m.box(p.add(v(0, 13.7, z)), 17.6, 0.46, 0.62, Slate)
      m.box(p.add(v(side * 8, 13.23, z)), 4.3, 0.09, 0.12, 0xffdf9b)
    }
    m.box(foot.up(13.79), 0.76, 0.48, 15.4, 0xb15d31)
  }
  for j in 0..<2 {
    let q = switch_pos(j)
    let pivot = v(q.x, p.y, q.z - 10)
    let col = if s[j] { Mint } else { Ready }
    m.box(pivot.add(v(0, 0.08, -4.79)), 2.01, 0.068, 2.97, Ink)
    for side in [-1.0, 1.0] {
      m.box(pivot.add(v(1.3 * side, 0.21, -4.6)), 0.11, 0.074, 3.15, 0x98a8ad)
      let f = if s[j] { east } else { north.mul(-1) }
      let tip = pivot.add(f.right().mul(side * 0.54)).up(0.33)
      m.line(tip, tip.add(f.mul(2.75)), 0.14, col)
    }
    m.line(q, pivot.up(0.18).add(north.mul(10)), 0.093, col)
    m.line(pivot.up(0.18).add(north.mul(10)), pivot.up(0.18), 0.097, col)
    m.tube(pivot.up(0.34), 1.1, 0.17, Slate)
    m.tube(pivot.up(0.53), 0.64, 0.078, col)
    m.waymarks(
      pivot.add(v(0, 0.21, -5.06)),
      north.mul(-1),
      if s[j] {
        Slate
      } else {
        Ready
      },
    )
    m.waymarks(
      pivot.add(v(3.52, 0.21, 0)),
      east,
      if s[j] {
        Mint
      } else {
        Slate
      },
    )
  }
  let hook = p.add(v(13, 10.9, 0))
  m.box(hook.up(2.46), 1.34, 0.58, 14.3, 0xb15d31)
  let dest = p.add(east.mul(13))
  m.ring(dest.up(0.31), 2.75, 0.13, if docked { Mint } else { Brass })
  m.line(
    dest.up(0.29),
    p.add(v(19, 0.29, 0)),
    0.11,
    if docked {
      Mint
    } else {
      Brass
    },
  )
}

///|
fn Mesh::dispatch_panel(m : Mesh, g : Game) -> Unit {
  let s = g.rec.switches
  let moving = s[2] || g.rec.trolley > 0
  let stopped = g.blocks.any(b => b.mat == Shuttle && b.phase > 0)
  let msg = if stopped {
    "CLEAR THE RAILS"
  } else if moving {
    if s[2] {
      "HIT SIGNAL TO RECALL"
    } else {
      "RETURNING"
    }
  } else if s[0] && s[1] {
    "HIT THE CART BRAKE"
  } else {
    "HIT TRACK PADDLES"
  }
  m.panel(26, 24, 242, 156, Ink, alpha=0.92)
  m.panel(26, 24, 51, 3, Brass)
  m.engrave(42, 41, "DISPATCH", 12, White)
  let f = dir(g.yaw)
  let center = halls[11].p
  fn mark(q : V) -> V {
    let d = q.sub(center)
    v(147 + d.dot(f.right()) * 2.97, 102 - d.dot(f) * 2.97, 0)
  }
  m.stroke(
    mark(center.sub(east.mul(13))),
    mark(center.add(east.mul(13))),
    2,
    Slate,
  )
  for j in 0..<2 {
    let o = switch_pos(j)
    let a = v(o.x, center.y, center.z)
    let b = mark(a)
    let q = mark(o)
    let c = if s[j] { Mint } else { Ready }
    m.stroke(q, b, 1, c)
    m.stroke(
      b,
      mark(a.add((if s[j] { east } else { north.mul(-1) }).mul(6))),
      2.5,
      c,
    )
    m.circle(q.x, q.y, 4, 1, c)
  }
  let dest = mark(center.add(east.mul(13)))
  let cart = mark(g.rec.shuttle_pos(g.rec.trolley))
  let signal = mark(switch_pos(2))
  m.circle(dest.x, dest.y, 6, 1, Blue)
  m.circle(cart.x, cart.y, 5, 1, Brass)
  m.circle(signal.x, signal.y, 4, 1, if s[2] { Mint } else { Slate })
  let player = mark(g.p)
  if g.p.near(center, 17) {
    m.circle(player.x, player.y, 3, 1, White)
  }
  m.engrave(42, 153, msg, 10, if stopped { Red } else { Ready })
}

///|
/// One gantry spans both buildings. Travel, cross-feed and lowering take
/// place as the player follows the cart's newly opened exit.
fn Mesh::gantry(m : Mesh, g : Game) -> Unit {
  let a = halls[11].p.add(v(13, 13.2, 0))
  let b = halls[12].p.up(13.2)
  let c = b.add(north.mul(8))
  for sign in [-1.0, 1.0] {
    let offset = north.mul(1.01 * sign)
    let rail = a.add(offset)
    m.box(rail.add(east.mul(25.5)), 25.6, 0.42, 0.21, 0xb86a38)
    m.box(rail.add(east.mul(25.5)).up(-0.42), 25.8, 0.12, 0.42, Ink)
    m.box(b.add(v(sign, 0, 4)), 0.26, 0.45, 5, 0xb86a38)
    for j in 0..<12 {
      let q = rail.add(east.mul(j.to_double() * 4.48))
      m.line(q.up(0.38), q.add(east.mul(2.24)).up(1.84), 0.096, Slate)
      m.line(
        q.add(east.mul(2.24)).up(1.84),
        q.add(east.mul(4.48)).up(0.38),
        0.096,
        Slate,
      )
      if j % 2 == 1 {
        m.box(q.up(-0.59), 1.4, 0.071, 0.12, 0xffdf9b)
      }
    }
    m.line(rail.up(1.84), b.add(offset).up(1.84), 0.21, Slate)
  }
  let elapsed = if g.rec.trolley < 26 { 0.0 } else { 3.6 - g.delivery }
  let u = (elapsed / 2.2).min(1)
  let v1 = ((elapsed - 2.2) / 0.56).clamp(min=0, max=1)
  let down = ((elapsed - 2.76) / 0.84).clamp(min=0, max=1)
  let head = a.add(b.sub(a).mul(u * u * (3 - 2 * u))).add(c.sub(b).mul(v1))
  m.box(head.up(-0.84), 1.61, 0.43, 1.57, Slate)
  m.box(head.up(-1.29), 1.45, 0.14, 1.41, 0xc47b32)
  let point = head.up(-3.2 - 8.0 * down)
  let clamp = if elapsed >= 3.6 { head.up(-2.4) } else { point.up(1.41) }
  for s in [-1.0, 1.0] {
    let delta = east.mul(0.79 * s)
    m.line(head.add(delta), clamp.add(delta), 0.092, Brass)
  }
  m.box(clamp, 1.45, 0.16, 0.61, Ink)
  if elapsed < 3.6 {
    m.horseshoe(point, dir(-0.91 + v1 * 0.91))
  }
}

///|
fn Mesh::workshop(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  let p = h.p
  let height = if i == 9 { 8.0 } else { 13.0 }
  let ceiling = if i == 12 { 11.2 } else { height }
  for s in [-1.0, 1.0] {
    let edge = p.add(north.mul(s * 15.8))
    m.box(edge.up(ceiling), 18.5, 0.53, 0.64, 0xac5b34)
    for k in -1..<=1 {
      let rack = edge.add(east.mul(k.to_double() * 12))
      if k == 0 {
        continue
      }
      if m.eye.sub(edge).dot(north) * s > 0 {
        continue
      }
      for side in [-1.0, 1.0] {
        let post = rack.add(east.mul(side * 4.16))
        m.box(post.up(ceiling / 2), 0.41, ceiling / 2, 0.52, 0x2b5260)
        m.line(
          post.up(ceiling - 2.9),
          post.add(east.mul(-side * 2.85)).up(ceiling),
          0.18,
          Brass,
        )
      }
      for level in 0..<(if i == 9 { 2 } else { 3 }) {
        let bed = rack.up(1.85 + level.to_double() * 3.19)
        m.box(bed, 4.21, 0.21, 1.84, Slate)
        m.box(bed.sub(north.mul(1.89 * s)), 3.98, 0.093, 0.1, 0xb86a38)
        if i == 12 {
          m.carrier(bed.up(0.26), level == 0, north.mul(-s))
        } else {
          for j in -1..<=1 {
            if (j + k + level) % 3 == 0 {
              continue
            }
            let bin = bed.add(east.mul(j.to_double() * 2.55)).up(1.29)
            m.box(
              bin,
              1.17,
              1.04,
              1.63,
              if level % 2 == 0 {
                0x975638
              } else {
                0x476071
              },
            )
            for t in [-0.81, 0.81] {
              m.box(bin.add(east.mul(t)), 0.076, 1.08, 1.69, Ink)
            }
            m.box(bin.sub(north.mul(1.66 * s)), 0.44, 0.18, 0.064, 0xd6c5a2)
          }
        }
      }
      m.box(
        rack.up(ceiling - 0.47).sub(north.mul(0.72 * s)),
        2.98,
        0.14,
        0.1,
        0xffdf9b,
      )
    }
  }
  if i == 12 {
    let bay = h.pickup()
    m.ring(bay.up(0.084), 5.7, 0.18, 0x72d4ff)
    for j in 0..<24 {
      let f = dir(j.to_double() * Pi / 12)
      m.box(
        bay.add(f.mul(5.08)).up(0.097),
        0.14,
        0.06,
        0.38,
        if g.has(Magnet) {
          Mint
        } else {
          Brass
        },
        f~,
      )
    }
    if g.has(Magnet) {
      m.waymarks(bay.add(north.mul(7.7)), north, Mint)
    } else {
      m.waymarks(p.add(v(-8, 0, 1)), dir(0.78), Blue)
    }
  } else {
    for x in [-13.0, 0.0, 13.0] {
      let bar = p.add(v(x, height, 0))
      m.box(bar, 0.46, 0.29, 16.7, 0x263b45)
      for j in -4..<4 {
        let a = bar.add(north.mul(4 * j.to_double()))
        m.line(a, a.add(north.mul(2)).up(1.65), 0.114, 0x92522e)
        m.line(
          a.add(north.mul(2)).up(1.65),
          a.add(north.mul(4)),
          0.114,
          0x92522e,
        )
      }
      m.box(bar.up(1.66), 0.41, 0.2, 16.33, Ink)
      for z in [-9.0, 9.0] {
        m.box(bar.add(north.mul(z)).up(-0.36), 0.15, 0.071, 2.54, 0xffdf9b)
      }
    }
    for s in [-1.0, 1.0] {
      m.box(p.add(v(0, 0.067, 4.96 * s)), 18.7, 0.036, 0.16, 0xe5ca8c)
      for j in -5..<=5 {
        m.box(
          p.add(v(j.to_double() * 3.42, 0.067, 5.62 * s)),
          0.13,
          0.039,
          0.44,
          0xe5ca8c,
          f=dir(s * 0.62),
        )
      }
    }
    if i == 10 {
      let tower = p.add(v(-18.5, 8.3, 0))
      m.box(tower, 1.23, 7.4, 6.59, 0x324a56)
      m.impeller(tower.add(east.mul(1.26)), east, 5.46, -g.clock * 0.81)
      m.waymarks(p.add(v(0, 0, -13)), north.mul(-1), Brass)
    }
  }
}
