///|
/// Linear combination of load cases tied to identical oriented member geometry.
/// Rejects merely size-compatible cases from a different topology.
pub fn combine(
  cases : Array[(Double, LoadCase)],
) -> Result[LoadCase, FrameError] {
  if cases.is_empty() {
    return Err(Invalid("combination requires at least one case"))
  }
  if cases.length() > 256 {
    return Err(Limit("at most 256 combination terms"))
  }
  let base = cases[0].1
  let out = match base.scaled(0.0) {
    Ok(c) => c
    Err(e) => return Err(e)
  }
  for (factor, load) in cases {
    if !finite(factor) {
      return Err(Invalid("combination factor must be finite"))
    }
    if load.forces.length() != base.forces.length() ||
      load.geometry != base.geometry {
      return Err(Invalid("combination topology mismatch"))
    }
    for i in 0..<out.forces.length() {
      out.forces[i] += factor * load.forces[i]
    }
    for i in 0..<out.uniform.length() {
      let a = out.uniform[i]
      let b = load.uniform[i]
      out.uniform[i] = (a.0 + factor * b.0, a.1 + factor * b.1)
    }
  }
  if !out.forces.all(finite) ||
    !out.uniform.all(q => finite(q.0) && finite(q.1)) {
    return Err(Numerical("combination overflow"))
  }
  match out.equivalent_vector() {
    Err(e) => Err(e)
    Ok(_) => Ok(out)
  }
}
