///|
/// Cut-force convention: N tension positive, V positive upwards on left segment,
/// M sagging positive. x is measured from the member start in undeformed geometry.
#derive(Debug)
pub struct SectionForce {
  x : Double
  axial : Double
  shear : Double
  moment : Double
}

///|
pub fn Solution::section_force(
  self : Solution,
  index : Int32,
  x : Double,
) -> Result[SectionForce, FrameError] {
  if index < 0 || index >= self.bars.length() {
    return Err(Invalid("section member out of range"))
  }
  let bar = self.bars[index]
  if !finite(x) || x < 0.0 || x > bar.axis.length {
    return Err(Invalid("section station outside member"))
  }
  let f = match self.member_end_forces(index) {
    Ok(f) => f
    Err(e) => return Err(e)
  }
  let q = self.distributed[index]
  let axial = -f[0] - q.0 * x
  let shear = f[1] + q.1 * x
  let moment = -f[2] + f[1] * x + q.1 * x * x / 2.0
  if ![axial, shear, moment].all(finite) {
    return Err(Numerical("section force overflow"))
  }
  Ok({ x, axial, shear, moment, })
}

///|
/// Include equally spaced endpoints. The interval bound limits report allocations.
pub fn Solution::force_diagram(
  self : Solution,
  index : Int32,
  intervals : Int32,
) -> Result[Array[SectionForce], FrameError] {
  if index < 0 || index >= self.bars.length() {
    return Err(Invalid("diagram member out of range"))
  }
  if intervals < 1 || intervals > 4096 {
    return Err(Limit("diagram needs 1..4096 intervals"))
  }
  let l = self.bars[index].axis.length
  let out : Array[SectionForce] = []
  for i in 0..<=intervals {
    let x = if i == intervals {
      l
    } else {
      l * i.to_double() / intervals.to_double()
    }
    match self.section_force(index, x) {
      Ok(f) => out.push(f)
      Err(e) => return Err(e)
    }
  }
  Ok(out)
}

///|
/// Exact force extrema stations for a constant distributed load: endpoints and
/// the interior root of shear. No coarse sampling is used for the peak moment.
pub fn Solution::force_critical_stations(
  self : Solution,
  index : Int32,
) -> Result[Array[Double], FrameError] {
  let f = match self.member_end_forces(index) {
    Ok(f) => f
    Err(e) => return Err(e)
  }
  let l = self.bars[index].axis.length
  let qy = self.distributed[index].1
  if qy != 0.0 {
    let root = -f[1] / qy
    if root > 0.0 && root < l {
      return Ok([0.0, root, l])
    }
  }
  Ok([0.0, l])
}
