///|
test "tip spring shares transverse load in parallel" {
  let m = cantilever_model()
  // Cantilever tip stiffness is 3EI/L^3 = 150.
  m.add_spring(1, Y, 150.0).unwrap()
  let s = m.supports()
  s.fixed(0).unwrap()
  let loads = m.load_case()
  loads.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let solution = m.solve(s, loads).unwrap()
  assert_true(nearly_equal(solution.displacement_at(1, Y).unwrap(), -0.04))
  assert_true(nearly_equal(solution.reaction_at(0, Y).unwrap(), 6.0))
  assert_true(m.add_spring(1, X, -1.0) is Err(_))
}
