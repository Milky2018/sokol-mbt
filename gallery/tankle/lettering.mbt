///|
/// Single-line engraved capitals on a six-by-eight drafting grid. Pairs
/// encode the control points of each stroke. A space lifts the pen.
fn engraving(c : Char) -> String {
  match c {
    'A' => "080220406268 0565"
    'B' => "08005061635404 5465675808"
    'C' => "601001071868"
    'D' => "08004062664808"
    'E' => "60000868 0454"
    'F' => "600008 0454"
    'G' => "6010010718686434"
    'H' => "0008 6068 0464"
    'I' => "1050 3038 1858"
    'J' => "6066482806"
    'K' => "0008 6005 2468"
    'L' => "000868"
    'M' => "0800346068"
    'N' => "08006860"
    'O' => "105061675818070110"
    'P' => "08005061635404"
    'Q' => "105061675818070110 4568"
    'R' => "08005061635404 3468"
    'S' => "60100103145465675808"
    'T' => "0060 3038"
    'U' => "000718586760"
    'V' => "000128486160"
    'W' => "000824486860"
    'X' => "0068 0860"
    'Y' => "003460 3438"
    'Z' => "00600868"
    '0' => "105061675818070110 0761"
    '1' => "123038 1858"
    '2' => "011050616354050868"
    '3' => "0061335465675808 1534"
    '4' => "500565 6068"
    '5' => "6000045465675808"
    '6' => "60200207185867655404"
    '7' => "006018"
    '8' => "105061635414030110 1405071858676554"
    '9' => "6454140301105061675808"
    '-' => "0464"
    '+' => "0464 3137"
    '.' => "3738"
    '%' => "0860 00200200 46666846"
    _ => ""
  }
}

///|
fn Mesh::engrave(
  m : Mesh,
  x : Double,
  y : Double,
  label : String,
  height : Double,
  col : Int32,
  spacing~ : Double = 1.16,
  weight~ : Double = 0.066,
  shear~ : Double = 0,
) -> Unit {
  let w = weight * height
  for i, c in label.to_upper() {
    let shape = engraving(c)
    let mut k = 0
    let mut prev : V? = None
    while k < shape.length() {
      if shape[k] == 32 {
        k += 1
        prev = None
        continue
      }
      let u = (shape[k].to_int() - 48).to_double() * height / 8
      let v0 = (shape[k + 1].to_int() - 48).to_double() * height / 8
      let p = v(
        x + i.to_double() * height * spacing + u + shear * (height - v0),
        y + v0,
        0,
      )
      if prev is Some(q) {
        m.stroke(q, p, w, col)
      }
      m.panel(p.x - w, p.y - w, w * 2, w * 2, col)
      prev = Some(p)
      k += 2
    }
  }
}

///|
fn Mesh::wordmark(m : Mesh) -> Unit {
  m.engrave(
    84,
    209,
    "Tankle",
    49,
    White,
    spacing=1.112,
    weight=0.119,
    shear=0.101,
  )
  m.engrave(
    421,
    238,
    "Adventure",
    20,
    White,
    spacing=1.08,
    weight=0.082,
    shear=0.101,
  )
  m.engrave(253, 292, "Astra", 15, Brass, spacing=2.21, weight=0.067)
  for s in [-1.0, 1.0] {
    let x = 325.0 + s * 101
    m.panel(if s < 0 { x - 142 } else { x }, 299, 142, 1, Brass)
    for j in 0..<3 {
      let a = x + s * (j.to_double() * 6 + 2)
      m.stroke(v(a, 304, 0), v(a + 3, 295, 0), 1, Brass)
    }
  }
}
