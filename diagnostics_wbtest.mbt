///|
test "global balance and spring strain energy" {
  let m = cantilever_model()
  m.add_spring(1, Y, 150.0).unwrap()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  let d = s.equilibrium().unwrap()
  assert_true(nearly_equal(d.force_x, 0.0))
  assert_true(nearly_equal(d.force_y, 0.0))
  assert_true(nearly_equal(d.moment_origin, 0.0))
  assert_true(d.max_free_residual < 1.0e-10)
  assert_true(nearly_equal(d.strain_energy, 0.12))
  assert_true(nearly_equal(d.spring_energy, 0.12))
  assert_true(nearly_equal(s.spring_reactions()[4], 6.0))
}
