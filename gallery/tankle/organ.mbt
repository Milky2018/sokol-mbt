///|
priv struct Piece {
  room : Int32
  name : String
  interval : Int32
  key : Int32
  notes : Array[Int32]
}

///|
fn piece(
  room : Int32,
  name : String,
  interval : Int32,
  key : Int32,
  score : Array[String],
) -> Piece {
  let notes = []
  for bar in score {
    for c in bar {
      if c != ' ' {
        notes.push(
          match c {
            'a' => 1
            's' => 2
            'w' => 0
            'd' => 3
            _ => -1
          },
        )
      }
    }
  }
  { room, name, interval, key, notes, }
}

///|
/// Eight slots to a bar. Each row is a four-bar phrase.
let organ_pieces : ReadOnlyArray[Piece] = [
  piece(173, "FIRST LIGHT", 22, 2, [
    "a...a... s...s... w...w... d...d...", "a.s.a... w.d.w... s.w.s... a...d...",
    "a.s.w.d. d.w.s.a. s.w.d.w. s.a.s...",
  ]),
  piece(175, "TWO MILLS", 20, 7, [
    "a.a.s... d.d.w... a.a.s... d.w.s...", "a.s.w.s. a.s.w... d.w.s.w. d.w.s...",
    "a..sa.s. d..wd.w. a..sa.s. d..ws...", "a.s.w.d. a..sd.w. d.w.s.a. w..sa...",
  ]),
  piece(177, "GLASS RAIN", 19, 4, [
    "w..d..w. s..w..s. a..s..a. w.d.w...", "a.s..ws. w.d..wd. s.a..sa. d.w..s..",
    "ds..ws.. as..wa.. dw..sw.. a.s.w...", "a..s..w. d.w.s.a. w..d..w. s.a.d...",
  ]),
  piece(179, "EMBER DANCE", 20, 9, [
    "a..s.w.. a..s.d.. w..s.a.. w.s.d...", "a.saw... d.wsd... s.was... a.dw.s..",
    "d..w.s.. s..a.w.. a..d.w.. s.w.a...", "a.s.w..d d.w.s..a w.s.d..w a.s.w...",
  ]),
  piece(181, "FOUNDRY CALL", 17, 5, [
    "a.s.a.w. a.s.a.d. s.w.s.d. a.s.w...", "ad..ad.. ws..ws.. aw..sd.. a.w.s...",
    "a.s..ads w.d..wsa d.s..dwa w.s..a..", "sw..as.. dw..sw.. as..dw.. s.w.d...",
    "d.w.s.a. w..sd..w a.s.w.d. s.a.d...",
  ]),
  piece(183, "LAST SHIFT", 16, 2, [
    "a..s..w. d..w..s. a.s.w.s. a.d.w...", "a.swa.s. d.wsd.w. s.wds.w. a.saw...",
    "ad..ws.. da..sw.. wd..as.. d.w.s...", "a..sa.sw d..wd.ws a..sa.sw d.w.s...",
    "a.s.w.d. ds..wa.. w.d.ws.a s.w.a...",
  ]),
]

///|
fn song_in(i : Int32) -> Piece? {
  for p in organ_pieces {
    if p.room == i {
      return Some(p)
    }
  }
  None
}

///|
priv struct MusicRoll {
  piece : Piece
  mut tick : Int32
  mut phrase : Int32
  mut strikes : Int32
  mut bad : Int32
  mut attempts : Int32
  mut finish : Int32
  mut last : Int32
  mut feedback : Int32
  mut grade : Int32
  mut streak : Int32
  played : Array[Bool]
}

///|
fn MusicRoll::required(r : MusicRoll) -> Int32 {
  let mut count = 0
  let start = r.phrase * 32
  for j in start..<(start + 32) {
    if r.piece.notes[j] >= 0 {
      count += 1
    }
  }
  (3 * count + 3) / 4
}

///|
fn MusicRoll::points(r : MusicRoll) -> Int32 {
  (r.strikes - r.bad / 2).max(0)
}

///|
fn Game::begin_roll(g : Game, p : Piece) -> Unit {
  if !g.p.near(halls[p.room].p, 6) {
    return
  }
  g.music_roll = Some({
    piece: p,
    tick: -6 * p.interval,
    phrase: 0,
    strikes: 0,
    bad: 0,
    attempts: 0,
    finish: 0,
    last: -1,
    feedback: 0,
    grade: 0,
    streak: 0,
    played: Array::make(32, false),
  })
  g.held.fill(false)
  g.ads = false
  g.boost = false
  g.speed = 10
  g.beam.clear()
  g.last_velocity = zero
  g.sound(4)
}

///|
fn MusicRoll::root(r : MusicRoll, j : Int32) -> Int32 {
  r.piece.key + [0, 8, 3, 10, 0, 5, 8, 10][(r.phrase * 4 + j / 8) % 8]
}

///|
fn MusicRoll::pitch(r : MusicRoll, j : Int32, key : Int32) -> Int32 {
  r.root(j) + [19, 12, 15, 24][key]
}

///|
fn Game::play_note(g : Game, r : MusicRoll, key : Int32) -> Unit {
  if r.finish > 0 {
    return
  }
  let keys = g.settings.keys
  if key == keys[5] {
    g.music_roll = None
    g.held.fill(false)
    return
  }
  for k in 0..<=3 {
    if key != keys[k] {
      continue
    }
    let p = r.piece
    let j = (r.tick + p.interval / 2) / p.interval
    let delta = (r.tick - j * p.interval).abs()
    if r.tick < -10 {
      return
    }
    r.last = k
    r.feedback = 13
    if j >= 0 &&
      j < 32 &&
      delta <= 10 &&
      p.notes[r.phrase * 32 + j] == k &&
      !r.played[j] {
      r.played[j] = true
      r.strikes += 1
      r.streak += 1
      r.grade = if delta <= 4 { 2 } else { 1 }
      g.sound(112 + r.pitch(j, k))
    } else {
      r.grade = -1
      r.bad += 1
      r.streak = 0
      g.sound(9)
    }
    break
  }
}

///|
fn Game::wind(g : Game, r : MusicRoll) -> Unit {
  if r.finish > 0 {
    r.finish -= 1
    if r.finish == 0 {
      g.music_roll = None
      g.held.fill(false)
      g.yaw = roads[g.room + 23].axis.yaw()
    }
    return
  }
  let p = r.piece
  let span = p.interval
  r.tick += 1
  r.feedback = (r.feedback - 1).max(0)
  if r.tick == 32 * span - span / 2 {
    if r.points() < r.required() {
      r.tick = -6 * span
      r.attempts += 1
      r.streak = 0
      g.sound(9)
    } else if r.phrase + 1 == p.notes.length() / 32 {
      r.finish = 118
      g.rec.won[g.room] = true
      g.dirty = true
      g.sound(6)
      return
    } else {
      r.phrase += 1
      r.attempts = 0
      r.tick = -span / 2
    }
    r.strikes = 0
    r.bad = 0
    r.played.fill(false)
  }
  if r.tick < 0 {
    if r.tick % (span * 2) == 0 {
      g.sound(30)
    }
    return
  }
  let j = r.tick / span
  let note = p.notes[r.phrase * 32 + j]
  if r.tick % span == 0 {
    let base = r.root(j)
    if p.room >= 179 && j % 2 == 1 && (p.room != 179 || j % 4 == 3) {
      g.sound(33)
    }
    if j % 2 == 0 {
      g.sound(if j % 8 == 0 { 31 } else if j % 4 == 0 { 32 } else { 30 })
      g.sound(40 + base + (if j % 4 == 0 { 0 } else { 7 }))
    }
    if note >= 0 {
      g.sound(40 + r.pitch(j, note))
    }
  }
  if r.tick % span == span.min(22) / 2 + 1 && note >= 0 && !r.played[j] {
    r.feedback = 10
    r.last = note
    r.grade = -2
    r.streak = 0
  }
}
