///|
test "settlement and fixed support conflict is atomic" {
  let m = Model::new()
  ignore(m.add_node(0.0, 0.0).unwrap())
  let s = m.supports()
  s.prescribe(0, Y, 0.01).unwrap()
  assert_true(s.fixed(0) is Err(_))
  assert_eq(s.entries().length(), 1)
  s.prescribe(0, X, 0.0).unwrap()
  s.prescribe(0, X, 0.0).unwrap()
  assert_eq(s.entries().length(), 2)
  assert_true(s.prescribe(0, Y, 0.0) is Err(_))
}
