///|
/// Extremal value with the contributing zero-based case index.
#derive(Debug)
pub struct Extreme {
  value : Double
  case_index : Int32
}

///|
#derive(Debug)
pub struct Range {
  minimum : Extreme
  maximum : Extreme
}

///|
#derive(Debug)
pub struct ForceEnvelope {
  x : Double
  axial : Range
  shear : Range
  moment : Range
}

///|
/// Envelopes are pointwise, not a single physically simultaneous force state.
/// Geometry, member properties and releases must match; supports may differ.
pub fn force_envelope(
  solutions : Array[Solution],
  index : Int32,
  stations : Array[Double],
) -> Result[Array[ForceEnvelope], FrameError] {
  if solutions.is_empty() {
    return Err(Invalid("envelope requires solutions"))
  }
  if solutions.length() > 256 ||
    stations.length() > 4097 ||
    solutions.length() * stations.length() > 65536 {
    return Err(Limit("envelope case/station budget exceeded"))
  }
  let base = solutions[0]
  if index < 0 || index >= base.bars.length() {
    return Err(Invalid("envelope member out of range"))
  }
  let b = base.bars[index]
  for solution in solutions {
    if solution.nodes != base.nodes ||
      solution.bars.length() != base.bars.length() {
      return Err(Invalid("envelope model geometry differs"))
    }
    for i in 0..<base.bars.length() {
      let x = solution.bars[i]
      let y = base.bars[i]
      if x.start != y.start ||
        x.end != y.end ||
        x.axis != y.axis ||
        x.section != y.section ||
        x.release_start != y.release_start ||
        x.release_end != y.release_end {
        return Err(Invalid("envelope model members differ"))
      }
    }
  }
  let out : Array[ForceEnvelope] = []
  for x in stations {
    if !finite(x) || x < 0.0 || x > b.axis.length {
      return Err(Invalid("envelope station outside member"))
    }
    let lows = Array::make(3, Extreme::{ value: 0.0, case_index: 0, })
    let highs = lows.copy()
    for case_index in 0..<solutions.length() {
      let f = match solutions[case_index].section_force(index, x) {
        Ok(f) => f
        Err(e) => return Err(e)
      }
      let values = [f.axial, f.shear, f.moment]
      for i in 0..<3 {
        let value = values[i]
        if case_index == 0 || value < lows[i].value {
          lows[i] = { value, case_index, }
        }
        if case_index == 0 || value > highs[i].value {
          highs[i] = { value, case_index, }
        }
      }
    }
    out.push({
      x,
      axial: { minimum: lows[0], maximum: highs[0], },
      shear: { minimum: lows[1], maximum: highs[1], },
      moment: { minimum: lows[2], maximum: highs[2], },
    })
  }
  Ok(out)
}
