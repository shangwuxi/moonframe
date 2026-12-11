///|
/// Validated coordinates in the global Cartesian plane.
#derive(Eq, Debug)
pub struct Point {
  x : Double
  y : Double
}

///|
pub fn Point::new(x : Double, y : Double) -> Result[Point, FrameError] {
  if !finite(x) || !finite(y) {
    Err(Invalid("node coordinates must be finite"))
  } else {
    Ok({ x, y, })
  }
}

///|
/// Local X goes from start to end; local Y is its counterclockwise normal.
#derive(Eq, Debug)
pub struct Axis {
  length : Double
  c : Double
  s : Double
}

///|
pub fn Axis::between(start : Point, end : Point) -> Result[Axis, FrameError] {
  let dx = end.x - start.x
  let dy = end.y - start.y
  let scale = dx.abs().max(dy.abs())
  if !positive(scale) {
    return Err(Invalid("coincident or overflowing member endpoints"))
  }
  let rx = dx / scale
  let ry = dy / scale
  let length = scale * (rx * rx + ry * ry).sqrt()
  if !positive(length) {
    return Err(Numerical("invalid member length"))
  }
  Ok({ length, c: dx / length, s: dy / length, })
}

///|
pub fn Axis::to_local(self : Axis, x : Double, y : Double) -> (Double, Double) {
  (self.c * x + self.s * y, -self.s * x + self.c * y)
}

///|
pub fn Axis::to_global(self : Axis, x : Double, y : Double) -> (Double, Double) {
  (self.c * x - self.s * y, self.s * x + self.c * y)
}

///|
/// Transform six global member displacements to local coordinates.
pub fn Axis::local_vector(
  self : Axis,
  vector : Array[Double],
) -> Result[Array[Double], FrameError] {
  if vector.length() != 6 {
    return Err(Invalid("member vector must have six entries"))
  }
  if !vector.all(finite) {
    return Err(Invalid("member vector must be finite"))
  }
  let (u0, v0) = self.to_local(vector[0], vector[1])
  let (u1, v1) = self.to_local(vector[3], vector[4])
  Ok([u0, v0, vector[2], u1, v1, vector[5]])
}

///|
/// Transform local generalized forces to the global coordinate system.
pub fn Axis::global_vector(
  self : Axis,
  vector : Array[Double],
) -> Result[Array[Double], FrameError] {
  if vector.length() != 6 {
    return Err(Invalid("member vector must have six entries"))
  }
  if !vector.all(finite) {
    return Err(Invalid("member vector must be finite"))
  }
  let (u0, v0) = self.to_global(vector[0], vector[1])
  let (u1, v1) = self.to_global(vector[3], vector[4])
  Ok([u0, v0, vector[2], u1, v1, vector[5]])
}
