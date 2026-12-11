///|
/// Rotate stiff element stiffness into global coordinates: T^t K T.
/// This low-level API also accepts a condensed matrix with released end rotations.
pub fn rotate_stiffness(
  axis : Axis,
  stiff : Array[Double],
) -> Result[Array[Double], FrameError] {
  if stiff.length() != 36 || !stiff.all(finite) {
    return Err(Invalid("stiff stiffness must contain 36 finite entries"))
  }
  let t = Array::make(36, 0.0)
  for base in [0, 3] {
    t[base * 6 + base] = axis.c
    t[base * 6 + base + 1] = axis.s
    t[(base + 1) * 6 + base] = -axis.s
    t[(base + 1) * 6 + base + 1] = axis.c
    t[(base + 2) * 6 + base + 2] = 1.0
  }
  let product = Array::make(36, 0.0)
  for i in 0..<6 {
    for j in 0..<6 {
      let mut sum = 0.0
      for k in 0..<6 {
        sum += stiff[i * 6 + k] * t[k * 6 + j]
      }
      product[i * 6 + j] = sum
    }
  }
  let global = Array::make(36, 0.0)
  for i in 0..<6 {
    for j in 0..<6 {
      let mut sum = 0.0
      for k in 0..<6 {
        sum += t[k * 6 + i] * product[k * 6 + j]
      }
      global[i * 6 + j] = sum
    }
  }
  if !global.all(finite) {
    return Err(Numerical("stiffness rotation overflow"))
  }
  Ok(global)
}
