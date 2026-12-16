///|
/// The first number is the suspended load. Other entries are stacks,
/// bottom to top, with the units digit accessible to the hoist.
fn initial_loads() -> Array[Array[Int32]] {
  [
    [0, 2, 1, 0],
    [0, 21, 32, 13, 0],
    [0, 321, 213, 132, 0],
    [0, 243, 311, 124, 432, 0],
  ]
}

///|
fn yard_index(room : Int32) -> Int32 {
  match room {
    72 => 0
    74 => 1
    76 => 2
    79 => 3
    _ => -1
  }
}

///|
fn bay_offset(bay : Int32) -> V {
  match bay {
    1 => v(-9, 0, -9)
    2 => v(9, 0, -9)
    3 => v(9, 0, 9)
    4 => v(-9, 0, 9)
    _ => zero
  }
}

///|
fn bay_goal(yard : Int32, bay : Int32) -> Int32 {
  if bay == [3, 4, 4, 5][yard] {
    0
  } else {
    bay * [1, 11, 111, 111][yard]
  }
}

///|
fn Game::berth(g : Game, a : Array[Int32]) -> Int32 {
  for j in 1..<a.length() {
    if g.p.near(halls[g.room].p.add(bay_offset(j)), 4.5) {
      return j
    }
  }
  0
}

///|
fn may_shift(a : Array[Int32], yard : Int32, j : Int32) -> Bool {
  if j == 0 {
    return false
  }
  if a[0] == 0 {
    a[j] > 0
  } else {
    a[j] < [1, 10, 100, 100][yard]
  }
}

///|
fn Game::transfer(g : Game) -> Unit {
  if g.rec.won[g.room] {
    return
  }
  let yard = yard_index(g.room)
  let a = g.rec.loads.unwrap()[yard]
  let j = g.berth(a)
  g.shift_time = g.time + 0.87
  if !may_shift(a, yard, j) {
    g.shift_result = if j == 0 {
      "MOVE CLOSER"
    } else if a[0] > 0 {
      "STACK FULL"
    } else {
      "EMPTY"
    }
    g.sound(9)
    return
  }
  if a[0] == 0 {
    a[0] = a[j] % 10
    g.shift_result = "LIFTED  " + a[0].to_string()
    a[j] = a[j] / 10
  } else {
    a[j] = a[j] * 10 + a[0]
    g.shift_result = "PLACED  " + a[0].to_string()
    a[0] = 0
  }
  g.dirty = true
  g.sound(4)
  g.spark(g.p.up(3.2), Brass, 1.5)
  for k in 1..<a.length() {
    if a[k] != bay_goal(yard, k) {
      return
    }
  }
  g.rec.won[g.room] = true
  g.shift_result = "BAY CLEAR"
  g.spark(g.p.up(3.3), Mint, 4)
  g.sound(6)
}

///|
fn freight_color(id : Int32) -> Int32 {
  match id {
    1 => 0xff873c
    2 => 0x55c7ff
    3 => 0xc39bff
    4 => 0xa3e759
    _ => 0xc5cace
  }
}

///|
fn Mesh::parcel(m : Mesh, p : V, id : Int32) -> Unit {
  let c = freight_color(id)
  m.box(p, 1.64, 0.83, 1.64, 0x27343d)
  m.box(p, 1.43, 0.73, 1.68, c)
  m.box(p, 1.68, 0.73, 1.43, c)
  for i in 0..<4 {
    let f = cardinal(i)
    let plate = p.add(f.mul(1.72))
    m.box(plate, 1.01, 0.44, 0.036, Ink, f~)
    for k in 0..<id {
      m.box(
        plate
        .add(f.mul(0.083))
        .add(f.right().mul((2 * k - id + 1).to_double() * 0.216)),
        0.125,
        0.31,
        0.053,
        c,
        f~,
      )
    }
  }
  for x in [-1.1, 1.1] {
    m.box(p.add(v(x, 0.834, 0)), 0.11, 0.043, 1.61, 0xb0a180)
  }
}

///|
fn Mesh::freight_yard(m : Mesh, g : Game, i : Int32, yard : Int32) -> Unit {
  let a = g.rec.loads.unwrap()[yard]
  let p = halls[i].p
  let near = g.room == i
  let focus = if near { g.berth(a) } else { 0 }
  for j in 1..<a.length() {
    let q = p.add(bay_offset(j))
    let c = if j == a.length() - 1 { 0xc5cace } else { freight_color(j) }
    let done_ = a[j] == bay_goal(yard, j)
    let trim = if done_ { Mint } else if j == focus { Ready } else { Slate }
    m.tube(q.up(0.067), 4.6, 0.06, 0x27343d)
    m.ring(q.up(0.15), 4.21, 0.28, c)
    m.ring(q.up(0.16), 3.69, 0.11, trim)
    for k in 0..<j {
      m.box(
        q.add(v((2 * k - j + 1).to_double() * 0.57, 0.16, 0)),
        0.33,
        0.041,
        1.72,
        c,
      )
    }
    let out = bay_offset(j).unit()
    let rack = q.add(out.mul(6.85))
    let base = if j == 5 { 5.92 } else { 0.65 }
    if j != 5 {
      m.box(rack.up(0.36), 2.26, 0.35, 2.26, Slate)
      m.box(rack.up(0.71), 2.3, 0.075, 2.3, c)
      let mast = rack.add(out.mul(3.6))
      m.box(mast.up(6.5), 0.75, 6.5, 0.75, 0x336471)
      m.box(mast.up(9.1), 1.89, 1.71, 1.89, Ink)
      for k in 0..<4 {
        let f = cardinal(k)
        let front = mast.up(9.13).add(f.mul(1.91))
        for n in 0..<j {
          m.box(
            front.add(f.right().mul((2 * n - j + 1).to_double() * 0.37)),
            0.19,
            0.94,
            0.098,
            c,
            f~,
          )
        }
      }
      m.tube(mast.up(11.34), 0.86, 0.29, trim)
    } else {
      m.box(rack.up(base), 1.94, 0.16, 1.94, Ink)
      for s in [-1.0, 1.0] {
        let cord = rack.add(v(1.87 * s, base, 0))
        m.line(cord, cord.up(7.3), 0.084, Brass)
      }
    }
    let mut stack = a[j]
    let mut height = 0
    for _ in 0..<3 {
      if stack > 0 {
        height += 1
        stack = stack / 10
      }
    }
    stack = a[j]
    for n in 0..<height {
      m.parcel(
        rack.up(base + 1.03 + (height - n - 1).to_double() * 1.81),
        stack % 10,
      )
      stack = stack / 10
    }
  }
  for s in [-1.0, 1.0] {
    m.box(p.add(v(17 * s, 13.49, 0)), 0.65, 0.53, 21, 0xa76938)
    for n in [-16.5, 16.5] {
      let post = p.add(v(s * 17, 0, n))
      m.box(post.up(6.72), 0.76, 6.74, 0.76, 0x31535f)
      m.line(post.up(9.62), post.up(13.4).sub(east.mul(s * 4)), 0.46, Brass)
      m.box(post.up(13.56).sub(east.mul(s * 8.5)), 8.51, 0.56, 0.58, 0x7b4930)
    }
  }
  let trolley = if near && g.p.near(p, 23) { g.p } else { p }
  let cab = trolley.up(12.55)
  m.box(v(p.x, cab.y, cab.z), 17.5, 0.45, 0.67, 0xbd7936)
  m.box(cab.up(-0.4), 2.17, 0.63, 1.74, Slate)
  let y = if a[0] > 0 { 5.12 } else { 9.55 }
  if a[0] > 0 {
    m.parcel(trolley.up(y), a[0])
  }
  for s in [-1.0, 1.0] {
    let hook = trolley.add(v(1.19 * s, y + 0.95, 0))
    m.line(hook, cab.add(east.mul(1.19 * s)), 0.074, Brass)
  }
  m.box(trolley.up(y + 1.02), 1.67, 0.16, 0.66, Ink)
}

///|
fn Mesh::quay_hud(m : Mesh, g : Game) -> Unit {
  let yard = yard_index(g.room)
  if yard >= 0 && g.time < g.shift_time {
    m.panel(543, 466, 194, 38, Ink, alpha=0.9)
    m.engrave(
      556,
      479,
      g.shift_result,
      12,
      if g.rec.won[g.room] {
        Mint
      } else {
        Ready
      },
    )
  }
  if yard < 0 || g.rec.won[g.room] {
    return
  }
  let a = g.rec.loads.unwrap()[yard]
  let focus = g.berth(a)
  let facing = dir(g.yaw)
  let p = halls[g.room].p
  fn point(q : V) -> V {
    let d = q.sub(p)
    v(154 + d.dot(facing.right()) * 5.64, 166 - d.dot(facing) * 5.64, 0)
  }
  m.panel(24, 24, 262, 294, Ink, alpha=0.92)
  m.panel(24, 24, 54, 3, Brass)
  m.engrave(39, 39, "SORT BY MARK", 11, White)
  m.engrave(
    39,
    61,
    if a[0] == 0 {
      "HOOK EMPTY"
    } else {
      "HOOK   " + a[0].to_string()
    },
    10,
    freight_color(a[0]),
  )
  for j in 1..<a.length() {
    let loc = point(p.add(bay_offset(j)))
    let x = loc.x
    let y = loc.y
    let color = if a[j] == bay_goal(yard, j) { Mint } else { Slate }
    m.panel(x - 24, y - 22, 48, 44, if j == focus { Ready } else { color })
    m.panel(x - 22, y - 20, 44, 40, Ink)
    let spare = j == a.length() - 1
    m.engrave(
      x - 19,
      y - 6,
      if spare {
        "-"
      } else {
        j.to_string()
      },
      10,
      if spare {
        White
      } else {
        freight_color(j)
      },
    )
    let mut stack = a[j]
    for k in 0..<3 {
      if stack == 0 {
        break
      }
      let c = stack % 10
      let yy = y - 15 + k.to_double() * 11
      m.panel(x - 4, yy, 22, 9, freight_color(c))
      for n in 0..<c {
        m.panel(x - 1 + n.to_double() * 5, yy + 2, 2, 5, Ink)
      }
      stack = stack / 10
    }
  }
  let pos = point(g.p)
  if g.p.near(p, 18) {
    m.circle(pos.x, pos.y, 4, 1, White)
  }
  let hint = if focus == 0 {
    "DRIVE TO A RING"
  } else if !may_shift(a, yard, focus) {
    if a[0] == 0 {
      "EMPTY BAY"
    } else {
      "STACK FULL"
    }
  } else {
    key_name(g.settings.keys[5]) +
    (if a[0] == 0 { "   TAKE TOP" } else { "   PLACE" })
  }
  m.engrave(39, 272, hint, 10, Ready)
  m.engrave(39, 294, "DASH IS TEMPORARY", 9, White)
}
