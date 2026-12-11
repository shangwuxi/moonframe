///|
/// Solve a dense square system using symmetric diagonal equilibration and pivoted LU.
/// Input arrays are copied. Size is bounded to 384 unknowns; singular/ill-conditioned
/// systems fail instead of returning an unstable structural solution.
pub fn solve_dense(
  matrix : Array[Double],
  rhs : Array[Double],
) -> Result[Array[Double], FrameError] {
  let n = rhs.length()
  if n == 0 {
    return Ok([])
  }
  if n > 384 {
    return Err(Limit("dense solve supports at most 384 unknowns"))
  }
  if matrix.length() != n * n {
    return Err(Invalid("matrix size does not match rhs"))
  }
  if !matrix.all(finite) || !rhs.all(finite) {
    return Err(Invalid("nonfinite system entry"))
  }
  let scale = Array::make(n, 0.0)
  for i in 0..<n {
    let mut largest = 0.0
    for j in 0..<n {
      largest = largest.max(matrix[i * n + j].abs())
    }
    if largest == 0.0 {
      return Err(Singular(i))
    }
    let d = matrix[i * n + i].abs()
    scale[i] = 1.0 / (if d > 0.0 { d } else { largest }).sqrt()
    if !positive(scale[i]) {
      return Err(Numerical("equilibration overflow"))
    }
  }
  let a = Array::make(n * n, 0.0)
  let b = Array::make(n, 0.0)
  for i in 0..<n {
    b[i] = rhs[i] * scale[i]
    for j in 0..<n {
      a[i * n + j] = matrix[i * n + j] * scale[i] * scale[j]
    }
  }
  if !a.all(finite) || !b.all(finite) {
    return Err(Numerical("scaled system overflow"))
  }
  let mut norm = 0.0
  for x in a {
    norm = norm.max(x.abs())
  }
  for k in 0..<n {
    let mut pivot = k
    for i in (k + 1)..<n {
      if a[i * n + k].abs() > a[pivot * n + k].abs() {
        pivot = i
      }
    }
    if a[pivot * n + k].abs() <= 1.0e-12 * norm {
      return Err(Singular(k))
    }
    if pivot != k {
      for j in 0..<n {
        let temp = a[k * n + j]
        a[k * n + j] = a[pivot * n + j]
        a[pivot * n + j] = temp
      }
      let temp = b[k]
      b[k] = b[pivot]
      b[pivot] = temp
    }
    for i in (k + 1)..<n {
      let factor = a[i * n + k] / a[k * n + k]
      a[i * n + k] = 0.0
      for j in (k + 1)..<n {
        a[i * n + j] -= factor * a[k * n + j]
      }
      b[i] -= factor * b[k]
    }
  }
  let x = Array::make(n, 0.0)
  for step in 0..<n {
    let i = n - step - 1
    let mut value = b[i]
    for j in (i + 1)..<n {
      value -= a[i * n + j] * x[j]
    }
    x[i] = value / a[i * n + i]
  }
  for i in 0..<n {
    x[i] *= scale[i]
  }
  if !x.all(finite) {
    return Err(Numerical("solution overflow"))
  }
  // Componentwise backward-error check, not just successful elimination.
  for i in 0..<n {
    let mut sum = 0.0
    let mut denominator = rhs[i].abs()
    for j in 0..<n {
      let term = matrix[i * n + j] * x[j]
      sum += term
      denominator += term.abs()
    }
    if !finite(sum) || !finite(denominator) {
      return Err(Numerical("residual overflow"))
    }
    if (sum - rhs[i]).abs() > 1.0e-8 * denominator.max(1.0e-300) {
      return Err(Numerical("backward residual exceeds tolerance"))
    }
  }
  Ok(x)
}
