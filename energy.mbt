///|
/// Physical member strain energy including the distributed-load particular field,
/// not just 1/2 u^t K u. Three-point Gauss integration is exact for N^2 and M^2
/// (polynomial degrees 2 and 4) under the supported uniform load model.
pub fn Solution::member_strain_energy(
  self : Solution,
) -> Result[Double, FrameError] {
  let root = (3.0 / 5.0).sqrt()
  let abscissae = [-root, 0.0, root]
  let weights = [5.0 / 9.0, 8.0 / 9.0, 5.0 / 9.0]
  let mut energy = 0.0
  for index in 0..<self.bars.length() {
    let bar = self.bars[index]
    for i in 0..<3 {
      let x = bar.axis.length * (1.0 + abscissae[i]) / 2.0
      let f = match self.section_force(index, x) {
        Ok(f) => f
        Err(e) => return Err(e)
      }
      let density = f.axial * f.axial / bar.section.ea() +
        f.moment * f.moment / bar.section.ei()
      energy += weights[i] * bar.axis.length * density / 4.0
    }
  }
  if !finite(energy) {
    return Err(Numerical("strain energy overflow"))
  }
  Ok(energy)
}
