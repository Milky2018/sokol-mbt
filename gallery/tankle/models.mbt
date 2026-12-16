///|
/// The static vertex stream stores unit coordinates and normals. The fourth
/// coordinate tells the vertex shader how to offset a bevel or a ring edge.
fn pack4(data : Array[Float], p : V, w : Double) -> Unit {
  data.push(Float::from_double(p.x))
  data.push(Float::from_double(p.y))
  data.push(Float::from_double(p.z))
  data.push(Float::from_double(w))
}

///|
let north : V = v(0, 0, 1)

///|
let east : V = v(1, 0, 0)

///|
let vertical : V = v(0, 1, 0)

///|
fn V::cross(a : V, b : V) -> V {
  v(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}

///|
const PanelMesh = 0

///|
const BoxMesh = 1

///|
const CasingMesh = 2

///|
const PipeMesh = 3

///|
const BandMesh = 4

///|
const ShellMesh = 5

///|
const ImpellerMesh = 6

///|
const LeafMesh = 7

///|
const DishPanel = 8

///|
const DistantPipeMesh = 9

///|
const ModelCount = 10

///|
fn model_vertices(model : Int32) -> Array[Float] {
  if model == ImpellerMesh {
    return unpack_glb(impeller_glb)
  }
  let data : Array[Float] = []
  fn vertex(p : V, n : V, mode : Double) -> Unit {
    pack4(data, p, mode)
    // Ramps and their lane markings are always part of the traversable floor.
    pack4(data, n, if model == PanelMesh { -1 } else { 0 })
  }
  fn face(n : V, x : V, y : V) -> Unit {
    let center = if model == PanelMesh { zero } else { n }
    for
      d in [
        x.add(y),
        x.sub(y),
        y.add(x).mul(-1),
        x.add(y),
        y.add(x).mul(-1),
        y.sub(x),
      ] {
      vertex(center.add(d), n, if model == CasingMesh { 1 } else { 0 })
    }
  }
  match model {
    DishPanel =>
      // Each of the 24 sectors meets the next at the same parabolic profile.
      for i in 0..<12 {
        for
          (k, side) in [
            (0, -1.0),
            (1, -1.0),
            (1, 1.0),
            (0, -1.0),
            (1, 1.0),
            (0, 1.0),
          ] {
          let radius = (i + k).to_double() * 8 / 12
          let radial = dir(side * Pi / 24)
          vertex(
            radial.mul(radius).up(0.042 * radius * radius),
            vertical.sub(radial.mul(0.084 * radius)).unit(),
            0,
          )
        }
      }
    LeafMesh =>
      // Two cupped blades share a raised vein and droop towards the tip.
      for k in 0..<8 {
        for side in [-1.0, 1.0] {
          for (row, edge) in [(0, 0), (1, 0), (1, 1), (0, 0), (1, 1), (0, 1)] {
            let t = (k + row).to_double() / 8
            let x = side * edge.to_double() * @math.sin(Pi * t)
            let y = t * (1.35 - t) - x.abs() * 0.057
            vertex(v(x, y, t), v(side * 0.32, 1, 2 * t - 1.35).unit(), -2)
          }
        }
      }
    ShellMesh =>
      // Project a subdivided cube onto spherical corner patches.
      for i, a in [east, vertical, north] {
        let b = if i == 0 { vertical } else if i == 1 { north } else { east }
        let c = a.cross(b)
        for sign in [-1.0, 1.0] {
          for x in -4..<=4 {
            for y in -4..<=4 {
              for (u, v0) in [(0, 0), (1, 0), (1, 1), (0, 0), (1, 1), (0, 1)] {
                let s = x + u
                let t = y + v0
                let sx : Double = if s > 0 { 1 } else { -1 }
                let sy : Double = if t > 0 { 1 } else { -1 }
                let corner = a.mul(sign).add(b.mul(sx)).add(c.mul(sy))
                let n = a
                  .mul(sign)
                  .add(b.mul((s.to_double() - (sx + 1) / 2) / 4))
                  .add(c.mul((t.to_double() - (sy + 1) / 2) / 4))
                vertex(corner, n.unit(), 2)
              }
            }
          }
        }
      }
    PanelMesh => face(vertical, east, north)
    BoxMesh | CasingMesh =>
      for i, a in [east, vertical, north] {
        let b = if i == 0 { vertical } else if i == 1 { north } else { east }
        let c = a.cross(b)
        face(a, b, c)
        face(a.mul(-1), b, c)
        if model == CasingMesh {
          for sign in [-1.0, 1.0] {
            for side in [-1.0, 1.0] {
              let u = a.mul(sign)
              let w = b.mul(side)
              let p = u.add(w)
              // A pair of axis normals defines the endpoints of each chamfer.
              for
                (t, edge) in [
                  (1.0, u),
                  (1.0, w),
                  (-1.0, w),
                  (1.0, u),
                  (-1.0, w),
                  (-1.0, u),
                ] {
                pack4(data, p.add(c.mul(t)), 1)
                pack4(data, edge, 0.5)
              }
              if i == 0 {
                for z in [-1.0, 1.0] {
                  let corner = p.add(c.mul(z))
                  for normal in [u, w, c.mul(z)] {
                    pack4(data, corner, 1)
                    pack4(data, normal, 1)
                  }
                }
              }
            }
          }
        }
      }
    _ => {
      let count = match model {
        PipeMesh => 24
        DistantPipeMesh => 12
        _ => 64
      }
      let mut a = north
      for j in 1..<=count {
        let b = dir(j.to_double() * 2 * Pi / count.to_double())
        for
          (p, t) in [
            (a, 1.0),
            (a, -1.0),
            (b, -1.0),
            (a, 1.0),
            (b, -1.0),
            (b, 1.0),
          ] {
          if model != BandMesh {
            vertex(p.up(t), p, 0)
          } else {
            vertex(p, vertical, if t < 0 { -1 } else { 0 })
          }
        }
        if model != BandMesh {
          for s in [-1.0, 1.0] {
            let n = vertical.mul(s)
            vertex(a.up(s), n, 0)
            vertex(b.up(s), n, 0)
            vertex(n, n, 0)
          }
        }
        a = b
      }
    }
  }
  data
}

///|
priv struct Pose {
  pivot : V
  x : V
  y : V
  z : V
}

///|
fn Pose::rotate(t : Pose, d : V) -> V {
  t.x.mul(d.x).add(t.y.mul(d.y)).add(t.z.mul(d.z))
}

///|
fn Pose::point(t : Pose, p : V) -> V {
  t.pivot.add(t.rotate(p.sub(t.pivot)))
}

///|
priv enum Finish {
  Paint
  Sky
  Glass(Int32)
}

///|
fn Mesh::instance(
  m : Mesh,
  model : Int32,
  p : V,
  x : V,
  y : V,
  z : V,
  col : Int32,
  finish~ : Finish = Paint,
) -> Unit {
  let model = if model == PipeMesh && !p.near(m.eye, 55) && x.dot(x) < 1 {
    DistantPipeMesh
  } else {
    model
  }
  let a = m.instances[model]
  let glow : Double = if finish is Glass(i) {
    -3.0 - i.to_double()
  } else if finish is Sky {
    -2
  } else if model == LeafMesh {
    -0.25
  } else {
    match col {
      0xf6ab56 => 1.25
      0x268581 | 0x22787c | 0x435d61 => -1
      0xffe0a1 | 0xffdf9b | 0xffefc9 | 0xfff3cf | 0xfff3a1 => 4.8
      0x60dfff
      | 0xffb645
      | Mint
      | Red
      | Ready
      | Blue
      | 0xff84cb
      | 0xff6e99
      | 0xff833c
      | 0xfd9f57 => 2.0
      _ => 0
    }
  }
  // Two 8-bit channels fit exactly in a float, leaving a lane for coverage.
  let rg = ((col >> 8) & 65535).to_double()
  let blue = (col & 255).to_double() / 255
  if m.pose is Some(t) {
    pack4(a, t.point(p), glow)
    pack4(a, t.rotate(x), rg)
    pack4(a, t.rotate(y), m.coverage)
    pack4(a, t.rotate(z), blue)
  } else {
    pack4(a, p, glow)
    pack4(a, x, rg)
    pack4(a, y, m.coverage)
    pack4(a, z, blue)
  }
}

///|
fn Mesh::quad(m : Mesh, a : V, b : V, c : V, d : V, col : Int32) -> Unit {
  let x = b.sub(a).mul(0.5)
  let z = d.sub(a).mul(0.5)
  m.instance(PanelMesh, a.add(c).mul(0.5), x, z.cross(x).unit(), z, col)
}

///|
fn Mesh::box(
  m : Mesh,
  p : V,
  w : Double,
  h : Double,
  l : Double,
  col : Int32,
  f~ : V = north,
) -> Unit {
  let model = if w.min(h).min(l) > 0.075 && p.near(m.eye, 39) {
    CasingMesh
  } else {
    BoxMesh
  }
  m.instance(model, p, f.right().mul(w), vertical.mul(h), f.mul(l), col)
}

///|
fn Mesh::tube(m : Mesh, p : V, r : Double, h : Double, col : Int32) -> Unit {
  m.instance(PipeMesh, p, east.mul(r), vertical.mul(h), north.mul(r), col)
}

///|
fn Mesh::line(m : Mesh, a : V, b : V, w : Double, col : Int32) -> Unit {
  let d = b.sub(a)
  if d.dot(d) < 0.000001 {
    return
  }
  let axis = d.unit()
  let x = (if axis.y.abs() > 0.95 {
    axis.cross(north)
  } else {
    axis.cross(vertical)
  }).unit()
  m.instance(
    PipeMesh,
    a.add(b).mul(0.5),
    x.mul(w),
    d.mul(0.5),
    x.cross(axis).mul(w),
    col,
  )
}

///|
fn Mesh::ring(m : Mesh, p : V, r : Double, w : Double, col : Int32) -> Unit {
  m.instance(
    BandMesh,
    p,
    east.mul(r + w),
    vertical.mul(w),
    north.mul(r + w),
    col,
  )
}
