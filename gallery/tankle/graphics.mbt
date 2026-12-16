///|
/// Shader sources for each desktop backend selected by build.mbtx.
fn color_shader() -> @gfx.ShaderDesc {
  let (vertex, fragment, entry) = match @gfx.query_backend() {
    MetalMacos | MetalIos | MetalSimulator =>
      (
        (
          #|#include <metal_stdlib>
          #|using namespace metal;
          #|struct Input { float4 position [[attribute(0)]]; float4 color [[attribute(1)]]; };
          #|struct Output { float4 position [[position]]; float4 color; };
          #|vertex Output vs_main(Input in [[stage_in]]) { return { in.position, in.color }; }
          #|fragment float4 fs_main(Output in [[stage_in]]) { return in.color; }
        ),
        "",
        "vs_main",
      )
    D3d11 =>
      (
        (
          #|struct Input { float4 position : POSITION; float4 color : COLOR0; };
          #|struct Output { float4 position : SV_Position; float4 color : COLOR0; };
          #|Output main(Input i) { Output o; o.position=i.position; o.color=i.color; return o; }
        ),
        (
          #|float4 main(float4 position : SV_Position, float4 color : COLOR0) : SV_Target0 { return color; }
        ),
        "main",
      )
    _ =>
      (
        (
          #|#version 410
          #|layout(location=0) in vec4 position;
          #|layout(location=1) in vec4 color;
          #|out vec4 v_color;
          #|void main() { gl_Position=position; v_color=color; }
        ),
        (
          #|#version 410
          #|in vec4 v_color;
          #|out vec4 frag_color;
          #|void main() { frag_color=v_color; }
        ),
        "main",
      )
  }
  let fs_source = if fragment == "" { vertex } else { fragment }
  let fs_entry = if @gfx.query_backend()
    is (MetalMacos | MetalIos | MetalSimulator) {
    "fs_main"
  } else {
    entry
  }
  @gfx.ShaderDesc::new()
  .set_vertex_func(
    @gfx.ShaderFunction::new().set_source(vertex).set_entry(entry),
  )
  .set_fragment_func(
    @gfx.ShaderFunction::new().set_source(fs_source).set_entry(fs_entry),
  )
  .set_attrs(
    0,
    @gfx.ShaderVertexAttr::new()
    .set_base_type(Float)
    .set_hlsl_sem_name("POSITION"),
  )
  .set_attrs(
    1,
    @gfx.ShaderVertexAttr::new().set_base_type(Float).set_hlsl_sem_name("COLOR"),
  )
}

///|
priv struct Graphics {
  scene : Renderer
  buffer : @gfx.Buffer
  pipe : @gfx.Pipeline
  bindings : @gfx.Bindings
}

///|
fn Graphics::new(
  environment : @gfx.Environment,
  w : Int32,
  h : Int32,
) -> Graphics {
  @gfx.setup(
    @gfx.Desc::new()
    .set_environment(environment)
    .set_logger(@gfx.Logger::default()),
  )
  let buffer = @gfx.make_buffer(
    @gfx.BufferDesc::new()
    .set_size(16777216UL)
    .set_usage(
      @gfx.BufferUsage::new().set_vertex_buffer(true).set_write_transient(true),
    ),
  )
  let attr = @gfx.VertexAttrState::new().set_format(Float4)
  let layout = @gfx.VertexLayoutState::new()
    .set_attrs(0, attr)
    .set_attrs(1, attr)
  let blend = @gfx.BlendState::new()
    .set_enabled(true)
    .set_src_factor_rgb(SrcAlpha)
    .set_dst_factor_rgb(OneMinusSrcAlpha)
  let pipe = @gfx.make_pipeline(
    @gfx.PipelineDesc::new()
    .set_shader(@gfx.make_shader(color_shader()))
    .set_layout(layout)
    .set_colors(0, @gfx.ColorTargetState::new().set_blend(blend))
    .set_depth(
      @gfx.DepthState::new().set_write_enabled(true).set_compare(LessEqual),
    ),
  )
  guard @gfx.query_pipeline_state(pipe) == Valid else {
    abort("Astra pipeline creation failed")
  }
  let bindings = @gfx.Bindings::new().set_vertex_buffers(0, buffer)
  { scene: Renderer::new(w, h), buffer, pipe, bindings, }
}

///|
fn viewport(w : Int32, h : Int32) -> (Int32, Int32, Int32, Int32) {
  let width = w.min(h * 16 / 9)
  let height = h.min(w * 9 / 16)
  ((w - width) / 2, (h - height) / 2, width, height)
}

///|
fn Graphics::present(
  gpu : Graphics,
  m : Mesh,
  g : Game,
  output? : Target,
) -> Unit {
  let (x, y, w, h) = match output {
    Some(t) =>
      (0, 0, @gfx.query_image_width(t.image), @gfx.query_image_height(t.image))
    None => viewport(@app.width(), @app.height())
  }
  if w <= 0 || h <= 0 {
    return
  }
  gpu.scene.resize(w, h)
  gpu.scene.render(m, g)
  if !m.data.is_empty() {
    let data = @gfx.Range::from_floats(FixedArray::from_array(m.data[:]))
    @gfx.write_buffer_transient(
      @gfx.WriteBufferDesc::new()
      .set_src(@gfx.WriteBufferSource::new().set_data(data))
      .set_dst(@gfx.BufferLocation::new().set_buffer(gpu.buffer))
      .set_size(data.size()),
    )
  }
  let action = @gfx.PassAction::new().set_colors(
    0,
    @gfx.ColorAttachmentAction::new()
    .set_store_action(Dontcare)
    .set_clear_value(@gfx.Color::new().set_a(1)),
  )
  let pass = @gfx.Pass::new().set_action(action)
  @gfx.begin_pass(
    match output {
      Some(t) => pass.set_attachments(t.attachments)
      None => pass.set_swapchain(@glue.swapchain())
    },
  )
  @gfx.apply_viewport(x, y, w, h, true)
  @gfx.apply_scissor_rect(x, y, w, h, true)
  @gfx.apply_pipeline(gpu.scene.finish)
  @gfx.apply_bindings(gpu.scene.post)
  @gfx.draw(0, 3, 1)
  if !m.data.is_empty() {
    @gfx.apply_pipeline(gpu.pipe)
    @gfx.apply_bindings(gpu.bindings)
    @gfx.draw(0, m.data.length() / 8, 1)
  }
  @gfx.end_pass()
  @gfx.commit()
}

///|
priv struct Mesh {
  pose : Pose?
  coverage : Double
  instances : Array[Array[Float]]
  mirrors : Array[(V, V)]
  data : Array[Float]
  eye : V
  forward : V
  right : V
  up : V
  focus : V
  zoom : Double
}

///|
fn camera(eye : V, focus : V, zoom~ : Double = 1.58) -> Mesh {
  let forward = focus.sub(eye).unit()
  let right = forward.flat().right().unit()
  let up = forward.flat().unit().mul(-forward.y).up(forward.flat().len())
  {
    pose: None,
    coverage: 1,
    instances: Array::makei(ModelCount, _ => []),
    mirrors: [],
    data: Array(capacity=60000),
    eye,
    focus,
    forward,
    right,
    up,
    zoom,
  }
}

///|
fn Mesh::fade(m : Mesh, amount : Double) -> Mesh {
  if amount >= 1 {
    m
  } else {
    { ..m, coverage: m.coverage * amount, }
  }
}

///|
fn ramp(value : Double, lo : Double, hi : Double) -> Double {
  let t = ((value - lo) / (hi - lo)).clamp(min=0, max=1)
  t * t * (3 - 2 * t)
}

///|
fn Game::camera(g : Game) -> Mesh {
  if g.tow is Some(_) {
    let p = halls[g.room].p
    return camera(p.up(68).sub(roads[g.room + 22].axis.mul(9)), p, zoom=2.13)
  }
  if g.music_roll is Some(r) {
    let p = halls[g.room].p
    let f = roads[r.piece.room + 22].axis
    return camera(p.sub(f.mul(12)).up(5.1), p.add(f.mul(9)).up(7.2), zoom=1.58)
  }
  if g.signal > 0 {
    let focus = halls[134].p.add(v(0, 12, 17))
    let a = if g.settings.reduced { 0.84 } else { 0.63 + g.signal * 0.07 }
    return camera(focus.sub(dir(a).mul(30)).up(-4), focus, zoom=1.81)
  }
  if g.link is Some(_) {
    let p = halls[g.room].p
    return camera(p.up(54).sub(roads[g.room + 22].axis.mul(6)), p, zoom=3.06)
  }
  if g.run is Some(_) {
    let p = halls[g.room].p
    return camera(p.up(66).sub(roads[g.room + 21].axis.mul(7)), p, zoom=2.22)
  }
  if g.spool is Some(_) {
    let p = halls[g.room].p
    return camera(p.up(63).sub(roads[g.room + 21].axis.mul(6)), p, zoom=2.61)
  }
  if g.optics is Some(o) {
    let p = halls[o.b.room].p
    return camera(p.up(58).sub(o.b.axis.mul(8)), p, zoom=2.38)
  }
  if g.deck is Some(d) {
    let p = halls[g.room].p
    return camera(p.up(53).sub(d.board.axis.mul(11)), p, zoom=2.35)
  }
  if g.table is Some(t) {
    let p = halls[t.rig.room].p.up(3.4)
    return camera(p.up(54).sub(t.rig.forward.mul(9)), p, zoom=2.53)
  }
  if g.mode == Title {
    let p = halls[0].p
    let a = 0.56 +
      (if g.settings.reduced { 0.0 } else { 0.095 * @math.sin(g.clock * 0.18) })
    let eye = p.add(dir(a).mul(10.95)).up(4.68)
    return camera(eye, p.add(dir(a).right().mul(3.62)).up(1.55), zoom=2.46)
  }
  if g.mode == Ending ||
    g.mode == Complete ||
    (g.mode == Pause && g.prior == Ending) {
    let t = g.sequence
    let still = g.settings.reduced
    if t < 9 {
      let p = halls[51].p
      let u = if still { 0.38 } else { t / 9 }
      let eye = p
        .add(dir(0.62 - 1.11 * u).mul(8.4 + 5.82 * u))
        .up(3.4 + 3.16 * u)
      return camera(eye, p.up(1.67 + 1.32 * u), zoom=1.91)
    }
    if t < 15 {
      let p = halls[11].p
      let k = (t - 9) * 4.3 - 13
      let q = p.add(v(k, 1.91, 0))
      return camera(p.add(v(0.62 * k + 2, 6.8, 10.8)), q, zoom=1.86)
    }
    if t < 20 {
      let p = halls[22].p
      let u = if still { 0.5 } else { (t - 15) / 5 }
      return camera(
        p.add(dir(3.2 + 0.66 * u).mul(12.4 - 2.78 * u)).up(5.5 + 2 * u),
        p.up(3.27),
        zoom=1.84,
      )
    }
    let p = halls[0].p.add(
      v(-9.0 + (t - 21).clamp(min=0, max=3) * 1.4, 1.15, 4),
    )
    let u = if still { 0.5 } else { (t - 20) / 6 }
    return camera(p.add(v(7.4 - 2 * u, 3.1 - u, 6.4 - 2.6 * u)), p, zoom=1.91)
  }
  let f = dir(g.yaw)
  if g.ads && g.slot == 2 {
    // Frame the whole path, including the ground around the hull. Keep the
    // camera steady when the cursor crosses a raised platform or a tray.
    let point = g.p.add(f.mul(g.range * 0.46))
    let h = 15.0 + g.range * 0.94
    return camera(point.sub(f.mul(h * 0.29)).up(h), point)
  }
  if g.ads {
    let eye = g.muzzle().add(g.aim().mul(1.1))
    return camera(
      eye,
      eye.add(g.aim()),
      zoom=if g.has(Scope) { 2.8 } else { 2.17 },
    )
  }
  let target = g.p
    .up(3.2 + g.settings.height)
    .add(f.right().mul(g.settings.offset))
  let angle = g.pitch.max(-0.12)
  let sight = f.mul(@math.cos(angle)).up(-@math.sin(angle))
  let chase = target.sub(sight.mul(g.settings.distance))
  if g.aerial > 0 {
    let p = halls[g.room].p
    let u = g.aerial
    let k = u * u * (3 - 2 * u)
    let (center, offset) = match lock(g.room) {
      Some(b) => (p, b.forward.mul(-8).up(46))
      None => (p.add(g.p.sub(p).mul(0.19)), f.mul(-9.8).up(46))
    }
    let focus = target.mul(1 - k).add(center.mul(k))
    return camera(
      chase.mul(1 - k).add(center.add(offset).mul(k)),
      focus,
      zoom=1.58 + 0.14 * k,
    )
  }
  camera(chase, target)
}

///|
fn Mesh::clip(m : Mesh, p : V) -> V {
  let point = if m.pose is Some(t) { t.point(p) } else { p }
  let d = point.sub(m.eye)
  v(d.dot(m.right) * m.zoom * 0.5625, d.dot(m.up) * m.zoom, d.dot(m.forward))
}

///|
fn tint(color : Int32, amount : Double) -> Int32 {
  let r = (((color >> 16) & 255).to_double() * amount).to_int().min(255)
  let g = (((color >> 8) & 255).to_double() * amount).to_int().min(255)
  let b = ((color & 255).to_double() * amount).to_int().min(255)
  (r << 16) | (g << 8) | b
}

///|
fn rgb(c : Int32) -> V {
  v(
    ((c >> 16) & 255).to_double() / 255,
    ((c >> 8) & 255).to_double() / 255,
    (c & 255).to_double() / 255,
  )
}

///|
fn Mesh::vertex(m : Mesh, p : V, c : V, alpha : Float, depth : Double) -> Unit {
  let a = m.data
  a.push(Float::from_double(p.x))
  a.push(Float::from_double(p.y))
  a.push(Float::from_double(depth))
  a.push(Float::from_double(p.z))
  a.push(Float::from_double(c.x))
  a.push(Float::from_double(c.y))
  a.push(Float::from_double(c.z))
  a.push(alpha)
}

///|
fn screen(x : Double, y : Double) -> V {
  v(x / 640 - 1, 1 - y / 360, 1)
}

///|
fn Mesh::panel(
  m : Mesh,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  col : Int32,
  alpha~ : Float = 1,
  depth~ : Double = 0,
) -> Unit {
  let a = screen(x, y)
  let b = screen(x + w, y)
  let c = screen(x + w, y + h)
  let d = screen(x, y + h)
  let color = rgb(col)
  m.vertex(a, color, alpha, depth)
  m.vertex(b, color, alpha, depth)
  m.vertex(c, color, alpha, depth)
  m.vertex(c, color, alpha, depth)
  m.vertex(d, color, alpha, depth)
  m.vertex(a, color, alpha, depth)
}

///|
fn Mesh::stroke(m : Mesh, a : V, b : V, w : Double, col : Int32) -> Unit {
  let delta = b.sub(a)
  let side = v(delta.y, -delta.x, 0).unit().mul(w)
  let color = rgb(col)
  for
    p in [
      a.add(side),
      b.add(side),
      b.sub(side),
      b.sub(side),
      a.sub(side),
      a.add(side),
    ] {
    m.vertex(screen(p.x, p.y), color, 1, 0)
  }
}
