///|
/// Recoverable modelling or numerical error; no unchecked indexing is public.
#derive(Eq, Debug)
pub(all) enum FrameError {
  Invalid(String)
  Singular(Int32)
  Numerical(String)
  Limit(String)
}

///|
/// Three planar degrees of freedom: global translation X/Y and counterclockwise rotation.
#derive(Eq, Debug)
pub(all) enum Dof {
  X
  Y
  Rz
}

///|
pub fn Dof::offset(self : Dof) -> Int32 {
  match self {
    X => 0
    Y => 1
    Rz => 2
  }
}

///|
/// Isotropic axial/flexural properties, with consistent user-selected units.
#derive(Eq, Debug)
pub struct Section {
  young : Double
  area : Double
  inertia : Double
}

///|
pub fn Section::new(
  young : Double,
  area : Double,
  inertia : Double,
) -> Result[Section, FrameError] {
  if !positive(young) || !positive(area) || !positive(inertia) {
    return Err(Invalid("E, A and I must be finite and strictly positive"))
  }
  if !finite(young * area) || !finite(young * inertia) {
    return Err(Numerical("section rigidity overflow"))
  }
  Ok({ young, area, inertia, })
}

///|
pub fn Section::ea(self : Section) -> Double {
  self.young * self.area
}

///|
pub fn Section::ei(self : Section) -> Double {
  self.young * self.inertia
}

///|
fn finite(x : Double) -> Bool {
  x.is_finite()
}

///|
fn positive(x : Double) -> Bool {
  finite(x) && x > 0.0
}

///|
/// Scale-aware comparison for independent equilibrium and analytical checks.
pub fn nearly_equal(
  a : Double,
  b : Double,
  atol~ : Double = 1.0e-10,
  rtol~ : Double = 1.0e-9,
) -> Bool {
  finite(a) &&
  finite(b) &&
  finite(atol) &&
  finite(rtol) &&
  atol >= 0.0 &&
  rtol >= 0.0 &&
  (a - b).abs() <= atol + rtol * a.abs().max(b.abs())
}
