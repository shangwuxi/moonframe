///|
/// Member-local displacements at its two nodes, in the six-DOF element order.
pub fn Solution::member_displacements(
  self : Solution,
  index : Int32,
) -> Result[Array[Double], FrameError] {
  if index < 0 || index >= self.bars.length() {
    return Err(Invalid("solution member out of range"))
  }
  let bar = self.bars[index]
  let values = bar.dofs().map(i => self.displacement[i])
  bar.axis.local_vector(values)
}

///|
/// End forces exerted by joints on the member, in LOCAL axes, after subtracting
/// its equivalent distributed loads. The two end face conventions are opposite.
pub fn Solution::member_end_forces(
  self : Solution,
  index : Int32,
) -> Result[Array[Double], FrameError] {
  let u = match self.member_displacements(index) {
    Ok(u) => u
    Err(e) => return Err(e)
  }
  let bar = self.bars[index]
  let k = match element_stiffness(bar.axis, bar.section) {
    Ok(k) => k
    Err(e) => return Err(e)
  }
  let q = self.distributed[index]
  let f = match uniform_vector(bar.axis, q.0, q.1) {
    Ok(f) => f
    Err(e) => return Err(e)
  }
  let forces = Array::make(6, 0.0)
  for i in 0..<6 {
    forces[i] = -f[i]
    for j in 0..<6 {
      forces[i] += k[i * 6 + j] * u[j]
    }
  }
  if !forces.all(finite) {
    return Err(Numerical("member force overflow"))
  }
  Ok(forces)
}
