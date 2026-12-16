///|
fn main {
  let benchmark = @env.args().contains("--benchmark")
  let fullscreen = @env.args().contains("--fullscreen")
  let smoke = @env.args().contains("--smoke")
  let transient = smoke || benchmark
  if @env.args().contains("--frames") || @env.args().contains("--session") {
    guard @env.get_env_var("TANKLE_FRAMES") is Some(dir) && dir != "" else {
      abort("Set TANKLE_FRAMES to an existing capture directory")
    }
    render_frames(dir)
    return
  }
  let game = Game::new(
    if transient {
      { record: Record::new(), settings: Settings::new(), }
    } else {
      load_slot()
    },
  )
  let graphics : Ref[Graphics?] = Ref(None)
  let mixer = Mixer::new()
  let mut elapsed = 0.0
  let mut start = 0UL
  let mut previous = 0UL
  let mut slow = 0
  @app.run(
    @app.Desc::new()
    .set_width(1280)
    .set_height(720)
    .set_high_dpi(true)
    .set_sample_count(SceneSamples)
    .set_window_title("Tankle Adventure - Astra")
    .set_logger(@app.Logger::default()),
    init=fn() {
      let (_, _, w, h) = viewport(@app.width(), @app.height())
      if benchmark {
        @time.setup()
      }
      graphics.val = Some(
        Graphics::new(@glue.environment(), w.max(1), h.max(1)),
      )
      @audio.setup(
        @audio.Desc::new().set_num_channels(2).set_sample_rate(44100),
      )
    },
    frame=fn() {
      // Let the window present its first frame before switching display modes.
      if fullscreen && @app.frame_count() == 1UL && !@app.is_fullscreen() {
        @app.toggle_fullscreen()
      }
      let old = game.mode
      if smoke && @app.frame_count() == 3UL {
        game.start(true)
      }
      if benchmark && @app.frame_count() == 60UL {
        game.start(true)
        game.input(87, true)
        start = @time.now()
        previous = start
      } else if benchmark && @app.frame_count() > 60UL {
        let now = @time.now()
        if @time.ms(now - previous) > 25 {
          slow += 1
        }
        previous = now
        if @app.frame_count() == 300UL {
          let ms = @time.ms(now - start)
          let (_, _, w, h) = viewport(@app.width(), @app.height())
          println(
            "\{w}x\{h} window, DPI \{@app.dpi_scale()}, 240 frames in \{ms} ms, \{240000.0 / ms} FPS, \{slow} intervals over 25 ms",
          )
          @app.quit()
          return
        }
      }
      elapsed += if benchmark {
        1.0 / 60
      } else {
        @app.frame_duration().min(0.12)
      }
      while elapsed >= 1.0 / 60 {
        game.step(1.0 / 60)
        elapsed -= 1.0 / 60
      }
      if old != game.mode && !benchmark {
        game.cursor()
      }
      if game.dirty && !transient {
        game.save()
      }
      let mesh = game.camera()
      mesh.scene(game)
      mesh.hud(game)
      graphics.val.unwrap().present(mesh, game)
      mixer.pump(game)
      if smoke && @app.frame_count() >= 12UL {
        @app.quit()
      }
    },
    event=fn(e) { if !benchmark { game.event(e) } },
    cleanup=fn() {
      if !transient && game.rec.started {
        game.save()
      }
      @audio.shutdown()
      @gfx.shutdown()
    },
  )
}
