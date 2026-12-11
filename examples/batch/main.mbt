///|
fn build() -> @moonframe.Model {
  let model = @moonframe.Model::new()
  ignore(model.add_node(0.0, 0.0).unwrap())
  ignore(model.add_node(2.0, 0.0).unwrap())
  ignore(
    model
    .add_member(0, 1, @moonframe.Section::new(100.0, 3.0, 4.0).unwrap())
    .unwrap(),
  )
  model
}

///|
fn main {
  let model = build()
  let supports = model.supports()
  supports.fixed(0).unwrap()
  let dead = model.load_case()
  dead.add_uniform(0, 0.0, -6.0).unwrap()
  let wind = model.load_case()
  wind.add_nodal(1, 0.0, 8.0, 0.0).unwrap()
  let a = @moonframe.combine([(1.2, dead), (1.5, wind)]).unwrap()
  let b = @moonframe.combine([(1.0, dead), (-1.0, wind)]).unwrap()
  let sa = model.solve(supports, a).unwrap()
  let sb = model.solve(supports, b).unwrap()
  let envelope = @moonframe.force_envelope([sa, sb], 0, [0.0, 1.0, 2.0]).unwrap()
  if envelope.length() != 3 {
    abort("envelope mismatch")
  }
  if envelope[0].moment.minimum.case_index ==
    envelope[0].moment.maximum.case_index {
    abort("case attribution mismatch")
  }
  println("batch: 2 combinations; 3 station envelopes with controlling cases")
}
