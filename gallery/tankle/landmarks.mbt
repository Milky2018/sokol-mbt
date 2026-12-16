///|
/// The collector drains into two settling pots. Leave the lane between them open.
fn Mesh::ladle(m : Mesh, p : V, t : Double, done_ : Bool) -> Unit {
  let col = if done_ { Mint } else { 0xff833c }
  for z in [-11.0, 11.0] {
    let a = p.add(v(-15.5, 0, z))
    if m.eye.x < a.x {
      continue
    }
    m.tube(a.up(1.2), 2.38, 1.2, 0x573939)
    for y in [0.3, 1.9, 2.45] {
      m.tube(a.up(y), 2.54, 0.16, Slate)
    }
    m.ring(a.up(2.66), 2.25, 0.19, Brass)
    m.tube(a.up(2.64), 2.11, 0.07, col)
    m.tube(a.up(9.8), 2.2, 1.85, 0x83412d)
    for y in [8.07, 9.3, 11.26] {
      m.tube(a.up(y), 2.35, 0.19, Ink)
    }
    m.line(a.up(7.8), a.up(7.43), 1.15, Brass)
    m.line(a.up(7.43), a.up(2.61), 0.64 + 0.085 * @math.sin(t * 7), col)
    for j in 0..<28 {
      let n = j.to_double()
      let phase = t * (0.77 + n * 0.013) + n * 0.413
      let k = phase - phase.floor()
      let d = dir(n * 5.34)
      let fleck = if j % 2 == 0 {
        a.add(d.mul(0.66)).up(7.4 - 4.5 * k * k)
      } else {
        a.add(d.mul(0.65 + k * 1.48)).up(2.8 + 3.9 * k * (1 - k))
      }
      m.line(fleck, fleck.up(0.17), 0.061, 0xffdf9b)
    }
    let feed = a.add(east.mul(13)).up(10.48)
    m.line(a.up(10.48), feed, 0.72, 0x714636)
    m.line(feed, feed.up(1.72), 0.75, Ink)
    for j in 1..<5 {
      m.line(
        feed.sub(east.mul(j.to_double() * 2.6)),
        feed.sub(east.mul(j.to_double() * 2.6 + 0.32)),
        0.84,
        Brass,
      )
    }
  }
}

///|
/// A sequence of induction arches leads west after the first uphill belt.
fn Mesh::induction(m : Mesh, g : Game, p : V) -> Unit {
  let west = east.mul(-1)
  for j in -2..<=2 {
    let a = p.add(west.mul(j.to_double() * 7))
    let lit = g.has(Drive) && g.p.near(a, 9)
    let c = if lit { Mint } else { Brass }
    m.waymarks(a, west, c)
    for s in [-1.0, 1.0] {
      let side = north.mul(s)
      let base = a.add(side.mul(16))
      let cover = m.wall_coverage(base, side, 12)
      if cover <= 0 {
        continue
      }
      let m = m.fade(cover)
      let shoulder = base.up(6.7)
      let crown = a.add(side.mul(7.6)).up(12.6)
      m.box(base.up(3.43), 0.94, 3.41, 1.12, 0x365264)
      m.line(shoulder, crown, 1.04, 0x985b36)
      m.line(shoulder.up(-1.21), crown.up(-1.21), 0.19, c)
      m.box(crown, 1.31, 1.2, 1.31, Ink)
      m.box(crown.up(-1.21), 0.85, 0.16, 1.12, c)
      for n in 0..<4 {
        let lamp = base.sub(side.mul(1.13)).up(n.to_double() + 1.5)
        m.box(lamp, 0.62, 0.15, 0.08, if lit || n == 0 { c } else { Slate })
      }
    }
    m.box(a.up(12.62), 0.81, 0.69, 7.87, Slate)
    m.box(a.up(11.88), 0.27, 0.12, 5.31, c)
  }
  for z in [-4.8, 4.8] {
    m.box(p.add(v(0, 0.061, z)), 18.5, 0.051, 0.28, Ink)
    for j in 0..<20 {
      let phase = g.clock * 2.2 + j.to_double()
      let x = 18.0 - 1.8 * (phase - 20 * (phase / 20).floor())
      m.box(p.add(v(x, 0.124, z)), 0.52, 0.037, 0.13, Mint)
    }
  }
}

///|
fn Mesh::return_tower(m : Mesh, p : V, t : Double) -> Unit {
  let a = p.sub(east.mul(22))
  for sign in [-1.0, 1.0] {
    let foot = a.add(north.mul(9 * sign))
    m.box(foot.up(10.2), 2.1, 16.5, 1.5, 0x763e2e)
    m.box(foot.up(26.82), 2.41, 0.53, 2, Slate)
    m.tube(foot.up(28.0), 0.39, 0.67, 0xff833c)
    for j in 0..<6 {
      let joint = foot.up(j.to_double() * 4.36)
      m.box(joint, 2.3, 0.38, 1.68, Ink)
      m.line(joint, joint.sub(north.mul(9 * sign)).up(4.36), 0.26, 0xb36a37)
    }
  }
  let cap = a.up(24.9)
  m.box(cap, 2.5, 1.3, 11, 0xbf7536)
  for z in [-4.5, 4.5] {
    m.flywheel(cap.add(v(2.52, 0, z)), east, t * 0.48)
  }
  let lift = a.up(12.1 + 4 * @math.sin(t * 0.49))
  m.box(lift, 2.4, 2.81, 6.4, 0x94523a)
  for j in -4..<=4 {
    let q = lift.add(north.mul(j.to_double() * 1.45))
    m.box(q.add(east.mul(2.42)), 0.13, 2.62, 0.17, Ink)
    if j % 2 == 0 {
      m.line(q, cap.add(north.mul(j.to_double() * 1.45)), 0.11, Brass)
    }
  }
  m.box(lift.add(v(2.52, -2.18, 0)), 0.15, 0.12, 5.91, 0xffdf9b)
  m.waymarks(p.add(v(13, 0, 0)), east.mul(-1), Brass)
  m.waymarks(p.up(0.06), dir(Pi * 1.25), Ready)
  m.waymarks(p.sub(north.mul(12)), north.mul(-1), Ready)
}

///|
fn Mesh::gallery_windows(m : Mesh, p : V, t : Double) -> Unit {
  for sign in [-1.0, 1.0] {
    let side = east.mul(sign)
    let ledge = p.add(side.mul(14.82)).up(8.74)
    let cover = m.wall_coverage(ledge, side, 15)
    if cover <= 0 {
      continue
    }
    let m = m.fade(cover)
    m.box(ledge, 2.6, 0.47, 14.5, 0x313b42)
    m.box(ledge.sub(side.mul(2.61)), 0.13, 0.096, 14.2, Brass)
    m.box(ledge.up(5.52), 2.65, 0.66, 14.5, 0x83412d)
    for j in -4..<=4 {
      let q = ledge.add(north.mul(j.to_double() * 3.12)).sub(side.mul(1.7))
      m.box(
        q.up(2.78),
        0.21,
        2.18,
        1.51,
        if j % 3 == 0 {
          0x213547
        } else {
          0x477882
        },
      )
      m.box(q.up(2.73).sub(side.mul(0.28)), 0.16, 2.27, 0.123, Ink)
      m.box(q.up(3.96).sub(side.mul(0.25)), 0.09, 0.095, 1.53, Ink)
      let panel = q.up(1.18).sub(side.mul(0.57))
      m.box(panel, 0.37, 0.62, 1.42, 0x374552)
      for k in 0..<3 {
        let led = panel
          .sub(side.mul(0.4))
          .add(north.mul(k.to_double() * 0.55 - 0.53))
        m.box(
          led,
          0.075,
          0.091,
          0.19,
          if @math.sin(t * 3 + j.to_double() + k.to_double()) > 0 {
            Mint
          } else {
            Slate
          },
        )
      }
    }
  }
}

///|
/// Exposed transmission at the exchange. The copper crane faces freight,
/// the two hanging blue shoes mark the entrance to the workshop.
fn Mesh::exchange(m : Mesh, p : V, t : Double) -> Unit {
  let rear = p.sub(north.mul(20.8))
  for s in [-1.0, 1.0] {
    let pillar = rear.add(east.mul(9.1 * s))
    m.box(pillar.up(8.1), 1.28, 8.1, 1.72, 0x28606c)
    for y in [1.2, 7.2, 15.3] {
      m.box(pillar.up(y), 1.54, 0.47, 1.96, 0x754632)
    }
    m.box(pillar.add(v(0, 4.11, 1.76)), 0.25, 2.11, 0.13, Mint)
    let shaft = pillar.up(11.34).add(north.mul(1.8))
    m.box(shaft, 3.71, 3.68, 0.35, 0x2a3c44)
    m.flywheel(shaft.add(north.mul(0.37)), north, t * 0.47 * s)
    m.line(shaft.up(4.25), shaft.add(v(8.98 * s, -4.1, 0)), 0.63, 0x27606c)
    m.line(
      shaft.up(4.25).add(north.mul(0.62)),
      shaft.add(v(8.98 * s, -4.1, 0.62)),
      0.12,
      Brass,
    )
  }
  m.box(rear.up(15.9), 11, 0.66, 1.54, Ink)
  m.box(rear.add(v(0, 15.9, 1.61)), 10.4, 0.11, 0.1, Brass)
  m.impeller(rear.add(v(0, 11.99, 0.13)), north, 3.73, -t * 0.76)
  for s in [-1.0, 1.0] {
    let axis = east.mul(s)
    let q = p.add(axis.mul(20.7))
    let rust = s > 0
    let paint = if rust { 0xb35b2f } else { 0x28606c }
    let c = if rust { Brass } else { 0x72d4ff }
    let cover = m.wall_coverage(q, axis, 10)
    if cover > 0 {
      let m = m.fade(cover)
      for sign in [-1.0, 1.0] {
        let col = q.add(north.mul(7.15 * sign))
        m.box(col.up(6.4), 1.34, 6.51, 0.91, paint)
        m.box(col.up(4.68).sub(axis.mul(1.38)), 0.12, 1.55, 0.27, c)
        m.line(
          col.up(8.34),
          col.up(12.32).sub(north.mul(3.89 * sign)),
          0.38,
          Ink,
        )
      }
      m.box(q.up(12.67), 1.44, 0.73, 9.1, paint)
      let pulley = q.up(11.88).add(north.mul(2.38 * @math.sin(t * 0.55)))
      m.box(pulley, 0.92, 0.45, 2.24, Slate)
      for sign in [-1.0, 1.0] {
        let end = pulley.add(north.mul(1.45 * sign))
        m.line(end, end.up(-2.94), 0.094, Ink)
        m.box(end.up(-2.87), 0.75, 0.43, 0.37, c)
        if !rust {
          m.box(end.up(-2.02), 0.72, 0.76, 0.34, 0x335fa5)
        }
      }
      if rust {
        m.box(pulley.up(-2.86), 0.78, 0.26, 1.1, paint)
      } else {
        m.box(pulley.up(-1.35), 0.74, 0.33, 1.7, 0x335fa5)
      }
    }
    for sign in [-1.0, 1.0] {
      let lane = p.add(north.mul(3 * sign))
      m.line(
        lane.add(axis.mul(4.21)).up(0.082),
        lane.add(axis.mul(21)).up(0.082),
        0.097,
        c,
      )
    }
    m.waymarks(p.add(axis.mul(12)), axis, c)
  }
}
