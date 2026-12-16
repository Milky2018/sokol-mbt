///|
/// Original procedural score. Each phase has its own bass pulse and arpeggio.
priv struct Mixer {
  mut beat : Double
  mut motor : Double
  mut gain : Double
  mut phase : Int32
  mut noise : UInt32
  mut low : Double
  mut rpm : Double
  mut clock : Double
  mut duck : Double
  mut tread : Double
  mut drums : Double
  mut previous_music : Bool
  mut previous_effects : Bool
  mut cursor : Int32
  echo_l : FixedArray[Double]
  echo_r : FixedArray[Double]
}

///|
fn Mixer::new() -> Mixer {
  {
    beat: 0,
    motor: 0,
    gain: 0,
    phase: 0,
    noise: 1U,
    low: 0,
    rpm: 31,
    clock: 0,
    duck: 1,
    tread: 0,
    drums: 1,
    previous_music: true,
    previous_effects: true,
    cursor: 0,
    echo_l: FixedArray::make(12289, 0),
    echo_r: FixedArray::make(16547, 0),
  }
}

///|
fn Game::theme(g : Game) -> Int32 {
  if g.music_roll is Some(_) {
    return -1
  }
  if g.signal > 0 || (g.room == 134 && g.rec.switches[6]) {
    return -1
  }
  if g.mode == Death || (g.mode == Play && g.rec.won[50]) {
    return -1
  }
  if g.mode == Ending && g.sequence < 4 {
    return -1
  }
  if g.mode is (Ending | Complete) {
    return 3
  }
  if g.arena >= 0 {
    return match g.arena {
      3 => 4
      15 => 5
      28 => 6
      37 => 7
      _ => 8
    }
  }
  if halls[g.room].region == 2 && g.mode != Title {
    return 9
  }
  if halls[g.room].region == 3 && g.mode != Title {
    return 10
  }
  if halls[g.room].region == 4 && g.mode != Title {
    return 11
  }
  if halls[g.room].region == 5 && g.mode != Title {
    return 12
  }
  if g.has(Loop) {
    3
  } else if g.has(Phoenix) {
    2
  } else if g.has(Drive) {
    1
  } else {
    0
  }
}

///|
priv struct Cue {
  id : Int32
  stop : Int32
  mut age : Double
  left : Double
  right : Double
}

///|
fn Cue::sample(c : Cue, n : Double, low : Double) -> Double {
  let t = c.age
  if t >= 0.88 {
    return 0
  }
  match c.id {
    112..<=183 => {
      let x = t * scale[c.id - 112] * 2
      0.069 *
      @math.exp(-10 * t) *
      (
        sine(x + 0.16 * sine(3.02 * x)) +
        0.28 * sine(2.03 * x) +
        0.74 * n * @math.exp(-64 * t)
      )
    }
    30 => 0.046 * @math.exp(-58 * t) * (sine(1560 * t) + 0.45 * n)
    31 => 0.13 * @math.exp(-9 * t) * sine(54 * t - 1.6 * @math.exp(-33 * t))
    32 =>
      0.072 *
      @math.exp(-15 * t) *
      (sine(147 * t) + 1.84 * low + 0.48 * sine(316 * t))
    33 => 0.038 * @math.exp(-25 * t) * (n - low + 0.24 * sine(3220 * t))
    40..<=111 => {
      let key = c.id - 40
      let x = scale[key] * t
      let pulse = 1.0 - @math.exp(-74 * t)
      let fade = 1.0 - t / 0.88
      let extra = match c.stop {
        175 => 0.57 * sine(0.5 * x) + 0.16 * sine(4 * x)
        177 => 0.52 * sine(x * 4.016) * @math.exp(-9 * t)
        179 => 0.45 * sine(x * 1.5 + 0.03 * sine(5 * t))
        181 => 0.52 * sine(0.5 * x) + 0.32 * sine(5.01 * x) * @math.exp(-6 * t)
        183 =>
          0.37 * sine(0.5 * x) + 0.27 * sine(2.013 * x + 0.05 * sine(6 * t))
        _ => 0.0
      }
      fade *
      fade *
      pulse *
      0.088 *
      (
        sine(x) +
        0.46 * sine(x * 2.001) +
        0.23 * sine(x * 3.005 + 0.12 * sine(x * 0.5)) +
        extra
      )
    }
    19 | 20 => {
      let hz = if c.id == 19 { 220.0 } else { 329.63 }
      @math.exp(-32 * t) *
      (
        0.047 * sine(hz * t) +
        0.026 * sine(2.02 * hz * t) +
        @math.exp(-78 * t) * (0.042 * n + 0.026 * sine(1610 * t))
      )
    }
    18 => {
      let amp = sine(t / 1.76)
      let x = t * (330 + 608 * t)
      0.076 *
      amp *
      amp *
      (sine(x) + 0.47 * sine(1.5 * x) + 0.26 * sine(2.001 * x))
    }
    17 =>
      @math.exp(-19 * t) *
      (
        0.058 * sine(t * 462) +
        0.035 * sine(t * 939) +
        0.051 * n * @math.exp(-84 * t)
      )
    11..<=16 => {
      let pitch = scale[[31, 33, 38, 40, 45, 50][c.id - 11]]
      let tail = (0.88 - t) / 0.88
      let drop = sine(
        t * pitch + 0.63 * sine(t * pitch * 2.008) * @math.exp(-18 * t),
      )
      tail * tail * 0.097 * (drop + 0.38 * sine(t * pitch * 3.02))
    }
    1 => {
      let x = if t < 0.15 { t } else { t - 0.15 }
      if x >= 0.13 {
        return 0
      }
      let envelope = sine(x / 0.26)
      0.125 * envelope * envelope * sine(x * (if t < 0.15 { 582 } else { 810 }))
    }
    2 | 3 | 8 => {
      let rate = if c.id == 3 { 51.0 } else if c.id == 8 { 76.0 } else { 94.0 }
      let impulse = 0.165 *
        sine(rate * t + 2.1 * (1 - @math.exp(-32 * t))) *
        @math.exp(-15 * t)
      let echo = if t > 0.115 {
        0.26 * low * @math.exp(-21 * (t - 0.115))
      } else {
        0.0
      }
      let hit = impulse +
        n * 0.10 * @math.exp(-92 * t) +
        0.44 * low * @math.exp(-11 * t) +
        echo
      hit * (if c.id == 2 { 0.56 } else { 0.91 })
    }
    4 => {
      let latch = felt(t, 329.63) + 0.59 * felt(t, 493.88)
      let motor = sine(t * 46 - 0.57 * sine(t * 1.14)) + 0.43 * sine(t * 138)
      let clank = if t > 0.52 {
        0.09 * @math.exp(-23 * (t - 0.52)) * (low + sine((t - 0.52) * 88))
      } else {
        0.0
      }
      0.071 * latch + 0.048 * sine(t / 1.76) * (motor + 0.93 * low) + clank
    }
    7 => {
      let x = t * 6
      let u = x - x.floor()
      0.13 *
      sine(u * 0.5) *
      sine((if x.to_int() % 2 == 0 { 520.0 } else { 394.0 }) * t)
    }
    9 => 0.06 * @math.exp(-10 * t) * sine(t * 92 + 0.7 * sine(t * 44))
    10 =>
      0.097 *
      @math.exp(-14 * t) *
      (sine(947 * t + 0.37 * sine(407 * t)) + 0.46 * sine(1781 * t))
    _ => {
      let hz = if c.id == 5 { 196.0 } else { 392.0 }
      let e = 1.0 - t / 0.88
      let reply = if t > 0.15 { felt(t - 0.15, hz * 1.5) } else { 0.0 }
      e * 0.085 * (felt(t, hz) + reply * 0.77)
    }
  }
}

///|
fn Mixer::pump(m : Mixer, g : Game) -> Unit {
  if !@audio.isvalid() {
    g.cues.clear()
    return
  }
  let count = @audio.expect()
  if count > 0 {
    ignore(@audio.push(m.samples(g, count, @audio.sample_rate())))
  }
}

///|
fn Mixer::samples(
  m : Mixer,
  g : Game,
  count : Int32,
  rate : Int32,
) -> FixedArray[Float] {
  let buf = FixedArray::make(count * 2, 0.0F)
  if g.mode is (Pause | MapView) {
    return buf
  }
  let dt = 1.0 / rate.to_double()
  let next = g.theme()
  let driving = g.last_velocity.flat().len().min(32)
  let pressure = if g.boost { 1.0 } else { driving / 32 }
  let target = 29.0 + 1.9 * driving + pressure * 25
  let alerts = g.settings.effects &&
    g.cues.any(c => c.id is (1 | 7 | 8) && c.age < 0.38)
  let echo_l = m.echo_l
  let echo_r = m.echo_r
  if m.previous_music != g.settings.music ||
    m.previous_effects != g.settings.effects {
    echo_l.fill(0)
    echo_r.fill(0)
    m.previous_music = g.settings.music
    m.previous_effects = g.settings.effects
  }
  let room = halls[g.room]
  let resonance = if room.roof > 0 { 0.31 } else { 0.13 }
  for i in 0..<count {
    let k = m.cursor % echo_l.length()
    let j = m.cursor % echo_r.length()
    let mut left = 0.0
    let mut right = 0.0
    if next != m.phase {
      m.gain = (m.gain - dt * 2.8).max(0)
      if m.gain == 0 {
        m.phase = next
        m.beat = 0
      }
    } else {
      m.gain = (m.gain + dt * 1.45).min(1)
    }
    m.duck += ((if alerts { 0.67 } else { 1.0 }) - m.duck) * dt * 10
    if g.settings.music && m.phase >= 0 {
      if m.phase == 12 {
        let level = if g.spool is Some(_) { 0.17 } else { 1.0 }
        m.drums += (level - m.drums) * dt * 3
      }
      let (l, r) = m.score()
      left = l * m.duck * m.gain
      right = r * m.duck * m.gain
    }
    m.beat += dt
    m.clock += dt
    m.noise = m.noise * 1664525U + 1013904223U
    let n = (m.noise >> 16).reinterpret_as_int().to_double() / 32768 - 1
    m.low += (n - m.low) * 0.084
    if g.settings.effects {
      if g.mode == Ending && g.sequence < 9 {
        left += 0.047 * sine(m.clock * 55) * (0.6 + 0.4 * sine(m.clock))
        right = left
      }
      if g.mode == Play && g.music_roll is None {
        m.rpm += (target - m.rpm) * dt * 6
        m.motor += dt * m.rpm
        let gear = 0.31 * sine(m.motor * 2.01) +
          0.19 * sine(m.motor * 3) +
          0.11 * sine(m.motor * 5.03)
        let motor = (1.0 - 0.42 * g.float_extension) *
          (0.022 + 0.023 * pressure) *
          (sine(m.motor) + gear + 0.16 * m.low)
        m.tread += dt * driving * 32 / (6.48 + Pi * 1.02)
        let link = m.tread - m.tread.floor()
        let clack = if g.afloat {
          0.0
        } else {
          @math.exp(-12 * link) *
          (n * 0.006 + m.low * 0.031 + 0.009 * sine(link * 4)) *
          driving.min(18) /
          16
        }
        let ambience = 0.028 * m.low * (0.64 + 0.36 * sine(m.clock * 0.15))
        let hiss = if g.hot && g.spool is None { 0.061 * m.low } else { 0.0 }
        if g.speed > 16 && g.has(Phoenix) {
          let spool = (g.speed - 16) / 16
          let turbine = spool *
            (0.026 * sine(m.motor * 3.52) + 0.056 * m.low + 0.014 * n)
          left += turbine
          right += turbine
        }
        let wash = g.float_extension * (0.018 + 0.054 * pressure)
        left += wash * m.low * (0.78 + 0.22 * sine(m.clock * 1.32))
        right += wash * m.low * (0.78 + 0.22 * sine(m.clock * 1.03))
        let whine = if g.chart is None &&
          g.spool is None &&
          g.held[12] &&
          g.slot is (1 | 3) &&
          !g.hot {
          0.036 * sine(m.clock * 245 + 0.44 * sine(m.clock * 31))
        } else {
          0.0
        }
        left += motor + clack + ambience + hiss + whine
        right += motor + clack * 0.59 + ambience * 0.75 + hiss + whine
      }
    }
    for cue in g.cues {
      if (cue.id is (30..<=111) && g.settings.music) ||
        (!(cue.id is (30..<=111)) && g.settings.effects) {
        let sample = cue.sample(n, m.low)
        left += cue.left * sample
        right += cue.right * sample
      }
    }
    for cue in g.cues {
      cue.age += dt
    }
    let a = echo_l[k]
    let b = echo_r[j]
    echo_l[k] = right + resonance * b
    echo_r[j] = left + resonance * a
    m.cursor += 1
    buf[2 * i] = Float::from_double(@math.tanh((left + resonance * a) * 1.64))
    buf[2 * i + 1] = Float::from_double(
      @math.tanh((right + resonance * b) * 1.64),
    )
  }
  g.cues.retain(c => c.age < 0.88)
  buf
}
