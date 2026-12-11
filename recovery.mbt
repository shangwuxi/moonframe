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
  let u = match bar.axis.local_vector(values) {
    Ok(u) => u
    Err(e) => return Err(e)
  }
  let released : Array[Int32] = []
  if bar.release_start {
    released.push(2)
  }
  if bar.release_end {
    released.push(5)
  }
  if released.is_empty() {
    return Ok(u)
  }
  let k = match element_stiffness(bar.axis, bar.section) {
    Ok(k) => k
    Err(e) => return Err(e)
  }
  let q = self.distributed[index]
  let f = match uniform_vector(bar.axis, q.0, q.1) {
    Ok(f) => f
    Err(e) => return Err(e)
  }
  let nr = released.length()
  let rr = Array::make(nr * nr, 0.0)
  let rhs = Array::make(nr, 0.0)
  for i in 0..<nr {
    let row = released[i]
    rhs[i] = f[row]
    for j in 0..<6 {
      if !released.contains(j) {
        rhs[i] -= k[row * 6 + j] * u[j]
      }
    }
    for j in 0..<nr {
      rr[i * nr + j] = k[row * 6 + released[j]]
    }
  }
  let rotations = match solve_dense(rr, rhs) {
    Ok(x) => x
    Err(e) => return Err(e)
  }
  for i in 0..<nr {
    u[released[i]] = rotations[i]
  }
  Ok(u)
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
