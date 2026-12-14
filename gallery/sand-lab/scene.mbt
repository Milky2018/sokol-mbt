///|
fn World::reset(self : World) -> Unit {
  self.seed = 42U
  self.tick = 0
  self.cells.fill(Air)
  // Terraced cliffs frame a basin with a sand dune on its left bank.
  for x in 0..<W {
    let floor = (match x {
        0..<=53 => 65 + x / 18
        54..<=64 => 82
        65..<=84 => 105
        85..<=147 => 112
        148..<=223 => 130 - (x - 185).abs() / 5
        224..<=241 => 100
        242..<=259 => 79
        _ => 69
      }) +
      self.random(3)
    let dune = 71 + (x - 111).abs() * 4 / 5
    for y in 0..<H {
      self.cells[y * W + x] = if y >= floor {
        Stone
      } else if y >= dune && x < 178 {
        Sand
      } else if y >= 103 {
        Water
      } else {
        Air
      }
    }
    if x < 61 || x >= 232 {
      for i in 1..<=(self.random(5) + 2) {
        self.cells[(floor - i) * W + x] = Plant
      }
    }
  }
  for (x, y, size) in [(27, 65, 26), (48, 66, 13), (268, 69, 22), (245, 79, 12)] {
    for h in 0..<size {
      self.brush(x + h / 9, y - h, 2, Plant)
    }
    for _ in 0..<28 {
      self.brush(
        x + self.random(size) - size / 2,
        y - size + self.random(size / 2) - size / 4,
        2 + self.random(5),
        Plant,
      )
    }
  }
  for y in 0..<68 {
    self.brush(111 + self.random(3), y, 1, Sand)
    self.brush(214 + self.random(3), y + 28, 3, Water)
  }
}

///|
/// Pack RGB colors for Sokol's RGBA8 texture.
fn rgba(rgb : Int32) -> UInt32 {
  let c = rgb.reinterpret_as_uint()
  0xff000000U | ((c & 255U) << 16) | (c & 0xff00U) | (c >> 16)
}

///|
fn rect(
  p : FixedArray[UInt32],
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  rgb : Int32,
) -> Unit {
  let color = rgba(rgb)
  for row in y..<(y + h) {
    p.fill(color, start=row * Width + x, end=row * Width + x + w)
  }
}

///|
fn tile(p : FixedArray[UInt32], x : Int32, y : Int32, rgb : Int32) -> Unit {
  let i = (Header + y * 2) * Width + x * 2
  let c = rgba(rgb)
  p[i] = c
  p[i + 1] = c
  p[i + Width] = c
  p[i + Width + 1] = c
}

///|
fn mix(a : Int32, b : Int32, t : Int32, n : Int32) -> Int32 {
  fn channel(shift : Int32) -> Int32 {
    ((((a >> shift) & 255) * (n - t) + ((b >> shift) & 255) * t) / n) << shift
  }
  channel(16) | channel(8) | channel(0)
}

///|
fn noise(x : Int32, y : Int32) -> Int32 {
  let n = x * 347 + y * 941
  ((n * n * 17 + n * 151) >> 9) & 255
}

///|
fn landscape() -> FixedArray[UInt32] {
  let p = FixedArray::make(Width * Height, rgba(0x151525))
  for y in 0..<H {
    let sky = if y < 50 {
      mix(0x252455, 0xb65e91, y, 50)
    } else {
      mix(0xb65e91, 0xffac77, (y - 50).min(34), 34)
    }
    for x in 0..<W {
      let d = (x - 163) * (x - 163) + (y - 59) * (y - 59)
      let c = if d <= 20 * 20 && y != 66 && y != 72 && y != 73 {
        mix(0xfff5b6, 0xffab68, y - 39, 40)
      } else if d < 52 * 52 {
        mix(sky, 0xff9766, 52 * 52 - d, 4200)
      } else if y < 37 && noise(x, y) == 0 {
        0xffdcbc
      } else {
        sky
      }
      tile(p, x, y, c)
    }
  }
  for (x, y) in [(12, 19), (82, 29), (136, 10), (194, 23), (241, 12), (279, 35)] {
    rect(p, x * 2 - 2, Header + y * 2, 6, 2, 0xffc5a9)
    rect(p, x * 2, Header + y * 2 - 2, 2, 6, 0xffc5a9)
  }
  for
    (x, y, w) in [
      (0, 26, 48),
      (53, 46, 38),
      (120, 64, 33),
      (173, 54, 42),
      (221, 33, 59),
      (80, 12, 20),
    ] {
    for dx in 0..<w {
      let h = (w / 3 - (dx - w / 3).abs()).max(0) / 3 +
        (w / 4 - (dx - 2 * w / 3).abs()).max(0) / 4
      for dy in 0..<=h {
        tile(
          p,
          x + dx,
          y - dy,
          if dy == 0 {
            0xffad95
          } else {
            mix(0xd4789c, 0xf9a59b, dy, 8)
          },
        )
      }
    }
  }
  for layer, color in [0x9b547d, 0x693f74, 0x423262, 0x29254c] {
    for x in 0..<W {
      let u = x + layer * 67
      let ridge = 53 +
        layer * 12 +
        (u % 83 - 41).abs() / 2 +
        (u % 29 - 14).abs() / 2 +
        noise(x, layer) % 3
      for y in ridge..<H {
        tile(p, x, y, color)
      }
      if layer == 3 && x % 5 == 0 {
        let h = 5 + noise(x, 0) % 10
        for i in 0..<h {
          let r = (i + 2) / 4
          for dx in -r..<=r {
            if inside(x + dx, ridge - h + i) {
              tile(p, x + dx, ridge - h + i, color)
            }
          }
        }
      }
    }
  }
  p
}

///|
fn World::shade(self : World, x : Int32, y : Int32) -> Int32 {
  let i = y * W + x
  let n = noise(x, y)
  let top = y == 0 || self.cells[i - W] != self.cells[i]
  match self.cells[i] {
    Sand =>
      if top {
        0xffedab
      } else if n < 36 {
        0xd5783e
      } else if n < 120 {
        0xffce6a
      } else {
        0xf4a74f
      }
    Water => {
      let glint = noise(x / 4 + self.tick / 9, y)
      if top {
        0xaffcfd
      } else if glint < 9 {
        0x6fe5fb
      } else if y < 103 || (y >= 3 && self.cells[i - W * 3] != Water) {
        0x32bdee
      } else if y < 113 {
        0x288de0
      } else {
        0x2952b2
      }
    }
    Plant =>
      if top {
        if n < 24 {
          0xff8e83
        } else {
          0xb4eb63
        }
      } else if n < 34 {
        0x74c850
      } else if y > 3 && self.cells[i - 4 * W] == Plant {
        if n < 143 {
          0x156461
        } else {
          0x23965f
        }
      } else {
        0x46b754
      }
    Stone =>
      if top {
        0x93718a
      } else if y >= 3 && self.cells[i - 3 * W] != Stone {
        0x644e71
      } else if n < 13 {
        0x514569
      } else if (x / 9 + y / 5) % 4 == 0 {
        0x312943
      } else {
        0x252238
      }
    Fire =>
      match noise(x + self.tick, y) {
        0..<=60 => 0xffec82
        61..<=144 => 0xff9a28
        _ => 0xff502f
      }
    Steam => 0xe6dafa
    Air => 0
  }
}

///|
fn Lab::render(self : Lab, p : FixedArray[UInt32]) -> Unit {
  for y in 0..<H {
    for x in 0..<W {
      if self.world.cells[y * W + x] != Air {
        tile(p, x, y, self.world.shade(x, y))
      }
    }
  }
  if self.my >= Header && self.my < Footer && self.mx >= 0 && self.mx < Width {
    let r = self.radius * 2 + 1
    for dy in -r..<=r {
      for dx in -r..<=r {
        let x = self.mx + dx
        let y = self.my + dy
        if x >= 0 &&
          x < Width &&
          y >= Header &&
          y < Footer &&
          (dx * dx + dy * dy - r * r).abs() <= r {
          p[y * Width + x] = 0xffffffffU
        }
      }
    }
  }
  self.toolbar(p)
}
