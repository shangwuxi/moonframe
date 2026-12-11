///|
/// Row-major 6x6 Euler-Bernoulli element stiffness in local coordinates.
/// Order: u0, v0, rz0, u1, v1, rz1. Positive rotations are counterclockwise.
pub fn element_stiffness(
  axis : Axis,
  section : Section,
) -> Result[Array[Double], FrameError] {
  let l = axis.length
  let a = section.ea() / l
  let b = 12.0 * section.ei() / l / l / l
  let c = 6.0 * section.ei() / l / l
  let d = 4.0 * section.ei() / l
  let e = 2.0 * section.ei() / l
  if !positive(a) ||
    !positive(b) ||
    !positive(c) ||
    !positive(d) ||
    !positive(e) {
    return Err(Numerical("member stiffness overflow or underflow"))
  }
  Ok([
    a,
    0.0,
    0.0,
    -a,
    0.0,
    0.0,
    0.0,
    b,
    c,
    0.0,
    -b,
    c,
    0.0,
    c,
    d,
    0.0,
    -c,
    e,
    -a,
    0.0,
    0.0,
    a,
    0.0,
    0.0,
    0.0,
    -b,
    -c,
    0.0,
    b,
    -c,
    0.0,
    c,
    e,
    0.0,
    -c,
    d,
  ])
}
