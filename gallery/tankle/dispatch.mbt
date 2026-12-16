///|
/// The route is fixed between releasing the brake and returning to the
/// west stop. Switch 2 is true on the outward leg, false during recall.
fn Record::branch(r : Record) -> Double {
  if !r.switches[0] {
    7
  } else if !r.switches[1] {
    19
  } else {
    26
  }
}

///|
fn Record::shuttle_pos(r : Record, distance : Double) -> V {
  let along = distance.min(r.branch())
  halls[11].p.add(v(along - 13, 1.55, along - distance))
}

///|
fn Game::dispatch_hit(g : Game, p : V) -> Bool {
  let r = g.rec
  let s = r.switches
  if r.trolley >= 26 {
    return false
  }
  if r.trolley == 0 && !s[2] {
    if p.near(r.shuttle_pos(0), 2.32) {
      s[2] = true
    } else if p.near(switch_pos(0), 1.75) {
      s[0] = !s[0]
    } else if p.near(switch_pos(1), 1.75) {
      s[1] = !s[1]
    } else {
      return false
    }
  } else if s[2] && p.near(switch_pos(2), 1.75) {
    s[2] = false
  } else {
    return false
  }
  g.spark(p, Brass, 1.32)
  g.sound(4, at=p)
  g.dirty = true
  true
}

///|
fn Game::dispatch(g : Game, b : Block, dt : Double) -> Unit {
  let r = g.rec
  let outbound = r.switches[2]
  if r.trolley >= 26 || (!outbound && r.trolley == 0) {
    return
  }
  let end = if r.branch() == 26 { 26.0 } else { r.branch() + 6 }
  let next = if outbound {
    (r.trolley + 4 * dt).min(end)
  } else {
    (r.trolley - 4 * dt).max(0)
  }
  let old = b.p
  b.p = r.shuttle_pos(next)
  if b.hit(g.p.up(1), 2.16) ||
    g.foes.any(f => f.hp > 0 && f.home == 11 && b.hit(f.center(), f.radius)) {
    b.p = old
    b.phase = 1
    return
  }
  b.phase = 0
  r.trolley = next
  if next == end || next == 0 {
    if next < 26 {
      r.switches[2] = false
    }
    if next == 26 {
      g.delivery = 3.6
    }
    g.sound(if next == 26 { 6 } else { 4 }, at=b.p)
    g.spark(b.p, if next == 26 { Mint } else { Brass }, 2.4)
    g.dirty = true
  }
}
