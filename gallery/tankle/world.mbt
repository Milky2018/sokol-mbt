///|
#valtype
#derive(Eq)
priv struct V {
  x : Double
  y : Double
  z : Double
}

///|
fn v(x : Double, y : Double, z : Double) -> V {
  { x, y, z, }
}

///|
let zero : V = v(0, 0, 0)

///|
fn V::add(a : V, b : V) -> V {
  v(a.x + b.x, a.y + b.y, a.z + b.z)
}

///|
fn V::sub(a : V, b : V) -> V {
  v(a.x - b.x, a.y - b.y, a.z - b.z)
}

///|
fn V::mul(a : V, k : Double) -> V {
  v(a.x * k, a.y * k, a.z * k)
}

///|
fn V::up(a : V, h : Double) -> V {
  v(a.x, a.y + h, a.z)
}

///|
fn V::dot(a : V, b : V) -> Double {
  a.x * b.x + a.y * b.y + a.z * b.z
}

///|
fn V::len(a : V) -> Double {
  a.dot(a).sqrt()
}

///|
fn V::unit(a : V) -> V {
  a.mul(1.0 / a.len().max(0.00001))
}

///|
fn V::flat(a : V) -> V {
  v(a.x, 0, a.z)
}

///|
fn V::right(a : V) -> V {
  v(a.z, 0, -a.x)
}

///|
fn V::yaw(a : V) -> Double {
  @math.atan2(a.x, a.z)
}

///|
fn dir(yaw : Double) -> V {
  v(@math.sin(yaw), 0, @math.cos(yaw))
}

///|
fn V::near(a : V, b : V, r : Double) -> Bool {
  let d = a.sub(b)
  d.dot(d) < r * r
}

///|
const Pi = 3.141592653589793

///|
#derive(Eq, ToJson, FromJson)
priv enum Part {
  Cannon
  Magnet
  Mortar
  Laser
  Drive
  FloatKit
  Phoenix
  Loop
  Flower
  Dock
  Nose
  Lens
  Hearth
  Jacket
  Band
  Iris
  Filter
  Scope
}

///|
let part_names : ReadOnlyArray[String] = [
  "Cannon", "Magnetic Traction", "Mortar", "Laser", "Overdrive", "Flotation Chassis",
  "Phoenix Engine", "Water Circulation", "Armor +5", "Armor +5", "Armor +5", "Armor +5",
  "Armor +5", "Cannon +50%", "Mortar +50%", "Laser +50%", "Cooling +25%", "Scope +50%",
]

///|
let slots : ReadOnlyArray[Part] = [Cannon, Magnet, Mortar, Laser]

///|
let regions : ReadOnlyArray[String] = [
  "Recycling Foundry", "Freight Exchange", "Sunken Gardens", "Proving Grounds", "Silent Observatory",
  "Circulation Works", "Central Furnace",
]

///|
#derive(Eq)
priv enum Kind {
  Scout
  Turret
  Guard
  Skirmisher
  Sniper
  Artillery
  Miner
  Welder
  Repairer
  Inspector
  Hunter
  Dredger
  Interceptor
  Bastion
  Siege
  Prism
  Flanker
  Ram
  Sorter
  Overseer
  Guardian
  Keeper
}

///|
#derive(Eq)
priv enum Gate {
  Open
  Impact
  Grip
  Tray
  Shutter
  Receiver
  Thermal
  Back
  Boss
  Carrier
  Battery
  Dish
  Foundry
  Channel
  Manifest
  Sluice
  Proof
}

///|
#derive(Eq)
priv enum Bed {
  Dry
  Water
  Belt
  Reverse
  Heat
  Lift
}

///|
priv struct Hall {
  p : V
  region : Int32
  radius : Double
  roof : Double
  foes : Array[Kind]
  prize : Part?
  hive : Bool
}

///|
fn hall(
  x : Int32,
  z : Int32,
  level : Int32,
  region : Int32,
  foes : Array[Kind],
  prize? : Part,
  hive~ : Bool = false,
  roof~ : Double = 0,
  r~ : Double = 19,
) -> Hall {
  {
    p: v(x.to_double() * 64, level.to_double() * 8, z.to_double() * 64),
    region: region - 1,
    foes,
    prize,
    hive,
    roof,
    radius: r,
  }
}

///|
let halls : ReadOnlyArray[Hall] = [
  // A, press, switch gallery, Scrap Ram, reverse-belt training and the original ascent.
  hall(0, 0, -1, 1, [], hive=true, roof=16), // 0
  hall(0, 1, -2, 1, [Scout, Turret], roof=16),
  hall(1, 1, -2, 1, [Scout, Welder], roof=16),
  hall(2, 1, -2, 1, [Ram], r=25, roof=24),
  hall(2, 2, -2, 1, [], prize=Drive),
  hall(1, 2, -2, 1, [], roof=16),
  hall(0, 2, -2, 1, []),
  hall(0, -1, -1, 1, [Turret, Skirmisher, Guard], roof=16),
  // B. Workshop wraps around the dry garden entrance.
  hall(0, -2, 0, 2, [], hive=true, r=22), // 8
  hall(-1, -2, 0, 2, [Scout, Turret], roof=9),
  hall(-2, -2, 0, 2, [Guard, Sniper]),
  hall(-2, -3, 1, 2, [Artillery]),
  hall(-1, -3, 1, 2, [], prize=Magnet, roof=16),
  // Cargo: the service cage returns from below the approach.
  hall(1, -2, 0, 2, [], r=21), // 13
  hall(1, -1, -1, 2, [Artillery, Artillery, Artillery, Artillery], r=24),
  hall(3, -1, -1, 2, [Sorter], r=25),
  hall(3, -2, 0, 2, [], prize=Mortar, roof=14),
  hall(1, -2, -2, 2, []),
  // Filters, launch basin, pump court and foundation.
  hall(-1, -1, -1, 3, [Sniper], r=21), // 18
  hall(-2, -1, -2, 3, [], prize=FloatKit),
  hall(-2, 0, -2, 3, [Turret, Hunter]),
  hall(-1, 0, -2, 3, [Dredger, Interceptor], prize=Dock, r=23),
  hall(-3, 0, -2, 3, [], prize=Flower),
  hall(-3, -1, -2, 3, [Hunter, Dredger], prize=Filter),
  // Shared testing foundation, impact court, runway and roof lift.
  hall(0, -3, 0, 4, []), // 24
  hall(0, -4, 0, 4, []),
  hall(1, -4, 0, 4, []),
  hall(1, -3, 1, 4, [Artillery, Guard, Welder], r=24),
  hall(2, -3, 2, 4, [Overseer], r=25, roof=24),
  hall(2, -2, 3, 4, [], prize=Phoenix, r=22),
  hall(1, -2, 3, 4, []),
  hall(0, -2, 3, 4, []),
  // C, optics galleries, calibration, Guardian and shaft.
  hall(2, -2, 1, 5, [], hive=true, r=21), // 32
  hall(3, -2, 2, 5, [Flanker, Turret], roof=9),
  hall(3, -3, 3, 5, [Prism, Sniper], r=23),
  hall(4, -3, 4, 5, [Inspector, Scout], prize=Laser),
  hall(4, -2, 3, 5, [], r=22),
  hall(3, -1, 2, 5, [Guardian], r=25),
  hall(4, -1, 2, 5, []),
  hall(4, -1, -2, 6, [], hive=true), // 39
  hall(4, -2, -2, 6, [Bastion, Miner], roof=9),
  hall(3, -2, -2, 6, [Siege, Welder], r=24),
  hall(3, -1, -3, 6, [], prize=Loop),
  hall(4, 0, -3, 6, [], r=22),
  hall(4, 0, -6, 7, [Interceptor, Sniper]), // 44
  hall(3, 0, -6, 7, [], roof=14.2),
  hall(2, 0, -6, 7, [], hive=true, r=22),
  hall(2, 1, -6, 7, [Flanker, Interceptor], r=24),
  hall(1, 1, -6, 7, [Bastion, Repairer], roof=9),
  hall(1, 0, -6, 7, []),
  hall(2, -1, -7, 7, [Keeper], r=26, roof=24), // 50
  hall(2, -2, -7, 7, []),
  hall(0, 0, -6, 7, []),
  // Optional workshops and restorations.
  hall(1, -1, 2, 4, []), // 53
  hall(3, -4, 4, 5, [], prize=Lens),
  hall(3, 1, -6, 7, [], prize=Hearth),
  hall(1, 0, -1, 2, [], prize=Jacket),
  hall(1, -5, 0, 4, [], prize=Band),
  hall(5, -1, 3, 5, [], prize=Iris),
  hall(-1, -4, 1, 2, [], prize=Scope),
  hall(-1, 1, -2, 3, []),
  // The two casting loops share a distributor. Both returns open from inside.
  hall(1, 0, -3, 1, [], r=21, roof=12), // 61 collector
  hall(2, 0, -3, 1, [], r=22, roof=14), // 62 distributor
  hall(2, -1, -3, 1, [], r=22, roof=13), // 63 stamping beds
  hall(1, -1, -3, 1, [], r=20, roof=12), // 64 primer
  hall(3, 0, -4, 1, [Scout, Turret, Welder], r=24, roof=13), // 65 transfer
  hall(3, 1, -4, 1, [], r=23, roof=13), // 66 ore rail
  hall(3, 2, -4, 1, [], r=23), // 67 crucible
  hall(2, 2, -4, 1, [Skirmisher, Guard], r=24, roof=13), // 68 slag trench
  hall(2, 1, -4, 1, [], r=22, roof=13), // 69 return
  // The exchange has a lower delivery tunnel and an upper marshalling loop.
  hall(2, -1, -1, 2, [], hive=true, r=22), // 70 weighbridge
  hall(2, -2, -2, 2, [], r=23, roof=15), // 71 release
  hall(2, 0, 0, 2, [], r=23), // 72 intake
  hall(3, 0, 0, 2, [], r=25, roof=15), // 73 transfer hall
  hall(4, 0, 0, 2, [], r=23), // 74 bonded cargo
  hall(5, 0, 0, 2, [Guard, Skirmisher, Welder], r=25),
  hall(5, 1, 0, 2, [], r=23), // 76 export
  hall(4, 1, 0, 2, [], r=25, roof=15),
  hall(3, 1, 1, 2, [Repairer, Turret, Scout], r=24),
  hall(2, 1, 2, 2, [], r=23), // 79 skyline terminal
  // Irrigation terrace. The nursery divides the two loops.
  hall(-2, 1, -2, 3, [], r=27), // 80
  hall(-2, 2, -2, 3, [], r=25), // 81
  hall(-3, 2, -2, 3, [], r=27), // 82
  hall(-4, 2, -2, 3, [Hunter, Turret, Scout], r=24), // 83
  hall(-5, 2, -2, 3, [], r=27), // 84
  hall(-5, 1, -2, 3, [], r=24, hive=true), // 85
  hall(-4, 1, -2, 3, [Dredger, Hunter], r=24), // 86
  hall(-3, 1, -2, 3, [], r=22), // 87
  hall(-6, 1, -2, 3, [], r=26), // 88
  hall(-6, 0, -2, 3, [], r=27), // 89
  hall(-6, -1, -2, 3, [Hunter, Interceptor, Dredger], r=25), // 90
  hall(-5, -1, -2, 3, [], r=26), // 91
  hall(-5, 0, -2, 3, [], r=27), // 92
  hall(-4, 0, -2, 3, [], r=24), // 93
  hall(-4, -1, -2, 3, [], r=23), // 94
  hall(1, -3, 3, 4, [], r=21, hive=true), // 95 above the impact floor
  // Instrument loop below the test runway.
  hall(0, -5, 0, 4, [], r=27), // 96
  hall(0, -6, 0, 4, [], r=22),
  hall(1, -6, 0, 4, [], r=27),
  hall(2, -6, 0, 4, [Guard, Scout, Welder], r=24),
  hall(2, -5, 0, 4, [], r=22),
  hall(3, -5, 0, 4, [], r=27),
  hall(4, -5, 0, 4, [Artillery, Skirmisher, Guard], r=25),
  hall(4, -4, 0, 4, [], r=22),
  hall(3, -4, 0, 4, [], r=25),
  hall(2, -4, 0, 4, [], r=27), // 105
  // The crash decks form a raised optional loop above the foundry.
  hall(1, 0, 3, 4, [], r=25), // 106
  hall(1, 1, 4, 4, [], r=25),
  hall(0, 1, 4, 4, [], r=25),
  hall(-1, 1, 4, 4, [], r=25),
  hall(-1, 0, 4, 4, [], r=25),
  hall(-1, -1, 3, 4, [], r=25),
  hall(0, -1, 2, 4, [], prize=Nose), // 112
  // The eastern collimator climbs around the open telescope well.
  hall(5, -2, 3, 5, [], r=27), // 113
  hall(6, -2, 3, 5, [], r=27),
  hall(7, -2, 3, 5, [], r=25),
  hall(7, -3, 4, 5, [], r=27),
  hall(8, -3, 4, 5, [Inspector, Repairer, Scout], r=25),
  hall(8, -4, 5, 5, [], r=27),
  hall(7, -4, 5, 5, [], hive=true, r=22),
  hall(6, -4, 5, 5, [], r=27),
  hall(6, -5, 5, 5, [], r=25),
  hall(5, -5, 5, 5, [], r=27),
  hall(5, -4, 4, 5, [Prism, Guard, Skirmisher], r=25),
  hall(5, -3, 4, 5, [], r=27), // 124
  // Archive stair, tuning station and downhill return to the lens workshop.
  hall(4, 0, 4, 5, [], r=23), // 125
  hall(5, 0, 4, 5, [], r=23),
  hall(6, 0, 4, 5, [Skirmisher, Sniper], r=24),
  hall(6, 1, 5, 5, [], r=23),
  hall(7, 1, 5, 5, [], hive=true, r=22),
  hall(8, 1, 5, 5, [], r=23),
  hall(8, 0, 6, 5, [Prism, Interceptor, Repairer], r=25),
  hall(8, -1, 6, 5, [], r=23),
  hall(7, -1, 5, 5, [], r=23),
  hall(6, -1, 4, 5, [], r=25), // 134
  // The cooling loop crosses twice beneath the old collimator. Both
  // returning lifts stay in the original distribution shaft.
  hall(5, 0, -3, 6, [], r=27), // 135
  hall(6, 0, -3, 6, [], r=27),
  hall(6, -1, -3, 6, [Guard, Hunter, Welder], r=25),
  hall(6, -2, -4, 6, [], r=27),
  hall(5, -2, -4, 6, [], r=28),
  hall(5, -3, -4, 6, [], r=28),
  hall(6, -3, -4, 6, [], r=27),
  hall(7, -3, -3, 6, [], r=21, hive=true), // 142
  hall(8, -3, -3, 6, [], r=27),
  hall(8, -2, -3, 6, [Miner, Artillery, Prism], r=25),
  hall(7, -2, -4, 6, [], r=27),
  hall(7, -1, -4, 6, [], r=28),
  hall(8, -1, -4, 6, [], r=28),
  hall(8, 0, -4, 6, [], r=27),
  hall(7, 0, -4, 6, [Bastion, Repairer, Sniper], r=25),
  hall(7, 1, -4, 6, [], r=21, hive=true), // 150
  hall(7, 2, -4, 6, [], r=27),
  hall(6, 2, -4, 6, [], r=28),
  hall(6, 1, -4, 6, [], r=28),
  hall(5, 1, -4, 6, [], r=27),
  hall(5, 2, -4, 6, [Siege, Skirmisher, Interceptor], r=25),
  hall(4, 2, -4, 6, [], r=28),
  hall(4, 1, -4, 6, [], r=28), // 157
  // The racks beneath the press store drive units from earlier hulls.
  hall(2, 2, -7, 7, [], r=29), // 158
  hall(2, 3, -7, 7, [], r=29),
  hall(2, 4, -7, 7, [Guard, Flanker, Repairer], r=25),
  hall(3, 4, -7, 7, [], r=29),
  hall(4, 4, -7, 7, [], r=29),
  hall(4, 3, -7, 7, [], hive=true, r=22), // 163
  hall(4, 2, -7, 7, [], r=29),
  hall(5, 2, -7, 7, [], r=29),
  hall(6, 2, -7, 7, [Hunter, Prism, Bastion], r=25),
  hall(6, 3, -7, 7, [], r=29),
  hall(5, 3, -7, 7, [], r=29),
  hall(5, 4, -7, 7, [Siege, Miner, Welder], r=25),
  hall(6, 4, -7, 7, [], r=29),
  hall(7, 4, -7, 7, [], r=29),
  hall(7, 3, -7, 7, [], hive=true, r=22), // 172
  // Pressure organs. The paired service turns pass beneath the cooling line.
  hall(7, 2, -7, 7, [], r=26), // 173
  hall(7, 1, -7, 7, [Turret, Prism, Flanker], r=24),
  hall(7, 0, -7, 7, [], r=26),
  hall(6, 0, -7, 7, [Hunter, Miner, Skirmisher], r=25),
  hall(6, 1, -7, 7, [], r=26),
  hall(5, 1, -7, 7, [], hive=true, r=21), // 178
  hall(5, 0, -7, 7, [], r=26),
  hall(5, -1, -7, 7, [Guard, Sniper, Repairer], r=25),
  hall(6, -1, -7, 7, [], r=26),
  hall(7, -1, -7, 7, [Bastion, Welder, Prism], r=25),
  hall(7, -2, -7, 7, [], r=26),
  hall(6, -2, -7, 7, [], hive=true, r=21), // 184
  // Return the induction line to the underside of the press.
  hall(5, -2, -7, 7, [], r=29),
  hall(4, -2, -7, 7, [], r=29),
  hall(4, -3, -7, 7, [Skirmisher, Repairer, Prism], r=25),
  hall(5, -3, -7, 7, [], r=29),
  hall(6, -3, -7, 7, [], hive=true, r=22),
  hall(7, -3, -7, 7, [], r=29), // 190
  hall(7, -4, -7, 7, [Flanker, Interceptor, Miner, Guard], r=27),
  hall(6, -4, -7, 7, [], r=29),
  hall(5, -4, -7, 7, [], r=29),
  hall(4, -4, -7, 7, [], hive=true, r=22),
  hall(3, -4, -7, 7, [], r=29), // 195
  hall(3, -3, -7, 7, [Welder, Hunter, Turret, Prism], r=28),
  hall(3, -2, -7, 7, [], r=29),
  hall(3, -1, -7, 7, [], r=29), // 198
]

///|
priv struct Road {
  a : Int32
  b : Int32
  gate : Gate
  bed : Bed
  start : V
  end : V
  axis : V
  length : Double
}

///|
fn road(a : Int32, b : Int32, gate~ : Gate = Open, bed~ : Bed = Dry) -> Road {
  let p = halls[a].p
  let q = halls[b].p
  let axis = q.sub(p).flat().unit()
  let start = p.add(axis.mul(halls[a].radius))
  let end = q.sub(axis.mul(halls[b].radius))
  { a, b, gate, bed, start, end, axis, length: end.sub(start).flat().len(), }
}

///|
let roads : ReadOnlyArray[Road] = [
  road(0, 1, bed=Belt),
  road(1, 2, gate=Impact),
  road(2, 3, gate=Foundry),
  road(3, 4, gate=Boss),
  road(4, 5, bed=Reverse),
  road(5, 6),
  road(6, 1, gate=Back),
  road(0, 7, bed=Reverse),
  road(7, 8),
  road(8, 9),
  road(9, 10),
  road(10, 11),
  road(11, 12, gate=Carrier),
  road(12, 9, gate=Grip),
  road(8, 13),
  road(13, 14, bed=Reverse),
  road(14, 70),
  road(15, 16, gate=Boss),
  road(16, 71, gate=Tray),
  road(17, 13, bed=Lift),
  road(9, 18),
  road(18, 19, gate=Impact),
  road(19, 20, bed=Water),
  road(20, 21, bed=Water),
  road(21, 0, gate=Back),
  road(20, 22, bed=Water),
  road(22, 23, bed=Water),
  road(23, 19, bed=Water),
  road(10, 19, gate=Grip),
  road(8, 24, gate=Grip),
  road(24, 25, bed=Water, gate=Sluice),
  road(25, 26, gate=Proof),
  road(26, 27, gate=Tray),
  road(95, 28),
  road(28, 29, gate=Boss),
  road(29, 30, gate=Shutter),
  road(30, 31),
  road(31, 8, bed=Lift),
  road(13, 32, gate=Shutter),
  road(32, 33),
  road(33, 34),
  road(34, 35),
  road(35, 36),
  road(36, 33, gate=Receiver),
  road(33, 37, gate=Receiver),
  road(37, 38, gate=Boss),
  road(38, 39, bed=Lift),
  road(39, 40),
  road(40, 41),
  road(41, 42),
  road(42, 39, gate=Thermal, bed=Heat),
  road(39, 43, gate=Thermal, bed=Heat),
  road(43, 44, bed=Lift),
  road(44, 45),
  road(45, 46),
  road(46, 47),
  road(47, 48, gate=Tray),
  road(48, 49),
  road(49, 46),
  road(46, 50, gate=Receiver),
  road(50, 51, gate=Boss),
  road(49, 52, gate=Back),
  road(52, 0, bed=Lift),
  road(30, 53, gate=Shutter),
  road(34, 54, gate=Grip),
  road(45, 55),
  road(14, 56, gate=Battery),
  road(26, 57, gate=Tray),
  road(38, 58, gate=Dish),
  road(12, 59, gate=Grip),
  road(41, 33, bed=Lift),
  road(1, 60, bed=Water),
  road(60, 21, bed=Water),
  road(2, 61),
  road(61, 64),
  road(64, 63, gate=Channel),
  road(63, 62),
  road(62, 61, gate=Back),
  road(62, 65, gate=Channel),
  road(65, 66, gate=Impact),
  road(66, 67, gate=Channel),
  road(67, 68, gate=Channel),
  road(68, 69, gate=Impact),
  road(69, 62, gate=Channel),
  road(70, 15, gate=Manifest),
  road(71, 17),
  road(70, 72),
  road(72, 73, gate=Channel),
  road(73, 74),
  road(74, 75, gate=Channel),
  road(75, 76, gate=Channel),
  road(76, 77, gate=Channel),
  road(77, 78),
  road(78, 79, gate=Channel),
  road(79, 72, gate=Channel),
  road(20, 80, bed=Water), // 95
  road(80, 81, bed=Water, gate=Channel), // 96
  road(81, 82, bed=Water, gate=Channel), // 97
  road(82, 83, bed=Water, gate=Channel), // 98
  road(83, 84, gate=Channel), // 99
  road(84, 85, bed=Water, gate=Channel), // 100
  road(85, 86), // 101
  road(86, 87, gate=Channel), // 102
  road(87, 22, bed=Water, gate=Channel), // 103
  road(85, 88, bed=Water), // 104
  road(88, 89, bed=Water, gate=Channel), // 105
  road(89, 90, bed=Water, gate=Channel), // 106
  road(90, 91, gate=Channel), // 107
  road(91, 92, bed=Water, gate=Channel), // 108
  road(92, 93, bed=Water, gate=Channel), // 109
  road(93, 94), // 110
  road(94, 23, bed=Water, gate=Channel), // 111
  road(27, 95, bed=Lift),
  road(25, 96),
  road(96, 97, gate=Channel),
  road(97, 98, gate=Channel),
  road(98, 99, gate=Channel),
  road(99, 100, gate=Channel),
  road(100, 101, gate=Channel),
  road(101, 102, gate=Channel),
  road(102, 103, gate=Channel),
  road(103, 104, gate=Channel),
  road(104, 105, gate=Channel),
  road(105, 26, gate=Channel),
  road(53, 106),
  road(106, 107, gate=Channel),
  road(107, 108, gate=Channel),
  road(108, 109, gate=Channel),
  road(109, 110, gate=Channel),
  road(110, 111, gate=Channel),
  road(111, 112, gate=Channel),
  road(112, 53, gate=Back),
  road(36, 113, gate=Receiver), // 132
  road(113, 114, gate=Channel),
  road(114, 115, gate=Channel),
  road(115, 116, gate=Channel),
  road(116, 117, gate=Channel),
  road(117, 118, gate=Channel),
  road(118, 119, gate=Channel),
  road(119, 120),
  road(120, 121, gate=Channel),
  road(121, 122, gate=Channel),
  road(122, 123, gate=Channel),
  road(123, 124, gate=Channel),
  road(124, 35, gate=Channel),
  road(38, 125), // 145
  road(125, 126, gate=Channel),
  road(126, 127, gate=Channel),
  road(127, 128, gate=Channel),
  road(128, 129, gate=Channel),
  road(129, 130),
  road(130, 131, gate=Channel),
  road(131, 132, gate=Channel),
  road(132, 133, gate=Channel),
  road(133, 134, gate=Channel),
  road(134, 58, gate=Dish),
  road(43, 135), // 156
  road(135, 136, gate=Channel),
  road(136, 137, gate=Channel),
  road(137, 138, gate=Channel),
  road(138, 139, gate=Channel),
  road(139, 140, gate=Channel),
  road(140, 141, gate=Channel),
  road(141, 142, gate=Channel),
  road(142, 143),
  road(143, 144, gate=Channel),
  road(144, 145, gate=Channel),
  road(145, 146, gate=Channel),
  road(146, 147, gate=Channel),
  road(147, 148, gate=Channel),
  road(148, 149, gate=Channel),
  road(149, 150, gate=Channel),
  road(150, 151),
  road(151, 152, gate=Channel),
  road(152, 153, gate=Channel),
  road(153, 154, gate=Channel),
  road(154, 155, gate=Channel),
  road(155, 156, gate=Channel),
  road(156, 157, gate=Channel),
  road(157, 43, gate=Channel),
  road(47, 158), // 180
  road(158, 159, gate=Channel),
  road(159, 160, gate=Channel),
  road(160, 161, gate=Channel),
  road(161, 162, gate=Channel),
  road(162, 163, gate=Channel),
  road(163, 164),
  road(164, 165, gate=Channel),
  road(165, 166, gate=Channel),
  road(166, 167, gate=Channel),
  road(167, 168, gate=Channel),
  road(168, 169, gate=Channel),
  road(169, 170, gate=Channel),
  road(170, 171, gate=Channel),
  road(171, 172, gate=Channel),
  road(172, 173), // 195
  road(173, 174, gate=Channel),
  road(174, 175, gate=Channel),
  road(175, 176, gate=Channel),
  road(176, 177, gate=Channel),
  road(177, 178, gate=Channel),
  road(178, 179),
  road(179, 180, gate=Channel),
  road(180, 181, gate=Channel),
  road(181, 182, gate=Channel),
  road(182, 183, gate=Channel),
  road(183, 184, gate=Channel),
  road(184, 185),
  road(185, 186, gate=Channel),
  road(186, 187, gate=Channel),
  road(187, 188, gate=Channel),
  road(188, 189, gate=Channel),
  road(189, 190),
  road(190, 191, gate=Channel),
  road(191, 192, gate=Channel),
  road(192, 193, gate=Channel),
  road(193, 194, gate=Channel),
  road(194, 195),
  road(195, 196, gate=Channel),
  road(196, 197, gate=Channel),
  road(197, 198, gate=Channel),
  road(198, 45, gate=Channel),
]

///|
fn Road::point(self : Road, t : Double) -> V {
  self.start.add(self.end.sub(self.start).mul(t))
}

///|
fn Road::other(self : Road, h : Int32) -> Int32 {
  if self.a == h {
    self.b
  } else {
    self.a
  }
}

///|
fn Hall::boss(self : Hall) -> Bool {
  self.foes.length() == 1 &&
  self.foes[0] is (Ram | Sorter | Overseer | Guardian | Keeper)
}

///|
fn Hall::pickup(self : Hall) -> V {
  self.p.add(v(0, 0, 8))
}

///|
fn Hall::inside(self : Hall, p : V, margin~ : Double = 0) -> Bool {
  let d = p.sub(self.p)
  d.x.abs().max(d.z.abs()) <= self.radius - margin && d.y.abs() < 2
}
