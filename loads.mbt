///|
/// A reusable load vector for a fixed node count. Positive moments are CCW.
/// Mutations accumulate, with overflow checks before changing state.
pub struct LoadCase {
  priv forces : Array[Double]
  priv geometry : Array[(Int32, Int32, Axis)]
  priv uniform : Array[(Double, Double)]
}

///|
pub fn Model::load_case(self : Model) -> LoadCase {
  {
    forces: Array::make(self.node_count() * 3, 0.0),
    geometry: self.members.map(b => (b.start, b.end, b.axis)),
    uniform: Array::make(self.member_count(), (0.0, 0.0)),
  }
}

///|
pub fn LoadCase::node_count(self : LoadCase) -> Int32 {
  self.forces.length() / 3
}

///|
pub fn LoadCase::add_nodal(
  self : LoadCase,
  node : Int32,
  fx : Double,
  fy : Double,
  mz : Double,
) -> Result[Unit, FrameError] {
  if node < 0 || node >= self.node_count() {
    return Err(Invalid("load node out of range"))
  }
  let i = node * 3
  let x = self.forces[i] + fx
  let y = self.forces[i + 1] + fy
  let z = self.forces[i + 2] + mz
  if !finite(x) || !finite(y) || !finite(z) {
    return Err(Invalid("nonfinite nodal force or overflow"))
  }
  self.forces[i] = x
  self.forces[i + 1] = y
  self.forces[i + 2] = z
  Ok(())
}

///|
/// Defensive copy, so editing a report does not change a later solve.
pub fn LoadCase::nodal_vector(self : LoadCase) -> Array[Double] {
  self.forces.copy()
}

///|
pub fn LoadCase::scaled(
  self : LoadCase,
  factor : Double,
) -> Result[LoadCase, FrameError] {
  if !finite(factor) {
    return Err(Invalid("load scale must be finite"))
  }
  let forces = self.forces.map(x => x * factor)
  if !forces.all(finite) {
    return Err(Numerical("scaled load overflow"))
  }
  let uniform = self.uniform.map(q => (q.0 * factor, q.1 * factor))
  if !uniform.all(q => finite(q.0) && finite(q.1)) {
    return Err(Numerical("uniform load scale overflow"))
  }
  Ok({ forces, geometry: self.geometry.copy(), uniform, })
}
