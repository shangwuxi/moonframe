///|
/// Equilibrium diagnostics: positive ground-on-structure reaction convention.
#derive(Debug)
pub struct Equilibrium {
  force_x : Double
  force_y : Double
  moment_origin : Double
  max_free_residual : Double
  strain_energy : Double
  spring_energy : Double
}

///|
/// Spring reaction vector (ground on structure). Prescribed reactions from
/// reaction_vector exclude these; summing both closes global equilibrium.
pub fn Solution::spring_reactions(self : Solution) -> Array[Double] {
  let vector = Array::make(self.displacement.length(), 0.0)
  for (i, k) in self.springs {
    vector[i] -= k * self.displacement[i]
  }
  vector
}

///|
pub fn Solution::equilibrium(
  self : Solution,
) -> Result[Equilibrium, FrameError] {
  let n = self.displacement.length()
  let ground = self.spring_reactions()
  let mut fx = 0.0
  let mut fy = 0.0
  let mut moment = 0.0
  let mut max_residual = 0.0
  let mut total_energy = 0.0
  let mut spring_energy = 0.0
  for (i, k) in self.springs {
    spring_energy += 0.5 * k * self.displacement[i] * self.displacement[i]
  }
  for i in 0..<n {
    if !self.restrained[i] {
      max_residual = max_residual.max(self.reactions[i].abs())
    }
    for j in 0..<n {
      total_energy += 0.5 *
        self.displacement[i] *
        self.stiffness[i * n + j] *
        self.displacement[j]
    }
  }
  for node in 0..<self.nodes.length() {
    let i = node * 3
    let rx = if self.restrained[i] { self.reactions[i] } else { 0.0 }
    let ry = if self.restrained[i + 1] { self.reactions[i + 1] } else { 0.0 }
    let rz = if self.restrained[i + 2] { self.reactions[i + 2] } else { 0.0 }
    let x = self.applied[i] + ground[i] + rx
    let y = self.applied[i + 1] + ground[i + 1] + ry
    fx += x
    fy += y
    moment += self.applied[i + 2] +
      ground[i + 2] +
      rz +
      self.nodes[node].x * y -
      self.nodes[node].y * x
  }
  let strain_energy = total_energy - spring_energy
  if ![fx, fy, moment, max_residual, strain_energy, spring_energy].all(finite) {
    return Err(Numerical("diagnostic accumulation overflow"))
  }
  Ok({
    force_x: fx,
    force_y: fy,
    moment_origin: moment,
    max_free_residual: max_residual,
    strain_energy,
    spring_energy,
  })
}
