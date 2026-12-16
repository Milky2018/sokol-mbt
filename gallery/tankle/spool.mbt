///|
/// The recorded layout supplies the numbered terminals and the optional
/// guide. A different routing is valid if it cools every plate.
priv struct Rack {
  room : Int32
  n : Int32
  lines : Array[Array[Int32]]
}

///|
fn rack(room : Int32, n : Int32, routes : Array[(Int32, String)]) -> Rack {
  let lines = []
  for (first, steps) in routes {
    let path = [first]
    let mut j = first
    for c in steps {
      j += match c {
        'w' => -n
        's' => n
        'd' => 1
        _ => -1
      }
      path.push(j)
    }
    lines.push(path)
  }
  { room, n, lines, }
}

///|
let racks : ReadOnlyArray[Rack] = [
  rack(135, 5, [(1, "ddd"), (7, "sds"), (21, "aww"), (0, "sdssdsddwwwa")]),
  rack(136, 6, [
    (32, "aaw"),
    (25, "wawww"),
    (20, "sdsddwwwawaa"),
    (28, "wawaawwdddds"),
  ]),
  rack(138, 7, [
    (6, "aaa"),
    (19, "awaawaassssssdddwdd"),
    (23, "ass"),
    (12, "dssaaawaaw"),
    (37, "wddddssaa"),
  ]),
  rack(141, 7, [
    (30, "aawwwwddddddsss"),
    (40, "awawaawwdddds"),
    (35, "sdd"),
    (36, "ddsdddwwawawaa"),
  ]),
  rack(143, 8, [
    (20, "wwaaassss"),
    (0, "sssssds"),
    (11, "ass"),
    (19, "sddwwwdds"),
    (61, "ddwwwwwaw"),
    (44, "ass"),
    (54, "www"),
    (48, "sddwwwdddssas"),
  ]),
  rack(145, 8, [
    (5, "ddssassss"),
    (11, "ass"),
    (0, "sssssds"),
    (20, "wwaaassss"),
    (14, "assaaw"),
    (31, "ssssaaawwa"),
    (48, "sdd"),
    (59, "wawwdddss"),
  ]),
  rack(148, 9, [
    (8, "aaasassaasasssddw"),
    (10, "dds"),
    (20, "aawwdddd"),
    (33, "ssddwwwwaa"),
    (39, "ddwwddss"),
    (28, "asssssddddwwwaas"),
    (70, "awaw"),
    (61, "dssaaaw"),
  ]),
  rack(151, 9, [
    (21, "assdssaaawwwwwwdddddsdsd"),
    (6, "dd"),
    (16, "dssssssaaaawwdd"),
    (30, "dsdddssaa"),
    (47, "awwwwdddsdsdd"),
    (66, "aaa"),
    (80, "aaaaaaaa"),
  ]),
  rack(154, 10, [
    (38, "dwwwaaaasssa"),
    (42, "ww"),
    (17, "asssaaawwwaassssdssssddwwwddds"),
    (83, "wwwddddd"),
    (81, "wwawwwwwwddddss"),
    (86, "ddwwdwwaawwdw"),
    (70, "ssd"),
    (76, "assddddww"),
  ]),
]

///|
fn rack_in(room : Int32) -> Rack? {
  for r in racks {
    if r.room == room {
      return Some(r)
    }
  }
  None
}

///|
fn Rack::point(r : Rack, j : Int32) -> V {
  let u = 40.0 / r.n.to_double()
  let f = roads[r.room + 21].axis
  let center = halls[r.room].p
  center
  .add(f.mul(20 - (j / r.n).to_double() * u - u / 2))
  .add(f.right().mul((j % r.n).to_double() * u + u / 2 - 20))
}

///|
priv struct Spool {
  rack : Rack
  paths : Array[Array[Int32]]
  mut line : Int32
  mut prev : V
  mut motion : Double
  mut jump : Bool
  mut pending : Int32
  mut guide : Bool
  mut alarm : Double
  mut finish : Double
}

///|
fn Spool::complete(s : Spool, line : Int32) -> Bool {
  s.paths[line].last() == s.rack.lines[line].last()
}

///|
fn Spool::tip(s : Spool) -> Int32 {
  s.paths[s.line].last().unwrap()
}

///|
fn Spool::filled(s : Spool) -> Int32 {
  let mut n = 0
  for i, p in s.paths {
    n += p.length()
    if !s.complete(i) {
      n += 1
    }
  }
  n
}

///|
fn Spool::joined(s : Spool) -> Int32 {
  let mut count = 0
  for i in 0..<s.paths.length() {
    if s.complete(i) {
      count += 1
    }
  }
  count
}

///|
fn Game::enter_rack(g : Game, r : Rack) -> Unit {
  if !g.p.near(halls[r.room].p, 6) {
    return
  }
  g.spool = Some({
    rack: r,
    paths: r.lines.map(path => [path[0]]),
    line: 0,
    prev: g.p,
    motion: 0,
    jump: true,
    pending: -1,
    guide: false,
    alarm: 0,
    finish: 0,
  })
  g.ads = false
  g.held.fill(false)
  g.beam.clear()
  g.speed = 10
  g.boost = false
  g.last_velocity = zero
  g.sound(4)
}

///|
fn Game::spool_key(g : Game, s : Spool, key : Int32) -> Unit {
  if s.finish > 0 {
    return
  }
  for k, binding in g.settings.keys {
    if binding != key {
      continue
    }
    match k {
      5 => {
        g.spool = None
        g.held.fill(false)
      }
      10 => {
        s.guide = !s.guide
        g.sound(17)
      }
      0..<=4 | 12 | 13 => {
        g.held[k] = true
        s.pending = k
      }
      _ => ()
    }
    break
  }
}

///|
fn Spool::select(s : Spool, line : Int32) -> Unit {
  s.prev = s.rack.point(s.tip())
  s.line = line
  s.jump = true
  s.motion = 0
}

///|
fn Spool::lay_step(s : Spool, key : Int32) -> Bool {
  let r = s.rack
  let n = r.n
  let at = s.tip()
  let path = s.paths[s.line]
  let j = match key {
    0 => at - n
    1 => if at % n == 0 { -1 } else { at - 1 }
    2 => at + n
    3 => if at % n == n - 1 { -1 } else { at + 1 }
    _ => if path.length() > 1 { path[path.length() - 2] } else { -1 }
  }
  if j < 0 || j >= n * n {
    return false
  }
  if path.length() > 1 && j == path[path.length() - 2] {
    ignore(path.pop())
  } else {
    if s.complete(s.line) {
      return false
    }
    for i, p in s.paths {
      if p.contains(j) || (i != s.line && r.lines[i].last() == Some(j)) {
        return false
      }
    }
    path.push(j)
  }
  s.prev = r.point(at)
  s.jump = false
  s.motion = 0
  true
}

///|
fn Game::lay(g : Game, s : Spool, dt : Double) -> Unit {
  let n = s.paths.length()
  if g.delay <= 0 {
    g.heat = (g.heat - (if g.has(Filter) { 62.5 } else { 50.0 }) * dt).max(0)
    if g.heat <= 30 {
      g.hot = false
    }
  }
  s.alarm = (s.alarm - dt).max(0)
  if s.finish > 0 {
    s.finish -= dt
    if s.finish <= 0 {
      g.spool = None
      g.held.fill(false)
      g.yaw = roads[g.room + 22].axis.yaw()
    }
    return
  }
  if s.motion < 1 {
    s.motion = (s.motion + dt * (if s.jump { 2.12 } else { 3.5 })).min(1)
    if s.motion == 1 && !s.jump {
      if s.complete(s.line) {
        g.sound(11 + s.line % 6)
        if s.joined() == n {
          if s.filled() == s.rack.n * s.rack.n {
            s.finish = 1.35
            g.rec.won[g.room] = true
            g.dirty = true
            g.sound(6)
          }
        } else {
          for j in 1..<n {
            let next = (s.line + j) % n
            if !s.complete(next) {
              s.select(next)
              s.pending = -1
              g.held.fill(false)
              break
            }
          }
        }
      } else {
        let path = s.paths[s.line]
        let j = path.length() - 1
        let bend = j >= 2 && path[j] - path[j - 1] != path[j - 1] - path[j - 2]
        g.sound(if bend { 20 } else { 19 })
      }
    }
    return
  }
  let mut k = s.pending
  s.pending = -1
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
  if k == 12 || k == 13 {
    s.select((s.line + (if k == 12 { 1 } else { n - 1 })) % n)
    g.sound(17)
  } else if !s.lay_step(k) && s.alarm <= 0 {
    s.alarm = 0.32
    g.sound(9)
  }
}
