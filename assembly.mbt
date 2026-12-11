///|
/// Assemble the complete unconstrained global stiffness, row-major.
/// Isolated nodes intentionally remain zero and become a singularity at solve time.
pub fn Model::stiffness(self : Model) -> Result[Array[Double], FrameError] {
  let n = self.node_count() * 3
  if n == 0 {
    return Err(Invalid("empty frame"))
  }
  let matrix = Array::make(n * n, 0.0)
  for bar in self.members {
    let kl = match element_stiffness(bar.axis, bar.section) {
      Ok(k) => k
      Err(e) => return Err(e)
    }
    let condensed = match
      condense_rotations(
        kl,
        Array::make(6, 0.0),
        bar.release_start,
        bar.release_end,
      ) {
      Ok(c) => c
      Err(e) => return Err(e)
    }
    let kg = match rotate_stiffness(bar.axis, condensed.0) {
      Ok(k) => k
      Err(e) => return Err(e)
    }
    let dofs = bar.dofs()
    for i in 0..<6 {
      for j in 0..<6 {
        matrix[dofs[i] * n + dofs[j]] += kg[i * 6 + j]
      }
    }
  }
  for (i, stiffness) in self.springs {
    matrix[i * n + i] += stiffness
  }
  if !matrix.all(finite) {
    return Err(Numerical("assembled stiffness overflow"))
  }
  Ok(matrix)
}
