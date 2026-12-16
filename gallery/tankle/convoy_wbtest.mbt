///|
test "all linked drives fit the displayed shortest routes using normal inputs" {
  let lengths = [9, 15, 20, 26, 28, 30, 25, 30, 34, 38]
  for j, b in garages {
    let g = fixture()
    g.room = b.room
    g.p = halls[g.room].p
    g.input(69, true)
    g.input(69, false)
    let t = g.link.unwrap()
    g.input(81, true)
    g.input(81, false)
    let keys = t.hints.unwrap()
    assert_eq(keys.length(), lengths[j])
    for _ in 0..<lengths[j] {
      let key = g.settings.keys[keys.last().unwrap()]
      g.input(key, true)
      g.frames(7)
      g.input(key, false)
      g.frames(21)
    }
    assert_true(g.open(b.room + 23) && t.finish > 0)
    g.frames(90)
    assert_true(g.link is None)
    assert_true(dir(g.yaw).dot(roads[b.room + 23].axis) > 0.99)
  }
}

///|
test "a wall holds only one drive and a rewind restores the whole assembly" {
  let g = fixture()
  let b = garages[0]
  g.room = b.room
  g.p = halls[b.room].p
  g.engage(b)
  let t = g.link.unwrap()
  g.input(68, true)
  g.frames(7)
  g.input(68, false)
  g.frames(20)
  assert_eq(t.history[1], b.origin + 1)
  g.input(340, true)
  g.frames(7)
  g.input(340, false)
  g.frames(20)
  assert_eq(t.history.length(), 1)
  assert_eq(t.history[0], b.origin)
  g.input(69, true)
  assert_true(g.link is None && !g.open(b.room + 23))
}
