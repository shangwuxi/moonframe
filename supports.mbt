///|
/// Prescribed translations/rotations. Nonzero values model support settlements.
pub struct Supports {
  priv size : Int32
  priv values : Array[(Int32, Double)]
}

///|
pub fn Model::supports(self : Model) -> Supports {
  { size: self.node_count() * 3, values: [], }
}

///|
pub fn Supports::prescribe(
  self : Supports,
  node : Int32,
  dof : Dof,
  value : Double,
) -> Result[Unit, FrameError] {
  if node < 0 || node >= self.size / 3 || !finite(value) {
    return Err(Invalid("invalid prescribed degree of freedom or value"))
  }
  let index = node * 3 + dof.offset()
  for (old, settlement) in self.values {
    if old == index {
      if settlement == value {
        return Ok(())
      }
      return Err(Invalid("conflicting support prescriptions"))
    }
  }
  self.values.push((index, value))
  Ok(())
}

///|
/// Fix all three DOFs atomically. Does not silently overwrite a settlement.
pub fn Supports::fixed(
  self : Supports,
  node : Int32,
) -> Result[Unit, FrameError] {
  if node < 0 || node >= self.size / 3 {
    return Err(Invalid("support node out of range"))
  }
  for (i, value) in self.values {
    if i / 3 == node && value != 0.0 {
      return Err(Invalid("fixed support conflicts with settlement"))
    }
  }
  for dof in [X, Y, Rz] {
    match self.prescribe(node, dof, 0.0) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  Ok(())
}

///|
pub fn Supports::entries(self : Supports) -> Array[(Int32, Double)] {
  self.values.copy()
}
