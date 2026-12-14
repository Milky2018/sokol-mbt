///|
/// Draw a full-screen triangle. UV (0,0) is the top left of the uploaded image.
fn screen_shader() -> @gfx.ShaderDesc {
  let (vs, fs, entry) = match @gfx.query_backend() {
    MetalMacos | MetalIos | MetalSimulator =>
      (
        (
          #|#include <metal_stdlib>
          #|using namespace metal;
          #|struct Out { float4 pos [[position]]; float2 uv; };
          #|vertex Out vs_main(uint id [[vertex_id]]) {
          #|  float2 uv = float2((id << 1) & 2, id & 2);
          #|  return {float4(uv * float2(2,-2) + float2(-1,1),0,1), uv};
          #|}
          #|fragment float4 fs_main(Out v [[stage_in]], texture2d<float> tex [[texture(0)]], sampler s [[sampler(0)]]) {
          #|  return tex.sample(s, v.uv);
          #|}
        ),
        "",
        "vs_main",
      )
    D3d11 =>
      (
        (
          #|struct Out { float4 pos : SV_Position; float2 uv : TEXCOORD0; };
          #|Out main(uint id : SV_VertexID) {
          #|  Out o;
          #|  o.uv = float2((id << 1) & 2, id & 2);
          #|  o.pos = float4(o.uv * float2(2,-2) + float2(-1,1),0,1);
          #|  return o;
          #|}
        ),
        (
          #|Texture2D tex : register(t0);
          #|SamplerState s : register(s0);
          #|float4 main(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target0 {
          #|  return tex.Sample(s,uv);
          #|}
        ),
        "main",
      )
    _ =>
      (
        (
          #|#version 410
          #|out vec2 uv;
          #|void main() {
          #|  uv = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
          #|  gl_Position = vec4(uv * vec2(2,-2) + vec2(-1,1),0,1);
          #|}
        ),
        (
          #|#version 410
          #|uniform sampler2D tex;
          #|in vec2 uv;
          #|out vec4 color;
          #|void main() { color = texture(tex,uv); }
        ),
        "main",
      )
  }
  @gfx.ShaderDesc::new()
  .set_vertex_func(@gfx.ShaderFunction::new().set_source(vs).set_entry(entry))
  .set_fragment_func(
    @gfx.ShaderFunction::new()
    .set_source(if fs == "" { vs } else { fs })
    .set_entry(if fs == "" { "fs_main" } else { "main" }),
  )
  .set_views(
    0,
    @gfx.ShaderView::new().set_texture(
      @gfx.ShaderTextureView::new()
      .set_stage(Fragment)
      .set_image_type(V2d)
      .set_sample_type(Float),
    ),
  )
  .set_samplers(
    0,
    @gfx.ShaderSampler::new().set_stage(Fragment).set_sampler_type(Filtering),
  )
  .set_texture_sampler_pairs(
    0,
    @gfx.ShaderTextureSamplerPair::new()
    .set_stage(Fragment)
    .set_glsl_name("tex"),
  )
}

///|
priv struct Display {
  image : @gfx.Image
  pipeline : @gfx.Pipeline
  bindings : @gfx.Bindings
}

///|
fn Display::new() -> Display {
  @gfx.setup(
    @gfx.Desc::new()
    .set_environment(@glue.environment())
    .set_logger(@gfx.Logger::default()),
  )
  let image = @gfx.make_image(
    @gfx.ImageDesc::new()
    .set_width(Width)
    .set_height(Height)
    .set_pixel_format(Rgba8)
    .set_usage(@gfx.ImageUsage::new().set_write_transient(true)),
  )
  let view = @gfx.make_view(
    @gfx.ViewDesc::new().set_texture(
      @gfx.TextureViewDesc::new().set_image(image),
    ),
  )
  let sampler = @gfx.make_sampler(
    @gfx.SamplerDesc::new().set_mag_filter(Nearest).set_min_filter(Nearest),
  )
  let pipeline = @gfx.make_pipeline(
    @gfx.PipelineDesc::new().set_shader(@gfx.make_shader(screen_shader())),
  )
  guard @gfx.query_pipeline_state(pipeline) == Valid else {
    abort("Sand Lab pipeline creation failed")
  }
  let bindings = @gfx.Bindings::new()
    .set_views(0, view)
    .set_samplers(0, sampler)
  { image, pipeline, bindings, }
}

///|
fn Display::present(self : Display, pixels : FixedArray[UInt32]) -> Unit {
  @gfx.write_image_transient(
    @gfx.WriteImageDesc::new()
    .set_src(
      @gfx.WriteImageSource::new().set_data(@gfx.Range::from_uints(pixels)),
    )
    .set_dst(@gfx.ImageLocation::new().set_image(self.image)),
  )
  let clear = @gfx.ColorAttachmentAction::new().set_clear_value(
    @gfx.Color::new().set_a(1.0F),
  )
  @gfx.begin_pass(
    @gfx.Pass::new()
    .set_action(@gfx.PassAction::new().set_colors(0, clear))
    .set_swapchain(@glue.swapchain()),
  )
  let (x, y, w, h) = viewport(@app.width(), @app.height())
  @gfx.apply_viewport(x, y, w, h, true)
  @gfx.apply_pipeline(self.pipeline)
  @gfx.apply_bindings(self.bindings)
  @gfx.draw(0, 3, 1)
  @gfx.end_pass()
  @gfx.commit()
}
