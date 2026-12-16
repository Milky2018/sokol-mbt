///|
/// A player using only intersections of legal placements must be able to
/// deduce every square. No guesses or access to the hidden image required.
test "the six archive plates can be deduced from their row and column clues" {
  for p in archive {
    let n = p.n
    assert_eq(p.image.length(), n * n)
    let cells = Array::make(n * n, 0)
    let options = Array::makei(n * 2, _ => [])
    for mask in 0..<(1 << n) {
      let row = Array::makei(n, i => if (mask & (1 << i)) != 0 { 1 } else { -1 })
      let hint = chart_runs(row, n, 0)
      for i, clue in p.clues {
        if clue == hint {
          options[i].push(row)
        }
      }
    }
    for _ in 0..<(n * n) {
      let mut changes = 0
      for j, choices in options {
        fn at(i : Int32) -> Int32 {
          if j < n {
            j * n + i
          } else {
            i * n + j - n
          }
        }
        choices.retain(row => {
          for i, k in row {
            if cells[at(i)] != 0 && cells[at(i)] != k {
              return false
            }
          }
          true
        })
        for i in 0..<n {
          if cells[at(i)] == 0 && choices.all(r => r[i] == choices[0][i]) {
            cells[at(i)] = choices[0][i]
            changes += 1
          }
        }
      }
      if changes == 0 {
        break
      }
    }
    if cells.contains(0) {
      fail("ambiguous plate " + p.title)
    }
    assert_true(cells.map(k => k.max(0)) == p.image)
  }
}

///|
test "drag draws every intervening square, can erase and freezes the view" {
  let g = fixture()
  g.room = 125
  g.p = halls[125].p
  g.input(69, true)
  g.input(69, false)
  let c = g.chart.unwrap()
  let yaw = g.yaw
  g.look(0, 83)
  g.input(500, true)
  g.look(312, 0)
  g.input(500, false)
  for j in 10..<=14 {
    assert_eq(c.cells[j], 1)
  }
  assert_eq(g.yaw, yaw)
  g.input(500, true)
  g.look(-312, 0)
  g.input(500, false)
  assert_true(c.cells.all(cell => cell == 0))
  g.input(501, true)
  assert_eq(c.cells[10], -1)
  g.input(501, false)
  g.input(69, true)
  assert_true(g.chart is None && !g.open(146))
}

///|
test "one signal raises the dish and releases both exits after listening" {
  let g = fixture()
  g.room = 134
  g.p = halls[134].p
  assert_false(g.open(68) || g.open(155))
  assert_true(g.impact(switch_pos(6), false, g.p))
  g.frames(250)
  assert_true(g.signal > 4 && !g.open(155))
  g.frames(183)
  assert_true(g.open(68) && g.open(155) && g.signal == 0)
  assert_false(g.impact(switch_pos(6), false, g.p))
}
