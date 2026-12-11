///|
/// Consistent local nodal vector for constant axial/transverse force per length.
pub fn uniform_vector(
  axis : Axis,
  qx : Double,
  qy : Double,
) -> Result[Array[Double], FrameError] {
  let l = axis.length
  let fx = qx * l / 2.0
  let fy = qy * l / 2.0
  let moment = qy * l * l / 12.0
  let vector = [fx, fy, moment, fx, fy, -moment]
  if !vector.all(finite) {
    return Err(Numerical("uniform load overflow"))
  }
  Ok(vector)
}

///|
/// Add constant distributed force in member-local axes, checking its equivalent
/// vector before mutating. Multiple loads on the same member accumulate.
pub fn LoadCase::add_uniform(
  self : LoadCase,
  index : Int32,
  qx : Double,
  qy : Double,
) -> Result[Unit, FrameError] {
  if index < 0 || index >= self.uniform.length() {
    return Err(Invalid("uniform load member out of range"))
  }
  let old = self.uniform[index]
  let x = old.0 + qx
  let y = old.1 + qy
  let axis = self.geometry[index].2
  match uniform_vector(axis, x, y) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  if !finite(x) || !finite(y) {
    return Err(Invalid("uniform intensity must be finite"))
  }
  self.uniform[index] = (x, y)
  Ok(())
}

///|
/// Global force-per-length components; no angle convention is required by callers.
pub fn LoadCase::add_uniform_global(
  self : LoadCase,
  index : Int32,
  gx : Double,
  gy : Double,
) -> Result[Unit, FrameError] {
  if index < 0 || index >= self.geometry.length() {
    return Err(Invalid("uniform load member out of range"))
  }
  let (qx, qy) = self.geometry[index].2.to_local(gx, gy)
  self.add_uniform(index, qx, qy)
}

///|
/// Global assembled external force vector, including consistent distributed loads.
pub fn LoadCase::equivalent_vector(
  self : LoadCase,
) -> Result[Array[Double], FrameError] {
  let vector = self.forces.copy()
  for index in 0..<self.uniform.length() {
    let (a, b, axis) = self.geometry[index]
    let q = self.uniform[index]
    let f = match uniform_vector(axis, q.0, q.1) {
      Ok(f) => f
      Err(e) => return Err(e)
    }
    let g = match axis.global_vector(f) {
      Ok(g) => g
      Err(e) => return Err(e)
    }
    let dofs = [a * 3, a * 3 + 1, a * 3 + 2, b * 3, b * 3 + 1, b * 3 + 2]
    for i in 0..<6 {
      vector[dofs[i]] += g[i]
    }
  }
  if !vector.all(finite) {
    return Err(Numerical("assembled load overflow"))
  }
  Ok(vector)
}
