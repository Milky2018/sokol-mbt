///|
test "play every pressure organ muted with remapped keys, including phrase boundaries" {
  for p in organ_pieces {
    assert_eq(p.notes.length() % 32, 0)
    let g = fixture()
    g.settings.keys[1] = 74
    g.settings.music = false
    g.settings.effects = false
    g.cues.clear()
    g.room = p.room
    g.p = halls[p.room].p
    g.input(g.settings.keys[5], true)
    let r = g.music_roll.unwrap()
    g.frames(6 * p.interval)
    let mut hits = 0
    for j, k in p.notes {
      assert_eq(r.phrase, j / 32)
      assert_eq(r.tick, j % 32 * p.interval)
      if k >= 0 {
        g.input(g.settings.keys[k], true)
        g.input(g.settings.keys[k], false)
        hits += 1
        assert_eq(r.streak, hits)
      }
      g.frames(p.interval)
    }
    assert_true(g.cues.is_empty())
    assert_true(g.rec.won[p.room] && g.open(p.room + 23))
    g.frames(119)
    assert_true(g.music_roll is None)
  }
}

///|
test "pressure organ pause, held key, local retry and quit" {
  let p = organ_pieces[0]
  let g = fixture()
  g.room = p.room
  g.p = halls[g.room].p
  g.input(g.settings.keys[5], true)
  let r = g.music_roll.unwrap()
  g.frames(6 * p.interval)
  g.input(g.settings.keys[14], true)
  g.frames(90)
  assert_eq(r.tick, 0)
  g.input(g.settings.keys[14], true)
  for j in 0..<32 {
    let key = p.notes[j]
    if key >= 0 {
      g.input(g.settings.keys[key], true)
      g.input(g.settings.keys[key], false)
    }
    g.frames(p.interval)
  }
  assert_eq(r.phrase, 1)
  g.input(g.settings.keys[1], true)
  g.frames(32 * p.interval)
  assert_eq(r.attempts, 1)
  assert_eq(r.phrase, 1)
  assert_false(g.open(g.room + 23))
  g.input(g.settings.keys[5], true)
  assert_true(g.music_roll is None)
}
