///|
/// The opening motif descends through E minor, then resolves on an open fifth.
/// Each three-beat phrase overlaps the next. A longer response starts on bar 5.
let harmony : ReadOnlyArray[(Int32, Int32, Int32, Int32)] = [
  (4, 11, 19, 26),
  (0, 7, 16, 23),
  (7, 14, 23, 33),
  (2, 9, 18, 28),
  (4, 11, 19, 30),
  (0, 7, 16, 26),
  (9, 16, 24, 31),
  (2, 9, 21, 30),
]

///|
let refrain : ReadOnlyArray[Int32] = [
  35, -1, 30, 31, -1, 26, 28, -1, -1, 23, 31, -1, 35, -1, 38, -1, 31, -1, 33, -1,
  -1, 30, 26, -1, 28, 35, -1, 42, -1, 40, 35, -1, 31, 28, -1, 26, 24, -1, 31, 33,
  -1, 35, 30, -1, 26, -1, -1, -1,
]

///|
let scale : FixedArray[Double] = FixedArray::makei(72, i => {
  32.7032 * @math.pow(2, i.to_double() / 12)
})

///|
fn sine(cycles : Double) -> Double {
  @math.sin(2 * Pi * cycles)
}

///|
fn felt(t : Double, hz : Double) -> Double {
  let x = t * hz
  let strike = @math.exp(-6 * t)
  (1 - @math.exp(-180 * t)) *
  @math.exp(-2.5 * t) *
  (
    sine(x + 0.045 * strike * sine(3.01 * x)) +
    0.31 * sine(x * 2.002) +
    strike * (0.36 * sine(x * 3.004) + 0.19 * sine(x * 5.09))
  )
}

///|
fn Mixer::score(m : Mixer) -> (Double, Double) {
  if m.phase == 12 {
    return foundry_song(m.beat, m.drums)
  }
  if m.phase == 11 || m.phase == 7 {
    return nocturne(m.beat, m.phase == 7)
  }
  if m.phase == 10 {
    return testworks(m.beat)
  }
  if m.phase == 9 {
    return waterways(m.beat)
  }
  let phase = m.phase
  let urgent = phase >= 4
  let transposition = keys_by_phase[phase]
  let pace = if urgent {
    3.34 + phase.to_double() * 0.14
  } else {
    2.13 + phase.to_double() * 0.19
  }
  let t = m.beat
  let beat = t * pace
  let bar = (beat / 6).to_int()
  let position = (beat - bar.to_double() * 6) / 6
  let mut left = 0.0
  let mut right = 0.0
  for k in 0..<2 {
    if bar < k {
      continue
    }
    let chord = harmony[(bar + 8 - k + phase * 2) % 8]
    let age = position + k.to_double()
    let env = sine(age * 0.25)
    let amp = env * env * 0.071
    let bass = scale[chord.0 + transposition] * t
    let root = 0.95 * sine(bass) + 0.48 * sine(bass * 2)
    let third = scale[chord.2 + transposition] * t
    let fifth = scale[chord.1 + transposition] * t
    let high = scale[chord.3 + transposition] * t
    left += amp *
      (
        root +
        0.56 * sine(third) +
        0.59 * sine(fifth * 1.001) +
        0.27 * sine(high * 0.999)
      )
    right += amp *
      (
        root +
        0.51 * sine(third * 0.998) +
        0.59 * sine(fifth) +
        0.28 * sine(high)
      )
  }
  let step = beat.to_int()
  if urgent {
    // Staccato strings answer the low drums in paired sixteenth notes.
    let pulse = (beat * 2).to_int()
    let chord = harmony[(bar + phase * 2) % 8]
    let pitch = match (pulse + phase) % 12 {
      1 | 4 | 7 => chord.1 + 12
      3 | 8 => chord.2
      10 => chord.3
      _ => chord.0 + 12
    }
    let pos = beat * 2 - pulse.to_double()
    let envelope = sine(0.5 * pos) * @math.exp(-2.3 * pos)
    let cycles = t * scale[pitch + transposition]
    let strength = if pulse % 3 == 0 { 0.126 } else { 0.076 }
    let voice = envelope * strength
    left += voice *
      (sine(cycles) + 0.42 * sine(2 * cycles) + 0.21 * sine(3 * cycles))
    right += voice *
      (
        sine(cycles * 1.003) +
        0.42 * sine(2 * cycles) +
        0.21 * sine(3.01 * cycles)
      )
  }
  for k in 0..<4 {
    if step < k {
      break
    }
    let i = step - k
    let note = refrain[(i + phase * 6) % 48]
    if note < 0 {
      continue
    }
    let lift = if i / 48 % 2 == 1 && i % 3 == 0 { 12 } else { 0 }
    let value = felt(
        (beat - i.to_double()) / pace,
        scale[note + transposition + lift],
      ) *
      (if urgent { 0.069 } else { 0.095 })
    let pan = if i % 2 == 0 { 0.82 } else { 0.48 }
    left += value * pan
    right += value * (1.3 - pan)
  }
  if urgent || phase == 1 || phase == 2 {
    let x = (beat - step.to_double()) / pace
    let level = if urgent { 0.14 } else { 0.055 }
    let drum = if step % 3 == 0 {
      level * @math.exp(-12 * x) * sine(48 * x + 1.6 * (1 - @math.exp(-38 * x)))
    } else {
      level * 0.22 * @math.exp(-25 * x) * (sine(238 * x) + sine(315 * x))
    }
    left += drum
    right += drum
  }
  (left, right)
}

///|
let keys_by_phase : ReadOnlyArray[Int32] = [0, 3, 5, 0, 0, 7, 3, 8, 5]

///|
/// Suspended ninths in 6/8. A short glass melody answers a plucked bass.
/// The echo answers from the opposite bank in the second half of the phrase.
let pool_chords : ReadOnlyArray[(Int32, Int32, Int32, Int32)] = [
  (2, 9, 16, 26),
  (10, 17, 24, 29),
  (5, 12, 21, 28),
  (0, 7, 14, 28),
  (2, 9, 17, 24),
  (7, 14, 22, 29),
  (10, 17, 21, 24),
  (9, 16, 23, 26),
]

///|
let glass_notes : ReadOnlyArray[Int32] = [
  38, -1, 36, 33, -1, -1, 29, 33, -1, 36, -1, 38, 40, -1, -1, 45, -1, 41, 40, -1,
  38, 36, -1, -1, 33, -1, 38, 41, -1, -1, 43, -1, 41, 38, -1, 34, 33, -1, -1, 29,
  33, 36, 35, -1, -1, 33, -1, -1,
]

///|
fn waterways(t : Double) -> (Double, Double) {
  let pulse = t * 3.24
  let step = pulse.to_int()
  let bar = step / 6
  let mut l = 0.0
  let mut r = 0.0
  for k in 0..<2 {
    let chord = pool_chords[(bar - k + 8) % 8]
    let a = (pulse / 6 - bar.to_double() + k.to_double()) * 0.5
    let env = sine(a * 0.5)
    let bass = t * scale[chord.0]
    let low = 0.064 *
      env *
      env *
      (sine(bass) + 0.34 * sine(2 * bass) + 0.41 * sine(t * scale[chord.1]))
    let x = t * scale[chord.2]
    let y = t * scale[chord.3]
    l += low + 0.029 * env * env * (sine(x) + sine(y * 1.002))
    r += low + 0.029 * env * env * (sine(x * 0.998) + sine(y))
  }
  for k in 0..<6 {
    if step < k {
      break
    }
    let j = step - k
    let chord = pool_chords[j / 6 % 8]
    let age = (pulse - j.to_double()) / 3.24
    if j % 3 == 0 {
      let key = if j % 6 == 0 { chord.0 + 12 } else { chord.1 + 12 }
      let pluck = felt(age, scale[key]) * 0.038
      l += pluck
      r += pluck
    }
    let note = glass_notes[j % 48]
    if note < 0 || (j / 48 % 3 == 2 && j % 3 != 0) {
      continue
    }
    let key = note + (if j / 48 % 2 == 1 && j % 6 < 3 { 12 } else { 0 })
    let x = age * scale[key]
    let pan = if (j / 24 + j) % 2 == 0 { 0.31 } else { 0.69 }
    let ring = sine(x + 0.21 * sine(x * 2.01) * @math.exp(-6 * age)) +
      0.23 * sine(x * 3.009)
    let amp = 0.085 * (1 - @math.exp(-45 * age)) * @math.exp(-2.65 * age)
    l += amp * ring * pan
    r += amp * ring * (1 - pan)
  }
  (l, r)
}

///|
/// A staggered 3+3+2 pulse for the proving line. A pair of mallets
/// trade notes above a slow, detuned brass swell.
let works_bass : ReadOnlyArray[Int32] = [
  5, 5, 1, 3, 5, 8, 10, 3, 1, 5, 8, 10, 1, 3, 0, 0,
]

///|
let works_tune : ReadOnlyArray[Int32] = [
  41, -1, -1, 48, 46, -1, 44, -1, 41, -1, 43, -1, 36, -1, -1, -1, 37, -1, -1, 44,
  -1, -1, 48, -1, 46, 44, -1, 39, -1, 36, -1, -1, 32, -1, 36, 41, -1, 43, 44, -1,
  48, -1, -1, 51, -1, -1, 48, -1, 46, -1, 44, -1, 41, -1, -1, -1, 39, -1, -1, 34,
  -1, -1, 36, -1,
]

///|
fn testworks(t : Double) -> (Double, Double) {
  let pulse = t * 3.28
  let step = pulse.to_int()
  let pos = step % 8
  let bar = step / 8
  let age = (pulse - step.to_double()) / 3.28
  let accent = pos is (0 | 3 | 6)
  let drum = if accent {
    0.102 *
    @math.exp(-11 * age) *
    sine(51 * age + 1.47 * (1 - @math.exp(-28 * age)))
  } else {
    0.027 * @math.exp(-38 * age) * (sine(312 * age) + 0.44 * sine(1127 * age))
  }
  let mut l = drum
  let mut r = drum
  for j in 0..<2 {
    if j > bar {
      continue
    }
    let root = works_bass[(bar - j) % 16]
    let x = (pulse / 8 - (bar - j).to_double()) / 2
    let env = sine(x * 0.5)
    let a = scale[root + 12] * t
    let b = scale[root + 19] * t
    let swell = env * env * 0.071
    l += swell * (sine(a) + 0.54 * sine(b * 0.998) + 0.38 * sine(2.003 * a))
    r += swell * (sine(a * 0.999) + 0.54 * sine(b) + 0.38 * sine(2.007 * a))
  }
  for k in 0..<=5 {
    if k > step {
      break
    }
    let index = step - k
    let u = age + k.to_double() / 3.28
    if (index % 8) is (0 | 3 | 6) {
      let hz = scale[works_bass[index / 8 % 16]]
      let bass = 0.073 *
        @math.exp(-4 * u) *
        (1 - @math.exp(-84 * u)) *
        (sine(hz * u) + 0.38 * sine(hz * u * 2))
      l += bass
      r += bass
    }
    let note = works_tune[(index + index / 128 % 2 * 32) % 64]
    if note < 0 {
      continue
    }
    let shift = if index / 64 % 2 == 0 { 0 } else { -12 }
    let hit = felt(u, scale[note + shift]) * 0.082
    let pan = if index % 3 == 0 { 0.89 } else { 0.47 }
    l += hit * pan
    r += hit * (1.36 - pan)
  }
  (l, r)
}

///|
/// A slow rocking fifth in 6/8. A second glass chime answers from
/// across the room. The court brings the same figure into double time.
let night_roots : ReadOnlyArray[Int32] = [
  2, 2, 10, 10, 5, 0, 7, 9, 2, 5, 10, 0, 7, 2, 10, 9,
]

///|
let night_chimes : ReadOnlyArray[Int32] = [
  45, -1, 50, 53, -1, -1, 52, -1, -1, 45, 41, -1, 41, -1, -1, 48, 46, -1, 41, -1,
  38, -1, -1, -1, 45, -1, 48, 53, -1, 52, 48, -1, 43, 40, -1, -1, 43, -1, -1, 46,
  45, 43, 40, -1, 37, 33, -1, -1, 38, 45, -1, 50, -1, 52, 53, -1, -1, 57, -1, -1,
  53, -1, 50, 46, -1, -1, 43, 48, -1, 52, -1, -1, 46, -1, -1, 43, 41, -1, 45, -1,
  41, 38, -1, -1, 41, -1, 38, 34, -1, 38, 40, -1, 45, 49, -1, -1,
]

///|
fn nocturne(t : Double, court : Bool) -> (Double, Double) {
  let pace : Double = if court { 4.2 } else { 2.28 }
  let step = t * pace
  let beat = step.to_int()
  let bar = beat / 6
  let mut l = 0.0
  let mut r = 0.0
  for i in 0..<2 {
    if bar < i {
      break
    }
    let note = night_roots[(bar - i) % 16]
    let u = step / 6 - (bar - i).to_double()
    let env = sine(u * 0.25)
    let x = t * scale[note + 12]
    let y = t * scale[note + 19]
    let swell = env * env * 0.084
    l += swell * (sine(x) + 0.55 * sine(y * 1.0017) + 0.22 * sine(2 * x))
    r += swell * (sine(x * 1.002) + 0.55 * sine(y) + 0.22 * sine(1.998 * x))
  }
  for k in 0..<8 {
    let j = beat - k
    if j < 0 {
      break
    }
    let age = (step - j.to_double()) / pace
    let note = night_chimes[j % 96]
    if note >= 0 {
      let key = note + (if j / 96 % 3 == 1 && j % 12 < 6 { 12 } else { 0 })
      let x = age * scale[key]
      let env = 0.074 * (1 - @math.exp(-77 * age)) * @math.exp(-2.74 * age)
      let bell = env *
        (
          sine(x) +
          0.32 * sine(2.009 * x) +
          0.24 * sine(3.96 * x) * @math.exp(-7 * age)
        )
      let pan = if j / 6 % 2 == 0 { 0.81 } else { 0.37 }
      l += bell * pan
      r += bell * (1.18 - pan)
    }
    if court && k < 4 {
      let x = age * scale[night_roots[j / 6 % 16]]
      let accent = if j % 3 == 0 { 1.0 } else { 0.44 }
      let stroke = accent *
        0.11 *
        (1 - @math.exp(-108 * age)) *
        @math.exp(-7 * age) *
        (sine(x) + 0.54 * sine(x * 2) + 0.37 * sine(3 * x))
      let drum = if j % 3 == 0 {
        0.108 *
        @math.exp(-13 * age) *
        sine(55 * age + 1.68 * (1 - @math.exp(-34 * age)))
      } else {
        0.0
      }
      l += stroke + drum
      r += stroke + drum
    }
  }
  (l, r)
}

///|
/// The pipes answer a low D pedal in five beats. Leave room for the
/// coupling sounds by thinning out the percussion at the routing table.
let pipes : ReadOnlyArray[(Int32, Int32, Int32, Int32)] = [
  (2, 9, 17, 28),
  (2, 9, 17, 24),
  (10, 17, 26, 33),
  (7, 14, 22, 29),
  (2, 9, 17, 28),
  (5, 12, 21, 28),
  (0, 7, 16, 26),
  (9, 16, 25, 31),
  (10, 17, 26, 33),
  (0, 7, 16, 31),
  (2, 9, 17, 28),
  (5, 12, 21, 24),
  (7, 14, 22, 29),
  (0, 7, 16, 26),
  (9, 16, 25, 31),
  (9, 16, 28, 33),
]

///|
let chimes : ReadOnlyArray[Int32] = [
  38, -1, -1, 45, -1, 41, -1, 40, -1, -1, 38, 33, -1, -1, 36, -1, -1, 33, -1, -1,
  34, -1, 38, 41, -1, 45, -1, -1, 41, -1, 43, -1, -1, -1, 41, 38, -1, 34, -1, -1,
  38, -1, -1, 45, -1, 48, 45, -1, 41, -1, 40, -1, 41, -1, -1, 36, -1, -1, 33, -1,
  31, -1, -1, 36, -1, 40, -1, 43, -1, -1, 40, -1, 37, -1, 33, -1, -1, -1, -1, -1,
]

///|
fn foundry_song(t : Double, drums : Double) -> (Double, Double) {
  let beat = t * 3.52
  let j = beat.to_int()
  let bar = j / 10
  let u = beat - j.to_double()
  let a = u / 3.52
  let strike = match j % 10 {
    0 | 6 =>
      0.112 * @math.exp(-10 * a) * sine(57 * a - 1.65 * @math.exp(-31 * a))
    3 | 8 =>
      0.045 *
      @math.exp(-21 * a) *
      (sine(162 * a) + 0.74 * sine(319 * a + 0.43 * sine(970 * a)))
    _ => 0.019 * @math.exp(-57 * a) * sine(1720 * a + 0.96 * sine(2225 * a))
  }
  let mut l = strike * drums
  let mut r = l
  for k in 0..<2 {
    if bar < k {
      break
    }
    let (root, fifth, third, color) = pipes[(bar - k) % 16]
    let phase = (beat / 10 - (bar - k).to_double()) * 0.25
    let amp = sine(phase)
    let bass = t * scale[root]
    let swell = 0.07 * amp * amp
    let body = swell *
      (sine(bass) + 0.54 * sine(bass * 2.001) + 0.41 * sine(t * scale[fifth]))
    let x = t * scale[third]
    let y = t * scale[color]
    l += body + swell * (0.53 * sine(x) + 0.38 * sine(y * 1.002))
    r += body + swell * (0.48 * sine(x * 0.998) + 0.41 * sine(y))
  }
  for k in 0..<6 {
    let n = j - k
    if n < 0 {
      break
    }
    let chord = pipes[n / 10 % 16]
    let age = (beat - n.to_double()) / 3.52
    if (n % 10) is (0 | 3 | 6 | 8) {
      let key = if (n % 10) is (0 | 6) { chord.0 + 12 } else { chord.1 + 12 }
      let throb = felt(age, scale[key]) * (0.022 + 0.031 * drums)
      l += throb
      r += throb
    }
    let note = if n / 80 % 2 == 0 {
      chimes[n % 80]
    } else {
      match n % 10 {
        0 | 6 => chord.3 + 12
        3 => chord.2 + 12
        8 => chord.1 + 24
        _ => -1
      }
    }
    if note < 0 || (n / 160 % 3 == 1 && n % 10 > 5) {
      continue
    }
    let x = age * scale[note]
    let pan = if n % 2 == 0 { 0.62 } else { 0.38 }
    let chime = 0.083 *
      (1 - @math.exp(-97 * age)) *
      @math.exp(-3.1 * age) *
      (
        sine(x + 0.12 * sine(2.05 * x)) +
        0.26 * sine(x * 2.004) +
        0.23 * @math.exp(-7 * age) * sine(x * 5.36)
      )
    l += pan * chime
    r += (1 - pan) * chime
  }
  (l, r)
}
