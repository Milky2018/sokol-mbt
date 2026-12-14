///|
const W = 288

///|
const H = 138

///|
#derive(Eq)
priv enum Cell {
  Air
  Sand
  Water
  Plant
  Fire
  Stone
  Steam
}

///|
priv struct World {
  cells : FixedArray[Cell]
  moved : FixedArray[Bool]
  mut seed : UInt32
  mut tick : Int32
}

///|
fn World::new() -> World {
  {
    cells: FixedArray::make(W * H, Air),
    moved: FixedArray::make(W * H, false),
    seed: 42U,
    tick: 0,
  }
}

///|
fn World::random(self : World, n : Int32) -> Int32 {
  self.seed = self.seed * 1664525U + 1013904223U
  (self.seed >> 8).reinterpret_as_int() % n
}

///|
fn inside(x : Int32, y : Int32) -> Bool {
  x >= 0 && x < W && y >= 0 && y < H
}

///|
fn World::brush(
  self : World,
  x : Int32,
  y : Int32,
  radius : Int32,
  cell : Cell,
) -> Unit {
  for dy in -radius..<=radius {
    for dx in -radius..<=radius {
      if dx * dx + dy * dy <= radius * radius && inside(x + dx, y + dy) {
        let i = (y + dy) * W + x + dx
        if cell == Air || self.cells[i] is (Air | Steam) {
          self.cells[i] = cell
        }
      }
    }
  }
}

///|
fn World::flow(self : World, i : Int32, x : Int32, y : Int32) -> Bool {
  guard inside(x, y) else { return false }
  let j = y * W + x
  let cells = self.cells
  guard cells[j] == Air || (cells[i] == Sand && cells[j] == Water) else {
    return false
  }
  let dest = cells[j]
  cells[j] = cells[i]
  cells[i] = dest
  self.moved[j] = true
  true
}

///|
fn World::step(self : World) -> Unit {
  self.tick += 1
  self.moved.fill(false)
  let cells = self.cells
  for row in 0..<H {
    let y = H - 1 - row
    let reverse = self.random(2) == 0
    for col in 0..<W {
      let x = if reverse { W - 1 - col } else { col }
      let i = y * W + x
      if self.moved[i] || cells[i] is (Air | Stone) {
        continue
      }
      let dir = if self.random(2) == 0 { -1 } else { 1 }
      match cells[i] {
        Sand | Water => {
          if self.flow(i, x, y + 1) ||
            self.flow(i, x + dir, y + 1) ||
            self.flow(i, x - dir, y + 1) {
            continue
          }
          if cells[i] == Water && !self.flow(i, x + dir, y) {
            ignore(self.flow(i, x - dir, y))
          }
        }
        Plant =>
          // Grow a shoot by drinking one adjacent droplet.
          if y > 0 && cells[i - W] is (Air | Water) && self.random(12) == 0 {
            for (dx, dy) in [(0, -1), (dir, 0), (-dir, 0), (0, 1)] {
              if inside(x + dx, y + dy) && cells[i + dx + dy * W] == Water {
                cells[i + dx + dy * W] = Air
                cells[i - W] = Plant
                self.moved[i - W] = true
                break
              }
            }
          }
        Fire => {
          for (dx, dy) in [(0, 1), (0, -1), (-1, 0), (1, 0)] {
            if !inside(x + dx, y + dy) {
              continue
            }
            let j = i + dx + dy * W
            if cells[j] == Water {
              cells[i] = Steam
              break
            }
            if cells[j] == Plant && self.random(3) != 0 {
              cells[j] = Fire
              self.moved[j] = true
            }
          }
          if cells[i] == Steam {
            continue
          }
          if self.random(12) == 0 || y == 0 {
            cells[i] = Air
          } else if self.random(2) == 0 && !self.flow(i, x + dir, y - 1) {
            ignore(self.flow(i, x, y - 1))
          }
        }
        Steam =>
          if y == 0 || self.random(24) == 0 {
            cells[i] = Air
          } else if !self.flow(i, x + dir, y - 1) {
            ignore(self.flow(i, x, y - 1))
          }
        Air | Stone => ()
      }
    }
  }
}
