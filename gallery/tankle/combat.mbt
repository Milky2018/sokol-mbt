///|
priv struct Shot {
  from : V
  to : V
  time : Double
  rise : Double
  damage : Double
  owner : Int32
  mine : Bool
  mut drift : V?
  mut locked : Bool
  mut age : Double
  mut p : V
}

///|
priv struct Gear {
  mut p : V
  mut life : Double
}

///|
priv struct Fx {
  p : V
  color : Int32
  size : Double
  mut life : Double
}

///|
fn Game::spark(g : Game, p : V, color : Int32, size : Double) -> Unit {
  g.fx.push({ p, color, size, life: 0.42, })
}

///|
fn Game::drop_gear(g : Game, p : V) -> Unit {
  g.gears.push({ p: p.up(0.8), life: 14, })
}

///|
fn Game::launch(
  g : Game,
  from : V,
  to : V,
  time : Double,
  rise : Double,
  damage : Double,
  owner : Int32,
  mine~ : Bool = false,
  seeking~ : Bool = false,
) -> Unit {
  g.shots.push({
    from,
    to,
    time,
    rise,
    damage,
    owner,
    mine,
    drift: if seeking {
      Some(to.sub(from).unit())
    } else {
      None
    },
    locked: false,
    age: 0,
    p: from,
  })
}

///|
fn arc(a : V, b : V, t : Double, h : Double) -> V {
  a.add(b.sub(a).mul(t)).up(4 * h * t * (1 - t))
}

///|
fn Road::intercepts(e : Road, p : V) -> Bool {
  let d = p.sub(e.door())
  d.dot(e.axis).abs() < 0.7 &&
  d.dot(e.axis.right()).abs() <= 6 &&
  d.y >= -0.6 &&
  d.y < (if e.gate == Tray { 2.4 } else { 7 })
}

///|
fn Game::obstruction(g : Game, from : V, to : V) -> V? {
  let d = to.sub(from)
  let n = (d.len() * 1.5).to_int()
  for i in 1..<n {
    let p = from.add(d.mul(i.to_double() / n.to_double()))
    for b in g.blocks {
      if b.hit(p, 0.05) {
        return Some(p)
      }
    }
    if g.terrain(p) {
      return Some(p)
    }
  }
  None
}

///|
fn Game::clear(g : Game, from : V, to : V) -> Bool {
  g.obstruction(from, to) is None
}

///|
fn Game::terrain(g : Game, p : V) -> Bool {
  for h in halls {
    let d = p.sub(h.p)
    let x = d.x.abs().max(d.z.abs())
    if x > h.radius + 0.5 {
      continue
    }
    if d.y <= 0 && d.y > -1.5 {
      return true
    }
    if h.roof > 0 && d.y >= h.roof && d.y < h.roof + 1 {
      return true
    }
    if x > h.radius - 0.55 && d.x.abs().min(d.z.abs()) > 6 && d.y > 0 && d.y < 7 {
      return true
    }
  }
  for i, e in roads {
    if e.bed == Lift {
      continue
    }
    let d = p.sub(e.start)
    let u = d.dot(e.axis)
    if u < 0 || u > e.length || d.dot(e.axis.right()).abs() > 6 {
      continue
    }
    let y = p.y - e.point(u / e.length).y
    if y <= 0 && y > -1.2 {
      return true
    }
    if !g.open(i) && e.intercepts(p) {
      return true
    }
  }
  false
}

///|
fn Game::blast(
  g : Game,
  p : V,
  r : Double,
  damage : Double,
  hull : Double,
  owner : Int32,
) -> Unit {
  g.spark(p, 0xff923d, r)
  for j, f in g.foes {
    if j != owner &&
      f.hp > 0 &&
      f.center().near(p, r + f.radius) &&
      g.clear(p, f.center()) {
      g.damage(f, damage, f.center().sub(p), overhead=true, contact=p)
    }
  }
  if hull > 0 && p.near(g.p.up(1), r + 0.8) && g.clear(p, g.p.up(1)) {
    g.hurt_tank(hull, p)
  }
  for b in g.blocks {
    if b.p.near(p, r + 1) && b.hp > 0 {
      if b.mat == Vessel && b.fuse == 0 {
        b.fuse = 0.8
      }
      if b.mat == Wood {
        b.hp -= damage
      }
    }
  }
}

///|
fn Game::impact(g : Game, p : V, descending : Bool, from : V) -> Bool {
  if descending && g.room == 104 && !g.rec.won[104] && p.y >= 0 && p.y < 1.36 {
    let q = platen(g.plates, g.time)
    if p.flat().near(q, 2.93) {
      g.plates += 1
      g.sound(11 + g.plates)
      if g.plates == 5 {
        g.rec.won[104] = true
        g.dirty = true
        g.sound(6)
      }
      return true
    }
  }
  for i, e in roads {
    if g.open(i) || e.bed == Lift || !e.door().near(p, 5) {
      continue
    }
    let d = p.sub(e.door())
    if e.gate == Tray &&
      (e.a != 47 || g.primed()) &&
      descending &&
      d.y >= 2.1 &&
      d.y < 3.4 &&
      d.flat().len() < 3 {
      g.power(i, remote=true)
      return true
    }
    if d.up(-1.8).len() < 1.65 &&
      (
        e.gate == Impact ||
        (e.gate == Foundry && g.rec.won[69]) ||
        (e.gate == Back && from.sub(e.door()).dot(e.axis) < 0)
      ) {
      g.power(i)
      return true
    }
  }
  if p.near(halls[11].p, 21) && g.dispatch_hit(p) {
    return true
  }
  for i, on in g.rec.switches {
    if i < 3 {
      continue
    }
    if (!on || i == 8 || (i is (3 | 4) && g.rec.bloom < 2)) &&
      switch_pos(i).near(p, 1.75) {
      if i == 6 {
        if g.signal == 0 && g.room == 134 {
          g.signal = 0.001
          g.held.fill(false)
          g.ads = false
          g.sound(4)
        }
        return true
      } else if i == 8 {
        g.rec.mirror = (g.rec.mirror + 1) % 4
      } else if i == 7 {
        if g.ferry > 0 {
          return true
        }
        g.ferry = 0.001
      } else if i is (3 | 4) && g.gutters[i - 3] > 0 && g.gutters[i - 3] < 1 {
        // A detent cannot be engaged again while the trough is swinging.
        return true
      } else {
        g.rec.switches[i] = !on
      }
      g.sound(4)
      g.dirty = true
      return true
    }
  }
  false
}

///|
fn Game::collide(g : Game, s : Shot) -> Bool {
  let p = s.p
  let player = s.owner < 0
  if g.safe(p) {
    return true
  }
  if player && g.impact(p, s.rise > 0 && s.age > s.time * 0.5, s.from) {
    return true
  }
  if g.terrain(p) {
    return true
  }
  for b in g.blocks {
    if b.hit(p, 0.2) {
      if b.mat == Wood {
        b.hp -= s.damage
      }
      if b.mat == Vessel && b.fuse == 0 {
        b.fuse = 0.8
      }
      return true
    }
  }
  if !player && p.near(g.p.up(1.25), 0.8) {
    if s.rise == 0 {
      g.hurt_tank(s.damage, s.from)
    }
    return true
  }
  for j, f in g.foes {
    if j != s.owner && f.hp > 0 && f.center().near(p, f.radius * 1.15) {
      if s.rise == 0 {
        g.damage(
          f,
          if player {
            s.damage
          } else {
            1.5
          },
          p.sub(s.from),
          contact=p,
        )
      }
      return true
    }
  }
  if player {
    for other in g.shots {
      if other.owner >= 0 && other.p.near(p, 0.85) {
        other.age = 100
        return true
      }
    }
  }
  false
}

///|
fn Game::projectiles(g : Game, dt : Double) -> Unit {
  for s in g.shots {
    if s.age >= 100 {
      continue
    }
    if s.owner >= 0 {
      let shooter = g.foes[s.owner]
      if halls[shooter.home].boss() && g.rec.won[shooter.home] {
        s.age = 100
        continue
      }
    }
    if s.mine && s.age >= s.time {
      s.age += dt
      if s.p.near(g.p, 2.3) {
        g.blast(s.p, 3, 3, 5, s.owner)
        s.age = 100
      }
      if s.age > 12 {
        s.age = 100
      }
      continue
    }
    let n = if s.to.sub(s.from).len() / s.time > 60 { 4 } else { 2 }
    for _ in 0..<n {
      g.shot_step(s, dt / n.to_double())
      if s.mine && s.age >= s.time {
        s.p = s.to
        break
      }
      if g.collide(s) {
        if s.rise > 0 && !g.safe(s.p) {
          g.blast(
            s.p,
            3,
            if s.owner < 0 {
              s.damage
            } else {
              3
            },
            if s.owner < 0 {
              0
            } else {
              s.damage
            },
            s.owner,
          )
        } else {
          g.spark(s.p, 0xffc66d, 0.85)
        }
        s.age = 100
        break
      }
      if (s.rise == 0 && s.age >= s.time) || s.age > s.time * 2.4 {
        s.age = 100
        break
      }
    }
  }
  g.shots.retain(s => s.age < 100)
  for gear in g.gears {
    gear.life -= dt
    if gear.p.near(g.p.up(1), 2.1) {
      g.hp = (g.hp + 5).min(g.max_hp())
      g.heat = (g.heat - 50).max(0)
      g.hot = false
      gear.life = 0
      g.sound(5)
    }
  }
  g.gears.retain(a => a.life > 0)
  for fx in g.fx {
    fx.life -= dt
  }
  g.fx.retain(a => a.life > 0)
}

///|
fn Game::aim(g : Game) -> V {
  let pitch = (g.pitch - g.settings.pitch * Pi / 180).clamp(
    min=-0.698,
    max=0.698,
  )
  let flat = dir(g.yaw)
  if g.ads || g.slot is (1 | 2) {
    return flat.mul(@math.cos(pitch)).up(-@math.sin(pitch))
  }
  // Sight from the follow camera, then shoot from the actual turret.
  // Only a surface intersected by the center ray can change the barrel angle.
  let ray = flat.mul(@math.cos(g.pitch)).up(-@math.sin(g.pitch))
  let pivot = g.p
    .up(3.2 + g.settings.height)
    .add(flat.right().mul(g.settings.offset))
  for j in 1..<=(g.reach() * 2).to_int() {
    let p = pivot.add(ray.mul(j.to_double() / 2))
    let hit = g.foes.any(f => f.hp > 0 && f.center().near(p, f.radius)) ||
      g.blocks.any(b => b.hit(p, 0)) ||
      g.terrain(p)
    if hit {
      let d = p.sub(g.muzzle())
      if p.y <= g.p.y && (p.y - g.p.y).abs() < 0.6 && pitch.abs() < 0.11 {
        return flat
      }
      let a = @math.atan2(d.y, d.flat().len()).clamp(min=-0.698, max=0.698)
      return d.flat().unit().mul(@math.cos(a)).up(@math.sin(a))
    }
  }
  flat.mul(@math.cos(pitch)).up(-@math.sin(pitch))
}

///|
fn Game::muzzle(g : Game) -> V {
  g.p.up(1.7)
}

///|
fn Game::landing(g : Game) -> V {
  let point = g.p.add(dir(g.yaw).mul(g.range))
  for e in roads {
    if e.gate == Tray &&
      (e.a != 47 || g.primed()) &&
      point.sub(e.door()).flat().len() < 3 &&
      (point.y - e.door().y).abs() <= 8 {
      return e.door().up(2.6)
    }
  }
  for h in halls {
    if h.inside(point) {
      for b in g.blocks {
        if b.mat == Steel && b.hit(point.up(0.1), 0) {
          return v(point.x, b.p.y + b.size.y, point.z)
        }
      }
      return v(point.x, h.p.y, point.z)
    }
  }
  point
}

///|
fn Game::magnet(g : Game, dt : Double) -> Unit {
  let start = g.muzzle()
  if g.pump is Some(p) && !g.rec.won[p.room] {
    let target = p.aimed(g)
    if target >= 0 {
      g.beam.push(cylinder(p.room, target).up(1.5))
      if !p.latched {
        g.sound(if p.select(target) { 4 } else { 9 })
        p.latched = true
      }
      return
    }
  }
  let direction = g.aim()
  let mut best = 28.0
  let mut target = -1
  let mut end = start.add(direction.mul(17))
  fn consider(id : Int32, p : V, r : Double) -> Unit {
    let d = p.sub(start)
    let dist = d.len()
    let locked = g.tether == id
    if dist >=
      (if id >= 100 && id < 200 { 27 } else if locked { 22 } else { 17 }) {
      return
    }
    let offset = if id < 100 { d.flat() } else { d }
    let forward = if id < 100 { direction.flat().unit() } else { direction }
    if !locked &&
      (
        dist > best ||
        offset.dot(forward) < 0 ||
        offset.sub(forward.mul(offset.dot(forward))).len() > r
      ) {
      return
    }
    if id != 400 && !g.clear(start, p.sub(d.unit().mul(1))) {
      return
    }
    best = if locked { 0 } else { dist }
    target = id
    end = p
  }
  for i, e in roads {
    if e.gate == Grip && !g.open(i) {
      consider(i, e.door().up(1.8), 2.4)
    }
  }
  for i, f in g.foes {
    if f.hp > 0 && (f.shield || f.k is (Scout | Skirmisher | Miner)) {
      consider(100 + i, f.center(), 2.2)
    }
  }
  for i, a in g.gears {
    consider(200 + i, a.p, 2.4)
  }
  for i, s in g.shots {
    if s.owner >= 0 && s.rise > 0 {
      consider(500 + i, s.p, 2.5)
    }
  }
  for b in g.blocks {
    if b.mat == Slide {
      consider(400, b.p, 3)
    }
  }
  if g.tether != target {
    g.tension = 0
  }
  g.tether = target
  g.beam.push(end)
  g.tension += dt
  if target == 400 {
    for b in g.blocks {
      if b.mat == Slide {
        let z = (g.p.z - b.p.z).clamp(min=-12 * dt, max=12 * dt)
        let next = (g.rec.shield + z).clamp(min=-10, max=10)
        let p = halls[15].p.add(v(-6, 2, next))
        if p.flat().near(g.p.flat(), 5.5) || g.rec.shield == next {
          return
        }
        g.rec.shield = next
        b.p = p
        g.dirty = true
      }
    }
  } else if target >= 500 {
    g.shots[target - 500].age = 100
  } else if target >= 200 {
    let a = g.gears[target - 200]
    a.p = a.p.add(start.sub(a.p).unit().mul(32 * dt))
  } else if target >= 100 {
    let f = g.foes[target - 100]
    if f.shield {
      if g.tension >= 0.7 {
        f.shield = false
        f.delay = 1
        g.sound(4)
      }
    } else {
      ignore(g.walk(f, g.p.sub(f.p).flat().unit().mul(12 * dt)))
      f.attack = 0
      f.warn = 0
    }
  } else if target >= 0 && g.tension >= 0.6 {
    g.power(target)
  }
  g.add_heat(dt * (if target >= 0 { 12 } else { 3 }))
}

///|
fn mirror(room : Int32, side : Int32, angle : Int32) -> (V, V) {
  let p = halls[room].p.up(1.7)
  if room == 37 {
    let sign : Double = if side == 0 { -1 } else { 1 }
    let pane = v(12 * sign, 0, 13)
    // Bisect the rays from the approach and from the rear aperture.
    let inbound = pane.add(north.mul(17)).unit()
    return (p.add(pane), inbound.add(pane.unit()).unit())
  }
  let turn = if room == 36 { angle.to_double() * Pi / 2 } else { 0.0 }
  (p.add(v(0, 0, 9)), dir(-Pi / 4 + turn))
}

///|
fn receiver(room : Int32) -> V {
  halls[room].p.add(v(15, 1.7, 9))
}

///|
fn Game::laser(g : Game, dt : Double) -> Unit {
  let target = if g.room is (115 | 121) && !g.rec.won[g.room] {
    Some(star_position(g.room, g.scans, g.time))
  } else {
    None
  }
  let mut ray = g.aim()
  let mut p = g.muzzle()
  let mut bounces = 0
  let mut skip = 0
  let dmg = dt * (if g.has(Iris) { 4.5 } else { 3 })
  for _ in 0..<(g.reach() * 3).to_int() {
    p = p.add(ray.mul(1.0 / 3))
    if g.terrain(p) || g.safe(p) {
      break
    }
    if g.blocks.any(b => b.hit(p, 0)) {
      break
    }
    if target is Some(star) && p.near(star, 1.61) {
      if dt > 0 {
        g.expose(dt)
      }
      g.beam.push(p)
      return
    }
    if skip > 0 {
      skip -= 1
      continue
    }
    let mut normal = zero
    for room in [36, 49, 37] {
      if !p.near(halls[room].p, 24) {
        continue
      }
      let face = p.sub(receiver(room))
      if room != 37 &&
        face.x >= -0.5 &&
        face.x <= 0.34 &&
        face.y.abs() <= 1.6 &&
        face.z.abs() <= 1.6 {
        if room == 49 && !g.feed_ready() {
          break
        }
        if dt > 0 &&
          bounces > 0 &&
          ray.x > 0 &&
          face.x < 0 &&
          face.y.abs() <= 1.35 &&
          face.z.abs() <= 1.35 {
          for i, e in roads {
            if e.gate == Receiver &&
              ((room == 36 && e.a == 36) || (room == 49 && e.a == 46)) {
              g.power(i, remote=true)
            }
          }
        }
        g.beam.push(p)
        return
      }
      for j in 0..<(if room == 37 { 2 } else { 1 }) {
        let (center, n) = mirror(room, j, g.rec.mirror)
        // Intersect the same plane as the reflected camera. A slab test
        // shifts the outgoing segment and can bounce a parallel ray.
        let rate = ray.dot(n)
        if rate.abs() < 0.000001 {
          continue
        }
        let over = p.sub(center).dot(n) / rate
        if over < 0 || over > 1.0 / 3 {
          continue
        }
        let contact = p.sub(ray.mul(over))
        let d = contact.sub(center)
        if d.dot(n.right()).abs() < 4.5 && d.y.abs() < 2.4 {
          p = contact
          normal = n
          break
        }
      }
    }
    for f in g.foes {
      if f.hp <= 0 || !f.center().near(p, f.radius * 1.15) {
        continue
      }
      if f.k is (Inspector | Prism) && ray.dot(f.facing) < -0.25 {
        normal = f.facing
        break
      }
      if dt > 0 {
        g.damage(f, dmg, ray)
      }
      g.beam.push(p)
      return
    }
    if normal != zero {
      if bounces >= 5 {
        break
      }
      ray = ray.sub(normal.mul(2.0 * normal.dot(ray)))
      g.beam.push(p)
      skip = 3
      bounces += 1
    }
  }
  g.beam.push(p)
}

///|
fn Game::fire(g : Game, dt : Double) -> Unit {
  g.beam.clear()
  let active = g.held[12] && g.hurt <= 0 && !g.hot
  if g.slot == 3 {
    g.laser(if active && !g.safe(g.p) { dt } else { 0 })
  }
  if !active || g.slot != 1 {
    g.tether = -1
    g.tension = 0
  }
  if !active || g.cooldown > 0 {
    return
  }
  if g.slot != 1 && g.safe(g.p) {
    g.cooldown = 0.3
    g.sound(9)
    return
  }
  g.delay = 0.75
  match g.slot {
    0 => {
      g.launch(
        g.muzzle(),
        g.muzzle().add(g.aim().mul(g.reach())),
        g.reach() / 55,
        0,
        if g.has(Jacket) {
          2.25
        } else {
          1.5
        },
        -1,
      )
      g.cooldown = 0.4
      g.recoil = 0.2
      g.add_heat(14)
      g.sound(2)
    }
    1 => g.magnet(dt)
    2 => {
      g.launch(
        g.muzzle(),
        g.landing(),
        0.95,
        10,
        if g.has(Band) {
          3.75
        } else {
          2.5
        },
        -1,
      )
      g.cooldown = 1.05
      g.recoil = 0.3
      g.add_heat(35)
      g.sound(3)
    }
    _ => g.add_heat(42 * dt)
  }
}
