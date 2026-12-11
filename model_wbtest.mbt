///|
test "model topology validation and failure atomicity" {
  let model = Model::new()
  let a = model.add_node(0.0, 0.0).unwrap()
  let b = model.add_node(2.0, 0.0).unwrap()
  let section = Section::new(1.0, 1.0, 1.0).unwrap()
  assert_true(model.add_member(a, a, section) is Err(_))
  assert_true(model.add_member(a, 10, section) is Err(_))
  assert_eq(model.member_count(), 0)
  assert_eq(model.add_member(a, b, section).unwrap(), 0)
  assert_eq(model.get_member(0).unwrap().dofs(), [0, 1, 2, 3, 4, 5])
  assert_true(model.node(-1) is Err(_))
}
