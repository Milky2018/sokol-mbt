///|
/// Five columns per glyph, least significant bit at the top.
fn glyph(c : Char) -> Bytes {
  match c {
    'A' => b"\x7e\x09\x09\x09\x7e"
    'B' => b"\x7f\x49\x49\x49\x36"
    'C' => b"\x3e\x41\x41\x41\x22"
    'D' => b"\x7f\x41\x41\x22\x1c"
    'E' => b"\x7f\x49\x49\x49\x41"
    'F' => b"\x7f\x09\x09\x09\x01"
    'H' => b"\x7f\x08\x08\x08\x7f"
    'I' => b"\x00\x41\x7f\x41\x00"
    'L' => b"\x7f\x40\x40\x40\x40"
    'M' => b"\x7f\x02\x0c\x02\x7f"
    'N' => b"\x7f\x04\x08\x10\x7f"
    'O' => b"\x3e\x41\x41\x41\x3e"
    'P' => b"\x7f\x09\x09\x09\x06"
    'R' => b"\x7f\x09\x19\x29\x46"
    'S' => b"\x26\x49\x49\x49\x32"
    'T' => b"\x01\x01\x7f\x01\x01"
    'U' => b"\x3f\x40\x40\x40\x3f"
    'W' => b"\x3f\x40\x38\x40\x3f"
    '0' => b"\x3e\x51\x49\x45\x3e"
    '1' => b"\x00\x42\x7f\x40\x00"
    '2' => b"\x62\x51\x49\x49\x46"
    '3' => b"\x22\x41\x49\x49\x36"
    '4' => b"\x18\x14\x12\x7f\x10"
    '5' => b"\x27\x45\x45\x45\x39"
    '6' => b"\x3e\x49\x49\x49\x32"
    '7' => b"\x01\x71\x09\x05\x03"
    '8' => b"\x36\x49\x49\x49\x36"
    '9' => b"\x26\x49\x49\x49\x3e"
    '+' => b"\x08\x08\x3e\x08\x08"
    '/' => b"\x60\x10\x08\x04\x03"
    '-' => b"\x08\x08\x08\x08\x08"
    'G' => b"\x3e\x41\x49\x49\x3a"
    'J' => b"\x20\x40\x41\x3f\x01"
    'K' => b"\x7f\x08\x14\x22\x41"
    'Q' => b"\x3e\x41\x51\x21\x5e"
    'V' => b"\x1f\x20\x40\x20\x1f"
    'X' => b"\x63\x14\x08\x14\x63"
    'Y' => b"\x03\x04\x78\x04\x03"
    'Z' => b"\x61\x51\x49\x45\x43"
    '%' => b"\x63\x13\x08\x64\x63"
    '.' => b"\x00\x60\x60\x00\x00"
    _ => b""
  }
}

///|
const White = 0xfff1d3

///|
fn Mesh::text(
  m : Mesh,
  x : Double,
  y : Double,
  s : String,
  size : Double,
  col : Int32,
  center~ : Bool = false,
) -> Unit {
  let start = if center { x - s.length().to_double() * 3 * size } else { x }
  for i, c in s.to_upper() {
    for j, bits in glyph(c) {
      for k in 0..<7 {
        if (bits.to_int() & (1 << k)) != 0 {
          m.panel(
            start + (i * 6 + j).to_double() * size,
            y + k.to_double() * size,
            size + 0.15,
            size + 0.15,
            col,
          )
        }
      }
    }
  }
}

///|
fn Mesh::menu(m : Mesh, g : Game) -> Unit {
  let x : Double = if g.mode == Complete { 456 } else { 80 }
  if g.mode == Complete {
    m.panel(0, 0, 1280, 720, Ink, alpha=0.87)
    m.text(640, 254, "Mission Accomplished", 5, White, center=true)
  } else {
    for j in 0..<430 {
      let t = j.to_double() / 430
      m.panel(
        j.to_double() * 2,
        0,
        2,
        720,
        0x050e16,
        alpha=Float::from_double(0.982 * (1 - t * t * t * t)),
      )
    }
    if g.mode == Title {
      m.wordmark()
    } else {
      m.text(
        x,
        54,
        match g.menu {
          1 => "Camera"
          2 => "Audio"
          3 => "Bindings"
          _ => "Pause"
        },
        4,
        White,
      )
    }
  }
  let h = g.row_h()
  for i, label in g.buttons() {
    let selected = i == g.focus
    let y = g.menu_y() + i.to_double() * h
    if selected {
      m.panel(x, y, 368, h - 5, Brass)
      m.panel(x - 9, y, 4, h - 5, Brass)
      for k in 0..<2 {
        let a = x + 327 + k.to_double() * 11
        m.stroke(v(a, y + h / 2 - 10, 0), v(a + 7, y + h / 2 - 3, 0), 1.6, Ink)
        m.stroke(v(a + 7, y + h / 2 - 3, 0), v(a, y + h / 2 + 4, 0), 1.6, Ink)
      }
    } else {
      m.panel(x, y + h - 5, 368, 1, 0xa1b6bd, alpha=0.34)
    }
    let size = if label.length() > 17 || g.menu == 3 { 12.0 } else { 15.0 }
    m.engrave(
      x + 24,
      y + (h - size) / 2 - 3,
      label,
      size,
      if selected {
        Ink
      } else {
        White
      },
      spacing=1.10,
      weight=0.082,
    )
  }
}

///|
fn Mesh::circle(
  m : Mesh,
  x : Double,
  y : Double,
  r : Double,
  t : Double,
  c : Int32,
) -> Unit {
  // Adjacent wedges share both endpoints, including at high DPI.
  let color = rgb(c)
  let mut inner = screen(x, y - r + 2)
  let mut outer = screen(x, y - r - 2)
  for j in 1..<=(t * 60).to_int() {
    let a = j.to_double() * Pi / 30
    let dx = @math.sin(a)
    let dy = -@math.cos(a)
    let next_inner = screen(x + (r - 2) * dx, y + (r - 2) * dy)
    let next_outer = screen(x + (r + 2) * dx, y + (r + 2) * dy)
    for p in [inner, outer, next_outer, next_outer, next_inner, inner] {
      m.vertex(p, color, 1, 0)
    }
    inner = next_inner
    outer = next_outer
  }
}

///|
fn Mesh::map(m : Mesh, g : Game, full : Bool) -> Unit {
  let y = if full { g.map_y } else { halls[g.room].p.y }
  let f = if full { north } else { dir(g.yaw) }
  let scale = if full {
    if y <= -48 {
      0.91
    } else if halls[g.room].region == 4 {
      0.97
    } else {
      1.08
    }
  } else {
    1.62
  }
  let center = if full { v(594, 342, 0) } else { v(1135, 136, 0) }
  let origin = if !full {
    g.p
  } else if y <= -48 {
    v(192, 0, 64)
  } else {
    v(0, 0, -96)
  }
  fn loc(p : V) -> V {
    let d = p.sub(origin)
    center.add(v(d.dot(f.right()) * scale, -d.dot(f) * scale, 0))
  }
  let title = regions[halls[g.room].region]
  if full {
    m.panel(0, 0, 1280, 720, 0x0e191e, alpha=0.96)
    m.text(50, 36, title, 3, White)
    for i, h in halls {
      if !g.rec.seen[i] {
        continue
      }
      let offset = 310.0 - h.p.y * 5
      m.panel(
        1150,
        offset,
        60,
        11,
        if h.p.y == y {
          Brass
        } else {
          finishes[h.region]
        },
      )
      if h.hive {
        m.panel(1220, offset, 9, 9, Mint)
      }
      if h.p.y == halls[g.room].p.y {
        m.panel(1132, offset, 10, 10, White)
      }
    }
  } else {
    m.panel(1016, 24, 238, 196, 0x08121a, alpha=0.62)
    m.panel(1016, 24, 32, 3, Brass)
    m.engrave(1030, 38, title, 10, White, spacing=1.06, weight=0.084)
  }
  for i, h in halls {
    if !g.rec.seen[i] || h.p.y != y || (!full && !h.p.near(g.p, 39)) {
      continue
    }
    let p = loc(h.p)
    let r = h.radius * scale
    m.panel(
      p.x - r,
      p.y - r,
      r * 2,
      r * 2,
      tint(finishes[h.region], 1.46),
      alpha=0.83,
    )
    m.panel(p.x - r + 1.5, p.y - r + 1.5, r * 2 - 3, r * 2 - 3, Ink, alpha=0.73)
    if h.hive {
      m.circle(p.x, p.y, 7, 1, Mint)
    }
    if full {
      if h.prize is Some(a) && !g.has(a) && g.rec.seen_prizes[i] {
        let q = loc(h.pickup())
        m.circle(q.x, q.y, 6, 1, Brass)
        m.panel(q.x - 2, q.y - 2, 4, 4, White)
      }
      for j, s in switches {
        if s.0 != i || !g.rec.seen_switches[j] {
          continue
        }
        let q = loc(switch_pos(j))
        m.panel(
          q.x - 3,
          q.y - 3,
          6,
          6,
          if g.rec.switches[j] {
            Mint
          } else {
            Ready
          },
        )
      }
      if g.rec.seen_receivers[i] {
        let q = loc(receiver(i))
        m.circle(q.x, q.y, 4, 1, Receiver.color())
      }
    }
  }
  for j, e in roads {
    if !g.rec.known[j] || (e.start.y != y && e.end.y != y) {
      continue
    }
    if full && !g.open(j) && e.bed != Lift {
      for room in [e.a, e.b] {
        if g.rec.seen[room] {
          m.panel(1236, 310 - halls[room].p.y * 5, 9, 9, e.gate.color())
        }
      }
    }
    if !full && !e.door().near(g.p, 40) {
      continue
    }
    let a = loc(e.start)
    let b = loc(e.end)
    let p = loc(e.door())
    if e.bed == Lift {
      let l = loc(e.lift_center())
      if full && g.open(j) && g.rec.seen[if y == e.start.y { e.a } else { e.b }] {
        m.panel(l.x - 5, l.y - 5, 10, 10, Brass)
        let other = if y == e.start.y { e.b } else { e.a }
        if g.rec.seen[other] {
          m.panel(1120, 310 - halls[other].p.y * 5, 6, 10, Brass)
        }
      }
    } else {
      m.stroke(
        if g.rec.seen[e.a] {
          a
        } else {
          p
        },
        if g.rec.seen[e.b] {
          b
        } else {
          p
        },
        5,
        if e.bed == Water {
          0x44bdb5
        } else {
          0x809098
        },
      )
      if full && !g.open(j) {
        m.panel(p.x - 6, p.y - 6, 12, 12, e.gate.color())
      }
      if full && g.rec.power[j] > 0 {
        for k in 0..<6 {
          let q = a.add(b.sub(a).mul(k.to_double() / 6))
          m.panel(
            q.x - 2,
            q.y - 2,
            4,
            4,
            if g.rec.power[j] < 1 {
              Ready
            } else {
              Mint
            },
          )
        }
      }
    }
  }
  if !full {
    for a in g.foes {
      if a.hp > 0 &&
        a.p.near(g.p, 39) &&
        a.home == g.room &&
        g.clear(g.muzzle(), a.center()) {
        let q = loc(a.p)
        m.panel(q.x - 3, q.y - 3, 7, 7, Red)
      }
    }
  }
  if y == halls[g.room].p.y {
    let a = loc(g.p)
    let d = dir(g.heading)
    let tip = v(d.dot(f.right()), -d.dot(f), 0)
    let right = v(-tip.y, tip.x, 0)
    for s in [-1.0, 1.0] {
      m.stroke(
        a.add(tip.mul(7)),
        a.sub(tip.mul(4)).add(right.mul(s * 5)),
        2,
        White,
      )
    }
    let aim = dir(g.yaw)
    m.stroke(a, a.add(v(aim.dot(f.right()), -aim.dot(f), 0).mul(21)), 1, Ready)
  }
}

///|
fn Mesh::icon(m : Mesh, x : Double, y : Double, k : Int32, c : Int32) -> Unit {
  match k {
    0 => {
      m.panel(x - 13, y - 5, 14, 10, c)
      m.panel(x, y - 3, 17, 5, c)
    }
    1 => {
      m.panel(x - 11, y - 9, 5, 18, c)
      for s in [-1.0, 1.0] {
        m.panel(x - 6, y + s * 7 - 2, 17, 4, c)
      }
    }
    2 => {
      m.stroke(v(x - 8, y + 7, 0), v(x + 5, y - 9, 0), 5, c)
      m.panel(x - 12, y + 8, 24, 3, c)
    }
    _ => {
      m.circle(x - 9, y, 6, 1, c)
      m.panel(x - 2, y - 1, 20, 3, c)
    }
  }
}

///|
fn Mesh::key_hint(m : Mesh, x : Double, y : Double, key : Int32) -> Unit {
  if key is (500..<=502) {
    m.panel(x - 10, y - 13, 20, 26, Slate)
    for i in 0..<3 {
      let button = if i == 1 { 502 } else if i == 2 { 501 } else { 500 }
      m.panel(
        x - 9 + i.to_double() * 6,
        y - 12,
        5,
        11,
        if key == button {
          Brass
        } else {
          Ink
        },
      )
    }
    m.panel(x - 8, y + 1, 16, 10, Ink)
  } else {
    m.text(x, y - 6, key_name(key), 1.6, White, center=true)
  }
}

///|
fn Mesh::hud(m : Mesh, g : Game) -> Unit {
  if g.mode is (Title | Pause | Complete) {
    m.menu(g)
    return
  }
  if g.mode == MapView {
    m.map(g, true)
    return
  }
  if g.signal > 0 {
    return
  }
  if g.mode == Ending {
    if g.sequence > 2 {
      m.text(1070, 655, key_name(g.settings.keys[15]) + "   Skip", 2, White)
    }
    return
  }
  if g.mode == Death {
    let cover = 360.0 * (g.sequence - 0.8).clamp(min=0, max=1)
    m.panel(0, 0, 1280, cover, Ink)
    m.panel(0, 720 - cover, 1280, cover, Ink)
    return
  }
  if g.hurt > 0 && !g.settings.reduced {
    m.panel(
      0,
      0,
      1280,
      720,
      Red,
      alpha=Float::from_double(g.hurt * (if g.ads { 0.59 } else { 0.29 })),
    )
  }
  if g.tow is Some(t) {
    m.tow_hud(g, t)
    return
  }
  if g.music_roll is Some(r) {
    m.organ_hud(g, r)
    return
  }
  if g.link is Some(t) {
    m.carriage_hud(g, t)
    return
  }
  if g.run is Some(r) {
    m.exchange_hud(g, r)
    return
  }
  if g.spool is Some(s) {
    m.spool_hud(g, s)
    return
  }
  if g.chart is Some(c) {
    m.chart_hud(g, c)
    return
  }
  if g.optics is Some(o) {
    m.relay_hud(g, o)
    return
  }
  if g.deck is Some(d) {
    m.deck_hud(g, d)
    return
  }
  if g.table is Some(t) {
    m.tilt_hud(g, t)
    return
  }
  if g.drift is Some(d) {
    m.drift_hud(g, d)
    return
  }
  m.map(g, false)
  m.speed_panel(g)
  if g.room == 51 && g.rec.won[50] && g.p.near(halls[51].p, 4) {
    m.panel(452, 51, 376, 54, Ink, alpha=0.94)
    m.key_hint(494, 78, g.settings.keys[5])
    m.text(532, 70, "HOLD TO DOCK", 2.38, Mint)
  }
  if g.room == 49 && g.feed_ready() {
    m.panel(405, 51, 470, 55, Ink, alpha=0.93)
    m.text(
      640,
      72,
      if g.open(59) {
        "FEED ONLINE / RETURN TO HIVE"
      } else {
        "REFLECT INTO THE PINK RECEIVER"
      },
      2.13,
      White,
      center=true,
    )
  }
  if g.room == 47 {
    m.panel(414, 51, 452, 55, Ink, alpha=0.93)
    m.text(
      640,
      72,
      if !g.primed() {
        "POWER OFF / FOLLOW BERTHS"
      } else if !g.feed_ready() {
        "DROP THE LOAD / TOOL 3"
      } else {
        "FEED WINDOW OPEN"
      },
      2.23,
      White,
      center=true,
    )
  }
  if g.room >= 185 && induction(g.room) is Some(_) && !g.rec.won[g.room] {
    m.panel(432, 51, 416, 55, Ink, alpha=0.93)
    if g.p.near(halls[g.room].p, 6) {
      m.key_hint(477, 78, g.settings.keys[5])
      m.engrave(519, 67, "TOW THE CORE", 14, Mint)
    } else {
      m.engrave(467, 67, "ENTER THE GOLD RING", 14, White)
    }
  }
  if g.room >= 173 && song_in(g.room) is Some(_) && !g.rec.won[g.room] {
    m.panel(432, 51, 416, 55, Ink, alpha=0.93)
    if g.p.near(halls[g.room].p, 6) {
      m.key_hint(477, 78, g.settings.keys[5])
      m.engrave(519, 67, "PLAY THE ORGAN", 14, Mint)
    } else {
      m.engrave(467, 67, "ENTER THE GOLD RING", 14, White)
    }
  }
  if g.room >= 158 && !g.rec.won[g.room] && garage_in(g.room) is Some(_) {
    m.panel(432, 51, 416, 55, Ink, alpha=0.93)
    if g.p.near(halls[g.room].p, 6) {
      m.key_hint(477, 78, g.settings.keys[5])
      m.engrave(519, 67, "LINK CHASSIS", 14, Mint)
    } else {
      m.engrave(468, 67, "ENTER THE PINK RING", 14, White)
    }
  }
  if halls[g.room].region == 4 {
    m.observatory_hud(g)
  }
  if g.room is (80..<=94) {
    m.garden_hud(g)
  }
  if halls[g.room].region == 3 {
    m.proving_hud(g)
  }
  if g.room is (39 | 42 | 43) {
    m.thermal_hint(g)
  }
  if g.room is (43 | 44) && g.open(52) {
    let lift = roads[52].lift_center()
    let d = g.p.sub(lift)
    if d.flat().len() < (if g.room == 44 { 7.0 } else { 14.0 }) {
      let y = g.lift_y(52)
      let docked = (y - halls[g.room].p.y).abs() < 0.01
      let aboard = (y - g.p.y).abs() < 0.1 && d.x.abs().max(d.z.abs()) <= 4
      let label = if aboard {
        if g.room == 44 && docked {
          "EXIT TO WEST"
        } else if docked {
          "ON PLATFORM"
        } else {
          "IN TRANSIT"
        }
      } else if docked {
        "BOARD LIFT"
      } else {
        "WAIT FOR LIFT"
      }
      m.panel(469, 53, 342, 53, Ink, alpha=0.91)
      m.text(
        640,
        69,
        label,
        2.84,
        if docked {
          Mint
        } else {
          Ready
        },
        center=true,
      )
      m.panel(469, 102, 342, 4, Slate)
      m.panel(469 + 324 * (lift.y - y) / 24, 100, 18, 8, White)
    }
  }
  if g.room is (135..<=157) && !g.rec.won[g.room] && rack_in(g.room) is Some(_) {
    m.panel(432, 51, 416, 55, Ink, alpha=0.93)
    if g.p.near(halls[g.room].p, 6) {
      m.key_hint(477, 78, g.settings.keys[5])
      m.engrave(519, 67, "LAY COOLANT LINES", 14, Mint)
    } else {
      m.engrave(468, 67, "ENTER THE BLUE RING", 14, White)
    }
  }
  if g.room is (135..<=157) &&
    !g.rec.won[g.room] &&
    exchange_in(g.room) is Some(_) {
    m.panel(432, 51, 416, 55, Ink, alpha=0.93)
    if g.p.near(halls[g.room].p, 6) {
      m.key_hint(477, 78, g.settings.keys[5])
      m.engrave(519, 67, "START EXCHANGE", 14, Ready)
    } else {
      m.engrave(468, 67, "ENTER THE GOLD RING", 14, White)
    }
  }
  if g.room == 24 && !g.open(30) {
    m.panel(403, 47, 474, 93, Ink, alpha=0.87)
    m.engrave(431, 64, "RESTORE THE GARDEN WATERWAY", 13, White)
    for j, b in basins {
      m.circle(
        550 + j.to_double() * 45,
        110,
        11,
        1,
        if g.rec.won[b.room] {
          Mint
        } else {
          Brass
        },
      )
    }
  }
  m.mill_hud(g)
  if g.room is (70..<=79) {
    m.quay_hud(g)
  }
  if g.room == 14 || g.room == 16 {
    m.terminal_panel(g)
  }
  if g.room == 11 && g.rec.trolley < 26 {
    m.dispatch_panel(g)
  }
  m.panel(30, 632, 54 + g.max_hp() * 5.8, 58, Ink, alpha=0.89)
  m.icon(54, 661, 0, Brass)
  for j in 0..<(g.max_hp() / 5).to_int() {
    let x = 83.0 + j.to_double() * 29
    m.panel(x, 651, 24, 20, Slate)
    m.panel(
      x,
      651,
      24 * (g.hp / 5 - j.to_double()).clamp(min=0, max=1),
      20,
      if g.hp <= 5 {
        Red
      } else {
        Mint
      },
    )
  }
  if g.speed > 10 {
    m.panel(83, 678, (g.speed - 10) * 6.3, 4, Brass)
  }
  for j, a in [Flower, Dock, Nose, Lens, Hearth] {
    m.panel(
      35 + j.to_double() * 15,
      620,
      11,
      5,
      if g.has(a) {
        Brass
      } else {
        Slate
      },
    )
  }
  if g.has(Filter) {
    m.text(118, 613, "+25%", 1.6, Mint)
  }
  if g.has(Scope) {
    m.circle(191, 618, 8, 1, Ready)
    m.text(207, 613, "+50%", 1.6, Ready)
  }
  if g.has(Drive) {
    let color = if g.boost { Ready } else { White }
    for j in 0..<(if g.has(Phoenix) { 3 } else { 2 }) {
      let x = 836.0 + j.to_double() * 10
      for sign in [-1.0, 1.0] {
        m.stroke(v(x, 650 + sign * 7, 0), v(x + 7, 650, 0), 2, color)
      }
    }
    m.text(836, 669, key_name(g.settings.keys[4]), 1.2, White)
  }
  if g.has(FloatKit) {
    for i in 0..<6 {
      let x = 881.0 + i.to_double() * 5
      let y = if i % 2 == 0 { 4.0 } else { -4.0 }
      m.stroke(
        v(x, 656 + y, 0),
        v(x + 5, 656 - y, 0),
        1.7,
        if g.afloat {
          Mint
        } else {
          White
        },
      )
    }
  }
  if g.has(Loop) {
    m.circle(935, 656, 12, 1, if g.hot { Red } else { Mint })
  }
  for f in g.foes {
    if f.warn <= 0 || f.hp <= 0 || !f.p.near(g.p, 65) {
      continue
    }
    let pos = m.clip(f.center())
    if pos.z > 0 && pos.x.abs() < pos.z && pos.y.abs() < pos.z {
      continue
    }
    let d = f.p.sub(g.p).flat().unit()
    let aim = dir(g.yaw)
    let a = v(d.dot(aim.right()), -d.dot(aim), 0)
    let edge = v(640 + 540 * a.x, 360 + 248 * a.y, 0)
    m.stroke(edge, edge.sub(a.mul(27)), 4, Red)
  }
  for i, s in slots {
    let x = 962.0 + i.to_double() * 73
    let c = if g.slot == i { Brass } else if g.has(s) { White } else { Slate }
    m.panel(x, 626, 65, 62, Ink, alpha=0.9)
    m.panel(x, 684, 65, 4, c)
    m.icon(x + 33, 660, i, c)
    m.text(x + 6, 632, key_name(g.settings.keys[6 + i]), 1.5, c)
    if (i == 0 && g.has(Jacket)) ||
      (i == 2 && g.has(Band)) ||
      (i == 3 && g.has(Iris)) {
      m.text(x + 24, 632, "+50%", 1.3, Brass)
    }
  }
  for j, action in [10, 12, 13] {
    m.key_hint(1142 + j.to_double() * 40, 606, g.settings.keys[action])
  }
  if g.arena >= 0 {
    for f in g.foes {
      if f.home == g.arena && f.boss {
        m.panel(363, 38, 554, 18, Ink)
        m.panel(367, 42, 546 * f.hp / f.maxhp, 10, Red)
        if f.k == Keeper {
          m.keeper_hud(f)
        } else if f.k == Sorter {
          m.sorter_hud(f)
        } else if f.k == Overseer {
          m.overseer_hud(f)
        } else if f.k == Guardian {
          m.guardian_hud(f, g)
        }
      }
    }
  }
  let cursor = if g.slot == 2 {
    let q = m.clip(g.landing())
    v(640 + 640 * q.x / q.z, 360 - 360 * q.y / q.z, 0)
  } else {
    v(640, 360, 0)
  }
  m.circle(cursor.x, cursor.y, 22, 1, Ink)
  let c = if g.hot {
    if (g.time * 8).to_int() % 2 == 0 {
      Red
    } else {
      0xbe3722
    }
  } else if g.heat > 60 {
    0xff9e39
  } else {
    Ready
  }
  m.circle(cursor.x, cursor.y, 22, g.heat / 100, c)
  m.panel(cursor.x - 2, cursor.y - 2, 4, 4, White)
  for s in [-1.0, 1.0] {
    m.panel(cursor.x - 4 + s * 17, cursor.y - 1, 8, 2, White)
    m.panel(cursor.x - 1, cursor.y - 4 + s * 17, 2, 8, White)
  }
  if g.dock > 0 {
    m.circle(640, 360, 34, g.dock / 2, Mint)
  }
  if g.notice > 0 {
    let parts : Array[Part] = [
      Cannon,
      Magnet,
      Mortar,
      Laser,
      Drive,
      FloatKit,
      Phoenix,
      Loop,
      Flower,
      Dock,
      Nose,
      Lens,
      Hearth,
      Jacket,
      Band,
      Iris,
      Filter,
      Scope,
    ]
    for j, a in parts {
      if a == g.reward {
        m.panel(425, 100, 430, 74, Ink, alpha=0.88)
        m.text(640, 111, part_names[j], 2.5, Brass, center=true)
        if j < 4 {
          m.icon(525, 151, j, Brass)
          for k, action in [6 + j, 10, 12, 13] {
            m.key_hint(576 + k.to_double() * 53, 151, g.settings.keys[action])
          }
        }
        if a is (Drive | Phoenix) {
          m.text(
            640,
            139,
            key_name(g.settings.keys[4]),
            1.6,
            White,
            center=true,
          )
        }
      }
    }
  }
  if halls[g.room].hive && g.safe(g.p) {
    m.text(640, 563, key_name(g.settings.keys[5]), 3, Mint, center=true)
  }
}
