///|
fn Game::rack_press(g : Game, k : Int32) -> Unit {
  g.input(g.settings.keys[k], true)
  g.frames(6)
  g.input(g.settings.keys[k], false)
  g.frames(15)
}

///|
test "all nine coolant circuits can be laid using only the movement keys" {
  assert_eq(racks.length(), 9)
  for r in racks {
    let g = fixture()
    g.p = halls[r.room].p
    g.room = r.room
    g.rack_press(5)
    let s = g.spool.unwrap()
    for i, path in r.lines {
      g.frames(31)
      assert_eq(s.line, i)
      assert_eq(s.joined(), i)
      assert_false(g.open(r.room + 22))
      for j in 1..<path.length() {
        let delta = path[j] - path[j - 1]
        let key = [-r.n, -1, r.n, 1].search(delta).unwrap()
        g.rack_press(key)
        assert_eq(s.paths[i][j], path[j])
      }
    }
    assert_eq(s.filled(), r.n * r.n)
    assert_true(g.open(r.room + 22))
    g.frames(90)
    assert_true(g.spool is None)
    assert_true(dir(g.yaw).dot(roads[r.room + 22].axis) > 0.999)
  }
}

///|
test "a foreign socket blocks routing, changing lines keeps partial runs and undo restores the tip" {
  let g = fixture()
  g.room = 135
  g.p = halls[135].p
  g.rack_press(5)
  g.frames(15)
  let s = g.spool.unwrap()
  g.rack_press(1)
  assert_eq(s.tip(), 1)
  g.rack_press(3)
  assert_eq(s.tip(), 2)
  g.rack_press(12)
  g.frames(16)
  assert_eq(s.line, 1)
  g.rack_press(0)
  assert_eq(s.tip(), 7)
  g.rack_press(13)
  g.frames(16)
  assert_eq(s.tip(), 2)
  g.rack_press(4)
  assert_eq(s.tip(), 1)
  g.rack_press(5)
  assert_true(g.spool is None && !g.open(157))
}

///|
test "the furnace lift requires the return pump unless an earlier visit already unlocked it" {
  let g = fixture()
  g.rec.seen[43] = true
  assert_false(g.open(52))
  g.rec.won[157] = true
  assert_true(g.open(52))
  g.rec.won[157] = false
  g.rec.seen[44] = true
  assert_true(g.open(52))
}
