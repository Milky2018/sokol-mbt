///|
const Width : Int32 = W * 2

///|
const Header = 36

///|
const Footer : Int32 = Header + H * 2

///|
const Height : Int32 = Footer + 48

///|
let tools : ReadOnlyArray[Cell] = [Sand, Water, Plant, Fire, Stone, Air]

///|
priv struct Lab {
  world : World
  mut tool : Int32
  mut radius : Int32
  mut paused : Bool
  mut mx : Int32
  mut my : Int32
  mut button : @app.Mousebutton
}

///|
fn Lab::new() -> Lab {
  let world = World::new()
  world.reset()
  { world, tool: 0, radius: 4, paused: false, mx: -1, my: -1, button: Invalid, }
}

///|
fn Lab::resize_brush(self : Lab, change : Int32) -> Unit {
  self.radius = (self.radius + change).clamp(min=1, max=16)
}

///|
fn Lab::paint(self : Lab, x : Int32, y : Int32) -> Unit {
  if self.button != Invalid && x >= 0 && x < Width && y >= Header && y < Footer {
    let material = if self.button == Right { Air } else { tools[self.tool] }
    self.world.brush(x / 2, (y - Header) / 2, self.radius, material)
  }
}

///|
fn Lab::press(self : Lab, button : @app.Mousebutton) -> Unit {
  let (x, y) = (self.mx, self.my)
  if x >= 0 &&
    x < Width &&
    y >= Header &&
    y < Footer &&
    button is (Left | Right) {
    self.button = button
    self.paint(x, y)
  } else if button == Left {
    if y >= Footer + 8 &&
      y < Footer + 40 &&
      x >= 9 &&
      x < Width - 9 &&
      (x - 9) % 94 < 88 {
      self.tool = (x - 9) / 94
    } else if y >= 7 && y < 29 {
      match x {
        241..<=262 => self.resize_brush(-1)
        295..<=316 => self.resize_brush(1)
        332..<=406 => self.paused = !self.paused
        412..<=486 => self.world.reset()
        492..<=566 => self.world.cells.fill(Air)
        _ => ()
      }
    }
  }
}

///|
fn viewport(w : Int32, h : Int32) -> (Int32, Int32, Int32, Int32) {
  let vw = w.min(h * Width / Height)
  let vh = h.min(w * Height / Width)
  ((w - vw) / 2, (h - vh) / 2, vw, vh)
}

///|
fn Lab::event(self : Lab, e : @app.Event) -> Unit {
  match e.type_() {
    KeyDown if !e.key_repeat() =>
      match e.key_code() {
        Escape => @app.request_quit()
        Space => self.paused = !self.paused
        C => self.world.cells.fill(Air)
        R => self.world.reset()
        Minus | LeftBracket => self.resize_brush(-1)
        Equal | RightBracket => self.resize_brush(1)
        V1 | V2 | V3 | V4 | V5 | V6 =>
          self.tool = e.key_code().to_int() - @app.Keycode::V1.to_int()
        _ => ()
      }
    MouseMove | MouseDown => {
      let (left, top, w, h) = viewport(
        e.framebuffer_width(),
        e.framebuffer_height(),
      )
      guard w > 0 && h > 0 else { return }
      let px = e.mouse_x().to_int() - left
      let py = e.mouse_y().to_int() - top
      let x = if px < 0 { -1 } else { px * Width / w }
      let y = if py < 0 { -1 } else { py * Height / h }
      if self.button != Invalid {
        let dx = x - self.mx
        let dy = y - self.my
        let steps = (dx.abs().max(dy.abs()) + 1) / 2
        for k in 1..<=steps {
          self.paint(self.mx + dx * k / steps, self.my + dy * k / steps)
        }
      }
      self.mx = x
      self.my = y
      if e.type_() == MouseDown {
        self.press(e.mouse_button())
      }
    }
    MouseUp => if e.mouse_button() == self.button { self.button = Invalid }
    MouseLeave | Unfocused => {
      self.button = Invalid
      self.mx = -1
      self.my = -1
    }
    MouseScroll =>
      if e.scroll_y() != 0.0F {
        self.resize_brush(if e.scroll_y() > 0.0F { 1 } else { -1 })
      }
    _ => ()
  }
}

///|
fn main {
  let lab = Lab::new()
  let display : Ref[Display?] = Ref(None)
  let sky = landscape()
  let pixels = sky.copy()
  let smoke = @env.args().contains("--smoke")
  let mut elapsed = 0.0
  @app.run(
    @app.Desc::new()
    .set_width(Width * 2)
    .set_height(Height * 2)
    .set_window_title("Sand Lab")
    .set_logger(@app.Logger::default()),
    init=fn() { display.val = Some(Display::new()) },
    frame=fn() {
      elapsed += @app.frame_duration().min(0.1)
      while elapsed >= 1.0 / 60.0 {
        lab.paint(lab.mx, lab.my)
        if !lab.paused {
          lab.world.step()
        }
        elapsed -= 1.0 / 60.0
      }
      sky.blit_to(pixels, len=Width * Height)
      lab.render(pixels)
      display.val.unwrap().present(pixels)
      if smoke && @app.frame_count() >= 10UL {
        @app.quit()
      }
    },
    event=fn(e) { lab.event(e) },
    cleanup=fn() { @gfx.shutdown() },
  )
}
