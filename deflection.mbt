///|
/// Continuous exact Euler-Bernoulli displacement for constant member loads.
/// Unlike cubic nodal interpolation, includes the quartic load particular solution.
#derive(Debug)
pub struct Deflection {
  x : Double
  axial : Double
  transverse : Double
  rotation : Double
  global_x : Double
  global_y : Double
}

///|
pub fn Solution::deflection(
  self : Solution,
  index : Int32,
  x : Double,
) -> Result[Deflection, FrameError] {
  if index < 0 || index >= self.bars.length() {
    return Err(Invalid("deflection member out of range"))
  }
  let bar = self.bars[index]
  let l = bar.axis.length
  if !finite(x) || x < 0.0 || x > l {
    return Err(Invalid("deflection station outside member"))
  }
  let u = match self.member_displacements(index) {
    Ok(u) => u
    Err(e) => return Err(e)
  }
  let q = self.distributed[index]
  let t = x / l
  let t2 = t * t
  let t3 = t2 * t
  let h1 = 1.0 - 3.0 * t2 + 2.0 * t3
  let h2 = l * (t - 2.0 * t2 + t3)
  let h3 = 3.0 * t2 - 2.0 * t3
  let h4 = l * (-t2 + t3)
  let axial = (1.0 - t) * u[0] +
    t * u[3] +
    q.0 * x * (l - x) / (2.0 * bar.section.ea())
  let transverse = h1 * u[1] +
    h2 * u[2] +
    h3 * u[4] +
    h4 * u[5] +
    q.1 * x * x * (l - x) * (l - x) / (24.0 * bar.section.ei())
  let rotation = (-6.0 * t + 6.0 * t2) / l * u[1] +
    (1.0 - 4.0 * t + 3.0 * t2) * u[2] +
    (6.0 * t - 6.0 * t2) / l * u[4] +
    (-2.0 * t + 3.0 * t2) * u[5] +
    q.1 * x * (l - x) * (l - 2.0 * x) / (12.0 * bar.section.ei())
  let (global_x, global_y) = bar.axis.to_global(axial, transverse)
  if ![axial, transverse, rotation, global_x, global_y].all(finite) {
    return Err(Numerical("deflection recovery overflow"))
  }
  Ok({ x, axial, transverse, rotation, global_x, global_y, })
}

///|
pub fn Solution::deflection_diagram(
  self : Solution,
  index : Int32,
  intervals : Int32,
) -> Result[Array[Deflection], FrameError] {
  if index < 0 || index >= self.bars.length() {
    return Err(Invalid("deflection member out of range"))
  }
  if intervals < 1 || intervals > 4096 {
    return Err(Limit("diagram needs 1..4096 intervals"))
  }
  let l = self.bars[index].axis.length
  let out : Array[Deflection] = []
  for i in 0..<=intervals {
    let x = if i == intervals {
      l
    } else {
      l * i.to_double() / intervals.to_double()
    }
    match self.deflection(index, x) {
      Ok(f) => out.push(f)
      Err(e) => return Err(e)
    }
  }
  Ok(out)
}
