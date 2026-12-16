///|
priv struct Renderer {
  models : Array[(@gfx.Buffer, Int32)]
  stream : @gfx.Buffer
  shadow : Target
  reflections : Array[Target]
  mut hdr : Target
  depth_pipe : @gfx.Pipeline
  reflection_pipe : @gfx.Pipeline
  lit_pipe : @gfx.Pipeline
  finish : @gfx.Pipeline
  lit : @gfx.Bindings
  post : @gfx.Bindings
  bloom : Array[(@gfx.Attachments, @gfx.Pipeline, @gfx.Bindings)]
}

///|
priv enum GeometryPass {
  Shadow
  Reflection
  Scene
}

///|
const SceneSamples = 4

///|
fn geometry_pipe(pass : GeometryPass) -> @gfx.Pipeline {
  let (vs, fs) = scene_sources(pass)
  let metal = @gfx.query_backend() is (MetalMacos | MetalIos | MetalSimulator)
  let desc = @gfx.ShaderDesc::new()
    .set_vertex_func(
      @gfx.ShaderFunction::new()
      .set_source(vs)
      .set_entry(if metal { "vs_main" } else { "main" }),
    )
    .set_fragment_func(
      @gfx.ShaderFunction::new()
      .set_source(fs)
      .set_entry(if metal { "fs_main" } else { "main" }),
    )
    .set_uniform_blocks(
      0,
      @gfx.ShaderUniformBlock::new()
      .set_stage(Vertex)
      .set_size(176U)
      .set_glsl_uniforms(
        0,
        @gfx.GlslShaderUniform::new()
        .set_type(Float4)
        .set_array_count(11)
        .set_glsl_name("u"),
      ),
    )
  let layout = @gfx.VertexLayoutState::new()
    .set_buffers(0, @gfx.VertexBufferLayoutState::new().set_stride(32))
    .set_buffers(
      1,
      @gfx.VertexBufferLayoutState::new()
      .set_stride(64)
      .set_step_func(PerInstance)
      .set_step_rate(1),
    )
  for i in 0..<6 {
    ignore(
      desc.set_attrs(
        i,
        @gfx.ShaderVertexAttr::new()
        .set_base_type(Float)
        .set_hlsl_sem_name("TEXCOORD")
        .set_hlsl_sem_index(i.to_byte()),
      ),
    )
    ignore(
      layout.set_attrs(
        i,
        @gfx.VertexAttrState::new()
        .set_format(Float4)
        .set_buffer_index(if i < 2 { 0 } else { 1 })
        .set_offset((if i < 2 { i } else { i - 2 }) * 16),
      ),
    )
  }
  if pass is Scene {
    ignore(
      desc.set_samplers(
        0,
        @gfx.ShaderSampler::new()
        .set_stage(Fragment)
        .set_sampler_type(Filtering),
      ),
    )
    for i, name in ["shadowMap", "grit", "reflected", "otherGlass"] {
      ignore(
        desc
        .set_views(
          i,
          @gfx.ShaderView::new().set_texture(
            @gfx.ShaderTextureView::new()
            .set_stage(Fragment)
            .set_image_type(V2d)
            .set_sample_type(Float)
            .set_msl_texture_n(i.to_byte())
            .set_hlsl_register_t_n(i.to_byte()),
          ),
        )
        .set_texture_sampler_pairs(
          i,
          @gfx.ShaderTextureSamplerPair::new()
          .set_stage(Fragment)
          .set_view_slot(i.to_byte())
          .set_glsl_name(name),
        ),
      )
    }
  }
  let shader = @gfx.make_shader(desc)
  guard @gfx.query_shader_state(shader) == Valid else {
    abort("Geometry shader compilation failed")
  }
  let pipe = @gfx.make_pipeline(
    @gfx.PipelineDesc::new()
    .set_shader(shader)
    .set_sample_count(if pass is Scene { SceneSamples } else { 1 })
    .set_layout(layout)
    .set_colors(0, @gfx.ColorTargetState::new().set_pixel_format(Rgba16f))
    .set_depth(
      @gfx.DepthState::new()
      .set_pixel_format(Depth)
      .set_compare(LessEqual)
      .set_write_enabled(true),
    ),
  )
  guard @gfx.query_pipeline_state(pipe) == Valid else {
    abort("Geometry pipeline failed")
  }
  pipe
}

///|
/// Tileable grain. RG encode height derivatives, B oxide coverage, A roughness.
fn grain_texture() -> @gfx.View {
  let mut seed = 1327U
  let noise = FixedArray::makei(65536, _ => {
    seed = seed * 1664525U + 1013904223U
    (seed >> 24).reinterpret_as_int()
  })
  fn at(x : Int32, y : Int32) -> Int32 {
    noise[(x & 255) + ((y & 255) << 8)]
  }
  fn layer(x : Int32, y : Int32, s : Int32) -> Int32 {
    let a = x / s
    let b = y / s
    let u = x % s
    let v = y % s
    let hi = at(a, b) * (s - u) + at((a + 1) % (256 / s), b) * u
    let lo = at(a, (b + 1) % (256 / s)) * (s - u) +
      at((a + 1) % (256 / s), (b + 1) % (256 / s)) * u
    (hi * (s - v) + lo * v) / (s * s)
  }
  let pixels = FixedArray::makei(65536, i => {
    let x = i & 255
    let y = i >> 8
    let dx = 128 + (at(x + 1, y) - at(x - 1, y)) / 2
    let dy = 128 + (at(x, y + 1) - at(x, y - 1)) / 2
    let ox = (
        layer(x, y, 32) * 3 + layer(x, y, 8) * 2 + layer(x, y, 4) + noise[i] * 2
      ) /
      8
    let rough = (layer(x, y, 16) + at(x / 6, y) + noise[i]) / 3
    (dx | (dy << 8) | (ox << 16) | (rough << 24)).reinterpret_as_uint()
  })
  let image = @gfx.make_image(
    @gfx.ImageDesc::new()
    .set_width(256)
    .set_height(256)
    .set_pixel_format(Rgba8)
    .set_data(@gfx.Range::from_uints(pixels)),
  )
  @gfx.make_view(
    @gfx.ViewDesc::new().set_texture(
      @gfx.TextureViewDesc::new().set_image(image),
    ),
  )
}

///|
fn reflection_target(w : Int32, h : Int32) -> Target {
  target((w / 2).max(1), (h / 2).max(1), Rgba16f)
}

///|
fn Renderer::new(w : Int32, h : Int32) -> Renderer {
  let shadow = target(2048, 2048, Rgba16f)
  let reflections = Array::makei(2, _ => reflection_target(w, h))
  let hdr = target(w, h, Rgba16f, samples=SceneSamples)
  let models = Array::makei(ModelCount, i => {
    let data = model_vertices(i)
    let buffer = @gfx.make_buffer(
      @gfx.BufferDesc::new().set_data(
        @gfx.Range::from_floats(FixedArray::from_array(data[:])),
      ),
    )
    (buffer, data.length() / 8)
  })
  let stream = @gfx.make_buffer(
    @gfx.BufferDesc::new()
    .set_size(4194304UL)
    .set_usage(
      @gfx.BufferUsage::new().set_vertex_buffer(true).set_write_transient(true),
    ),
  )
  let sampler = @gfx.make_sampler(
    @gfx.SamplerDesc::new()
    .set_min_filter(Linear)
    .set_mag_filter(Linear)
    .set_wrap_u(Repeat)
    .set_wrap_v(Repeat),
  )
  let lit = @gfx.Bindings::new()
    .set_views(0, shadow.texture)
    .set_views(1, grain_texture())
    .set_views(2, reflections[0].texture)
    .set_views(3, reflections[1].texture)
    .set_samplers(0, sampler)
  let clamp = @gfx.make_sampler(
    @gfx.SamplerDesc::new()
    .set_min_filter(Linear)
    .set_mag_filter(Linear)
    .set_wrap_u(ClampToEdge)
    .set_wrap_v(ClampToEdge),
  )
  let a = target(320, 180, Rgba16f, depth=false)
  let b = target(320, 180, Rgba16f, depth=false)
  let bloom = [(Extract, hdr, a), (Horizontal, a, b), (Vertical, b, a)].map(fn(
    pass,
  ) {
    let (effect, input, out) = pass
    let pipe = @gfx.make_pipeline(
      @gfx.PipelineDesc::new()
      .set_shader(@gfx.make_shader(screen_shader(effect)))
      .set_sample_count(1)
      .set_colors(0, @gfx.ColorTargetState::new().set_pixel_format(Rgba16f))
      .set_depth(@gfx.DepthState::new().set_pixel_format(None)),
    )
    guard @gfx.query_pipeline_state(pipe) == Valid else {
      abort("Bloom pipeline failed")
    }
    (
      out.attachments,
      pipe,
      @gfx.Bindings::new().set_views(0, input.texture).set_samplers(0, clamp),
    )
  })
  let post = @gfx.Bindings::new()
    .set_views(0, hdr.texture)
    .set_views(1, a.texture)
    .set_samplers(0, clamp)
  let finish = @gfx.make_pipeline(
    @gfx.PipelineDesc::new().set_shader(
      @gfx.make_shader(screen_shader(Compose)),
    ),
  )
  guard @gfx.query_pipeline_state(finish) == Valid else {
    abort("Tone mapping pipeline failed")
  }
  {
    models,
    stream,
    shadow,
    reflections,
    hdr,
    depth_pipe: geometry_pipe(Shadow),
    reflection_pipe: geometry_pipe(Reflection),
    lit_pipe: geometry_pipe(Scene),
    finish,
    lit,
    post,
    bloom,
  }
}

///|
fn Renderer::resize(r : Renderer, w : Int32, h : Int32) -> Unit {
  if @gfx.query_image_width(r.hdr.image) == w &&
    @gfx.query_image_height(r.hdr.image) == h {
    return
  }
  r.hdr.destroy()
  r.hdr = target(w, h, Rgba16f, samples=SceneSamples)
  ignore(r.post.set_views(0, r.hdr.texture))
  ignore(r.bloom[0].2.set_views(0, r.hdr.texture))
  for i, old in r.reflections {
    old.destroy()
    r.reflections[i] = reflection_target(w, h)
    ignore(r.lit.set_views(i + 2, r.reflections[i].texture))
  }
}

///|
fn scene_parameters(
  m : Mesh,
  g : Game,
  water : Double,
  plane~ : (V, V) = (zero, zero),
) -> @gfx.Range {
  let params : Array[Float] = []
  pack4(params, m.eye, g.clock)
  pack4(params, m.right.mul(m.zoom * 0.5625), g.p.y + 4.75)
  pack4(params, m.up.mul(m.zoom), water)
  pack4(params, m.forward, 0)
  let sun = v(-0.52, 0.81, 0.33).unit()
  let x = sun.flat().right().unit()
  let y = sun.cross(x)
  let focus = m.focus.up(-3)
  let center = v(
    (focus.x * 8).round() / 8,
    (focus.y * 8).round() / 8,
    (focus.z * 8).round() / 8,
  )
  pack4(params, center, if halls[g.room].roof > 0 { 10 } else { 44 })
  let depth = if halls[g.room].region >= 5 || (g.room == 38 && g.p.y < 16) {
    ((16.0 - g.p.y) / 32).clamp(min=0, max=1)
  } else {
    0.0
  }
  pack4(
    params,
    x,
    if (g.mode is (Ending | Complete) || (g.mode == Pause && g.prior == Ending)) &&
      g.sequence >= 9 {
      if g.sequence < 15 {
        0.37
      } else if g.sequence < 20 {
        0.08
      } else {
        0.62
      }
    } else if g.tow is Some(_) ||
      g.spool is Some(_) ||
      g.run is Some(_) ||
      g.link is Some(_) {
      0.54
    } else {
      g.night + depth
    },
  )
  pack4(params, y, 0)
  let follow = g.mode is (Play | Pause | MapView | Death) &&
    !g.ads &&
    g.signal == 0 &&
    g.table is None &&
    g.optics is None &&
    g.spool is None &&
    g.run is None &&
    g.link is None &&
    g.tow is None &&
    g.music_roll is None &&
    g.deck is None
  let cut = if follow { m.focus.sub(m.eye).len() - 4.2 } else { 0.0 }
  pack4(params, sun, cut)
  pack4(
    params,
    halls[g.room].p.add(v(4, 5, 1)),
    if halls[g.room].region == 6 &&
      g.link is None &&
      g.tow is None &&
      (g.mode != Ending || g.sequence < 9) {
      -halls[g.room].radius
    } else if halls[g.room].hive {
      118
    } else {
      42
    },
  )
  pack4(
    params,
    g.p.add(dir(g.hull_yaw).mul(4)).up(2.4),
    if g.mode == Death {
      0
    } else {
      25 + g.recoil * 400
    },
  )
  let (p, n) = plane
  pack4(params, n, n.dot(p))
  @gfx.Range::from_floats(FixedArray::from_array(params[:]))
}

///|
fn Renderer::render(r : Renderer, m : Mesh, g : Game) -> Unit {
  let instances : Array[Float] = []
  for batch in m.instances {
    instances.append(batch)
  }
  let data = @gfx.Range::from_floats(FixedArray::from_array(instances[:]))
  @gfx.write_buffer_transient(
    @gfx.WriteBufferDesc::new()
    .set_src(@gfx.WriteBufferSource::new().set_data(data))
    .set_dst(@gfx.BufferLocation::new().set_buffer(r.stream))
    .set_size(data.size()),
  )
  let mut pool : Double? = None
  let mut nearest = 74.0
  for e in roads {
    if e.bed == Water && e.point(0.5).near(m.focus, nearest) {
      nearest = e.point(0.5).sub(m.focus).len()
      pool = Some(e.start.y)
    }
  }
  // The two optical faces share the water pass. No pool is visible
  // on a calibration floor.
  let planes = m.mirrors.copy()
  let water = if !planes.is_empty() { -1024.0 } else { pool.unwrap_or(-1024.0) }
  if planes.is_empty() && pool is Some(y) {
    planes.push((v(0, y, 0), vertical))
  }
  let view = scene_parameters(m, g, water)
  for stage in 0..<(planes.length() + 2) {
    let pass = if stage == 0 {
      Shadow
    } else if stage > planes.length() {
      Scene
    } else {
      Reflection
    }
    let uniforms = if pass is Reflection {
      scene_parameters(m, g, water, plane=planes[stage - 1])
    } else {
      view
    }
    let color = if pass is Shadow {
      @gfx.Color::new().set_r(1)
    } else if pass is Reflection && !m.mirrors.is_empty() {
      @gfx.Color::new().set_r(0.075).set_g(0.059).set_b(0.17).set_a(1)
    } else {
      @gfx.Color::new().set_r(0.46).set_g(0.59).set_b(0.68).set_a(250)
    }
    let action = @gfx.PassAction::new().set_colors(
      0,
      @gfx.ColorAttachmentAction::new()
      .set_store_action(if pass is Scene { Dontcare } else { Store })
      .set_clear_value(color),
    )
    let (target, pipe) = match pass {
      Shadow => (r.shadow, r.depth_pipe)
      Reflection => (r.reflections[stage - 1], r.reflection_pipe)
      Scene => (r.hdr, r.lit_pipe)
    }
    @gfx.begin_pass(
      @gfx.Pass::new().set_action(action).set_attachments(target.attachments),
    )
    @gfx.apply_pipeline(pipe)
    @gfx.apply_uniforms(0, uniforms)
    let bindings = if pass is Scene { r.lit } else { @gfx.Bindings::new() }
    let mut offset = 0
    for j, batch in m.instances {
      if batch.is_empty() {
        continue
      }
      let (buffer, count) = r.models[j]
      @gfx.apply_bindings(
        bindings
        .set_vertex_buffers(0, buffer)
        .set_vertex_buffers(1, r.stream)
        .set_vertex_buffer_offsets(1, offset),
      )
      @gfx.draw(0, count, batch.length() / 16)
      offset += batch.length() * 4
    }
    @gfx.end_pass()
  }
  for pass in r.bloom {
    let (attachments, pipe, bindings) = pass
    @gfx.begin_pass(@gfx.Pass::new().set_attachments(attachments))
    @gfx.apply_pipeline(pipe)
    @gfx.apply_bindings(bindings)
    @gfx.draw(0, 3, 1)
    @gfx.end_pass()
  }
}
