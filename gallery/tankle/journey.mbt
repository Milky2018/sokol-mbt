///|
#derive(ToJson, FromJson)
priv struct Record {
  mut started : Bool
  mut completed : Bool
  mut anchor : Int32
  parts : Array[Part]
  seen : Array[Bool]
  known : Array[Bool]
  seen_prizes : Array[Bool]
  seen_switches : Array[Bool]
  seen_receivers : Array[Bool]
  won : Array[Bool]
  power : Array[Double]
  switches : Array[Bool]
  mut trolley : Double
  mut shield : Double
  mut bloom : Double
  mut mirror : Int32
  mut valves : Array[Int32]?
  mut loads : Array[Array[Int32]]?
}

///|
fn Record::new() -> Record {
  {
    started: false,
    completed: false,
    anchor: 0,
    parts: [Cannon],
    seen: Array::make(halls.length(), false),
    known: Array::make(roads.length(), false),
    seen_prizes: Array::make(halls.length(), false),
    seen_switches: Array::make(switches.length(), false),
    seen_receivers: Array::make(halls.length(), false),
    won: Array::make(halls.length(), false),
    power: Array::make(roads.length(), 0.0),
    switches: Array::make(switches.length(), false),
    trolley: 0,
    shield: 0,
    bloom: 0,
    mirror: 0,
    valves: Some(initial_valves()),
    loads: Some(initial_loads()),
  }
}

///|
#derive(ToJson, FromJson)
priv struct Settings {
  mut pitch : Double
  mut distance : Double
  mut height : Double
  mut offset : Double
  mut sensitivity : Int32
  mut music : Bool
  mut effects : Bool
  mut reduced : Bool
  keys : Array[Int32]
}

///|
fn Settings::new() -> Settings {
  {
    pitch: 15.3,
    distance: 15,
    height: 2.5,
    offset: 0,
    sensitivity: 3,
    music: true,
    effects: true,
    reduced: false,
    keys: [87, 65, 83, 68, 340, 69, 49, 50, 51, 52, 81, 258, 500, 501, 256, 32],
  }
}

///|
#derive(ToJson, FromJson)
priv struct Slot {
  record : Record
  settings : Settings
}

///|
extern "c" fn read_slot() -> Bytes = "tankle_load"

///|
#borrow(data)
extern "c" fn write_slot(data : Bytes) -> Bool = "tankle_save"

///|
fn load_slot() -> Slot {
  let bytes = read_slot()
  if bytes.is_empty() {
    return { record: Record::new(), settings: Settings::new(), }
  }
  try! @json.from_json(@json.parse(@utf8.decode(bytes)))
}

///|
fn Game::save(g : Game) -> Unit {
  let slot : Slot = { record: g.rec, settings: g.settings, }
  if !write_slot(@utf8.encode(@json.to_json(slot).stringify())) {
    println("Could not write Tankle save")
  }
  g.dirty = false
}

///|
#derive(Eq)
priv enum Mode {
  Title
  Play
  Pause
  MapView
  Death
  Ending
  Complete
}

///|
priv struct Game {
  mut rec : Record
  settings : Settings
  mut dirty : Bool
  mut mode : Mode
  mut prior : Mode
  mut focus : Int32
  mut menu : Int32
  mut binding : Int32
  mut map_y : Double
  mut time : Double
  mut clock : Double
  mut night : Double
  mut spinning : Int32
  mut last_turn : Double
  mut retry_yaw : Double?
  mut delivery : Double
  mut shift_result : String
  mut shift_time : Double
  mut sequence : Double
  mut p : V
  mut room : Int32
  mut yaw : Double
  mut pitch : Double
  mut heading : Double
  mut hull_yaw : Double
  mut travel : Double
  mut track_turn : Double
  mut float_extension : Double
  wake : Array[Wake]
  mut drift : Drift?
  mut table : Tilt?
  mut deck : Crossing?
  mut optics : Optics?
  mut chart : Chart?
  mut spool : Spool?
  mut run : Run?
  mut link : Convoy?
  mut tow : Tow?
  mut retract : Double
  mut music_roll : MusicRoll?
  mut signal : Double
  mut exposure : Double
  mut scans : Int32
  mut pump : Manifold?
  mut plates : Int32
  mut buoy : Int32
  mut aerial : Double
  mut canopy : Double
  mut ferry : Double
  gutters : Array[Double]
  mut body_pitch : Double
  mut body_roll : Double
  mut last_velocity : V
  mut ads : Bool
  mut slot : Int32
  mut range : Double
  mut hp : Double
  mut speed : Double
  mut stalled : Double
  mut boost : Bool
  mut afloat : Bool
  mut heat : Double
  mut hot : Bool
  mut delay : Double
  mut cooldown : Double
  mut hurt : Double
  mut impulse : V
  mut repair : Double
  mut tether : Int32
  mut tension : Double
  mut dock : Double
  mut notice : Double
  mut reward : Part
  mut arena : Int32
  mut recoil : Double
  cues : Array[Cue]
  held : Array[Bool]
  foes : Array[Enemy]
  shots : Array[Shot]
  beam : Array[V]
  fx : Array[Fx]
  gears : Array[Gear]
  blocks : Array[Block]
  lifts : Array[Double]
  mut last_mouse : V
}

///|
fn Game::new(slot : Slot) -> Game {
  // The original 61 hall save used positional arrays. New rooms and roads
  // are appended, so a previous journey keeps every existing discovery.
  let rec = slot.record
  for flags in [rec.seen, rec.seen_prizes, rec.seen_receivers, rec.won] {
    while flags.length() < halls.length() {
      flags.push(false)
    }
  }
  while rec.known.length() < roads.length() {
    rec.known.push(false)
  }
  while rec.power.length() < roads.length() {
    rec.power.push(0)
  }
  if rec.valves is None {
    rec.valves = Some(initial_valves())
  }
  if rec.loads is None {
    rec.loads = Some(initial_loads())
  }
  let g : Game = {
    rec: slot.record,
    settings: slot.settings,
    dirty: false,
    mode: Title,
    prior: Play,
    focus: 0,
    menu: 0,
    binding: -1,
    map_y: 0,
    time: 0,
    clock: 0,
    night: 0,
    spinning: -1,
    last_turn: 0,
    retry_yaw: None,
    delivery: 0,
    shift_result: "",
    shift_time: 0,
    sequence: 0,
    p: halls[0].p,
    room: 0,
    yaw: 0,
    pitch: slot.settings.pitch * Pi / 180,
    heading: 0,
    hull_yaw: 0,
    travel: 0,
    track_turn: 0,
    float_extension: 0,
    wake: [],
    drift: None,
    table: None,
    deck: None,
    optics: None,
    chart: None,
    spool: None,
    run: None,
    link: None,
    music_roll: None,
    retract: 0,
    tow: None,
    signal: 0,
    exposure: 0,
    scans: 0,
    pump: None,
    plates: 0,
    buoy: 0,
    aerial: 0,
    canopy: 0,
    ferry: 0,
    gutters: [0.0, 0.0],
    body_pitch: 0,
    body_roll: 0,
    last_velocity: zero,
    ads: false,
    slot: 0,
    range: 18,
    hp: 25,
    speed: 10,
    stalled: 0,
    boost: false,
    afloat: false,
    heat: 0,
    hot: false,
    delay: 0,
    cooldown: 0,
    hurt: 0,
    impulse: zero,
    repair: 0,
    tether: -1,
    tension: 0,
    dock: 0,
    notice: 0,
    reward: Cannon,
    arena: -1,
    recoil: 0,
    cues: [],
    held: Array::make(16, false),
    foes: [],
    shots: [],
    beam: [],
    fx: [],
    gears: [],
    blocks: [],
    lifts: Array::make(roads.length(), 0.0),
    last_mouse: zero,
  }
  g.rebuild()
  g
}

///|
fn Game::has(g : Game, a : Part) -> Bool {
  g.rec.parts.contains(a)
}

///|
fn Game::max_hp(g : Game) -> Double {
  let mut hp = 25.0
  for a in g.rec.parts {
    if a is (Flower | Dock | Nose | Lens | Hearth) {
      hp += 5
    }
  }
  hp
}

///|
fn Game::sound(g : Game, id : Int32, at? : V) -> Unit {
  if !(if id is (30..<=111) { g.settings.music } else { g.settings.effects }) {
    return
  }
  let d = match at {
    Some(p) => p.sub(g.p)
    None => zero
  }
  let pan = d.flat().unit().dot(dir(g.yaw).right()) * 0.83
  let volume = 1.0 / (1.0 + d.len() * 0.035)
  g.cues.push({
    id,
    stop: g.room,
    age: 0,
    left: volume * (1.0 - pan).sqrt(),
    right: volume * (1.0 + pan).sqrt(),
  })
}

///|
fn Game::change(g : Game, m : Mode) -> Unit {
  g.mode = m
  g.focus = 0
  g.menu = 0
  g.binding = -1
  g.held.fill(false)
  g.ads = false
  g.tether = -1
  g.tension = 0
}

///|
fn Game::rebuild(g : Game) -> Unit {
  g.shift_time = 0
  g.delivery = 0
  g.cues.clear()
  g.foes.clear()
  g.shots.clear()
  g.gears.clear()
  g.fx.clear()
  g.beam.clear()
  g.blocks.clear()
  g.arena = -1
  g.hp = g.max_hp()
  g.heat = 0
  g.hot = false
  g.hurt = 0
  g.cooldown = 0
  g.delay = 0
  g.dock = 0
  g.repair = 1.5
  g.tether = -1
  g.tension = 0
  g.notice = 0
  g.speed = 10
  g.stalled = 0
  g.boost = false
  g.afloat = false
  g.float_extension = 0
  g.wake.clear()
  g.drift = None
  g.table = None
  g.deck = None
  g.optics = None
  g.chart = None
  g.spool = None
  g.run = None
  g.link = None
  g.music_roll = None
  g.retract = 0
  g.tow = None
  g.signal = 0
  g.exposure = 0
  g.scans = 0
  g.pump = None
  g.plates = 0
  g.buoy = 0
  g.aerial = 0
  g.canopy = if g.rec.seen[93] { 1 } else { 0 }
  g.ferry = if g.rec.switches[7] { 1 } else { 0 }
  for j in 0..<2 {
    g.gutters[j] = if g.rec.switches[3 + j] { 1 } else { 0 }
  }
  g.impulse = zero
  g.recoil = 0
  for i, h in halls {
    if !g.rec.won[i] {
      for j, k in h.foes {
        g.foes.push(enemy(i, k, j))
      }
    }
    g.build_hall(i)
  }
}

///|
fn Game::start(g : Game, fresh : Bool) -> Unit {
  g.spinning = -1
  if g.mode != Death {
    g.retry_yaw = None
  }
  if fresh {
    g.rec = Record::new()
    g.rec.started = true
    g.dirty = true
  }
  g.change(Play)
  g.rebuild()
  g.room = g.rec.anchor
  g.night = if halls[g.room].region >= 4 { 1 } else { 0 }
  g.p = halls[g.room].p
  g.yaw = g.retry_yaw.unwrap_or(
    match g.room {
      8 | 32 | 95 | 129 | 142 => Pi / 2
      119 => -Pi / 2
      39 | 163 | 172 | 178 => Pi
      184 | 194 => -Pi / 2
      189 => Pi / 2
      46 => if g.open(59) { Pi } else { 0 }
      _ => 0
    },
  )
  g.heading = g.yaw
  g.hull_yaw = g.heading
  g.travel = 0
  g.track_turn = g.heading
  g.body_pitch = 0
  g.body_roll = 0
  g.last_velocity = zero
  g.pitch = g.settings.pitch * Pi / 180
  g.slot = 0
  g.rec.seen[g.room] = true
  g.time = 0
  g.range = 18
  g.lifts.fill(0)
  g.sequence = 0
  g.sound(5)
}

///|
fn Game::collect(g : Game, a : Part) -> Unit {
  if g.has(a) {
    return
  }
  let old = g.max_hp()
  g.rec.parts.push(a)
  g.hp += g.max_hp() - old
  g.notice = 8
  g.reward = a
  g.dirty = true
  g.sound(6)
  for i, s in slots {
    if a == s {
      g.select(i)
    }
  }
}

///|
fn Game::select(g : Game, s : Int32) -> Unit {
  if g.has(slots[s]) {
    g.slot = s
    g.ads = false
    g.tether = -1
    g.tension = 0
    g.range = g.range.min(g.reach())
  }
}

///|
fn Game::cycle(g : Game, n : Int32) -> Unit {
  for i in 1..<=4 {
    let s = (g.slot + i * n + 4) % 4
    if g.has(slots[s]) {
      g.select(s)
      break
    }
  }
}

///|
fn Game::reach(g : Game) -> Double {
  let base : Double = match g.slot {
    0 => 30
    1 => 27
    2 => 24
    _ => 90
  }
  if g.has(Scope) && g.slot != 1 {
    base * 1.5
  } else {
    base
  }
}

///|
let repair_bays : Array[V] = {
  let bays = []
  for h in halls {
    if h.hive {
      bays.push(h.p)
    }
  }
  bays
}

///|
fn Game::safe(_g : Game, p : V) -> Bool {
  for center in repair_bays {
    let d = p.sub(center)
    if d.y.abs() < 5 && d.flat().len() < 5 {
      return true
    }
  }
  false
}

///|
fn Game::open(g : Game, i : Int32) -> Bool {
  let e = roads[i]
  if g.arena == e.a || g.arena == e.b {
    return false
  }
  if e.bed == Lift {
    if e.a == 43 {
      return g.rec.won[157] || g.rec.seen[44]
    }
    return g.rec.seen[e.a]
  }
  match e.gate {
    Open => true
    Boss | Channel => g.rec.won[e.a]
    Manifest => g.rec.won[79] || g.rec.won[15]
    Sluice => g.rec.won[92] || g.rec.seen[25]
    Proof => g.rec.won[105] || g.rec.seen[26]
    Carrier => g.rec.trolley >= 26
    Battery => g.rec.won[14] && (g.rec.power[i] == 0 || g.rec.power[i] == 1)
    Dish => g.rec.switches[6]
    _ => g.rec.power[i] >= 1
  }
}

///|
fn Game::power(g : Game, i : Int32, remote~ : Bool = false) -> Unit {
  if g.rec.power[i] > 0 {
    return
  }
  g.rec.power[i] = if remote { 0.01 } else { 1.0 }
  g.sound(4, at=roads[i].door())
  g.dirty = true
}
