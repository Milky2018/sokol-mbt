///|
/// The projections and the attack share the same frozen set of rays.
fn Enemy::rays(f : Enemy) -> Array[(V, V)] {
  let paths = []
  let right = f.facing.right()
  let eye = f.center()
  let distance = f.target.sub(eye).len()
  fn add(from : V, offset : Double) -> Unit {
    let heading = f.target.add(right.mul(offset)).sub(from).unit()
    paths.push((from, from.add(heading.mul(f.reach))))
  }
  if f.pattern % 4 == 1 {
    for i in -2..<=2 {
      add(eye, i.to_double() * distance * 0.17)
    }
  } else {
    for s in [-1.0, 1.0] {
      let wing = eye.add(right.mul(s * 2.84)).add(f.facing.mul(1.44))
      match f.pattern % 4 {
        2 => add(wing, s * 0.52)
        3 =>
          for i in 0..<3 {
            add(wing, -s * i.to_double() * 2.14)
          }
        _ => add(wing, s * 2.5)
      }
    }
  }
  paths
}

///|
fn Game::guardian_attack(g : Game, f : Enemy, id : Int32) -> Unit {
  let seeking = f.pattern % 4 == 0
  let speed : Double = match f.pattern % 4 {
    0 => 11
    2 => 50
    _ => 22
  }
  for (from, to) in f.rays() {
    g.launch(
      from,
      to,
      f.reach / speed,
      0,
      if seeking {
        10
      } else {
        5
      },
      id,
      seeking~,
    )
  }
}

///|
fn Game::shot_step(g : Game, s : Shot, dt : Double) -> Unit {
  s.age += dt
  guard s.drift is Some(d) else {
    s.p = arc(s.from, s.to, s.age / s.time, s.rise)
    return
  }
  let delta = g.p.up(1.25).sub(s.p)
  if !s.locked && s.age < 1.34 && delta.len() > 6 && delta.dot(d) > 0 {
    s.drift = Some(d.add(delta.unit().mul(dt * 3.5)).unit())
  } else {
    s.locked = true
  }
  s.p = s.p.add(d.mul(dt * 11))
}

///|
fn Mesh::guardian_warning(m : Mesh, f : Enemy, g : Game, c : Int32) -> Unit {
  let seeking = f.pattern % 4 == 0
  for (from, to) in f.rays() {
    let end = g.obstruction(from, to).unwrap_or(to)
    let start = from.up(f.p.y - from.y + 0.18)
    let finish = end.up(f.p.y - end.y + 0.18)
    let tint = if seeking { Rose } else { c }
    m.line(start, finish, 0.072, tint)
    let p = start.add(finish.sub(start).mul(1 - f.warn / f.warning))
    m.ring(p, 0.39, 0.106, tint)
    if seeking {
      m.ring(from, 0.52, 0.12, tint)
    }
  }
}

///|
fn Mesh::guardian_hud(m : Mesh, f : Enemy, g : Game) -> Unit {
  let aligned = g.rear_sight(f)
  if aligned {
    for x in [-1.0, 1.0] {
      for y in [-1.0, 1.0] {
        m.stroke(
          v(640 + x * 20, 360 + y * 20, 0),
          v(640 + x * 28, 360 + y * 28, 0),
          4,
          Mint,
        )
      }
    }
  }
  m.panel(363, 56, 554, 55, Ink, alpha=0.89)
  m.engrave(379, 75, "GUARDIAN", 13, White)
  let label = if f.warn > 0 {
    match f.pattern % 4 {
      1 => "FAN"
      2 => "TWIN FLASH"
      3 => "CROSSFIRE"
      _ => "SEEKERS"
    }
  } else if aligned {
    "REAR ALIGNED"
  } else {
    "AIM IN MIRROR"
  }
  m.engrave(
    641,
    75,
    label,
    13,
    if f.warn > 0 {
      Ready
    } else if aligned {
      Mint
    } else {
      Rose
    },
  )
  if f.warn > 0 {
    m.panel(367, 105, 546 * (1 - f.warn / f.warning), 4, Ready)
  } else if f.delay > 0 {
    m.panel(367, 105, 546 * f.delay / f.recovery, 4, Mint)
  }
}

///|
fn Game::rear_sight(g : Game, f : Enemy) -> Bool {
  guard g.slot == 3 && g.beam.length() == 2 else { return false }
  let p = g.beam[1]
  p.near(f.center(), f.radius * 1.15) &&
  p.sub(g.beam[0]).flat().unit().dot(f.facing) >= 0.35
}
