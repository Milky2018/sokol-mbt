///|
priv struct Enemy {
  home : Int32
  k : Kind
  boss : Bool
  origin : V
  maxhp : Double
  radius : Double
  reach : Double
  speed : Double
  warning : Double
  recovery : Double
  mut hp : Double
  mut p : V
  mut facing : V
  mut target : V
  mut delay : Double
  mut warn : Double
  mut attack : Double
  mut memory : Double
  mut contact : Double
  mut flash : Double
  mut shield : Bool
  mut pattern : Int32
  mut reserves : Int32
  mut vent : Double
  mut jam : Double
  mut snag : Double
  sides : Array[Double]
  stations : Array[Station]
}

///|
fn enemy(home : Int32, k : Kind, j : Int32) -> Enemy {
  let (hp, speed, reach, warning, recovery) : (
    Double,
    Double,
    Double,
    Double,
    Double,
  ) = match k {
    Scout => (2, 5, 15, 1.05, 1.5)
    Turret => (if home == 33 { 6 } else { 2 }, 0, 27, 1.2, 1.5)
    Guard => (if home == 7 { 3 } else { 5 }, 3.8, 12, 1.5, 1.6)
    Skirmisher => (if home >= 30 { 4 } else { 2 }, 6.2, 18, 0.8, 1.4)
    Sniper =>
      (
        if home == 44 {
          6
        } else if home == 34 {
          5
        } else {
          3
        },
        2.8,
        86,
        2.2,
        2.2,
      )
    Artillery =>
      (
        if home == 27 {
          7
        } else if home == 14 {
          5
        } else {
          3
        },
        2.5,
        55,
        1.4,
        2.8,
      )
    Miner => (5, 4.6, 13, 0.8, 2.1)
    Welder => (if home == 41 { 8 } else { 3 }, 6.8, 18, 0.9, 0.9)
    Repairer => (6, 4.5, 10, 1, 2)
    Inspector => (5, 3.2, 16, 1.6, 1.9)
    Hunter => (3, 6, 24, 1.3, 2)
    Dredger => (5, 2.4, 11, 1.2, 2.4)
    Interceptor => (8, 11.2, 11, 0.75, 0.75)
    Bastion => (if home == 48 { 14 } else { 12 }, 7.6, 24, 0.85, 0.75)
    Siege => (11, 5, 55, 0.95, 1.4)
    Prism => (11, 6.4, 32, 0.9, 0.85)
    Flanker => (if home == 47 { 10 } else { 9 }, 12.4, 36, 0.55, 0.7)
    Ram => (9, 4, 44, 1.3, 1.8)
    Sorter => (24, 0, 50, 1.46, 1.36)
    Overseer => (36, 0, 55, 1.25, 1.55)
    Guardian => (36, 1, 58, 1.1, 2.2)
    Keeper => (63, 0, 60, 1.05, 1.4)
  }
  let boss = k is (Ram | Sorter | Overseer | Guardian | Keeper)
  let side : Double = if k == Overseer {
    10
  } else if k == Keeper {
    6.75
  } else {
    0
  }
  let offset = if boss {
    zero
  } else if home == 14 {
    v(if j < 2 { -17 } else { 17 }, 3.8, if j % 2 == 0 { -9 } else { 9 })
  } else if home == 41 {
    if k == Siege {
      v(-15, 0, -4)
    } else {
      v(-3, 0, 9)
    }
  } else if home == 131 {
    match k {
      Repairer => v(-14, 0, -7)
      Interceptor => v(10, 0, 3)
      _ => v(-5, 0, 2)
    }
  } else if home is (191 | 196) && j == 3 {
    v(0, 0, -12)
  } else if home == 78 && k == Scout {
    v(1, 0, 7)
  } else if home == 90 && k == Dredger {
    v(2, 0, 6)
  } else if halls[home].boss() {
    v(if j == 0 { -13 } else { 13 }, 0, 13)
  } else {
    match j {
      0 => v(-4, 0, 3)
      1 => v(6, 0, if home is (1 | 9 | 27) { 0 } else { -3 })
      _ => v(3, 0, 9)
    }
  }
  let p = halls[home].p.add(offset)
  {
    home,
    k,
    boss,
    origin: p,
    maxhp: hp,
    radius: if boss {
      3.6
    } else if hp >= 8 {
      2
    } else {
      1.35
    },
    reach,
    speed,
    warning,
    recovery,
    hp,
    p,
    facing: if k is (Ram | Sorter | Overseer) {
      east.mul(-1)
    } else {
      dir(Pi)
    },
    target: p,
    // The two banks alternate. Each pair locks onto roughly the same
    // position, leaving a window to aim from the next patch of clear floor.
    delay: if home == 14 {
      0.96 + (j / 2).to_double() * 2.1 + (j % 2).to_double() * 0.26
    } else {
      1.2 + j.to_double() * 0.63
    },
    warn: 0,
    attack: 0,
    memory: 0,
    contact: 0,
    flash: 0,
    shield: k is (Guard | Dredger | Bastion),
    pattern: 0,
    reserves: 0,
    vent: 0,
    jam: 0,
    snag: 0,
    sides: [side, side],
    stations: if k == Overseer {
      [station(0.45, 0), station(2.28, 1), station(0.73, 2)]
    } else {
      []
    },
  }
}

///|
fn Enemy::center(f : Enemy) -> V {
  f.p.up(if f.boss { 2.1 } else { 1.35 })
}

///|
fn Enemy::armored(f : Enemy) -> Bool {
  f.sides[0] + f.sides[1] > 0
}

///|
fn Game::damage(
  g : Game,
  f : Enemy,
  amount : Double,
  incoming : V,
  overhead~ : Bool = false,
  red~ : Bool = false,
  contact? : V,
) -> Unit {
  if f.hp <= 0 || (f.boss && g.arena != f.home) {
    return
  }
  let front = incoming.flat().unit().dot(f.facing) < -0.35
  let mut dmg = amount
  if !red {
    if front && !overhead && f.shield {
      if f.k == Guard {
        dmg *= 0.4
        g.spark(f.center().add(f.facing.mul(f.radius)), 0xc4e9ff, 1.4)
        g.sound(10, at=f.p)
      } else {
        dmg *= if f.k == Bastion { 0.25 } else { 0.0 }
      }
    }
    if f.k == Guardian && incoming.flat().unit().dot(f.facing) < 0.35 {
      dmg = 0
    }
    if f.k == Ram && front && f.delay < 0.6 {
      dmg *= 0.4
    }
    if f.k == Sorter {
      if f.jam > 0 {
        dmg *= 1.6
      } else if front {
        dmg *= 0.23
      }
    }
  }
  if f.armored() {
    let mut side = if incoming.dot(f.facing.right()) > 0 { 0 } else { 1 }
    if f.k == Keeper && contact is Some(pos) {
      side = if pos.x < f.p.x { 0 } else { 1 }
    }
    if f.sides[side] <= 0 {
      side = 1 - side
    }
    if f.k == Overseer && !red {
      if contact is Some(pos) {
        let across = pos.sub(f.p).dot(f.facing.right())
        if across.abs() > 1.1 {
          side = if across < 0 { 0 } else { 1 }
        } else if f.open_side(1 - side) {
          side = 1 - side
        }
      }
      if front && !f.open_side(side) {
        dmg = 0
        g.sound(10, at=f.p)
      }
    }
    if f.sides[side] <= 0 {
      return
    }
    dmg = dmg.min(f.sides[side])
    f.sides[side] -= dmg
    if f.sides[side] <= 0 {
      if f.k == Keeper {
        f.warn = 0
        f.delay = 1.17
        g.drop_gear(f.p.add(east.mul(if side == 0 { -5 } else { 5 })))
        g.sound(11 + side)
      } else {
        g.drop_gear(
          f.p.add(f.facing.right().mul(if side == 0 { -4 } else { 4 })),
        )
      }
      g.spark(f.center(), 0xff8b38, 4)
    }
  }
  if dmg <= 0 {
    g.spark(f.center(), 0xaacceb, 1)
    return
  }
  f.hp -= dmg
  f.flash = 0.14
  if overhead && !f.boss {
    f.delay = 0.6
    f.warn = 0
    f.attack = 0
  }
  if f.hp <= 0 {
    g.spark(f.center(), 0xff953b, f.radius * 1.8)
    g.sound(3, at=f.p)
    if f.home == 14 {
      let d = f.p.sub(halls[14].p)
      g.drop_gear(halls[14].p.add(v(d.x * 0.48, 0, d.z)))
    } else if f.maxhp >= 8 || (g.time * 1000).to_int() % 100 < 28 {
      g.drop_gear(f.p)
    }
    if f.boss {
      g.rec.won[f.home] = true
      if f.k == Keeper {
        g.retract = 2.4
        g.sound(18)
      }
      g.arena = -1
      for other in g.foes {
        if other.home == f.home {
          other.hp = 0
        }
      }
      g.dirty = true
      g.sound(6)
    } else if (
        f.home is (14 | 47 | 48) ||
        roads.any(e => e.a == f.home && e.gate == Channel)
      ) &&
      !g.foes.any(a => a.home == f.home && a.hp > 0) {
      g.rec.won[f.home] = true
      if f.home == 14 {
        g.power(66, remote=true)
      }
      g.sound(6)
      g.dirty = true
    }
  }
}

///|
fn Game::ram(g : Game, f : Enemy) -> Unit {
  if g.hot && g.has(Loop) {
    g.damage(
      f,
      if g.speed >= 31.99 {
        24
      } else if g.speed >= 13 {
        4
      } else {
        2
      },
      dir(g.heading),
      red=true,
    )
  } else if !f.boss && g.speed >= 31.99 {
    g.damage(f, 12, dir(g.heading), red=true)
  } else if g.speed >= 13 && f.k is (Scout | Turret | Guard) {
    if !f.shield || dir(g.heading).dot(f.facing) >= -0.35 {
      g.damage(f, if f.k == Scout { 2 } else { 1.5 }, dir(g.heading))
    }
  }
  f.contact = 0.5
}

///|
fn Game::hurt_tank(g : Game, damage : Double, from : V) -> Unit {
  if g.hurt > 0 || g.safe(g.p) || g.mode != Play {
    return
  }
  g.hp -= damage
  g.hurt = 0.6
  g.impulse = g.p.sub(from).flat().unit().mul(6.67)
  g.sound(8)
  if g.hp <= 0 {
    g.change(Death)
    g.sequence = 0
  }
}

///|
fn Game::walk(g : Game, f : Enemy, d : V) -> Bool {
  let p = f.p.add(d)
  if !halls[f.home].inside(p, margin=f.radius + 1) ||
    p.near(g.p, f.radius + 1.15) {
    return false
  }
  if f.k == Dredger && !p.near(halls[f.home].p, 8) {
    return false
  }
  for b in g.blocks {
    if b.hit(p.up(1), f.radius) {
      return false
    }
  }
  for a in g.foes {
    if a.origin != f.origin && a.hp > 0 && a.p.near(p, a.radius + f.radius) {
      return false
    }
  }
  f.p = p
  true
}

///|
fn Enemy::lob(f : Enemy) -> Bool {
  f.k is (Artillery | Siege) || (f.k == Keeper && f.cycle() == Rain)
}

///|
fn Enemy::charge(f : Enemy) -> Bool {
  f.k is (Scout | Interceptor) || (f.k == Ram && f.pattern % 2 == 1)
}

///|
fn Game::attack(g : Game, f : Enemy, id : Int32) -> Unit {
  let origin = f.center()
  let aim = f.target.sub(origin).unit()
  if f.k == Keeper {
    g.keeper_attack(f, id)
  } else if f.k == Guardian {
    g.guardian_attack(f, id)
  } else if f.charge() {
    f.attack = 1.15
  } else if f.lob() {
    let count = if f.k == Siege { 6 } else { 3 }
    for i in 0..<count {
      let offset = f.facing
        .right()
        .mul((i % 3 - 1).to_double() * 4)
        .add(f.facing.mul((i / 3).to_double() * 5))
      g.launch(
        origin,
        f.target.add(offset).up(-1),
        if f.k == Artillery {
          1.9
        } else {
          1.1
        },
        if f.boss {
          10
        } else {
          9
        },
        10,
        id,
      )
    }
  } else if f.k is (Welder | Dredger) {
    f.attack = if f.k == Dredger { 2.8 } else { 1.8 }
  } else if f.k == Miner {
    g.launch(origin, f.target.up(-0.6), 0.7, 3, 5, id, mine=true)
  } else {
    let count = match f.k {
      Prism => 4
      Ram | Bastion | Skirmisher => 3
      Flanker => 6
      Inspector | Hunter => 2
      _ => 1
    }
    let speed : Double = match f.k {
      Sniper => 120
      Guard => 15
      Hunter => 12
      Prism | Flanker | Bastion => 35
      _ => 17
    }
    for i in 0..<count {
      let spread = (i.to_double() - (count - 1).to_double() / 2) * 0.15
      let to = aim.add(f.facing.right().mul(spread)).unit()
      g.launch(
        origin,
        origin.add(to.mul(f.reach + 3)),
        (f.reach + 3) / speed,
        0,
        if f.k == Sniper {
          10
        } else {
          5
        },
        id,
      )
    }
  }
  g.sound(2, at=f.p)
}

///|
fn Game::ai(g : Game, dt : Double) -> Unit {
  let count = g.foes.length()
  for id in 0..<count {
    let f = g.foes[id]
    if f.hp <= 0 || !f.p.near(g.p, 95) {
      continue
    }
    if f.home == 44 && g.room == 43 {
      continue
    }
    f.flash = (f.flash - dt).max(0)
    f.contact = (f.contact - dt).max(0)
    if f.boss {
      if g.arena != f.home {
        continue
      }
      let ratio = f.hp / f.maxhp
      if (f.k == Overseer && ratio < 0.6 && f.reserves == 0) ||
        (
          f.k == Keeper &&
          (
            (ratio < 0.65 && f.reserves == 0) ||
            (ratio < 0.32 && f.reserves == 1)
          )
        ) {
        for j in 0..<2 {
          let reserve = enemy(
            f.home,
            if j == 0 {
              Scout
            } else {
              Skirmisher
            },
            j,
          )
          reserve.delay = 2
          g.foes.push(reserve)
          g.spark(reserve.p, 0xffac55, 2)
        }
        f.reserves += 1
      }
      if f.p.near(g.p, 6) {
        f.vent += dt
        if f.vent > 1.4 {
          g.hurt_tank(5, f.p)
          f.vent = 0
        }
      } else {
        f.vent = 0
      }
    }
    if f.k == Sorter {
      g.sort(f, id, dt)
      continue
    }
    if f.k == Overseer {
      g.inspect_floor(f, id, dt)
      continue
    }
    if g.arena == 50 && f.home == 50 && !f.boss {
      ignore(g.walk(f, g.feed_current(f.p).mul(dt)))
    }
    let delta = g.p.sub(f.p)
    let d = delta.len()
    let toward = delta.flat().unit()
    if f.attack > 0 {
      f.attack = (f.attack - dt).max(0)
      if f.charge() {
        if d < f.radius + 1.7 {
          g.hurt_tank(5, f.p)
          f.attack = 0
        } else if !g.walk(f, f.facing.mul(dt * 24)) {
          f.attack = 0
          f.delay = 2
        }
      } else if f.k == Dredger {
        if d < f.reach && toward.dot(f.facing) > IntakeCos {
          if f.attack == 0 && d < IntakeRadius {
            g.hurt_tank(5, f.p)
          } else {
            ignore(g.advance(toward.mul(-2.4 * dt)))
          }
        }
      } else {
        let beam = dir(f.facing.yaw() + 0.8 * (0.9 - f.attack))
        if toward.dot(beam) > 0.97 && d < 16 && g.clear(f.center(), g.p.up(1)) {
          g.hurt_tank(if f.boss { 10 } else { 5 }, f.p)
        }
      }
      continue
    }
    if f.k == Repairer {
      f.delay -= dt
      for a in g.foes {
        if a.hp > 0 && a.hp < a.maxhp && a.home == f.home && a.k != Repairer {
          if a.p.near(f.p, 10) && g.clear(f.center(), a.center()) {
            if f.delay <= 0 {
              a.hp = (a.hp + 1).min(a.maxhp)
              f.delay = 2
              g.spark(a.center(), 0x78ffb2, 1)
            }
          } else {
            ignore(g.walk(f, a.p.sub(f.p).unit().mul(4.5 * dt)))
          }
          break
        }
      }
      continue
    }
    let visible = d < f.reach.max(24) &&
      (g.room == f.home || (delta.y.abs() < 4 && d < 35)) &&
      !g.safe(g.p) &&
      (
        g.clear(f.center(), g.p.up(1)) ||
        (f.k != Keeper && f.lob() && f.home == g.room)
      )
    if f.warn > 0 {
      f.warn -= dt
      if visible && !f.boss && f.warn > (if f.k == Sniper { 0.8 } else { 0.5 }) {
        f.target = g.p.up(1)
        f.facing = toward
      }
      if f.warn <= 0 {
        g.attack(f, id)
        f.delay = f.recovery
      }
      continue
    }
    if visible {
      f.memory = 8
      f.target = g.p.up(1)
    } else {
      f.memory = (f.memory - dt).max(0)
    }
    if f.home != 14 || visible {
      f.delay = (f.delay - dt).max(0)
    }
    if f.k == Guardian &&
      f.delay <= 0 &&
      (d < 9 || !visible) &&
      f.p.near(f.origin, 5) {
      let sidestep = toward.right().mul(if f.pattern % 2 == 0 { 1 } else { -1 })
      if g.walk(f, sidestep.mul(dt * 5)) {
        continue
      }
    }
    if f.memory <= 0 {
      if !f.p.near(f.origin, 0.2) {
        ignore(g.walk(f, f.origin.sub(f.p).unit().mul(dt * f.speed)))
      }
      continue
    }
    if f.boss && f.delay > 0 {
      continue
    }
    f.facing = f.target.sub(f.p).flat().unit()
    if (visible || (f.k == Keeper && f.memory > 0 && (f.pattern + 1) % 4 == 0)) &&
      f.delay <= 0 &&
      d <= f.reach {
      f.pattern += 1
      f.warn = f.warning
      g.sound(1, at=f.p)
    } else if f.speed > 0 && f.home != 14 {
      let step = if d > f.reach * 0.68 || !visible {
        f.facing
      } else if f.k is (Skirmisher | Flanker | Hunter | Prism) {
        f.facing.right().mul(if @math.sin(g.time) > 0 { 1 } else { -1 })
      } else if f.k == Miner {
        f.facing.mul(-1)
      } else {
        zero
      }
      if step != zero {
        ignore(g.walk(f, step.mul(dt * f.speed)))
      }
    }
  }
}
