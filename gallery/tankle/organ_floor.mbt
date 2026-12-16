///|
let stops : ReadOnlyArray[Int32] = [0x85cfff, Ready, Mint, Rose]

///|
fn Mesh::pipe_organ(m : Mesh, g : Game, piece : Piece) -> Unit {
  let p = halls[piece.room].p
  let f = roads[piece.room + 22].axis
  let lamp = if g.rec.won[piece.room] { Mint } else { Ready }
  m.tube(p, 6.25, 0.12, Ink)
  m.ring(p.up(0.18), 5.84, 0.23, lamp)
  for j in 0..<24 {
    let a = dir(j.to_double() * Pi / 12)
    m.box(
      p.add(a.mul(4.94)).up(0.17),
      0.47,
      0.07,
      0.48,
      if j % 3 == 0 {
        Brass
      } else {
        Slate
      },
      f=a,
    )
  }
  for sign in [-1.0, 1.0] {
    let side = f.right().mul(sign)
    let base = p.add(f.mul(9.6)).add(side.mul(6.23))
    m.box(base.add(side.mul(7.1)).up(1), 8.1, 1, 1.56, Ink, f~)
    for layer in [0.46, 1.83] {
      m.box(base.add(side.mul(7.1)).up(layer), 8.12, 0.084, 1.62, Brass, f~)
    }
    for i in 0..<10 {
      let k = if sign < 0 {
        if i % 2 == 0 {
          2
        } else {
          1
        }
      } else if i % 2 == 0 {
        0
      } else {
        3
      }
      let q = base.add(side.mul(i.to_double() * 1.57))
      let x = i.to_double()
      let mut height = match piece.room {
        173 => 7.2 + x * 1.17
        175 => 8.0 + (x - 5).abs() * 1.72
        177 => 9.3 + (i % 3).to_double() * 3.2
        179 => 17.0 - (x - 4).abs() * 1.95
        181 => 13.3 + 3.71 * @math.cos(x * 1.14)
        _ => 16.2 - x * 0.75 + (i % 2).to_double() * 1.86
      }
      let mut color = lamp
      if g.music_roll is Some(r) && r.piece.room == piece.room {
        let hit = r.feedback > 0 && r.last == k && r.grade > 0
        color = if hit { White } else { stops[k] }
        if !g.settings.reduced {
          height += 0.47 *
            @math.cos(
              Pi * r.tick.to_double() / piece.interval.to_double() -
              i.to_double() * 0.52,
            )
          if hit {
            height += 1.35 * r.feedback.to_double() / 13
          }
        }
      }
      m.line(
        q.up(1.85),
        q.up(height),
        0.56,
        if i % 2 == 0 {
          0xc48b59
        } else {
          0x855643
        },
      )
      m.line(q.up(2), q.up(4.27), 0.67, Slate)
      m.line(q.up(4.14), q.up(4.7), 0.602, color)
      m.line(q.up(4.65), q.up(4.96), 0.68, Brass)
      m.line(q.up(height - 0.94), q.up(height - 0.58), 0.59, color)
      m.line(q.up(height - 0.36), q.up(height), 0.68, Brass)
      m.line(q.up(height), q.up(height + 0.024), 0.53, Ink)
      let stem = q.sub(f.mul(0.85))
      m.line(stem.up(2), stem.up(3.75), 0.12, Brass)
      m.line(stem.up(3.75), q.up(3.75), 0.12, Brass)
    }
  }
}

///|
fn Mesh::organ_hud(m : Mesh, g : Game, r : MusicRoll) -> Unit {
  let p = r.piece
  let t = r.tick.to_double() / p.interval.to_double()
  let ok = r.points() >= r.required()
  m.panel(444, 0, 392, 720, 0x101822, alpha=0.92)
  let lanes = [1, 2, 0, 3]
  for i, k in lanes {
    let x = 499.0 + i.to_double() * 94
    let c = stops[k]
    m.panel(x - 45, 64, 90, 545, c, alpha=0.066)
    m.panel(x - 44, 579, 88, 42, c)
    m.panel(x - 40, 582, 80, 36, Ink)
    m.key_hint(x, 600, g.settings.keys[k])
    if r.last == k && r.feedback > 0 {
      m.panel(
        x - 45,
        525,
        90,
        52,
        if r.grade > 0 {
          c
        } else {
          Red
        },
        alpha=0.52,
      )
    }
  }
  m.panel(445, 549, 390, 5, White)
  if r.finish == 0 {
    for j in 0..<40 {
      let y = 551.0 - (j.to_double() - t) * 72
      if y < 82 || y > 572 || r.phrase * 32 + j >= p.notes.length() {
        continue
      }
      if j % 2 == 0 {
        m.panel(452, y - 1, 376, 2, if j % 8 == 0 { Brass } else { Slate })
      }
      let key = p.notes[r.phrase * 32 + j]
      if key < 0 || (j < 32 && r.played[j]) {
        continue
      }
      let x = 499.0 + [2, 0, 1, 3][key].to_double() * 94
      m.panel(x - 40, y - 17, 80, 34, stops[key])
      m.panel(x - 30, y - 13, 60, 26, Ink)
      m.key_hint(x, y, g.settings.keys[key])
    }
  }
  m.panel(0, 0, 1280, 65, Ink, alpha=0.97)
  m.engrave(45, 24, p.name, 16, Brass)
  m.text(
    640,
    25,
    "PHRASE  " +
    (r.phrase + 1).to_string() +
    " / " +
    (p.notes.length() / 32).to_string(),
    2.25,
    White,
    center=true,
  )
  m.text(
    947,
    25,
    "HITS  " + r.points().to_string() + " / " + r.required().to_string(),
    2.32,
    if ok {
      Mint
    } else {
      White
    },
  )
  m.panel(
    0,
    63,
    1280 *
    ((r.phrase * 32).to_double() + t).max(0) /
    p.notes.length().to_double(),
    4,
    Mint,
  )
  m.panel(0, 644, 1280, 76, Ink, alpha=0.96)
  m.key_hint(62, 681, g.settings.keys[5])
  m.text(92, 674, "EXIT", 2, White)
  m.text(
    640,
    674,
    if r.finish > 0 {
      "PRESSURE RESTORED"
    } else if r.attempts > 0 && t < 0 {
      "RETRY THIS PHRASE"
    } else {
      "TAP AS THE NOTES CROSS THE LINE"
    },
    2.15,
    White,
    center=true,
  )
  m.text(1004, 674, "STREAK  " + r.streak.to_string(), 2.1, Brass)
  if r.finish > 0 || r.feedback > 0 {
    let msg = if r.finish > 0 {
      "IN TUNE"
    } else {
      match r.grade {
        2 => "PERFECT"
        1 => "GOOD"
        -2 => "MISS"
        _ => "OFF BEAT"
      }
    }
    m.panel(847, 531, 165, 40, Ink)
    m.text(
      930,
      543,
      msg,
      2.25,
      if r.finish > 0 || r.grade > 0 {
        Mint
      } else {
        Red
      },
      center=true,
    )
  }
}
