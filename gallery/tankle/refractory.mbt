///|
fn furnace_ceiling(i : Int32) -> Double {
  match i {
    44 => 14.8
    // The casting line is only two levels above these rooms.
    47 | 55 => 14.2
    51 => 23.0
    _ => if halls[i].roof > 0 { halls[i].roof } else { 18.8 }
  }
}

///|
/// Tall buttresses carry the arch above the feed lane. The two hot
/// galleries face the service floor on either side of the door reveal.
fn Mesh::refractory(
  m : Mesh,
  g : Game,
  i : Int32,
  wall : V,
  f : V,
  portal : Bool,
) -> Unit {
  let h = halls[i]
  let r = f.right()
  let span = h.radius
  let dark = g.rec.won[50] && (i == 50 || i == 51)
  let hot = if dark { 0x754734 } else { 0xff833c }
  let top = furnace_ceiling(i)
  let lintel = wall.up(8.08)
  m.box(wall.up((7.9 + top) / 2), span, (top - 7.9) / 2, 0.98, 0x251f22, f~)
  let detail = 1.0 - ramp(wall.sub(m.eye).len(), 68, 106)
  if detail <= 0 {
    return
  }
  let m = m.fade(detail)
  if portal {
    m.box(lintel, 7.28, 0.44, 1.31, 0x483b38, f~)
    m.box(lintel.up(0.23), 5.96, 0.13, 1.37, Brass, f~)
  } else {
    m.box(wall.up(4.3), 7.7, 4.3, 0.931, 0x352c2c, f~)
    m.box(wall.up(4.4), 5.68, 3.6, 1.07, Ink, f~)
    for k in -3..<=3 {
      let slot = wall.add(r.mul(k.to_double() * 1.48)).sub(f.mul(1.11))
      m.box(slot.up(4.4), 0.58, 3.21, 0.08, 0x783826, f~)
      m.box(slot.up(4.4), 0.28, 3.04, 0.09, hot, f~)
    }
    for k in 0..<6 {
      m.box(
        wall.up(1.74 + k.to_double() * 1.08),
        5.66,
        0.24,
        1.29,
        0x342d30,
        f~,
      )
    }
  }
  let close = 1.0 - ramp(wall.up(6).sub(m.eye).len(), 42, 60)
  for s in [-1.0, 1.0] {
    let base = wall.add(r.mul(7.61 * s)).sub(f.mul(0.36))
    let knee = base.up(8.24)
    let joint = wall.add(r.mul(s * 4.21)).up(12.8)
    m.box(base.up(4.26), 0.92, 4.26, 0.76, 0x4a3b35, f~)
    m.box(base.up(1.07), 1.04, 1.07, 0.86, 0x252632, f~)
    m.line(knee, joint, 0.91, 0x754d39)
    m.line(joint, wall.up(14.06), 0.91, 0x754d39)
    m.line(knee.sub(f), joint.sub(f), 0.24, 0xb67d45)
    m.line(joint.sub(f), wall.sub(f).up(14.06), 0.24, 0xb67d45)
    for a in [2.2, 7.43] {
      m.box(base.up(a), 1.05, 0.18, 0.91, Brass, f~)
    }
    let width = (span - 11.16) * 0.5
    let grate = wall.add(r.mul((9.17 + width) * s)).sub(f.mul(0.8))
    m.box(grate.up(3.22), width, 2.82, 0.21, 0x23191d, f~)
    m.box(grate.up(3.06), width - 0.47, 1.96, 0.27, hot, f~)
    m.box(grate.up(6.53), width + 0.61, 0.61, 0.96, 0x4a3533, f~)
    m.box(grate.up(1.25), width + 0.13, 1.06, 0.72, 0x33272c, f~)
    let count = width.to_int()
    for j in 0..<=count {
      let off = (j.to_double() / count.to_double() - 0.5) * (2 * width - 1.18)
      let rib = grate.add(r.mul(off))
      m.box(rib.up(3.69), 0.61, 2.48, 0.56, 0x48312e, f~)
      if close > 0 {
        let m = m.fade(close)
        m.box(rib.up(3.77), 0.14, 2.41, 0.65, 0x87634a, f~)
        for y in [2.54, 5.56] {
          m.box(rib.up(y), 0.36, 0.14, 0.68, Ink, f~)
        }
        if !dark {
          let t = g.time * 0.53 + j.to_double() * 0.68
          let u = t - t.floor()
          let ember = rib
            .sub(f.mul(0.81 + u * 0.66))
            .up(2.42 + u * 5.3)
            .add(r.mul(0.76 + 0.17 * @math.sin(7 * t)))
          m.line(ember, ember.up(0.17), 0.048 * (1 - u), 0xffe0a1)
        }
      }
    }
    for j in 0..<3 {
      let shaft = grate.add(r.mul((j.to_double() - 1) * width * 0.68))
      m.tube(shaft.up(11), 0.83, 4.2, if j == 1 { 0x9e6640 } else { 0x443436 })
      m.tube(shaft.up(8.21), 0.97, 0.24, Brass)
      m.tube(shaft.up(12.6), 0.97, 0.24, Brass)
    }
  }
}

///|
fn Mesh::furnace_roof(m : Mesh, g : Game, i : Int32, h : Hall) -> Unit {
  if i is (44 | 52) || h.roof > 0 {
    return
  }
  let p = h.p
  let height = furnace_ceiling(i)
  let cover = m.roof_coverage(h, height)
  if cover <= 0 {
    return
  }
  let m = m.fade(cover)
  m.box(p.up(height + 0.33), h.radius, 0.3, h.radius, 0x28242a)
  let detail = 1.0 - ramp(p.sub(m.eye).len(), 74, 112)
  if detail <= 0 {
    return
  }
  let m = m.fade(detail)
  let crown = p.up(height - 1.5)
  m.tube(crown.up(0.93), 6.66, 0.96, 0x433536)
  m.ring(crown, 5.34, 0.25, Brass)
  m.ring(
    crown.up(-0.09),
    4.47,
    0.12,
    if g.rec.won[50] {
      Mint
    } else {
      0xfd9f57
    },
  )
  for j in 0..<8 {
    let a = dir(Pi * j.to_double() / 4)
    let q = crown.add(a.mul(5.71))
    let edge = p.add(a.mul(h.radius)).up(13.87)
    m.line(q, edge, 0.76, 0x43383b)
    m.line(q.up(-0.83), edge.up(-0.83), 0.3, 0xb5784a)
  }
}
