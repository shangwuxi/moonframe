///|
test "fixed-fixed midspan exact quartic displacement and axial particular term" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(1).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 4.0, -6.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  let d = s.deflection(0, 1.0).unwrap()
  assert_true(nearly_equal(d.transverse, -6.0 * 16.0 / (384.0 * 400.0)))
  assert_true(nearly_equal(d.axial, 4.0 / (2.0 * 300.0)))
  assert_true(nearly_equal(d.rotation, 0.0))
  assert_true(nearly_equal(s.deflection(0, 2.0).unwrap().transverse, 0.0))
  assert_eq(s.deflection_diagram(0, 10).unwrap().length(), 11)
}
