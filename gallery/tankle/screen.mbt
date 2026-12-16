///|
#derive(Eq)
priv enum FilterPass {
  Extract
  Horizontal
  Vertical
  Compose
}

///|
fn screen_shader(effect : FilterPass) -> @gfx.ShaderDesc {
  let shade = match effect {
    Extract => extract
    Horizontal => "float2 stepUV=float2(1.0/320.0,0);\n" + gauss
    Vertical => "float2 stepUV=float2(0,1.0/180.0);\n" + gauss
    Compose => tone_map
  }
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
          #|fragment float4 fs_main(Out v [[stage_in]], texture2d<float> tex [[texture(0)]], texture2d<float> bloom [[texture(1)]], sampler s [[sampler(0)]]) {
          #|  float2 uv=v.uv;
          #|  #define SAMPLE(tex,uv) tex.sample(s,uv)
        ) +
        "\n" +
        shade +
        "\n return result;}",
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
          #|Texture2D bloom : register(t1);
          #|SamplerState s : register(s0);
          #|float4 main(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target0 {
          #|  #define SAMPLE(tex,uv) tex.Sample(s,uv)
        ) +
        "\n" +
        shade +
        "\n return result;}",
        "main",
      )
    _ =>
      (
        (
          #|#version 410
          #|out vec2 uv;
          #|void main() {
          #|  uv = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
          #|  gl_Position = vec4(uv * vec2(2,2) + vec2(-1,-1),0,1);
          #|}
        ),
        (
          #|#version 410
          #|uniform sampler2D tex;
          #|uniform sampler2D bloom;
          #|in vec2 uv;
          #|out vec4 color;
          #|#define float4 vec4
          #|#define float3 vec3
          #|#define float2 vec2
          #|#define SAMPLE(tex,uv) texture(tex,uv)
          #|void main() {
        ) +
        "\n" +
        shade +
        "\n color=result;}",
        "main",
      )
  }
  let desc = @gfx.ShaderDesc::new()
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
  if effect == Compose {
    ignore(
      desc
      .set_views(
        1,
        @gfx.ShaderView::new().set_texture(
          @gfx.ShaderTextureView::new()
          .set_stage(Fragment)
          .set_image_type(V2d)
          .set_sample_type(Float)
          .set_msl_texture_n(1)
          .set_hlsl_register_t_n(1),
        ),
      )
      .set_texture_sampler_pairs(
        1,
        @gfx.ShaderTextureSamplerPair::new()
        .set_stage(Fragment)
        .set_view_slot(1)
        .set_glsl_name("bloom"),
      ),
    )
  }
  desc
}

///|
priv struct Target {
  image : @gfx.Image
  texture : @gfx.View
  attachments : @gfx.Attachments
}

///|
fn target(
  width : Int32,
  height : Int32,
  format : @gfx.PixelFormat,
  depth~ : Bool = true,
  samples~ : Int32 = 1,
) -> Target {
  let surface = @gfx.make_image(
    @gfx.ImageDesc::new()
    .set_width(width)
    .set_height(height)
    .set_sample_count(samples)
    .set_pixel_format(format)
    .set_usage(@gfx.ImageUsage::new().set_color_attachment(true)),
  )
  let color = @gfx.make_view(
    @gfx.ViewDesc::new().set_color_attachment(
      @gfx.ImageViewDesc::new().set_image(surface),
    ),
  )
  let attachments = @gfx.Attachments::new().set_colors(0, color)
  let image = if samples > 1 {
    let resolved = @gfx.make_image(
      @gfx.ImageDesc::new()
      .set_width(width)
      .set_height(height)
      .set_sample_count(1)
      .set_pixel_format(format)
      .set_usage(@gfx.ImageUsage::new().set_resolve_attachment(true)),
    )
    let view = @gfx.make_view(
      @gfx.ViewDesc::new().set_resolve_attachment(
        @gfx.ImageViewDesc::new().set_image(resolved),
      ),
    )
    ignore(attachments.set_resolves(0, view))
    resolved
  } else {
    surface
  }
  let texture = @gfx.make_view(
    @gfx.ViewDesc::new().set_texture(
      @gfx.TextureViewDesc::new().set_image(image),
    ),
  )
  if depth {
    let z = @gfx.make_image(
      @gfx.ImageDesc::new()
      .set_width(width)
      .set_height(height)
      .set_sample_count(samples)
      .set_pixel_format(Depth)
      .set_usage(@gfx.ImageUsage::new().set_depth_stencil_attachment(true)),
    )
    let view = @gfx.make_view(
      @gfx.ViewDesc::new().set_depth_stencil_attachment(
        @gfx.ImageViewDesc::new().set_image(z),
      ),
    )
    ignore(attachments.set_depth_stencil(view))
  }
  { image, texture, attachments, }
}

///|
fn Target::destroy(t : Target) -> Unit {
  @gfx.destroy_view(t.texture)
  for
    view in [
      t.attachments.colors(0),
      t.attachments.resolves(0),
      t.attachments.depth_stencil(),
    ] {
    if view.id() != 0U {
      let image = @gfx.query_view_image(view)
      @gfx.destroy_view(view)
      @gfx.destroy_image(image)
    }
  }
}

///|
#cfg(not(platform="windows"))
#borrow(path)
extern "c" fn save_frame(
  tex : @native.Handle,
  queue : @native.Handle,
  path : Bytes,
) -> Bool = "tankle_frame"

///|
#cfg(not(platform="windows"))
fn Target::capture(t : Target, path : String) -> Unit {
  guard @gfx.query_backend() == MetalMacos else {
    abort("Frame capture requires macOS Metal")
  }
  let info = @gfx.mtl_query_image_info(t.image)
  guard save_frame(
    info.tex(info.active_slot()),
    @gfx.mtl_command_queue(),
    @native.cstring(path),
  ) else {
    abort("Failed to capture " + path)
  }
}

///|
#cfg(platform="windows")
fn Target::capture(_t : Target, _path : String) -> Unit {
  abort("Frame capture requires macOS Metal")
}

///|
#cfg(not(platform="windows"))
extern "c" fn metal_device() -> @native.Handle = "tankle_device"

///|
#cfg(not(platform="windows"))
extern "c" fn finish_queue(queue : @native.Handle) -> Bool = "tankle_finish"

///|
#cfg(not(platform="windows"))
fn render_frames(dir : String) -> Unit {
  let device = metal_device()
  guard !device.is_null() && !@gfx.is_headless() else {
    abort("Frame capture requires macOS Metal")
  }
  let env = @gfx.Environment::new()
    .set_defaults(
      @gfx.EnvironmentDefaults::new()
      .set_color_format(Rgba8)
      .set_depth_format(Depth)
      .set_sample_count(SceneSamples),
    )
    .set_metal(@gfx.MetalEnvironment::new().set_device(device))
  let (width, height) = if @env.args().contains("--4k") {
    (3840, 2160)
  } else {
    (1280, 720)
  }
  let gpu = Graphics::new(env, width, height)
  let output = target(width, height, Rgba8, samples=SceneSamples)
  let game = Game::new({ record: Record::new(), settings: Settings::new(), })
  if @env.args().contains("--session") {
    play_session(dir, gpu, output, game, @env.args().contains("--clip"))
    @gfx.shutdown()
    return
  }
  fn frame(name : String) -> Unit {
    let m = game.camera()
    m.scene(game)
    m.hud(game)
    gpu.present(m, game, output~)
    output.capture(dir + "/" + name + ".png")
  }
  frame("title")
  game.start(true)
  frame("bay")
  game.input(87, true)
  for _ in 0..<145 {
    game.step(1.0 / 60)
  }
  frame("descent")
  for _ in 0..<86 {
    game.step(1.0 / 60)
  }
  frame("press")
  if @env.args().contains("--benchmark") {
    game.start(true)
    game.input(87, true)
    @time.setup()
    let start = @time.now()
    for _ in 0..<240 {
      game.step(1.0 / 60)
      let m = game.camera()
      m.scene(game)
      m.hud(game)
      gpu.present(m, game, output~)
    }
    guard finish_queue(@gfx.mtl_command_queue()) else {
      abort("Metal queue did not finish")
    }
    let elapsed = @time.ms(@time.since(start))
    println(
      "\{width}x\{height} offscreen, 240 frames in \{elapsed} ms, \{240000.0 / elapsed} FPS",
    )
  }
  @gfx.shutdown()
}

///|
#cfg(platform="windows")
fn render_frames(_dir : String) -> Unit {
  abort("Frame capture requires macOS Metal")
}

///|
let extract =
  #|float3 sum=float3(0,0,0);
  #|for(int i=-1;i<=1;i+=2) for(int j=-1;j<=1;j+=2) {
  #|  float3 s0=SAMPLE(tex,uv+float2(float(i)/1280.0,float(j)/720.0)).rgb;
  #|  sum+=max(s0-0.72,float3(0,0,0));
  #|}
  #|float4 result=float4(sum*0.25,1.0);

///|
let gauss =
  #|float3 c=SAMPLE(tex,uv).rgb*0.227027;
  #|for(int i=-1;i<=1;i+=2){
  #|  c+=0.316216*SAMPLE(tex,uv+stepUV*(1.384615*float(i))).rgb;
  #|  c+=0.070270*SAMPLE(tex,uv+stepUV*(3.230769*float(i))).rgb;
  #|}
  #|float4 result=float4(c,1.0);

///|
let tone_map =
  #|float4 center=SAMPLE(tex,uv);
  #|float3 c=center.rgb;
  #|float3 halo=SAMPLE(bloom,uv).rgb;
  #|// AO radius is in design units so it covers the same area at every DPI.
  #|float2 pixel=float2(1.0/1280.0,1.0/720.0);
  #|float ao=0.0;
  #|float2 d=float2(0.0,1.0);
  #|float radius=clamp(80.0/max(1.0,center.a),2.0,18.0);
  #|for(int j=0;j<12;j++) {
  #|  float t=(float(j)+0.5)/12.0;
  #|  float2 off=pixel*d;
  #|  float dz=center.a-SAMPLE(tex,uv+off*radius*t).a;
  #|  ao+=smoothstep(0.02,0.19,dz)*(1.0-smoothstep(0.26,1.25,dz));
  #|  d=float2(-0.73737*d.x-0.67549*d.y,0.67549*d.x-0.73737*d.y);
  #|}
  #|ao*=1.0-smoothstep(35.0,75.0,center.a);
  #|c=c*(1.0-ao*0.063)+halo*0.39;
  #|float2 p=uv*2.0-float2(1,1);
  #|c*=1.04-0.19*dot(p,p);
  #|c=(c*(2.51*c+0.03))/(c*(2.43*c+0.59)+0.14);
  #|c=clamp(c,0.0,1.0);
  #|float4 result=float4(sqrt(c),1.0);
