///|
test "nodal accumulation scale snapshots and atomic rejection" {
  let m = Model::new()
  ignore(m.add_node(0.0, 0.0).unwrap())
  let c = m.load_case()
  c.add_nodal(0, 1.0, 2.0, 3.0).unwrap()
  c.add_nodal(0, 2.0, 0.0, -1.0).unwrap()
  assert_eq(c.nodal_vector(), [3.0, 2.0, 2.0])
  let vector = c.nodal_vector()
  vector[0] = 9.0
  assert_eq(c.nodal_vector()[0], 3.0)
  assert_eq(c.scaled(-2.0).unwrap().nodal_vector(), [-6.0, -4.0, -4.0])
  assert_true(c.add_nodal(1, 0.0, 0.0, 0.0) is Err(_))
}
