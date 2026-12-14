///|
test "sand sinks through confined water without losing either particle" {
  let w = World::new()
  let bottom = (H - 1) * W
  w.cells[bottom] = Water
  w.cells[bottom + 1] = Stone
  w.cells[bottom - W] = Sand
  w.step()
  assert_true(w.cells[bottom] == Sand)
  assert_true(w.cells[bottom - W] == Water)
  assert_true(w.cells[bottom + 1] == Stone)
}

///|
test "water spreads one cell at a time and cannot wrap at the edge" {
  let w = World::new()
  let last = H * W - 1
  w.cells[last] = Water
  w.step()
  assert_true(w.cells[last - 1] == Water)
  assert_true(w.cells[last] == Air)
}

///|
test "a plant absorbs trapped water and grows a shoot" {
  let w = World::new()
  let i = (H - 2) * W
  w.cells[i + W] = Plant
  w.cells[i] = Water
  w.cells[i + 1] = Stone
  w.cells[i + W + 1] = Stone
  for _ in 0..<120 {
    w.step()
  }
  assert_true(w.cells[i] == Plant)
  assert_true(w.cells[i - W] == Air)
}

///|
test "water puts out a flame and steam dissipates" {
  let w = World::new()
  let i = (H - 1) * W
  w.cells[i] = Water
  w.cells[i + 1] = Stone
  w.cells[i - W] = Fire
  w.step()
  assert_true(w.cells[i - W] == Steam)
  for _ in 0..<H {
    w.step()
  }
  assert_false(w.cells.contains(Steam))
  assert_true(w.cells[i] == Water)
}

///|
test "fire spreads through vegetation" {
  let w = World::new()
  w.brush(20, 20, 6, Plant)
  w.cells[20 * W + 20] = Fire
  for _ in 0..<30 {
    w.step()
  }
  assert_true(w.cells[20 * W + 21] != Plant)
}

///|
test "resized canvas maps material selection, strokes and right-button erasing" {
  let lab = Lab::new()
  let e = @app.Event::new()
    .set_framebuffer_width(1200)
    .set_framebuffer_height(720)
  lab.event(e.set_type(KeyDown).set_key_code(C))
  assert_false(lab.world.cells.contains(Stone))
  lab.event(e.set_key_code(Space))
  assert_true(lab.paused)
  // At 2x scale the canvas starts 24 pixels from the left.
  lab.event(
    e
    .set_type(MouseDown)
    .set_mouse_button(Left)
    .set_mouse_x(820.0F)
    .set_mouse_y(670.0F),
  )
  assert_true(tools[lab.tool] == Stone)
  lab.event(e.set_mouse_x(104.0F).set_mouse_y(152.0F))
  lab.event(e.set_type(MouseMove).set_mouse_x(424.0F))
  lab.event(e.set_type(MouseUp))
  for x in 20..<=100 {
    assert_true(lab.world.cells[20 * W + x] == Stone)
  }
  lab.event(e.set_type(MouseDown).set_mouse_button(Right).set_mouse_x(264.0F))
  assert_true(lab.world.cells[20 * W + 60] == Air)
  lab.event(e.set_type(MouseUp))
  lab.event(e.set_type(KeyDown).set_key_code(V2))
  assert_true(tools[lab.tool] == Water)
  lab.event(e.set_key_code(R))
  assert_true(lab.world.cells.contains(Sand))
}
