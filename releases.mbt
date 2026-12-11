///|
/// Condense member-end rotations using Kaa - Kar Krr^-1 Kra and the same load
/// transformation. The returned 6x6 matrix retains zero rows at released DOFs.
/// Uses original stiffness throughout, so double releases are not order dependent.
pub fn condense_rotations(
  stiffness : Array[Double],
  load : Array[Double],
  start : Bool,
  end : Bool,
) -> Result[(Array[Double], Array[Double]), FrameError] {
  if stiffness.length() != 36 ||
    load.length() != 6 ||
    !stiffness.all(finite) ||
    !load.all(finite) {
    return Err(
      Invalid("condensation requires finite 6x6 stiffness and six forces"),
    )
  }
  let released : Array[Int32] = []
  if start {
    released.push(2)
  }
  if end {
    released.push(5)
  }
  if released.is_empty() {
    return Ok((stiffness.copy(), load.copy()))
  }
  let nr = released.length()
  let rr = Array::make(nr * nr, 0.0)
  let fr = Array::make(nr, 0.0)
  for i in 0..<nr {
    fr[i] = load[released[i]]
    for j in 0..<nr {
      rr[i * nr + j] = stiffness[released[i] * 6 + released[j]]
    }
  }
  let load_rotation = match solve_dense(rr, fr) {
    Ok(x) => x
    Err(e) => return Err(e)
  }
  let coupling : Array[Array[Double]] = []
  for j in 0..<6 {
    let rhs = released.map(r => stiffness[r * 6 + j])
    match solve_dense(rr, rhs) {
      Ok(x) => coupling.push(x)
      Err(e) => return Err(e)
    }
  }
  let kc = stiffness.copy()
  let fc = load.copy()
  for i in 0..<6 {
    if released.contains(i) {
      fc[i] = 0.0
      for j in 0..<6 {
        kc[i * 6 + j] = 0.0
      }
    } else {
      for r in 0..<nr {
        fc[i] -= stiffness[i * 6 + released[r]] * load_rotation[r]
      }
      for j in 0..<6 {
        if released.contains(j) {
          kc[i * 6 + j] = 0.0
        } else {
          for r in 0..<nr {
            kc[i * 6 + j] -= stiffness[i * 6 + released[r]] * coupling[j][r]
          }
        }
      }
    }
  }
  if !kc.all(finite) || !fc.all(finite) {
    return Err(Numerical("release condensation overflow"))
  }
  Ok((kc, fc))
}

///|
/// Release a member rotational connection without releasing node translations.
/// A node with no connected rotational stiffness remains a mechanism unless its
/// unused rotational DOF is explicitly restrained; no hidden automatic pinning.
pub fn Model::release(
  self : Model,
  index : Int32,
  start : Bool,
  end : Bool,
) -> Result[Unit, FrameError] {
  if index < 0 || index >= self.members.length() {
    return Err(Invalid("release member out of range"))
  }
  let bar = self.members[index]
  self.members[index] = { ..bar, release_start: start, release_end: end, }
  Ok(())
}

///|
/// Assembled equivalent force after member-release condensation.
pub fn Model::effective_loads(
  self : Model,
  loads : LoadCase,
) -> Result[Array[Double], FrameError] {
  if loads.geometry.length() != self.member_count() ||
    loads.forces.length() != self.node_count() * 3 {
    return Err(Invalid("load topology differs from model"))
  }
  let out = loads.forces.copy()
  for index in 0..<self.member_count() {
    let bar = self.members[index]
    if loads.geometry[index] != (bar.start, bar.end, bar.axis) {
      return Err(Invalid("load member geometry differs from model"))
    }
    let k = match element_stiffness(bar.axis, bar.section) {
      Ok(k) => k
      Err(e) => return Err(e)
    }
    let q = loads.uniform[index]
    let f = match uniform_vector(bar.axis, q.0, q.1) {
      Ok(f) => f
      Err(e) => return Err(e)
    }
    let condensed = match
      condense_rotations(k, f, bar.release_start, bar.release_end) {
      Ok(c) => c
      Err(e) => return Err(e)
    }
    let global_force = match bar.axis.global_vector(condensed.1) {
      Ok(g) => g
      Err(e) => return Err(e)
    }
    let dofs = bar.dofs()
    for i in 0..<6 {
      out[dofs[i]] += global_force[i]
    }
  }
  if !out.all(finite) {
    return Err(Numerical("effective load overflow"))
  }
  Ok(out)
}
