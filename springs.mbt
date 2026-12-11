///|
/// Add a zero-reference elastic spring to ground. Repeated calls add in parallel.
/// Spring ground reactions are reported separately from prescribed reactions.
pub fn Model::add_spring(
  self : Model,
  node : Int32,
  dof : Dof,
  stiffness : Double,
) -> Result[Unit, FrameError] {
  if node < 0 || node >= self.node_count() || !positive(stiffness) {
    return Err(
      Invalid("spring requires a valid node and positive finite stiffness"),
    )
  }
  let index = node * 3 + dof.offset()
  let mut total = stiffness
  for (i, k) in self.springs {
    if i == index {
      total += k
    }
  }
  if !finite(total) {
    return Err(Numerical("parallel spring stiffness overflow"))
  }
  if self.springs.length() >= 384 {
    return Err(Limit("at most 384 springs"))
  }
  self.springs.push((index, stiffness))
  Ok(())
}
