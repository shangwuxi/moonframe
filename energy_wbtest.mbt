///|
test "fixed-fixed member stores distributed-load energy despite zero nodal motion" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(1).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 0.0, -6.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  // Integral of M^2/(2EI): q^2 L^5/(1440 EI).
  let exact = 36.0 * 32.0 / (1440.0 * 400.0)
  assert_true(nearly_equal(s.member_strain_energy().unwrap(), exact))
  assert_true(nearly_equal(s.equilibrium().unwrap().strain_energy, exact))
  assert_eq(s.displacements(), [0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
}
