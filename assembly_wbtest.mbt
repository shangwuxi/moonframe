///|
fn cantilever_model() -> Model {
  let m = Model::new()
  ignore(m.add_node(0.0, 0.0).unwrap())
  ignore(m.add_node(2.0, 0.0).unwrap())
  ignore(m.add_member(0, 1, Section::new(100.0, 3.0, 4.0).unwrap()).unwrap())
  m
}

///|
test "global assembly equals single element and sums shared nodes" {
  let m = cantilever_model()
  let k = m.stiffness().unwrap()
  let bar = m.get_member(0).unwrap()
  assert_eq(k, element_stiffness(bar.axis, bar.section).unwrap())
  ignore(m.add_member(0, 1, bar.section).unwrap())
  assert_eq(m.stiffness().unwrap()[0], 2.0 * k[0])
  assert_true(Model::new().stiffness() is Err(_))
}
