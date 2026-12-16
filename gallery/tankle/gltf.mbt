///|
/// The packaged GLB contains one untransformed, indexed triangle primitive.
/// The material and model transform are supplied per instance at draw time.
#derive(FromJson)
priv struct Accessor {
  bufferView : Int32
  byteOffset : Int32?
  count : Int32
  componentType : Int32
}

///|
#derive(FromJson)
priv struct BufferView {
  byteOffset : Int32?
  byteStride : Int32?
  byteLength : Int32
}

///|
#derive(FromJson)
priv struct Primitive {
  attributes : Map[String, Int32]
  indices : Int32
  mode : Int32?
}

///|
#derive(FromJson)
priv struct ModelNode {
  primitives : Array[Primitive]
}

///|
#derive(FromJson)
priv struct Glb {
  meshes : Array[ModelNode]
  accessors : Array[Accessor]
  bufferViews : Array[BufferView]
}

///|
fn unpack_glb(bytes : Bytes) -> Array[Float] {
  guard bytes
    is [
      u32le(0x46546c67),
      u32le(2),
      u32le(total),
      u32le(json_size),
      u32le(0x4e4f534a),
      ..,
    ] &&
    total.reinterpret_as_int() == bytes.length() else {
    abort("Expected glTF 2.0 binary")
  }
  let end = 20 + json_size.reinterpret_as_int()
  let doc : Glb = try! @json.from_json(@json.parse(@utf8.decode(bytes[20:end])))
  guard bytes[end:] is [u32le(size), u32le(0x004e4942), ..] &&
    end + 8 + size.reinterpret_as_int() == bytes.length() else {
    abort("Missing GLB binary chunk")
  }
  guard doc.meshes is [{ primitives: [prim], }] && prim.mode.unwrap_or(4) == 4 else {
    abort("Expected one triangle mesh")
  }
  fn field(id : Int32, width : Int32) -> (Int32, Int32) {
    let a = doc.accessors[id]
    let view = doc.bufferViews[a.bufferView]
    let stride = view.byteStride.unwrap_or(width)
    let offset = a.byteOffset.unwrap_or(0)
    guard a.count > 0 &&
      stride >= width &&
      offset + (a.count - 1) * stride + width <= view.byteLength else {
      abort("GLB accessor exceeds buffer view")
    }
    (end + 8 + view.byteOffset.unwrap_or(0) + offset, stride)
  }
  let ids = doc.accessors[prim.indices]
  guard ids.componentType is (5123 | 5125) && ids.count % 3 == 0 else {
    abort("Expected 16 or 32-bit indices")
  }
  let (first, step) = field(
    prim.indices,
    if ids.componentType == 5123 {
      2
    } else {
      4
    },
  )
  let verts : Array[Float] = Array(capacity=ids.count * 8)
  let count = doc.accessors[prim.attributes["POSITION"]].count
  let vectors = ["POSITION", "NORMAL"].map(fn(key) {
    let index = prim.attributes[key]
    guard doc.accessors[index].componentType == 5126 &&
      doc.accessors[index].count == count else {
      abort("Expected matching float attributes")
    }
    field(index, 12)
  })
  for i in 0..<ids.count {
    let p = first + i * step
    let index = if ids.componentType == 5123 {
      guard! bytes[p:] is [u16le(n), ..]
      n.reinterpret_as_int()
    } else {
      guard! bytes[p:] is [u32le(n), ..]
      n.reinterpret_as_int()
    }
    guard index >= 0 && index < count else {
      abort("GLB vertex index out of range")
    }
    for pair in vectors {
      let start = pair.0 + index * pair.1
      guard! bytes[start:] is [u32le(x), u32le(y), u32le(z), ..]
      verts.push(@float.Float::reinterpret_from_uint(x))
      verts.push(@float.Float::reinterpret_from_uint(y))
      verts.push(@float.Float::reinterpret_from_uint(z))
      verts.push(0.0F)
    }
  }
  verts
}
