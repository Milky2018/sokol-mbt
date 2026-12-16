///|
/// Inspect the submitted instance, so a replacement block at the same
/// distance cannot pass by merely keeping the instance count nonzero.
fn Mesh::has_solid(m : Mesh, model : Int32, center : V) -> Bool {
  let batch = m.instances[model]
  for k = 0; k < batch.length(); k = k + 16 {
    if batch[k] == Float::from_double(center.x) &&
      batch[k + 1] == Float::from_double(center.y) &&
      batch[k + 2] == Float::from_double(center.z) &&
      batch[k + 11] == 1 {
      return true
    }
  }
  false
}

///|
test "hall silhouette and bridge survive former distance cutoffs" {
  let g = fixture()
  let h = halls[0]
  let bridge = roads[0].point(0.5)
  for distance in [83.9, 84.1, 229.9, 230.1] {
    let eye = h.p.sub(east.mul(distance))
    let m = camera(eye, eye.add(east.mul(13)))
    m.scene(g)
    assert_true(m.has_solid(BoxMesh, h.p.up(h.roof + 0.3)))
    assert_true(
      m.has_solid(BoxMesh, h.p.add(v((h.radius + 6) / 2, 8, h.radius))),
    )
  }
  for distance in [117.9, 118.1, 230.1] {
    let eye = bridge.sub(east.mul(distance))
    let m = camera(eye, eye.add(east.mul(13)))
    m.scene(g)
    assert_true(m.has_solid(PanelMesh, bridge))
  }
}

///|
test "visibility includes an offscreen center until the entire extent leaves view" {
  let m = camera(zero, north, zoom=2)
  let half = v(20, 18, 20)
  assert_eq(m.visibility(v(151, 0, 165), half), 1.0)
  assert_eq(m.visibility(v(240, 0, 200), half), 0.0)
  assert_eq(m.visibility(v(0, 0, -200), half), 0.0)
  let a = m.visibility(v(0, 0, 275), half)
  let b = m.visibility(v(0, 0, 330), half)
  assert_true(1.0 > a && a > b && b > 0)
  assert_eq(m.visibility(v(0, 0, 360), half), 0.0)
}

///|
test "cutaways affect intervening structures and keep distant roofs" {
  let h = halls[0]
  let eye = h.p.up(30).sub(north.mul(10))
  let m = camera(eye, h.p)
  assert_eq(m.roof_coverage(h, h.roof), 0.0)
  assert_eq(m.roof_coverage(halls[1], halls[1].roof), 1.0)
  assert_eq(m.floor_coverage(h.p.up(8), 30), 0.0)
  assert_eq(m.floor_coverage(h.p, 30), 1.0)
  assert_eq(m.wall_coverage(h.p.sub(north.mul(5)), north, 6), 0.0)
  assert_eq(m.wall_coverage(h.p.add(north.mul(2)), north, 6), 1.0)
  let partial = m.wall_coverage(h.p.sub(north.mul(12)), north, 6)
  assert_true(partial > 0 && partial < 1)
}
