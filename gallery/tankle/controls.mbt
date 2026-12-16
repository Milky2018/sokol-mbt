///|
let actions : ReadOnlyArray[String] = [
  "Forward", "Left", "Back", "Right", "Boost", "Use", "Cannon", "Magnet", "Mortar",
  "Laser", "Cycle", "Map", "Fire", "Aim", "Pause", "Skip",
]

///|
fn key_name(key : Int32) -> String {
  match key {
    32 => "Space"
    256 => "Esc"
    257 => "Enter"
    258 => "Tab"
    340 | 344 => "Shift"
    500 => "LMB"
    501 => "RMB"
    502 => "MMB"
    33..<=126 => key.to_char().unwrap().to_string()
    _ => key.to_string()
  }
}

///|
fn Game::buttons(g : Game) -> Array[String] {
  let s = g.settings
  fn flag(value : Bool) -> String {
    if value {
      "On"
    } else {
      "Off"
    }
  }
  match g.mode {
    Title =>
      if g.rec.started {
        ["Continue", "New Game", "Quit"]
      } else {
        ["New Game", "Quit"]
      }
    Complete => ["Continue", "Main menu"]
    Pause =>
      match g.menu {
        1 =>
          [
            "Pitch   \{s.pitch}",
            "Distance   \{s.distance}",
            "Height   \{s.height}",
            "Offset   \{s.offset}",
            "Sensitivity   \{s.sensitivity}",
            "Reduced motion   \{flag(s.reduced)}",
            "Reset camera",
            "Back",
          ]
        2 =>
          ["Music   \{flag(s.music)}", "Effects   \{flag(s.effects)}", "Back"]
        3 => {
          let a : Array[String] = []
          for i, k in s.keys {
            a.push(
              actions[i] +
              "   " +
              (if g.binding == i { "..." } else { key_name(k) }),
            )
          }
          a.push("Back")
          a
        }
        _ =>
          [
            "Resume", "Camera", "Audio", "Bindings", "Restart", "Main menu", "Quit",
          ]
      }
    _ => []
  }
}

///|
fn Game::activate(g : Game, direction : Int32) -> Unit {
  let s = g.settings
  let n = direction.to_double()
  let label = g.buttons()[g.focus]
  match label {
    "Quit" => @app.request_quit()
    "New Game" | "Restart" => g.start(true)
    "Continue" => g.start(false)
    "Resume" => g.change(g.prior)
    "Main menu" => {
      g.change(Title)
      g.room = 0
      g.p = halls[0].p
      g.rebuild()
      g.heading = 0
      g.hull_yaw = 0
      g.yaw = 0
      g.pitch = s.pitch * Pi / 180
    }
    "Camera" | "Audio" | "Bindings" => {
      g.menu = g.focus
      g.focus = 0
    }
    "Back" => {
      g.menu = 0
      g.focus = 0
    }
    _ => {
      if g.menu == 3 {
        g.binding = g.focus
        return
      }
      if g.menu == 2 {
        if g.focus == 0 {
          s.music = !s.music
        } else {
          s.effects = !s.effects
        }
      } else {
        match g.focus {
          0 => s.pitch = (s.pitch + 2.0 * n).clamp(min=0, max=55)
          1 => s.distance = (s.distance + n).clamp(min=6, max=28)
          2 => s.height = (s.height + n * 0.5).clamp(min=1.5, max=6)
          3 => s.offset = (s.offset + n * 0.5).clamp(min=-4, max=4)
          4 => s.sensitivity = (s.sensitivity + direction).clamp(min=1, max=10)
          5 => s.reduced = !s.reduced
          _ => {
            s.pitch = 15.3
            s.distance = 15
            s.height = 2.5
            s.offset = 0
            s.sensitivity = 3
          }
        }
        g.pitch = s.pitch * Pi / 180
      }
      g.dirty = true
    }
  }
}

///|
fn Game::map_floor(g : Game, step : Int32) -> Unit {
  let mut best = 999.0
  for j, h in halls {
    let dist = (h.p.y - g.map_y) * step.to_double()
    if g.rec.seen[j] && dist > 0 && dist < best {
      best = dist
    }
  }
  if best < 999 {
    g.map_y += best * step.to_double()
  }
}

///|
fn Game::menu_y(g : Game) -> Double {
  if g.mode == Title {
    395
  } else if g.mode == Complete {
    362
  } else if g.menu == 3 {
    112
  } else {
    185
  }
}

///|
fn Game::row_h(g : Game) -> Double {
  if g.menu == 3 {
    32
  } else {
    52
  }
}

///|
fn Game::input(g : Game, key : Int32, down : Bool) -> Unit {
  let keys = g.settings.keys
  if !down {
    for i, k in keys {
      if key == k {
        g.held[i] = false
      }
    }
    return
  }
  if g.binding >= 0 {
    for i, k in keys {
      if k == key {
        keys[i] = keys[g.binding]
        break
      }
    }
    keys[g.binding] = key
    g.binding = -1
    g.dirty = true
    return
  }
  if g.mode is (Title | Pause | Complete) {
    let n = g.buttons().length()
    match key {
      265 | 87 => g.focus = (g.focus + n - 1) % n
      264 | 83 => g.focus = (g.focus + 1) % n
      257 | 32 => g.activate(1)
      262 | 263 =>
        if g.menu == 1 {
          g.activate(if key == 262 { 1 } else { -1 })
        }
      500 => {
        let p = g.last_mouse
        let x : Double = if g.mode == Complete { 456 } else { 80 }
        let d = p.y - g.menu_y()
        if p.x >= x && p.x < x + 368 && d >= 0 && d < g.row_h() * n.to_double() {
          g.focus = (d / g.row_h()).to_int()
          g.activate(if p.x < x + 64 && g.menu == 1 { -1 } else { 1 })
        }
      }
      _ =>
        if g.mode == Pause && (key == 256 || key == keys[14]) {
          if g.menu != 0 {
            g.menu = 0
            g.focus = 0
          } else {
            g.change(g.prior)
          }
        }
    }
    return
  }
  if g.mode == Death {
    if key == keys[15] {
      g.start(false)
    }
    return
  }
  if g.mode == MapView {
    if key == keys[11] || key == keys[14] {
      g.change(Play)
    } else if key == 265 || key == 264 {
      g.map_floor(if key == 265 { 1 } else { -1 })
    }
    return
  }
  if key == keys[14] {
    g.prior = g.mode
    g.change(Pause)
    return
  }
  if g.mode == Ending {
    if key == keys[15] && g.sequence > 2 {
      g.sequence = 26
      g.change(Complete)
    }
    return
  }
  if g.signal > 0 {
    return
  }
  if g.music_roll is Some(r) && key != keys[11] {
    g.play_note(r, key)
    return
  }
  if g.link is Some(t) && key != keys[11] {
    g.link_input(t, key)
    return
  }
  if g.tow is Some(t) && key != keys[11] {
    if key == keys[5] && t.finish == 0 {
      g.tow = None
      g.held.fill(false)
    } else {
      for k in [0, 1, 2, 3, 4, 12, 13] {
        if key == keys[k] {
          g.held[k] = true
        }
      }
    }
    return
  }
  if g.run is Some(r) && key != keys[11] {
    if key == keys[5] && r.finish == 0 {
      g.run = None
      g.held.fill(false)
    } else {
      for k in 0..<=4 {
        if key == keys[k] {
          g.held[k] = true
        }
      }
    }
    return
  }
  if g.spool is Some(s) && key != keys[11] {
    g.spool_key(s, key)
    return
  }
  if g.chart is Some(c) && key != keys[11] {
    g.chart_key(c, key)
    return
  }
  if g.optics is Some(o) && key != keys[11] {
    if key == keys[10] {
      o.guide = !o.guide
      g.sound(17)
    }
    for i in 0..<=5 {
      if key == keys[i] {
        g.held[i] = true
        o.queue = i
      }
    }
    return
  }
  if g.deck is Some(deck) && key != keys[11] {
    g.deck_key(deck, key)
    return
  }
  if g.table is Some(t) && key != keys[11] {
    if key == keys[5] && t.finish == 0 {
      g.leave_table()
    } else {
      for i in 0..<=4 {
        if key == keys[i] {
          g.held[i] = true
        }
      }
    }
    return
  }
  if g.drift is Some(d) && key != keys[11] {
    g.steer(d, key)
    return
  }
  for i, k in keys {
    if k != key {
      continue
    }
    g.held[i] = true
    match i {
      5 =>
        if halls[g.room].hive && g.safe(g.p) {
          g.rebuild()
          g.sound(5)
          g.dirty = true
        } else if !g.rec.won[g.room] && induction(g.room) is Some(line) {
          g.start_tow(line)
        } else if !g.rec.won[g.room] && song_in(g.room) is Some(piece) {
          g.begin_roll(piece)
        } else if !g.rec.won[g.room] && garage_in(g.room) is Some(b) {
          g.engage(b)
        } else if !g.rec.won[g.room] && exchange_in(g.room) is Some(e) {
          g.enter_exchange(e)
        } else if !g.rec.won[g.room] && rack_in(g.room) is Some(r) {
          g.enter_rack(r)
        } else if !g.rec.won[g.room] &&
          chart_in(g.room) is Some(plate) &&
          g.p.near(halls[g.room].p, 6) {
          g.enter_chart(plate)
        } else if !g.rec.won[g.room] && relay_in(g.room) is Some(b) {
          g.enter_relay(b)
        } else if g.room is (106..<=111) && !g.rec.won[g.room] {
          g.test_deck()
        } else if rig(g.room) is Some(r) && !g.rec.won[g.room] {
          g.begin_table(r)
        } else if g.pump is Some(p) && !g.rec.won[g.room] {
          g.pump = Some(Manifold::new(p.room))
          g.sound(4)
        } else if yard_index(g.room) >= 0 {
          g.transfer()
        } else if lock(g.room) is Some(board) && !g.rec.won[g.room] {
          g.launch_drift(board)
        } else {
          g.turn_valve()
        }
      6..<=9 => g.select(i - 6)
      10 => g.cycle(1)
      11 => {
        g.map_y = halls[g.room].p.y
        g.change(MapView)
      }
      13 => g.ads = !g.ads
      _ => ()
    }
  }
}

///|
fn Game::look(g : Game, dx : Double, dy : Double) -> Unit {
  if g.tow is Some(_) ||
    g.spool is Some(_) ||
    g.run is Some(_) ||
    g.link is Some(_) ||
    g.music_roll is Some(_) {
    return
  }
  if g.signal > 0 {
    return
  }
  if g.chart is Some(c) {
    g.chart_look(c, dx, dy)
    return
  }
  if g.drift is Some(_) ||
    g.table is Some(_) ||
    g.deck is Some(_) ||
    g.optics is Some(_) {
    return
  }
  let k = 0.0011 * g.settings.sensitivity.to_double()
  g.yaw += dx * k
  if g.slot == 2 {
    g.range = (g.range - dy * k * 18).clamp(min=3, max=g.reach())
  } else {
    g.pitch = (g.pitch + dy * k).clamp(min=-0.38, max=1.1)
  }
}

///|
fn Game::event(g : Game, e : @app.Event) -> Unit {
  let before = g.mode
  if e.type_() is (MouseDown | MouseMove) {
    let (x, y, w, h) = viewport(e.framebuffer_width(), e.framebuffer_height())
    if w > 0 && h > 0 {
      g.last_mouse = v(
        (e.mouse_x().to_double() - x.to_double()) * 1280 / w.to_double(),
        (e.mouse_y().to_double() - y.to_double()) * 720 / h.to_double(),
        0,
      )
    }
  }
  match e.type_() {
    KeyDown | KeyUp =>
      if !e.key_repeat() {
        g.input(e.key_code().to_int(), e.type_() == KeyDown)
      }
    MouseDown | MouseUp => {
      if before == Play && e.type_() == MouseDown {
        @app.lock_mouse(true)
      }
      g.input(500 + e.mouse_button().to_int(), e.type_() == MouseDown)
    }
    MouseMove =>
      if g.mode == Play && (@app.mouse_locked() || (e.modifiers() & 1024U) != 0) {
        g.look(e.mouse_dx().to_double(), e.mouse_dy().to_double())
      } else if g.mode is (Title | Complete | Pause) {
        let p = g.last_mouse
        let x : Double = if g.mode == Complete { 456 } else { 80 }
        let d = p.y - g.menu_y()
        if p.x >= x &&
          p.x < x + 368 &&
          d >= 0 &&
          d < g.row_h() * g.buttons().length().to_double() {
          g.focus = (d / g.row_h()).to_int()
        }
      }
    MouseScroll => {
      let delta = if e.scroll_y() > 0 { 1 } else { -1 }
      if g.mode == Play &&
        g.chart is None &&
        g.spool is None &&
        g.tow is None &&
        g.run is None &&
        g.music_roll is None &&
        g.link is None {
        g.cycle(delta)
      }
      if g.mode == MapView {
        g.map_floor(delta)
      }
    }
    Unfocused | Suspended =>
      if g.mode is (Play | Ending) {
        g.prior = g.mode
        g.change(Pause)
      }
    _ => ()
  }
  if before != g.mode {
    g.cursor()
  }
}

///|
fn Game::cursor(g : Game) -> Unit {
  if g.mode != Play {
    @app.lock_mouse(false)
  }
  @app.show_mouse(g.mode != Play)
}

///|
fn Game::discover(g : Game, seen : Array[Bool], index : Int32, p : V) -> Unit {
  if seen[index] {
    return
  }
  let d = p.sub(g.muzzle())
  if d.len() < 6 ||
    (
      d.len() < 48 &&
      d.flat().unit().dot(dir(g.yaw)) > 0.69 &&
      g.clear(g.muzzle(), p.sub(d.unit().mul(1.2)))
    ) {
    seen[index] = true
    g.dirty = true
  }
}

///|
fn Game::step(g : Game, dt : Double) -> Unit {
  if g.mode is (Pause | MapView) {
    return
  }
  g.clock += dt
  if g.mode is (Death | Ending) {
    g.sequence += dt
    if g.mode == Ending {
      g.time += dt
      for
        (time, id) in [
          (0.63, 4),
          (2.1, 5),
          (5.42, 18),
          (9.36, 19),
          (14.24, 20),
          (20.95, 5),
          (24.28, 19),
        ] {
        if g.sequence >= time && g.sequence - dt < time {
          g.sound(id)
        }
      }
    }
    if g.mode == Death && g.sequence >= 3 {
      g.start(false)
    }
    if g.mode == Ending && g.sequence >= 26 {
      g.change(Complete)
    }
    return
  }
  if g.mode != Play {
    return
  }
  g.time += dt
  g.delay = (g.delay - dt).max(0)
  g.cooldown = (g.cooldown - dt).max(0)
  if g.cooldown < 0.000001 {
    g.cooldown = 0
  }
  g.hurt = (g.hurt - dt).max(0)
  g.repair = (g.repair - dt).max(0)
  g.recoil = (g.recoil - dt).max(0)
  g.notice = (g.notice - dt).max(0)
  g.retract = (g.retract - dt).max(0)
  g.machinery(dt)
  if g.signal > 0 {
    g.broadcast(dt)
    return
  }
  if g.tow is Some(t) {
    g.tow_step(t, dt)
    return
  }
  if g.music_roll is Some(r) {
    g.wind(r)
    return
  }
  if g.link is Some(t) {
    g.crank(t, dt)
    return
  }
  if g.run is Some(r) {
    g.exchange_step(r, dt)
    return
  }
  if g.spool is Some(s) {
    g.lay(s, dt)
    return
  }
  if g.chart is Some(c) {
    g.chart_step(c, dt)
    return
  }
  if g.optics is Some(o) {
    g.relay_step(o, dt)
    return
  }
  if g.deck is Some(d) {
    g.cross_deck(d, dt)
    return
  }
  if g.table is Some(t) {
    g.tilt(t, dt)
    return
  } else if g.drift is Some(d) {
    g.glide(d, dt)
  } else {
    g.drive(dt)
  }
  let h = halls[g.room]
  g.night = (g.night + dt * (if h.region >= 4 { 0.22 } else { -0.34 })).clamp(
    min=0,
    max=1,
  )
  g.pressure_step(dt)
  if !(g.room is (115 | 121)) {
    g.scans = 0
    g.exposure = 0
  }
  if g.rec.won[92] && g.p.near(halls[93].p, 53) && g.canopy < 1 {
    let before = (g.canopy * 6).to_int()
    g.canopy = (g.canopy + dt / 5.36).min(1)
    if (g.canopy * 6).to_int() != before {
      g.sound(11 + before, at=halls[93].p)
    }
  }
  if g.room is (81 | 88 | 91) {
    g.slalom(h)
  } else {
    g.buoy = 0
  }
  let high = g.drift is Some(_) ||
    (g.room is (81 | 88 | 91) && !g.rec.won[g.room])
  g.aerial = (g.aerial + dt * (if high { 1.7 } else { -1.7 })).clamp(
    min=0,
    max=1,
  )
  if g.room is (87 | 94 | 197) && !g.rec.won[g.room] && h.inside(g.p, margin=4) {
    g.rec.won[g.room] = true
    g.dirty = true
    g.sound(4)
  }
  if !g.rec.seen[g.room] {
    g.rec.seen[g.room] = true
    g.dirty = true
  }
  for i, e in roads {
    if e.a != g.room && e.b != g.room {
      continue
    }
    if e.bed == Lift {
      if g.open(i) {
        g.discover(g.rec.known, i, h.p.add(v(-11, 0, 11)))
      }
    } else {
      g.discover(g.rec.known, i, e.door().up(2))
    }
  }
  for j, s in switches {
    if s.0 == g.room {
      g.discover(g.rec.seen_switches, j, switch_pos(j))
    }
  }
  if g.room == 36 || (g.room == 49 && g.feed_ready()) {
    g.discover(g.rec.seen_receivers, g.room, receiver(g.room))
  }
  if h.hive && g.p.near(h.p, 5) && g.rec.anchor != g.room {
    g.rec.anchor = g.room
    g.retry_yaw = None
    g.sound(5)
    g.dirty = true
  }
  if h.boss() && !g.rec.won[g.room] && g.arena < 0 && h.inside(g.p, margin=3) {
    g.arena = g.room
    g.sound(7)
  }
  if h.prize is Some(a) &&
    !g.has(a) &&
    (a != Flower || g.rec.bloom >= 2) &&
    (a != Magnet || (g.rec.trolley >= 26 && g.delivery == 0)) {
    g.discover(g.rec.seen_prizes, g.room, h.pickup().up(2))
    if g.p.near(h.pickup(), if g.held[5] { 5 } else { 3 }) {
      g.collect(a)
    }
  }
  if g.room == 51 && g.rec.won[50] && g.held[5] && g.p.near(h.p, 4) {
    g.dock += dt
    if g.dock >= 2 {
      g.rec.completed = true
      g.rec.anchor = 46
      g.p = h.p
      g.heading = 0
      g.hull_yaw = 0
      g.yaw = 0
      g.pitch = g.settings.pitch * Pi / 180
      g.boost = false
      g.hot = false
      g.beam.clear()
      g.shots.clear()
      g.dirty = true
      g.sequence = 0
      g.change(Ending)
      return
    }
  } else {
    g.dock = 0
  }
  g.fire(dt)
  g.ai(dt)
  g.projectiles(dt)
}
