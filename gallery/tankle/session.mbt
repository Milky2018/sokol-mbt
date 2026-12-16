///|
#cfg(not(platform="windows"))
extern "c" fn input_row(tick : Int32) -> Bytes = "tankle_input"

///|
#cfg(not(platform="windows"))
#owned(frame)
extern "c" fn draw_frame(
  invoke : FuncRef[(() -> Unit) -> Unit],
  frame : () -> Unit,
) = "tankle_draw"

///|
#cfg(not(platform="windows"))
#borrow(path)
extern "c" fn open_pcm(path : Bytes) -> Bool = "tankle_open_pcm"

///|
#cfg(not(platform="windows"))
#borrow(pcm)
extern "c" fn write_pcm(pcm : Bytes) -> Bool = "tankle_pcm"

///|
#cfg(not(platform="windows"))
extern "c" fn close_pcm() -> Bool = "tankle_close_pcm"

///|
/// Keys are the held set, so keeping a toggle pressed across rows cannot
/// trigger it twice. Changes pass through the same bindings as window events.
fn Game::keys(g : Game, previous : Array[Int32], held : Array[Int32]) -> Unit {
  for k in previous {
    if !held.contains(k) {
      g.input(k, false)
    }
  }
  for k in held {
    if !previous.contains(k) {
      g.input(k, true)
    }
  }
}

///|
/// One input row contains a duration in 60 Hz ticks, held keys and total
/// mouse displacement. Each reply is the composited frame after that input.
#cfg(not(platform="windows"))
fn play_session(
  dir : String,
  gpu : Graphics,
  output : Target,
  g : Game,
  recording : Bool,
) -> Unit {
  let mixer = Mixer::new()
  let rehearsal = !recording && @env.args().contains("--rehearse")
  let mut skip : Int32 = if rehearsal {
    try! @json.from_json(@json.parse(@env.args().last().unwrap()))
  } else {
    0
  }
  let mut previous : Array[Int32] = []
  let mut tick = 0
  guard rehearsal || open_pcm(@native.cstring(dir + "/clip.f32le")) else {
    abort("Cannot open session audio")
  }
  while true {
    let row = input_row(tick)
    if row.is_empty() {
      break
    }
    let command : (Int32, Array[Int32], Double, Double) = try! @json.from_json(
      @json.parse(@utf8.decode(row)),
    )
    let (n, held, dx, dy) = command
    guard n > 0 else { abort("Input must cover at least one frame") }
    g.keys(previous, held)
    previous = held
    for j in 1..<=n {
      if g.mode == Play {
        g.look(dx / n.to_double(), dy / n.to_double())
      }
      g.step(1.0 / 60)
      if rehearsal {
        g.cues.clear()
      } else {
        let samples = mixer.samples(g, 735, 44100)
        guard write_pcm(@gfx.Range::from_floats(samples).bytes()) else {
          abort("Audio capture failed")
        }
      }
      if recording || (j == n && skip <= 0) {
        draw_frame(fn(f) { f() }, fn() {
          let m = g.camera()
          m.scene(g)
          m.hud(g)
          gpu.present(m, g, output~)
          if recording {
            output.capture("")
          }
          if j == n {
            output.capture(dir + "/view.png")
          }
        })
      }
      tick += 1
    }
    if skip > 0 {
      skip -= 1
    }
  }
  guard rehearsal || close_pcm() else {
    abort("Could not finish session audio")
  }
}
