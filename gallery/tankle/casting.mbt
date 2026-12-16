///|
/// Ports are numbered clockwise, starting at +Z. Each tile has exactly
/// two connected ports. The network is evaluated from its actual inlet.
priv struct Casting {
  room : Int32
  first : Int32
  inlet : Int32
  outlet : Int32
  cells : Array[(Int32, Int32, Int32)]
}

///|
let castings : ReadOnlyArray[Casting] = [
  {
    room: 64,
    first: 0,
    inlet: 0,
    outlet: 1,
    cells: [(0, 1, 5), (0, 0, 12), (1, 0, 5)],
  },
  {
    room: 62,
    first: 3,
    inlet: 2,
    outlet: 1,
    cells: [(0, -1, 6), (-1, -1, 9), (-1, 0, 3), (0, 0, 10), (1, 0, 5)],
  },
  {
    room: 67,
    first: 8,
    inlet: 2,
    outlet: 3,
    cells: [
      (0, -1, 12),
      (1, -1, 6),
      (1, 0, 10),
      (1, 1, 9),
      (0, 1, 12),
      (0, 0, 6),
      (-1, 0, 10),
    ],
  },
  {
    room: 69,
    first: 15,
    inlet: 0,
    outlet: 2,
    cells: [
      (0, 1, 3),
      (-1, 1, 9),
      (-1, 0, 12),
      (0, 0, 5),
      (1, 0, 3),
      (1, -1, 6),
      (0, -1, 9),
    ],
  },
]

///|
fn initial_valves() -> Array[Int32] {
  let a = []
  for line in castings {
    for c in line.cells {
      a.push(c.2)
    }
  }
  a
}

///|
fn hot_plate(i : Int32) -> Bool {
  let h = halls[i]
  (
    i
    is (40..<=43
    | 137
    | 144
    | 149
    | 155
    | 160
    | 166
    | 169
    | 174
    | 176
    | 180
    | 182
    | 187
    | 191
    | 196) ||
    (h.region == 6 && i < 158 && i != 51) ||
    (h.region == 0 && h.p.y >= -16)
  ) &&
  !h.hive
}

///|
fn cardinal(port : Int32) -> V {
  match port {
    0 => north
    1 => east
    2 => north.mul(-1)
    _ => east.mul(-1)
  }
}

///|
fn Casting::point(line : Casting, index : Int32) -> V {
  let (x, z, _) = line.cells[index]
  halls[line.room].p.add(v(x.to_double() * 10, 0, z.to_double() * 10))
}

///|
/// Each live channel remembers which port received the flow.
fn Casting::flow(line : Casting, tiles : Array[Int32]) -> (Array[Int32], Bool) {
  let lit = Array::make(line.cells.length(), -1)
  let mut index = 0
  let mut entry = line.inlet
  while lit[index] < 0 {
    let mask = tiles[line.first + index]
    if (mask & (1 << entry)) == 0 {
      break
    }
    lit[index] = entry
    let exit = match mask ^ (1 << entry) {
      1 => 0
      2 => 1
      4 => 2
      _ => 3
    }
    if index == line.cells.length() - 1 && exit == line.outlet {
      return (lit, true)
    }
    let next = line.point(index).add(cardinal(exit).mul(10))
    let mut target = -1
    for i in 0..<line.cells.length() {
      if line.point(i) == next {
        target = i
        break
      }
    }
    if target < 0 {
      break
    }
    index = target
    entry = (exit + 2) % 4
  }
  (lit, false)
}

///|
fn Game::near_valve(g : Game, line : Casting) -> Int32 {
  for j in 0..<line.cells.length() {
    if line.point(j).near(g.p, 4.2) {
      return j
    }
  }
  -1
}

///|
fn Game::turn_valve(g : Game) -> Unit {
  for line in castings {
    if g.room != line.room || g.rec.won[line.room] {
      continue
    }
    let j = g.near_valve(line)
    if j < 0 {
      return
    }
    let a = g.rec.valves.unwrap()
    let i = line.first + j
    let before = line.flow(a).0
    a[i] = ((a[i] << 1) & 15) | (a[i] >> 3)
    g.spinning = i
    g.last_turn = g.clock
    let (lit, complete) = line.flow(a)
    let p = line.point(j)
    g.spark(p.up(0.3), Brass, 1.9)
    g.sound(9, at=p)
    if complete {
      g.rec.won[line.room] = true
      g.sound(6)
      g.spark(line.point(line.cells.length() - 1).up(0.44), Mint, 4)
    } else if lit.filter(x => x >= 0).length() >
      before.filter(x => x >= 0).length() {
      g.sound(5)
    }
    g.dirty = true
    return
  }
}

///|
/// A captive ingot can be nudged round each bend but cannot leave the
/// rails. A completed delivery stays at its receiver after reconstruction.
let rail_path : ReadOnlyArray[V] = [
  v(-12, 0, -9),
  v(-12, 0, 9),
  v(11, 0, 9),
  v(11, 0, -9),
  v(0, 0, -9),
  zero,
]

///|
fn Block::rail_direction(b : Block) -> V {
  let i = b.phase.to_int()
  rail_path[i + 1].sub(rail_path[i]).unit()
}

///|
fn Game::shunt(g : Game, b : Block, d : V) -> Bool {
  let a = b.rail_direction()
  let off = b.p.sub(g.p)
  if off.dot(a) < 3 || off.dot(a.right()).abs() > 2.9 || d.dot(a) <= 0 {
    return false
  }
  let stop = halls[66].p.add(rail_path[b.phase.to_int() + 1]).up(b.size.y)
  let step = d.dot(a)
  if stop.sub(b.p).dot(a) <= step {
    b.p = stop
    b.phase += 1
    g.sound(4, at=stop)
    if b.phase.to_int() == rail_path.length() - 1 {
      b.hp = 0
      g.rec.won[66] = true
      g.dirty = true
      g.sound(6)
      g.spark(stop, Mint, 3.5)
    }
    // The rail accepts only the remaining part of this tick's movement.
    // Keep the previous vehicle position if the full tick would overlap.
    return !b.hit(g.p.add(d).up(1), 2.15)
  } else {
    b.p = b.p.add(a.mul(step))
  }
  true
}

///|
/// The press opens slowly, flashes during the final second and drops.
/// Contact trips the clutch once and sends the die back up.
fn Game::stamp(g : Game, b : Block, dt : Double) -> Unit {
  let old = b.phase
  b.phase += dt
  if b.phase >= 5.2 {
    b.phase -= 5.2
  }
  let floor = halls[63].p.y
  let p = v(b.p.x, floor, b.p.z)
  let near = p.near(g.p, 36)
  if old < 2.45 && b.phase >= 2.45 && near {
    g.sound(1, at=p)
  }
  let down = b.phase >= 3.45
  let mut gap = if down {
    7.7 * (1 - ((b.phase - 3.45) / 0.47).clamp(min=0, max=1))
  } else {
    7.7 * (b.phase / 0.95).min(1)
  }
  if near && down && gap < 3.55 {
    let d = g.p.sub(p)
    if d.x.abs() < b.size.x + 2.16 && d.z.abs() < b.size.z + 2.16 {
      g.hurt_tank(5, p)
      b.phase = 0.45
      gap = 3.65
    } else if old < 3.92 && b.phase >= 3.92 {
      g.sound(3, at=p)
      g.spark(p.up(0.45), 0xff833c, 3.2)
    }
  }
  b.p = p.up(gap + b.size.y)
}

///|
fn slag(d : V, time : Double) -> Bool {
  for s in [-1.0, 1.0] {
    let x = d.x - 8 * s
    if x.abs() < 3.9 &&
      d.z.abs() < 21 &&
      (d.z - 10 * s * @math.sin(time * 0.58)).abs() > 4.6 {
      return true
    }
  }
  false
}
