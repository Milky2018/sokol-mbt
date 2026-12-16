///|
/// The unused lots between playable buildings carry the distant refineries.
/// Keep the foundations on the city grid so parallax is consistent on returns.
fn Mesh::basin(m : Mesh) -> Unit {
  m.instance(
    BoxMesh,
    m.eye,
    east.mul(540),
    vertical.mul(540),
    north.mul(540),
    0xb8c9d1,
    finish=Sky,
  )
  m.box(v(64, -91, -64), 600, 1, 600, 0x435d61)
  for z in -9..<=6 {
    for x in -7..<=9 {
      let p = v(x.to_double() * 64, 0, z.to_double() * 64)
      let visible = m.visibility(p.up(6), v(30, 98, 24))
      if visible <= 0 || halls.any(h => h.p.flat() == p) {
        continue
      }
      let m = m.fade(visible)
      let seed = ((x + 8) * 53 + (z + 11) * 91 + (x + 8) * (z + 11) * 67) % 197
      let height = seed.to_double() * 0.36 - 9
      let q = p.add(
        v((seed % 17).to_double() - 8, height, (seed % 23).to_double() - 11),
      )
      let width = 8.0 + (seed % 9).to_double()
      let c = if seed % 2 == 0 { 0x544745 } else { 0x48585b }
      m.box(q.up(-(height + 90) / 2), width, (height + 90) / 2, 11, c)
      m.box(q.up(-2), width + 1, 1, 12, Ink)
      if seed % 4 == 1 {
        m.box(q.up(6), 1, 8, 1, 0xb66334)
        m.box(q.up(11), 20, 0.59, 1.3, 0xab6d39)
        m.line(q.add(v(-13, 11, 0)), q.up(18), 0.18, Ink)
        m.line(q.add(v(19, 11, 0)), q.up(18), 0.18, Ink)
        m.line(q.add(v(18, 11, 0)), q.add(v(18, -4, 0)), 0.11, Ink)
        m.box(q.add(v(-14, 10, 0)), 3, 1.6, 1.8, Slate)
      } else {
        for j in 0..<(seed % 3 + 1) {
          let a = q.add(v(j.to_double() * 6 - 6, 0, 4))
          let rise = 12.0 + (seed % 7).to_double() * 3
          m.tube(a.up(rise / 2), 2.18, rise, c)
          m.tube(a.up(rise - 2), 2.4, 1.3, 0xb17a54)
          m.tube(a.up(rise), 2.48, 0.48, Ink)
        }
      }
      let windows = 1.0 - ramp(p.sub(m.eye).flat().len(), 130, 185)
      if windows > 0 {
        let m = m.fade(windows)
        for side in [-1.0, 1.0] {
          for j in 0..<6 {
            let b = q.add(v(side * width, -6 - j.to_double() * 5, 0))
            m.box(b, 0.4, 0.48, 9, Ink)
            for k in 0..<5 {
              let light = if (k * 5 + seed + j) % 7 == 0 {
                0xffe0a1
              } else {
                0x6c7975
              }
              m.box(
                b.add(v(side * 0.5, 0, k.to_double() * 3.6 - 7)),
                0.08,
                0.32,
                1.26,
                light,
              )
            }
          }
        }
      }
    }
  }
}

///|
/// Frame the factory entrance from outside. The actual opening begins at
/// +/-6. Keep the framing and steam mains clear of both vehicle and camera.
fn Mesh::facade(m : Mesh, wall : V, f : V, r : Double, time : Double) -> Unit {
  let x = f.right()
  fn at(u : Double, h : Double, d : Double) -> V {
    wall.add(x.mul(u)).up(h).add(f.mul(d))
  }
  m.box(at(0, 8.55, 1.2), 7, 0.46, 1.46, 0x293638, f~)
  m.box(at(0, 8.37, 2.69), 6.82, 0.23, 0.08, 0xaf7134, f~)
  for k in -8..<=8 {
    let u = k.to_double() * 0.77
    m.line(at(u - 0.2, 8.18, 2.77), at(u + 0.16, 8.57, 2.77), 0.137, 0x222a2f)
  }
  for s in [-1.0, 1.0] {
    let j = s * 7.38
    m.box(at(j, 6.4, 1.06), 0.67, 8.4, 0.75, 0x273c42, f~)
    m.box(at(j, 8.7, 1.91), 0.43, 6.4, 0.15, 0xae542e, f~)
    for y in [2.2, 6.6, 9.3, 12.8, 15.22] {
      m.box(at(j, y, 1.4), 0.88, 0.22, 0.84, 0x616260, f~)
    }
    m.box(at(s * 12.4, 7.9, 0.65), 3.5, 2.43, 0.16, Ink, f~)
    for row in 0..<3 {
      for k in 0..<5 {
        let b = at(
          s * (9.75 + k.to_double() * 1.31),
          6.6 + row.to_double() * 1.32,
          0.88,
        )
        m.box(
          b,
          0.59,
          0.58,
          0.06,
          if (k + row) % 4 == 0 {
            0x995333
          } else {
            0xf6ab56
          },
          f~,
        )
      }
    }
    for k in 0..<3 {
      let y = 1.05 + k.to_double() * 1.17
      let u = s * (9.4 + k.to_double() * 1.37)
      m.line(at(s * r, y, 1), at(u, y, 1), 0.42, 0x50646a)
      m.line(at(u, y, 1), at(u, -22, 1), 0.42, 0x50646a)
      for h in [-3.0, -9.0, -15.0] {
        m.tube(at(u, h, 1), 0.55, 0.31, 0xa4663d)
      }
    }
    m.line(at(s * 16.6, -6, 1), at(s * 16.6, 16, 1), 0.52, 0x384955)
    m.line(at(j, 10, 1.5), at(s * 3.9, 14, 1.5), 0.22, 0xb26a39)
    m.line(at(s * 3.6, 9.5, 1), at(s * 5.1, 9.5, 1), 0.14, 0xffe0a1)
  }
  m.box(at(0, 15.5, 0.8), r, 0.55, 1.24, Ink, f~)
  for i in -5..<=5 {
    m.box(at(i.to_double() * 3.6, 16.99, 1.84), 0.072, 1.02, 0.072, Ink, f~)
  }
  for y in [17.1, 17.96] {
    m.line(at(-18, y, 1.84), at(18, y, 1.84), 0.089, 0xa67c41)
  }
  m.impeller(at(0, 11.93, 0.86), f, 2.34, time * 0.85)
}
