///|
priv struct Deck {
  room : Int32
  axis : V
  n : Int32
  live : Array[Bool]
  end : Int32
  total : Int32
}

///|
fn deck(room : Int32, axis : V, rows : Array[String]) -> Deck {
  let live = []
  let mut end = 0
  let mut total = 0
  for row in rows {
    for ch in row {
      if ch == 'G' {
        end = live.length()
      }
      live.push(ch != '.')
      if ch != '.' {
        total += 1
      }
    }
  }
  { room, axis, n: rows.length(), live, end, total, }
}

///|
/// Read from the approach to the far side. Each deck has at least one
/// continuous crossing from the centre of row zero to the gold plate.
let decks : ReadOnlyArray[Deck] = [
  deck(106, north, ["++S++", "++.++", ".++++", "...++", "..G+."]),
  deck(107, north, ["++S++", "+++++", "++...", "++++.", "++++G"]),
  deck(108, east.mul(-1), [
    "...S++", "...+++", "++.++.", "+++.+G", "+.++++", "++++++",
  ]),
  deck(109, east.mul(-1), [
    ".++S++", "++++++", "++++++", "++++.+", "G....+", "++++++",
  ]),
  deck(110, north.mul(-1), [
    "+++S+++", "+++++++", "++...+.", "++...++", "+++.+++", "+++.+..", "++..+G.",
  ]),
  deck(111, north.mul(-1), [
    "+++S+++", "+.+++++", "++.++..", "G+++.++", "+.++.++", "+.+++++", "+++++++",
  ]),
]

///|
fn Deck::point(b : Deck, j : Int32) -> V {
  let off = (b.n - 1).to_double() * 0.5
  let size = 36.4 / b.n.to_double()
  halls[b.room].p
  .add(b.axis.mul(((j / b.n).to_double() - off) * size))
  .add(b.axis.right().mul(((j % b.n).to_double() - off) * size))
}

///|
fn Deck::next(b : Deck, at : Int32, key : Int32) -> Int32 {
  let j = match key {
    0 => at + b.n
    1 => if at % b.n == 0 { -1 } else { at - 1 }
    2 => at - b.n
    _ => if at % b.n == b.n - 1 { -1 } else { at + 1 }
  }
  if j < 0 || j >= b.live.length() || !b.live[j] {
    -1
  } else {
    j
  }
}

///|
priv struct Crossing {
  board : Deck
  path : Array[Int32]
  mut source : V
  mut u : Double
  mut queue : Int32
  mut finish : Double
  mut alarm : Double
}

///|
fn Game::test_deck(g : Game) -> Unit {
  let b = decks[g.room - 106]
  let index = b.n / 2
  if !g.p.near(b.point(index), 5.5) {
    return
  }
  g.deck = Some({
    board: b,
    path: [index],
    source: g.p,
    u: 0,
    queue: -1,
    finish: 0,
    alarm: 0,
  })
  g.held.fill(false)
  g.boost = false
  g.ads = false
  g.speed = 10
  g.last_velocity = zero
  g.beam.clear()
  g.sound(4)
}

///|
fn Game::deck_key(g : Game, d : Crossing, key : Int32) -> Unit {
  if d.finish > 0 {
    return
  }
  for i in 0..<=5 {
    if key == g.settings.keys[i] {
      g.held[i] = true
      d.queue = i
    }
  }
}

///|
fn Game::cross_deck(g : Game, d : Crossing, dt : Double) -> Unit {
  let b = d.board
  d.alarm = (d.alarm - dt).max(0)
  if d.finish > 0 {
    d.finish -= dt
    if d.finish <= 0 {
      g.deck = None
      g.held.fill(false)
    }
    return
  }
  let at = d.path[d.path.length() - 1]
  if d.u < 1 {
    let old = g.p
    d.u = (d.u + dt * 3).min(1)
    let goal = b.point(at)
    let t = d.u * d.u * (3 - 2 * d.u)
    g.p = d.source.mul(1 - t).add(goal.mul(t))
    g.last_velocity = g.p.sub(old).mul(1 / dt)
    g.travel += g.p.sub(old).len()
    let delta = g.heading - g.hull_yaw
    g.hull_yaw += @math.atan2(@math.sin(delta), @math.cos(delta)).clamp(
      min=-12 * dt,
      max=12 * dt,
    )
    if d.u == 1 {
      g.last_velocity = zero
      if at == b.end {
        d.finish = 1.22
        g.rec.won[g.room] = true
        g.dirty = true
        g.sound(6)
      } else {
        g.sound(17)
      }
    }
    return
  }
  let mut k = d.queue
  d.queue = -1
  if k < 0 {
    for i in 0..<=4 {
      if g.held[i] {
        k = i
      }
    }
  }
  if k < 0 {
    return
  }
  if k == 5 {
    g.deck = None
    g.held.fill(false)
    return
  }
  let next = if k == 4 && d.path.length() > 1 {
    d.path[d.path.length() - 2]
  } else if k == 4 {
    -1
  } else {
    b.next(at, k)
  }
  if next < 0 ||
    (k != 4 && d.path.contains(next)) ||
    (next == b.end && d.path.length() != b.total - 1) {
    g.held[k] = false
    d.alarm = 0.48
    g.sound(9)
    return
  }
  if k == 4 {
    ignore(d.path.pop())
  } else {
    d.path.push(next)
  }
  d.source = g.p
  d.u = 0
  g.heading = b.point(next).sub(g.p).yaw()
}

///|
fn Mesh::deck_floor(m : Mesh, g : Game, i : Int32) -> Unit {
  let b = decks[i - 106]
  let p = halls[i].p
  let w = 18.2 / b.n.to_double()
  let done = g.rec.won[i]
  let active = g.deck is Some(t) && t.board.room == i
  let path = if active { g.deck.unwrap().path } else { [] }
  m.box(p.up(0.027), 18.6, 0.042, 18.6, Ink)
  for j, on in b.live {
    if !on {
      continue
    }
    let a = b.point(j)
    let used = path.contains(j)
    let level = if active && !used { 0.39 } else { 0.16 }
    let col = if done {
      0x407669
    } else if j == b.end {
      0xbc7924
    } else if used {
      0x224646
    } else {
      0x889c9c
    }
    m.box(a.up(level / 2 + 0.07), w - 0.11, level / 2, w - 0.11, col)
    let top = a.up(level + 0.087)
    if j == b.end || (j == b.n / 2 && !active && !done) {
      m.ring(
        top,
        w - 0.74,
        0.17,
        if done {
          Mint
        } else if j == b.end {
          Ready
        } else {
          Blue
        },
      )
      if j == b.end {
        m.box(top, 0.84, 0.084, 0.84, Ready, f=dir(Pi / 4))
      }
    } else if !used {
      for s in [-1.0, 1.0] {
        m.box(
          top.add(east.mul(s * (w - 0.59))),
          0.094,
          0.052,
          w - 0.64,
          if done {
            Mint
          } else {
            White
          },
        )
      }
    }
  }
  for j in 1..<path.length() {
    let a = b.point(path[j - 1])
    let q = b.point(path[j])
    let u = if j == path.length() - 1 { g.deck.unwrap().u } else { 1.0 }
    let stop = a.add(q.sub(a).mul(u))
    if u > 0 {
      m.line(a.up(0.3), stop.up(0.3), 0.19, Mint)
      m.tube(a.up(0.3), 0.39, 0.094, Mint)
    }
  }
  for k in 0..<4 {
    let d = dir(k.to_double() * Pi / 2)
    let end = p.add(d.mul(23)).add(d.right().mul(22))
    m.tube(end.up(5.93), 0.68, 5.92, Slate)
    m.tube(end.up(12.3), 0.72, 0.54, if done { Mint } else { Brass })
    m.line(end.up(9), end.up(12).sub(d.mul(3)), 0.11, Ink)
    m.line(end.up(12), end.up(12).sub(d.mul(3.46)), 0.19, Ink)
    for s in [-1.0, 1.0] {
      let rail = p.add(d.mul(23.83)).add(d.right().mul(s * 14.72))
      m.box(rail.up(1.24), 8.66, 0.22, 0.3, 0x9b5831, f=d)
      m.box(rail.up(1.56), 8.66, 0.12, 0.3, Brass, f=d)
    }
  }
  if done {
    let exit = match i {
      106 => north
      107 | 108 => east.mul(-1)
      109 | 110 => north.mul(-1)
      _ => east
    }
    m.waymarks(p.add(exit.mul(21)), exit, Mint)
  }
}

///|
fn Mesh::deck_hud(m : Mesh, g : Game, d : Crossing) -> Unit {
  m.panel(26, 166, 262, 382, Ink, alpha=0.94)
  m.panel(26, 166, 97, 4, Mint)
  m.engrave(46, 191, "CRASH DECK", 16, White)
  let count = d.path.length()
  m.text(
    48,
    237,
    count.to_string() + " / " + d.board.total.to_string(),
    3,
    Mint,
  )
  m.engrave(46, 294, "CROSS EACH PLATE", 11, White)
  m.engrave(
    46,
    319,
    if d.finish > 0 {
      "CERTIFIED"
    } else {
      "GOLD LAST"
    },
    12,
    if d.alarm > 0 {
      Red
    } else {
      Ready
    },
  )
  for j in 0..<4 {
    m.key_hint(63 + j.to_double() * 53, 385, g.settings.keys[j])
  }
  m.key_hint(79, 451, g.settings.keys[4])
  m.engrave(134, 444, "UNDO", 12, Mint)
  m.key_hint(62, 505, g.settings.keys[5])
  m.engrave(97, 498, "LEAVE", 12, White)
}
