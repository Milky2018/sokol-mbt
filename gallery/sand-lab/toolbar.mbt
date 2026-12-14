///|
/// Five columns per glyph, least significant bit at the top.
fn glyph(c : Char) -> Bytes {
  match c {
    'A' => b"\x7e\x09\x09\x09\x7e"
    'B' => b"\x7f\x49\x49\x49\x36"
    'C' => b"\x3e\x41\x41\x41\x22"
    'D' => b"\x7f\x41\x41\x22\x1c"
    'E' => b"\x7f\x49\x49\x49\x41"
    'F' => b"\x7f\x09\x09\x09\x01"
    'H' => b"\x7f\x08\x08\x08\x7f"
    'I' => b"\x00\x41\x7f\x41\x00"
    'L' => b"\x7f\x40\x40\x40\x40"
    'M' => b"\x7f\x02\x0c\x02\x7f"
    'N' => b"\x7f\x04\x08\x10\x7f"
    'O' => b"\x3e\x41\x41\x41\x3e"
    'P' => b"\x7f\x09\x09\x09\x06"
    'R' => b"\x7f\x09\x19\x29\x46"
    'S' => b"\x26\x49\x49\x49\x32"
    'T' => b"\x01\x01\x7f\x01\x01"
    'U' => b"\x3f\x40\x40\x40\x3f"
    'W' => b"\x3f\x40\x38\x40\x3f"
    '0' => b"\x3e\x51\x49\x45\x3e"
    '1' => b"\x00\x42\x7f\x40\x00"
    '2' => b"\x62\x51\x49\x49\x46"
    '3' => b"\x22\x41\x49\x49\x36"
    '4' => b"\x18\x14\x12\x7f\x10"
    '5' => b"\x27\x45\x45\x45\x39"
    '6' => b"\x3e\x49\x49\x49\x32"
    '7' => b"\x01\x71\x09\x05\x03"
    '8' => b"\x36\x49\x49\x49\x36"
    '9' => b"\x26\x49\x49\x49\x3e"
    '+' => b"\x08\x08\x3e\x08\x08"
    '-' => b"\x08\x08\x08\x08\x08"
    _ => b""
  }
}

///|
fn label(
  p : FixedArray[UInt32],
  x : Int32,
  y : Int32,
  text : String,
  color : Int32,
  scale~ : Int32 = 1,
) -> Unit {
  for i, c in text {
    for j, bits in glyph(c) {
      for k in 0..<7 {
        if (bits.to_int() & (1 << k)) != 0 {
          rect(p, x + (i * 6 + j) * scale, y + k * scale, scale, scale, color)
        }
      }
    }
  }
}

///|
fn sprite(
  p : FixedArray[UInt32],
  x : Int32,
  y : Int32,
  rows : Array[String],
  light : Int32,
  base : Int32,
  shade : Int32,
) -> Unit {
  for j, row in rows {
    for i, c in row {
      if c != '.' {
        rect(
          p,
          x + i * 2,
          y + j * 2,
          2,
          2,
          match c {
            '+' => light
            '#' => base
            _ => shade
          },
        )
      }
    }
  }
}

///|
let names : ReadOnlyArray[String] = [
  "SAND", "WATER", "PLANT", "FIRE", "STONE", "ERASER",
]

///|
let colors : ReadOnlyArray[Int32] = [
  0xffc160, 0x55cfff, 0x85e564, 0xff7741, 0xb9acce, 0xff94b7,
]

///|
fn icon(p : FixedArray[UInt32], x : Int32, y : Int32, i : Int32) -> Unit {
  let c = colors[i]
  match tools[i] {
    Sand =>
      sprite(
        p,
        x,
        y,
        [
          "....+.....", "......#...", "...#......", "....++....", "...+###...", "..++##-#..",
          "..+#-###-.", ".+####-##-", "+##-###---", "----------",
        ],
        0xffec9b,
        c,
        0xc37138,
      )
    Water =>
      sprite(
        p,
        x,
        y,
        [
          "....##....", "....##....", "...+###...", "..++####..", "..+#####-.", ".++#####-.",
          ".++#####-.", ".######--.", "..##----..", "...----...",
        ],
        0xc3faff,
        c,
        0x3765d3,
      )
    Plant =>
      sprite(
        p,
        x,
        y,
        [
          ".......+++", "......+###", "++...+###-", "###..###--", "-###.---..", ".---##....",
          "....#.....", "....#.....", "...----...", "..------..",
        ],
        0xccff80,
        c,
        0x32905d,
      )
    Fire =>
      sprite(
        p,
        x,
        y,
        [
          "....-.....", "....--....", "...-#-..-.", "..-##-.#-.", "-.-####--.", "--##+###--",
          "-##++###--", "-#++++##-.", "..#+++#--.", "...####...",
        ],
        0xffed86,
        c,
        0xf43e36,
      )
    Stone =>
      sprite(
        p,
        x,
        y,
        [
          "..........", "...++++...", "..+####+..", ".+######-.", "+#++####--", "+#######--",
          "#######---", "-####-----", ".--------.", "..........",
        ],
        0xece4fc,
        c,
        0x6a638b,
      )
    Air | Steam =>
      sprite(
        p,
        x,
        y,
        [
          "......##..", ".....+###.", "....+####-", "...+####--", "..+####--.", ".+++##--..",
          "+++++--...", "-+++--....", ".----.....", ".....+++++",
        ],
        0xffe4e8,
        c,
        0xc65e92,
      )
  }
}

///|
fn Lab::toolbar(self : Lab, p : FixedArray[UInt32]) -> Unit {
  let white = 0xfff6e9
  let gold = 0xffc161
  sprite(
    p,
    11,
    7,
    [
      "..++++++..", "...+..+...", "...+..+...", "...+..+...", "..+....+..", "..+.##.+..",
      ".+######+.", ".+##+###+.", "+#####-##+", "+##-#####-", ".++++++++.",
    ],
    white,
    gold,
    0xd68046,
  )
  label(p, 39, 11, "SAND", gold, scale=2)
  label(p, 95, 11, "LAB", white, scale=2)
  label(p, 202, 15, "BRUSH", 0xc7bed8)
  let size = self.radius.to_string()
  label(p, 279 - size.length() * 3, 15, size, white)
  for
    (x, w, text) in [
      (241, 22, "-"),
      (295, 22, "+"),
      (332, 75, if self.paused { "RESUME" } else { "PAUSE" }),
      (412, 75, "RESET"),
      (492, 75, "CLEAR"),
    ] {
    let hover = self.mx >= x && self.mx < x + w && self.my >= 7 && self.my < 29
    rect(p, x, 7, w, 22, if hover { 0x484561 } else { 0x2b2a41 })
    let color = if self.paused && x == 332 { gold } else { white }
    if w == 22 {
      label(p, x + 6, 11, text, color, scale=2)
    } else {
      label(p, x + 29, 15, text, color)
      let mark = if x == 332 {
        if self.paused {
          ["#....", "##...", "####.", "##...", "#...."]
        } else {
          ["#..#.", "#..#.", "#..#.", "#..#.", "#..#."]
        }
      } else if x == 412 {
        ["#.##.", "##..#", "###.#", "....#", ".###."]
      } else {
        [".##..", "####.", "....#", "#.#.#", "####."]
      }
      sprite(p, x + 11, 13, mark, color, color, color)
    }
  }
  for i, name in names {
    let x = 9 + i * 94
    let y = Footer + 8
    let selected = self.tool == i
    let hover = self.mx >= x &&
      self.mx < x + 88 &&
      self.my >= y &&
      self.my < y + 32
    let c = colors[i]
    rect(p, x, y, 88, 32, if selected || hover { c } else { 0x3c3952 })
    rect(
      p,
      x + 2,
      y + 2,
      84,
      28,
      if selected {
        mix(0x151525, c, 1, 5)
      } else {
        0x252438
      },
    )
    icon(p, x + 7, y + 6, i)
    label(p, x + 33, y + 13, name, if selected { c } else { white })
    label(
      p,
      x + 76,
      y + 6,
      (i + 1).to_string(),
      if selected {
        c
      } else {
        0x9994b2
      },
    )
  }
}
