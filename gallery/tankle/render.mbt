///|
/// Rotate the running gear around the center of contact with the ramp.
/// The turret stays level and uses the same sight line as the simulation.
fn Mesh::chassis(m : Mesh, p : V) -> Mesh {
  for e in roads {
    let rise = e.end.y - e.start.y
    if rise == 0 || e.bed == Lift {
      continue
    }
    let d = p.sub(e.start)
    let u = d.dot(e.axis)
    if u < 0 ||
      u > e.length ||
      d.dot(e.axis.right()).abs() > 6 ||
      (e.point(u / e.length).y - p.y).abs() > 0.5 {
      continue
    }
    let tangent = e.end.sub(e.start).unit()
    let normal = e.axis.mul(-tangent.y).up(tangent.flat().len())
    let side = e.axis.right()
    fn to_world(a : V) -> V {
      tangent.mul(a.dot(e.axis)).add(side.mul(a.dot(side))).add(normal.mul(a.y))
    }
    return {
      ..m,
      pose: Some({ pivot: p, x: to_world(east), y: normal, z: to_world(north), }),
    }
  }
  m
}

///|
fn Mesh::tank(m : Mesh, g : Game) -> Unit {
  if g.ads && g.slot != 2 {
    return
  }
  let f = dir(g.hull_yaw)
  let coupling = if g.mode == Ending {
    @math.sin(Pi * ((g.sequence - 4) / 2).clamp(min=0, max=1))
  } else {
    0.0
  }
  let gun = dir(g.yaw + coupling * 0.18)
  let bob = if g.settings.reduced {
    0.0
  } else {
    g.float_extension * (0.085 * @math.sin(g.clock * 2.52) - 0.085)
  }
  let p = g.p.sub(gun.mul(g.recoil * 1.4)).up(0.17 + bob)
  let hull = if g.hurt > 0 && (g.hurt * 14).to_int() % 2 == 1 {
    0xfff3cf
  } else if g.hot {
    0xff4b22
  } else {
    0xe59c39
  }
  let light = if g.mode == Death {
    Ink
  } else if g.hp <= 5 {
    Red
  } else {
    0xffefc9
  }
  m.chassis(g.p).tracks(g, p, f, hull, light)
  m.cab(p, gun, hull, light)
  if g.has(Scope) && g.slot != 1 {
    m.box(p.add(gun.mul(0.59)).up(2.66), 0.26, 0.22, 0.82, Slate, f=gun)
    m.box(p.add(gun.mul(1.43)).up(2.66), 0.21, 0.16, 0.04, Mint, f=gun)
  }
  let mast = p.add(gun.right().mul(0.81)).sub(gun.mul(0.78)).up(2.2)
  m.line(mast, mast.up(1.42), 0.047, Ink)
  m.box(mast.up(1.43), 0.09, 0.14, 0.09, light)
  for s in [-0.45, 0.45] {
    if g.has(Lens) {
      m.box(
        p.add(gun.right().mul(s * 2.38)).up(2),
        0.14,
        0.25,
        0.8,
        Brass,
        f=gun,
      )
    }
  }
  let start = p.up(1.67)
  let end = start
    .add(g.aim().mul(if g.slot == 2 { 1.65 } else { 3.5 }))
    .up(if g.mode == Death { -1.1 } else if g.slot == 2 { 1.5 } else { 0 })
  if g.slot == 1 {
    for s in [-1.0, 1.0] {
      m.line(
        start,
        end.add(gun.right().mul(s * (if g.held[12] { 0.84 } else { 0.45 }))),
        0.25,
        Blue,
      )
    }
  } else {
    let w = if g.slot == 2 { 0.38 } else { 0.185 }
    let joint = end.sub(end.sub(start).unit().mul(0.6))
    m.line(start, joint, w, Slate)
    let upgraded = (g.slot == 0 && g.has(Jacket)) ||
      (g.slot == 2 && g.has(Band)) ||
      (g.slot == 3 && g.has(Iris))
    m.line(
      joint,
      end,
      w * 1.3,
      if upgraded {
        Brass
      } else if g.slot == 3 {
        0xf381ae
      } else {
        0x896345
      },
    )
    if upgraded && g.recoil > 0.16 {
      m.box(end, 0.39, 0.39, 0.39, White)
    }
  }
  if g.has(Loop) {
    m.ring(
      p.up(1.49),
      1.27,
      0.13,
      if g.hot || g.mode == Ending {
        Red
      } else {
        Brass
      },
    )
  }
  if g.hot || g.mode == Death {
    for j in 0..<6 {
      let u = g.clock * 0.8 + j.to_double() / 6
      let t = u - u.floor()
      let a = p
        .sub(f.mul(1.6 + t))
        .up(1.35 + 2.7 * t)
        .add(f.right().mul(if j % 2 == 0 { -0.66 } else { 0.66 }))
      let size = 0.06 + 0.18 * (1 - t)
      m.box(
        a,
        size,
        size,
        size,
        if g.mode == Death {
          Slate
        } else {
          0xd5dbd8
        },
        f=dir(u),
      )
    }
  }
}

///|
fn Mesh::tracks(
  m : Mesh,
  g : Game,
  p : V,
  f : V,
  hull : Int32,
  light : Int32,
) -> Unit {
  let right = f.right()
  m.box(p.up(-0.09), 1.65, 0.035, 2.12, 0x303b40, f~)
  m.box(p.up(0.7), 1.35, 0.57, 1.9, Ink, f~)
  m.engine_deck(g, p, f, hull)
  if g.has(Flower) {
    m.box(p.add(f.mul(1.96)).up(0.88), 1.1, 0.33, 0.14, Brass, f~)
  }
  if g.has(Hearth) {
    m.box(p.sub(f.mul(2)).up(0.62), 1.2, 0.24, 0.14, Brass, f~)
  }
  for s in [-1.0, 1.0] {
    let base = p.add(right.mul(s * 1.47))
    m.belt(g, base, f, s, hull)
    if g.has(if s < 0 { Dock } else { Nose }) {
      m.box(base.up(1.36), 0.48, 0.06, 1.18, Brass, f~)
    }
    let socket = base.add(f.mul(1.85)).up(1.21)
    m.shell(socket, 0.34, 0.17, 0.22, Ink, f)
    m.box(socket.add(f.mul(0.221)), 0.208, 0.048, 0.025, light, f~)
    let bumper = p.add(right.mul(s * 0.78)).add(f.mul(1.89)).up(0.75)
    m.box(bumper, 0.16, 0.22, 0.11, 0x606263, f~)
    m.line(bumper, bumper.add(f.mul(0.14)), 0.077, Ink)
    m.line(bumper.up(0.25), bumper.add(f.mul(0.16)).up(0.25), 0.053, Brass)
    m.box(base.sub(f.mul(1.85)).up(1.22), 0.26, 0.072, 0.058, Red, f~)
    if g.has(FloatKit) {
      m.pontoon(base, f, s, g.float_extension)
    }
    if g.has(Drive) {
      let a = p.sub(f.mul(1.8)).add(right.mul(s * 0.65)).up(1.1)
      m.box(
        a,
        0.34,
        0.43,
        0.55,
        if g.has(Phoenix) {
          0xb75831
        } else {
          Slate
        },
        f~,
      )
      m.box(
        a.sub(f.mul(0.55)),
        0.27,
        0.26,
        0.08,
        if g.boost {
          Ready
        } else {
          Ink
        },
        f~,
      )
      if g.boost {
        let full = g.speed >= 31.99
        m.line(
          a,
          a.sub(
            f.mul(
              if full {
                4.2 + 0.37 * @math.sin(g.clock * 35 + s)
              } else {
                1.6
              },
            ),
          ),
          0.19,
          if full {
            0xfff3a1
          } else {
            0xf68032
          },
        )
        if full {
          for j in 0..<6 {
            let u = g.clock * 5.9 + j.to_double() / 6
            let t = u - u.floor()
            let q = a
              .sub(f.mul(3.66 + 3.6 * t))
              .up(t * t * 0.53)
              .add(right.mul(0.23 * @math.sin(u * 13 + s)))
            m.line(q, q.sub(f.mul(0.48)), 0.072 * (1.0 - t) + 0.01, Ready)
          }
        }
      }
    }
  }
}

///|
fn Mesh::machine(m : Mesh, f : Enemy, g : Game) -> Unit {
  let p = f.p
  let r = f.radius
  let c = f.center()
  let body = if f.flash > 0 {
    0xffefd9
  } else {
    match f.k {
      Scout | Interceptor | Ram => 0xd35a35
      Inspector | Guardian | Prism => 0xc3bed3
      Hunter | Dredger => 0x447978
      Repairer => 0x699782
      Guard | Bastion | Overseer => 0x879499
      _ => 0x994949
    }
  }
  let a = f.facing
  let side = a.right()
  if f.k == Sorter {
    m.sorter(f, g, if f.flash > 0 { body } else { 0x36546a })
    return
  }
  if f.k == Overseer {
    m.overseer(f, g)
    return
  }
  if f.k == Keeper {
    m.keeper(g, f)
  } else if f.k == Guardian {
    m.guardian(f, g)
  } else if f.k is (Scout | Interceptor | Ram | Turret) {
    if f.k == Turret {
      m.watch(f, body)
    } else {
      m.roller(f, body, g.time)
    }
  } else {
    m.box(p.up(0.07), r, 0.055, r, 0x333f45, f=a)
    m.tube(p.up(0.57), r, 0.48, Ink)
    m.box(c, r * 0.82, r * 0.52, r * 0.85, body, f=a)
    m.box(
      c.add(a.mul(r * 0.87)),
      r * 0.66,
      0.15,
      0.12,
      if f.warn > 0 {
        Ready
      } else {
        Red
      },
      f=a,
    )
    if f.shield {
      m.box(
        c.add(a.mul(r)),
        r,
        1.22,
        0.24,
        if f.flash > 0 {
          0xc4e9ff
        } else {
          Blue
        },
        f=a,
      )
      m.box(c.add(a.mul(r + 0.25)), r * 0.66, 0.16, 0.06, Ink, f=a)
    }
    for s in [-1.0, 1.0] {
      let flank = c.add(side.mul(s * r * 0.83))
      match f.k {
        Artillery | Siege | Miner =>
          m.line(flank, flank.add(a).up(2.3), 0.44, Slate)
        Welder | Repairer =>
          m.tube(flank, 0.42, 1.15, if f.k == Welder { Red } else { Mint })
        Inspector | Prism =>
          m.box(
            flank,
            0.68,
            r * 0.85,
            0.27,
            0xcbe4ee,
            f=dir(a.yaw() + s * 0.64),
          )
        _ => m.box(flank, 0.3, r * 0.63, 0.6, Slate, f=a)
      }
    }
    if f.k is (Sniper | Flanker | Hunter | Guard | Bastion | Skirmisher) {
      m.line(
        c.up(0.58),
        c.up(0.58).add(a.mul(if f.k == Sniper { 4.2 } else { 2.3 })),
        0.23,
        Ink,
      )
    }
  }
  if f.warn > 0 {
    m.warning(f, g)
  }
  if f.vent > 0 {
    m.ring(p.up(0.23), 6, 0.24, Red)
  }
  if f.k == Dredger && (f.attack > 0 || f.warn > 0) {
    m.intake(f)
  } else if f.attack > 0 && !f.charge() {
    m.line(
      c,
      c.add(dir(a.yaw() + 0.8 * (0.9 - f.attack)).mul(16)),
      if g.ads && g.slot != 2 {
        0.08
      } else {
        0.4
      },
      Red,
    )
  }
}

///|
/// Test the full box against the four side planes. Keep nearby off-screen
/// casters and subjects of the mirror and water passes in the shared stream.
fn Mesh::visibility(m : Mesh, center : V, half : V) -> Double {
  let d = center.sub(m.eye)
  let distance = v(
    (d.x.abs() - half.x).max(0),
    (d.y.abs() - half.y).max(0),
    (d.z.abs() - half.z).max(0),
  ).len()
  if distance < 84 {
    return 1
  }
  if distance >= 340 {
    return 0
  }
  fn outside(n : V) -> Bool {
    d.dot(n) + half.x * n.x.abs() + half.y * n.y.abs() + half.z * n.z.abs() < 0
  }
  let x = m.right.mul(m.zoom * 0.5625)
  let y = m.up.mul(m.zoom)
  if outside(m.forward.add(x)) ||
    outside(m.forward.sub(x)) ||
    outside(m.forward.add(y)) ||
    outside(m.forward.sub(y)) {
    return 0
  }
  1.0 - ramp(distance, 235, 340)
}

///|
/// Cut away the storey between the chase camera and the player.
fn Mesh::floor_coverage(m : Mesh, p : V, radius : Double) -> Double {
  let above = ramp(p.y - m.focus.y, 3, 5)
  let below = 1.0 - ramp(p.y - m.eye.y, 2, 5)
  let proximity = 1.0 -
    ramp(p.flat().sub(m.focus.flat()).len(), radius, radius + 8)
  1 - above * below * proximity
}

///|
fn Mesh::scene(m : Mesh, g : Game) -> Unit {
  // The maintenance camera looks through the floors above the workshop.
  // Draw the whole local hall, keeping props from other storeys out.
  if g.tow is Some(t) {
    m.induction_floor(g, t)
    m.tank(g)
    return
  }
  if g.link is Some(t) {
    m.carriage_floor(g, t)
    return
  }
  if g.spool is Some(_) || g.run is Some(_) {
    let p = halls[g.room].p
    m.box(p.up(-9), 79, 1, 79, 0x0c1522)
    for k in -14..<=14 {
      let axis = roads[g.room + 21].axis
      m.box(
        p.up(-8).add(axis.mul(k.to_double() * 3)),
        68,
        0.18,
        0.43,
        0x232c35,
        f=axis,
      )
    }
    m.hall(g, g.room, halls[g.room])
    if g.run is Some(_) {
      m.tank(g)
    }
    return
  }
  let floor_plan = g.ads && g.slot == 2
  m.basin()
  let crane = 1.0 - ramp(roads[12].door().sub(m.eye).len(), 96, 150)
  if crane > 0 {
    m.fade(crane).gantry(g)
  }
  for i, h in halls {
    let lot = lots[i]
    let top = h.p.y + 46
    let height = (top - lot.floor) / 2
    let reach = lot.span.max(h.radius) + 18
    let visible = m.visibility(
      v(h.p.x, top - height, h.p.z),
      v(reach, height, reach),
    )
    if visible <= 0 {
      continue
    }
    if floor_plan && h.p.y > g.p.y + 5 {
      continue
    }
    let coverage = visible * m.floor_coverage(h.p, 30)
    if coverage > 0 {
      m.fade(coverage).hall(g, i, h)
    }
  }
  for i, e in roads {
    if floor_plan && e.point(0.5).y > g.p.y + 5 {
      continue
    }
    let d = e.end.sub(e.start)
    let half = if e.bed == Lift {
      v(18, d.y.abs() / 2 + 4, 18)
    } else {
      v(d.x.abs() / 2 + 7, d.y.abs() / 2 + 12, d.z.abs() / 2 + 7)
    }
    let visible = m.visibility(e.point(0.5), half)
    if visible <= 0 {
      continue
    }
    let coverage = if e.bed == Lift {
      visible
    } else {
      visible * m.floor_coverage(e.point(0.5), 40)
    }
    if coverage > 0 {
      m.fade(coverage).road(g, i, e)
    }
  }
  for j, on in g.rec.switches {
    let p = switch_pos(j)
    let visibility = 1.0 - ramp(p.sub(m.eye).len(), 72, 112)
    if visibility > 0 {
      let m = m.fade(visibility)
      m.box(p.up(-0.8), 0.54, 1, 0.54, Slate)
      if j == 2 {
        let c = if on && g.rec.trolley < 26 { Mint } else { 0x697f8a }
        m.line(p.sub(north.mul(0.24)), p.add(north.mul(0.24)), 1.75, Ink)
        let center = p.add(north.mul(0.31))
        for k in 0..<13 {
          let a = k.to_double() * 0.32
          let b = a + 0.32
          m.line(
            center.add(v(@math.sin(a), @math.cos(a), 0)),
            center.add(v(@math.sin(b), @math.cos(b), 0)),
            0.12,
            c,
          )
        }
        m.line(center.up(1), center.add(v(0.53, 1.48, 0)), 0.11, c)
        m.line(center.up(1), center.add(v(0.53, 0.48, 0)), 0.11, c)
        continue
      }
      m.button(
        p,
        p.sub(halls[switches[j].0].p).flat().unit(),
        if on {
          Mint
        } else {
          Ready
        },
      )
    }
  }
  for b in g.blocks {
    if floor_plan && b.p.y > g.p.y + 7 {
      continue
    }
    let visibility = 1.0 - ramp(b.p.sub(m.eye).len(), 88, 132)
    if b.hp <= 0 || visibility <= 0 {
      continue
    }
    let d = b.p.sub(m.eye)
    if b.mat != Ingot &&
      b.mat != Reef &&
      d.dot(m.forward) > 0 &&
      d.dot(m.forward) < m.focus.sub(m.eye).len() &&
      d.dot(m.right).abs() < b.size.x + 1 &&
      d.dot(m.up).abs() < b.size.y + 1 {
      continue
    }
    m.fade(visibility).freight(b, g)
  }
  for f in g.foes {
    let home = halls[f.home].p
    if floor_plan && home.y > g.p.y + 5 {
      continue
    }
    let visibility = (1.0 - ramp(f.p.sub(m.eye).len(), 96, 132)) *
      m.floor_coverage(home, 30)
    if f.hp > 0 && visibility > 0 {
      m.fade(visibility).machine(f, g)
    }
  }
  for s in g.shots {
    if s.drift is Some(d) {
      m.line(
        s.p,
        s.p.sub(d.mul(1.72)),
        0.16,
        if s.locked {
          Ready
        } else {
          Rose
        },
      )
      m.ring(s.p, 0.46, 0.12, Rose)
    }
    m.box(
      s.p,
      0.21,
      0.21,
      0.21,
      if s.owner < 0 {
        Ready
      } else if s.rise > 0 {
        Blue
      } else {
        Red
      },
    )
    if s.rise > 0 {
      let remaining = (1.0 - s.age / s.time).clamp(min=0, max=1)
      let urgent = s.owner >= 0 && remaining < 0.34 && !s.mine
      m.ring(
        s.to.up(0.16),
        3,
        if urgent {
          0.19
        } else {
          0.11
        },
        if s.owner < 0 {
          Ready
        } else {
          Red
        },
      )
      if s.owner >= 0 && !s.mine && remaining > 0 {
        m.ring(
          s.to.up(0.195),
          remaining * 3,
          0.096,
          if urgent {
            Ready
          } else {
            0xe57c39
          },
        )
      }
    }
  }
  for w in g.wake {
    m.foam(w)
  }
  for fx in g.fx {
    let r = fx.size * (1 - fx.life * 2)
    m.ring(fx.p, r, fx.life, fx.color)
    for j in 0..<7 {
      let p = fx.p.add(dir(j.to_double() * 0.89).mul(r)).up(r * 0.6)
      m.box(p, fx.life, fx.life, fx.life, fx.color)
    }
  }
  for a in g.gears {
    if a.life > 3 || (a.life * 8).to_int() % 2 == 0 {
      m.tube(a.p, 0.58, 0.22, Mint)
      for k in 0..<7 {
        m.box(
          a.p.add(dir(g.time + k.to_double() * 0.9).mul(0.67)),
          0.15,
          0.25,
          0.15,
          Brass,
        )
      }
    }
  }
  if g.mode is (Play | Pause | MapView) &&
    g.drift is None &&
    g.table is None &&
    g.optics is None &&
    g.deck is None {
    let mut start = if g.ads {
      m.eye.add(m.forward.mul(0.35)).sub(m.up.mul(0.48)).add(m.right.mul(0.25))
    } else {
      g.muzzle()
    }
    for end in g.beam {
      let d = end.sub(start)
      if g.slot == 3 && (!g.held[12] || g.hot) {
        for i in 0..<32 {
          let a = start.add(d.mul(i.to_double() / 32))
          m.line(a, a.add(d.mul(0.021)), 0.038, 0xff9fb1)
        }
      } else {
        m.line(
          start,
          end,
          if g.ads {
            0.018
          } else if g.slot == 3 && g.has(Iris) {
            0.18
          } else {
            0.11
          },
          if g.slot == 1 {
            Blue
          } else {
            0xff6e99
          },
        )
      }
      let width = if g.ads { 0.039 } else { 0.18 }
      m.box(end, width, width, width, if g.slot == 1 { Blue } else { 0xffa4ad })
      start = end
    }
    if g.slot == 2 {
      let dst = g.landing()
      let mut prev = g.muzzle()
      let mut blocked = false
      for j in 1..<=48 {
        let p = arc(g.muzzle(), dst, j.to_double() / 48, 10)
        if g.terrain(p) || g.blocks.any(b => b.hit(p, 0.1)) || g.safe(p) {
          if j < 47 {
            blocked = true
            m.box(p, 0.5, 0.5, 0.5, Red)
            if g.mode == Play {
              let q = m.clip(p)
              if q.z > 0 {
                let x = 640.0 + 640.0 * q.x / q.z
                let y = 360.0 - 360.0 * q.y / q.z
                m.stroke(v(x - 9, y - 9, 0), v(x + 9, y + 9, 0), 3, Red)
                m.stroke(v(x + 9, y - 9, 0), v(x - 9, y + 9, 0), 3, Red)
              }
            }
          }
          break
        }
        if j % 2 == 0 {
          m.line(prev, p, 0.075, Ready)
        }
        prev = p
      }
      if !blocked {
        m.ring(dst.up(0.15), 3, 0.12, Ready)
      }
    }
  }
  if (g.mode != Ending || g.sequence < 9) &&
    g.spool is None &&
    g.music_roll is None {
    m.tank(g)
  }
}
