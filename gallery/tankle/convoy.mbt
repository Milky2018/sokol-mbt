///|
priv struct Garage {
  room : Int32
  n : Int32
  gears : Array[Int32]
  walls : Array[Array[Bool]]
  origin : Int32
  target : Int32
  states : Int32
}

///|
/// Each chassis has its own deck. Store its square as one digit in
/// base n*n, so the complete crank position fits in a single integer.
fn link(room : Int32, decks : Array[(Int32, Array[String])]) -> Garage {
  let n = decks[0].1.length()
  let walls = []
  let gears = []
  let mut origin = 0
  let mut target = 0
  let mut factor = 1
  for (gear, rows) in decks {
    let wall = []
    gears.push(gear)
    for row in rows {
      for c in row {
        if c == 'S' {
          origin += factor * wall.length()
        }
        if c == 'G' {
          target += factor * wall.length()
        }
        wall.push(c == '#')
      }
    }
    walls.push(wall)
    factor *= n * n
  }
  { room, n, gears, walls, origin, target, states: factor, }
}

///|
let garages : ReadOnlyArray[Garage] = [
  link(158, [
    (0, ["..#..", "S.#.G", ".....", ".#.##", "..#.."]),
    (0, ["S#...", ".#.#.", "....#", "G....", "...#."]),
  ]), // 9
  link(159, [
    (0, [".....G", "##...#", "....#.", "......", "......", ".##..S"]),
    (0, ["#G....", "......", ".#.#..", ".##.S.", ".#..#.", "......"]),
  ]), // 15
  link(161, [
    (0, [".S.#.#", "...#.G", "#.....", ".#....", ".##.#.", "#..#.."]),
    (2, [".#...#", "#..#.#", ".....#", ".S.#.#", "...##.", "...G#."]),
  ]), // 20
  link(162, [
    (
      0,
      [
        "S#....#", "...#...", "..##...", ".####.#", ".#..#G.", "..#..#.", "#.....#",
      ],
    ),
    (
      2,
      [
        "......#", ".....#.", ".##.#.#", "S#....#", ".#....#", ".#.#G..", "...#...",
      ],
    ),
  ]), // 26
  link(164, [
    (
      0,
      [
        "...###.", ".G...#.", "##....#", "###....", "...#.S.", "###....", "..#.##.",
      ],
    ),
    (
      3,
      [
        "S#.....", "...#...", ".##.#.#", "###.#..", ".....#.", "#.#....", ".G.#..#",
      ],
    ),
  ]), // 28
  link(165, [
    (
      0,
      [
        "......#", ".#.....", "S#.##..", ".###..#", "#..##.#", ".#.....", "#...G.#",
      ],
    ),
    (
      1,
      [
        "..#.#.#", "G..#...", "#......", "....#.#", "....#S.", ".......", "..##...",
      ],
    ),
  ]), // 30
  link(167, [
    (0, ["##...#", "#..G..", ".#....", "#.....", "......", "..##.S"]),
    (0, ["##.#S.", ".#.#..", "..##..", "..#...", "..##..", "##.#G#"]),
    (0, ["....#.", "G..#.#", "..#..#", "..#S..", ".#....", "...#.."]),
  ]), // 25
  link(168, [
    (0, [".#....", "S#.#.#", "..#...", "#.....", ".#....", "#....G"]),
    (2, ["#....#", "..##..", "....S#", "...##.", ".G.#..", ".#.#.."]),
    (0, ["......", ".###.S", ".#....", "..G...", "..##.#", ".##..#"]),
  ]), // 30
  link(170, [
    (
      0,
      [
        "...G##.", "...#..#", ".......", "......S", "..#..#.", ".#.#...", ".#..##.",
      ],
    ),
    (
      3,
      [
        "......#", "#G.....", ".#...#.", ".##..#.", "....#.#", ".....S.", ".......",
      ],
    ),
    (
      1,
      [
        "......#", ".#....#", "##.....", "......S", "..G.#.#", "##...#.", "#......",
      ],
    ),
  ]), // 34
  link(171, [
    (
      0,
      [
        "#.###..", ".#...##", "#..#...", "..#.#G#", "...#.##", "..S..#.", ".#....#",
      ],
    ),
    (
      1,
      [
        ".#.#..#", "..##S..", "....#..", "#..#.#.", ".###...", "..#G.##", "##...##",
      ],
    ),
    (
      2,
      [
        "....##G", "##.....", ".......", "..S.#..", "....#..", "...##.#", "#.#....",
      ],
    ),
  ]), // 38
]

///|
fn garage_in(i : Int32) -> Garage? {
  for b in garages {
    if b.room == i {
      return Some(b)
    }
  }
  None
}

///|
fn Garage::shift_all(b : Garage, state : Int32, k : Int32) -> Int32 {
  let n = b.n
  let mut factor = 1
  let mut result = 0
  for i, gear in b.gears {
    let j = state / factor % (n * n)
    let next = match (k + gear) % 4 {
      0 => j - n
      1 => if j % n > 0 { j - 1 } else { j }
      2 => j + n
      _ => if j % n + 1 < n { j + 1 } else { j }
    }
    let valid = next >= 0 && next < n * n && !b.walls[i][next]
    result += factor * (if valid { next } else { j })
    factor *= n * n
  }
  result
}

///|
/// Search only on request. A suggested sequence survives while followed.
/// Taking another turn invalidates it, as does rewinding the crank.
fn Garage::route(b : Garage, state : Int32) -> Array[Int32] {
  let parent = Array::make(b.states, -1)
  let queue = [state]
  parent[state] = state
  let mut pos = 0
  while pos < queue.length() && parent[b.target] < 0 {
    let at = queue[pos]
    pos += 1
    for k in 0..<4 {
      let next = b.shift_all(at, k)
      if parent[next] >= 0 {
        continue
      }
      parent[next] = at * 4 + k
      queue.push(next)
    }
  }
  let steps = []
  let mut j = b.target
  while j != state && parent[j] >= 0 {
    steps.push(parent[j] % 4)
    j = parent[j] / 4
  }
  steps
}

///|
priv struct Convoy {
  b : Garage
  history : Array[Int32]
  mut prev : Int32
  mut motion : Double
  mut pending : Int32
  mut hints : Array[Int32]?
  mut finish : Double
  mut alarm : Double
}

///|
fn Game::engage(g : Game, b : Garage) -> Unit {
  if !g.p.near(halls[b.room].p, 6) {
    return
  }
  g.link = Some({
    b,
    history: [b.origin],
    prev: b.origin,
    motion: 1,
    pending: -1,
    hints: None,
    finish: 0,
    alarm: 0,
  })
  g.ads = false
  g.boost = false
  g.held.fill(false)
  g.beam.clear()
  g.speed = 10
  g.last_velocity = zero
  g.sound(4)
}

///|
fn Game::link_input(g : Game, t : Convoy, key : Int32) -> Unit {
  if t.finish > 0 {
    return
  }
  for k, binding in g.settings.keys {
    if key != binding {
      continue
    }
    match k {
      0..<=4 => {
        g.held[k] = true
        t.pending = k
      }
      5 => {
        g.link = None
        g.held.fill(false)
      }
      10 => {
        t.hints = if t.hints is Some(_) {
          None
        } else {
          Some(t.b.route(t.history.last().unwrap()))
        }
        g.sound(17)
      }
      _ => ()
    }
    return
  }
}

///|
fn Game::crank(g : Game, t : Convoy, dt : Double) -> Unit {
  t.alarm = (t.alarm - dt).max(0)
  if t.finish > 0 {
    t.finish -= dt
    if t.finish <= 0 {
      g.link = None
      g.held.fill(false)
      g.yaw = roads[g.room + 23].axis.yaw()
    }
    return
  }
  let b = t.b
  let state = t.history.last().unwrap()
  if t.motion < 1 {
    t.motion = (t.motion + dt * 2.6).min(1)
    if t.motion == 1 {
      if state == b.target {
        t.finish = 1.45
        g.rec.won[g.room] = true
        g.dirty = true
        g.sound(6)
      } else {
        g.sound(19)
        let mut f = 1
        for i in 0..<b.gears.length() {
          let goal = b.target / f % (b.n * b.n)
          if state / f % (b.n * b.n) == goal && t.prev / f % (b.n * b.n) != goal {
            g.sound(12 + i)
          }
          f *= b.n * b.n
        }
      }
    }
    return
  }
  let mut k = t.pending
  t.pending = -1
  if k < 0 {
    for d in 0..<=4 {
      if g.held[d] {
        k = d
      }
    }
  }
  if k < 0 {
    return
  }
  if k == 4 && t.history.length() > 1 {
    ignore(t.history.pop())
  } else if k < 4 && b.shift_all(state, k) != state {
    t.history.push(b.shift_all(state, k))
  } else {
    if t.alarm <= 0 {
      g.sound(9)
      t.alarm = 0.23
    }
    return
  }
  if t.hints is Some(path) {
    if path.last() == Some(k) {
      ignore(path.pop())
    } else {
      t.hints = Some(b.route(t.history.last().unwrap()))
    }
  }
  t.prev = state
  t.motion = 0
}
