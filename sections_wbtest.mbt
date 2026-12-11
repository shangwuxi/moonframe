///|
test "simply supported beam has exact shear and sagging parabola" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.prescribe(0, X, 0.0).unwrap()
  supports.prescribe(0, Y, 0.0).unwrap()
  supports.prescribe(1, Y, 0.0).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 0.0, -6.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  let f = s.section_force(0, 1.0).unwrap()
  assert_true(nearly_equal(f.moment, 3.0))
  assert_true(nearly_equal(f.shear, 0.0))
  assert_true(nearly_equal(s.section_force(0, 2.0).unwrap().moment, 0.0))
  assert_eq(s.force_critical_stations(0).unwrap(), [0.0, 1.0, 2.0])
  assert_eq(s.force_diagram(0, 4).unwrap().length(), 5)
  assert_true(s.force_diagram(0, 0) is Err(_))
  assert_true(s.section_force(0, -0.1) is Err(_))
}
