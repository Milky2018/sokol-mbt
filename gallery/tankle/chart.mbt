///|
priv struct Plate {
  room : Int32
  title : String
  n : Int32
  image : Array[Int32]
  clues : Array[Array[Int32]]
}

///|
/// Lines 0..n are rows, followed by the columns.
fn chart_runs(cells : Array[Int32], n : Int32, line : Int32) -> Array[Int32] {
  let result = []
  let mut count = 0
  for k in 0..<n {
    let j = if line < n { line * n + k } else { k * n + line - n }
    if cells[j] == 1 {
      count += 1
    } else if count > 0 {
      result.push(count)
      count = 0
    }
  }
  if count > 0 {
    result.push(count)
  }
  if result.is_empty() {
    result.push(0)
  }
  result
}

///|
fn plate(room : Int32, title : String, rows : Array[String]) -> Plate {
  let n = rows.length()
  let image = []
  for row in rows {
    for ch in row {
      image.push(if ch == '#' { 1 } else { 0 })
    }
  }
  {
    room,
    title,
    n,
    image,
    clues: Array::makei(n * 2, j => chart_runs(image, n, j)),
  }
}

///|
let archive : ReadOnlyArray[Plate] = [
  plate(125, "FIRST LIGHT", ["..#..", ".###.", "#####", ".###.", "..#.."]),
  plate(126, "CRESCENT", [
    "..####.", ".###...", "###....", "###....", "###...#", ".#####.", "..###..",
  ]),
  plate(128, "LIFTOFF", [
    "....#....", "...###...", "..#####..", "..##.##..", "..#####..", ".#######.",
    "###...###", "...#.#...", "....#....",
  ]),
  plate(130, "MIGRATION", [
    "#.........", "##........", "####....##", ".####..###", "..#######.", "...#####..",
    ".#######..", "###..###..", ".....##...", ".....#....",
  ]),
  plate(132, "OLD GROWTH", [
    "....###....", "...#####...", ".###.#####.", "#####.#####", "###########", ".##.###.##.",
    "..#######..", "....###....", "....###....", "...#####...", ".#########.",
  ]),
  plate(133, "LISTENING", [
    ".......####.", "......######", "......##..##", "#.....######", "##....#####.",
    "###..###....", "####.##.....", ".######.....", ".########...", "...#######..",
    "....##......", "..######....",
  ]),
]

///|
fn chart_in(i : Int32) -> Plate? {
  for p in archive {
    if p.room == i {
      return Some(p)
    }
  }
  None
}

///|
priv struct Chart {
  plate : Plate
  cells : Array[Int32]
  mut x : Double
  mut y : Double
  mut tool : Int32
  mut ink : Int32
  mut repeat_in : Double
  mut finish : Double
  mut check : Double
}

///|
fn Game::enter_chart(g : Game, plate : Plate) -> Unit {
  g.held.fill(false)
  g.ads = false
  g.boost = false
  g.speed = 10
  g.beam.clear()
  g.last_velocity = zero
  g.chart = Some({
    plate,
    cells: Array::make(plate.n * plate.n, 0),
    x: 0.5,
    y: 0.5,
    tool: -1,
    ink: 0,
    repeat_in: 0,
    finish: 0,
    check: 0,
  })
  g.sound(4)
}

///|
fn Chart::index(c : Chart) -> Int32 {
  c.y.to_int() * c.plate.n + c.x.to_int()
}

///|
fn Game::mark(g : Game, c : Chart) -> Unit {
  let i = c.index()
  if c.finish > 0 || c.cells[i] == c.ink {
    return
  }
  c.cells[i] = c.ink
  for j, want in c.plate.image {
    if (c.cells[j] == 1) != (want == 1) {
      g.sound(17)
      return
    }
  }
  c.finish = 1.45
  g.rec.won[g.room] = true
  g.dirty = true
  g.sound(6)
}

///|
/// Subdivide a long drag so consecutive cells in a stroke are never skipped.
fn Game::chart_look(g : Game, c : Chart, dx : Double, dy : Double) -> Unit {
  if c.finish > 0 {
    return
  }
  let n = c.plate.n.to_double()
  let scale = 0.024 * g.settings.sensitivity.to_double() / 3
  let count = (dx.abs().max(dy.abs()) * scale * 2).to_int() + 1
  for _ in 0..<count {
    c.x = (c.x + dx * scale / count.to_double()).clamp(min=0, max=n - 0.001)
    c.y = (c.y + dy * scale / count.to_double()).clamp(min=0, max=n - 0.001)
    if c.tool >= 0 && g.held[c.tool] {
      g.mark(c)
    }
  }
}

///|
fn Game::chart_move(g : Game, c : Chart, d : Int32) -> Unit {
  let col = c.x.to_int() + (if d == 1 { -1 } else if d == 3 { 1 } else { 0 })
  let row = c.y.to_int() + (if d == 0 { -1 } else if d == 2 { 1 } else { 0 })
  let n = c.plate.n
  c.x = col.clamp(min=0, max=n - 1).to_double() + 0.5
  c.y = row.clamp(min=0, max=n - 1).to_double() + 0.5
  if c.tool >= 0 && g.held[c.tool] {
    g.mark(c)
  }
}

///|
fn Game::chart_key(g : Game, c : Chart, key : Int32) -> Unit {
  if c.finish > 0 {
    return
  }
  for i, k in g.settings.keys {
    if k != key {
      continue
    }
    match i {
      0..<=3 => {
        g.held[i] = true
        c.repeat_in = 0.32
        g.chart_move(c, i)
      }
      12 | 13 => {
        g.held[i] = true
        c.tool = i
        let brush = if i == 12 { 1 } else { -1 }
        c.ink = if c.cells[c.index()] == brush { 0 } else { brush }
        g.mark(c)
      }
      5 => {
        g.chart = None
        g.held.fill(false)
      }
      10 => {
        c.check = 2.6
        g.sound(17)
      }
      _ => ()
    }
    return
  }
}

///|
fn Game::chart_step(g : Game, c : Chart, dt : Double) -> Unit {
  if c.finish > 0 {
    c.finish -= dt
    if c.finish <= 0 {
      g.held.fill(false)
      g.chart = None
      g.yaw = roads[g.room + 21].axis.yaw()
    }
    return
  }
  c.check = (c.check - dt).max(0)
  c.repeat_in -= dt
  if c.repeat_in <= 0 {
    for i in 0..<4 {
      if g.held[i] {
        g.chart_move(c, i)
        c.repeat_in = 0.105
        break
      }
    }
  }
}

///|
fn Game::broadcast(g : Game, dt : Double) -> Unit {
  let last = g.signal
  g.signal += dt
  if last < 2.3 && g.signal >= 2.3 {
    g.sound(18)
  }
  if g.signal >= 7.2 {
    g.rec.switches[6] = true
    g.signal = 0
    g.dirty = true
  }
}
