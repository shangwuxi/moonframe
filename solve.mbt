///|
/// Immutable solve snapshot. Array fields are package-private; query methods copy.
pub struct Solution {
  nodes : Array[Point]
  bars : Array[Member]
  displacement : Array[Double]
  reactions : Array[Double]
  applied : Array[Double]
  stiffness : Array[Double]
  restrained : Array[Bool]
  distributed : Array[(Double, Double)]
  springs : Array[(Int32, Double)]
}

///|
pub fn Model::solve(
  self : Model,
  supports : Supports,
  loads : LoadCase,
) -> Result[Solution, FrameError] {
  let n = self.node_count() * 3
  if supports.size != n || loads.forces.length() != n {
    return Err(Invalid("topology changed since supports/load case creation"))
  }
  if loads.geometry.length() != self.member_count() {
    return Err(Invalid("member topology changed since load case creation"))
  }
  let applied = match self.effective_loads(loads) {
    Ok(f) => f
    Err(e) => return Err(e)
  }
  let k = match self.stiffness() {
    Ok(k) => k
    Err(e) => return Err(e)
  }
  let fixed = Array::make(n, false)
  let u = Array::make(n, 0.0)
  for (i, value) in supports.values {
    fixed[i] = true
    u[i] = value
  }
  let free : Array[Int32] = []
  for i in 0..<n {
    if !fixed[i] {
      free.push(i)
    }
  }
  let nf = free.length()
  let reduced = Array::make(nf * nf, 0.0)
  let rhs = Array::make(nf, 0.0)
  for i in 0..<nf {
    let row = free[i]
    rhs[i] = applied[row]
    for j in 0..<n {
      if fixed[j] {
        rhs[i] -= k[row * n + j] * u[j]
      }
    }
    for j in 0..<nf {
      reduced[i * nf + j] = k[row * n + free[j]]
    }
  }
  let uf = match solve_dense(reduced, rhs) {
    Ok(x) => x
    Err(e) => return Err(e)
  }
  for i in 0..<nf {
    u[free[i]] = uf[i]
  }
  let residual = Array::make(n, 0.0)
  for i in 0..<n {
    let mut r = -applied[i]
    for j in 0..<n {
      r += k[i * n + j] * u[j]
    }
    residual[i] = r
  }
  if !residual.all(finite) {
    return Err(Numerical("reaction overflow"))
  }
  Ok({
    nodes: self.nodes.copy(),
    bars: self.members.copy(),
    displacement: u,
    reactions: residual,
    applied,
    stiffness: k,
    restrained: fixed,
    distributed: loads.uniform.copy(),
    springs: self.springs.copy(),
  })
}

///|
pub fn Solution::displacements(self : Solution) -> Array[Double] {
  self.displacement.copy()
}

///|
pub fn Solution::reaction_vector(self : Solution) -> Array[Double] {
  self.reactions.copy()
}

///|
pub fn Solution::displacement_at(
  self : Solution,
  node : Int32,
  dof : Dof,
) -> Result[Double, FrameError] {
  if node < 0 || node >= self.nodes.length() {
    return Err(Invalid("solution node out of range"))
  }
  Ok(self.displacement[node * 3 + dof.offset()])
}

///|
pub fn Solution::reaction_at(
  self : Solution,
  node : Int32,
  dof : Dof,
) -> Result[Double, FrameError] {
  if node < 0 || node >= self.nodes.length() {
    return Err(Invalid("solution node out of range"))
  }
  Ok(self.reactions[node * 3 + dof.offset()])
}
