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
  let load = model.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let solution = model.solve(supports, load).unwrap()
  let tip = solution.displacement_at(1, @moonframe.Y).unwrap()
  if !@moonframe.nearly_equal(tip, -0.08) {
    abort("analytical deflection mismatch")
  }
  let balance = solution.equilibrium().unwrap()
  if !@moonframe.nearly_equal(balance.moment_origin, 0.0) {
    abort("moment imbalance")
  }
  println("education: tip_y = -0.08; analytical and equilibrium checks passed")
}
