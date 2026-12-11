///|
test "cantilever tip load analytical displacement rotation and reactions" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let loads = m.load_case()
  loads.add_nodal(1, 3.0, -12.0, 0.0).unwrap()
  let s = m.solve(supports, loads).unwrap()
  assert_true(nearly_equal(s.displacement_at(1, X).unwrap(), 0.02))
  assert_true(
    nearly_equal(s.displacement_at(1, Y).unwrap(), -12.0 * 8.0 / 1200.0),
  )
  assert_true(
    nearly_equal(s.displacement_at(1, Rz).unwrap(), -12.0 * 4.0 / 800.0),
  )
  assert_true(nearly_equal(s.reaction_at(0, X).unwrap(), -3.0))
  assert_true(nearly_equal(s.reaction_at(0, Y).unwrap(), 12.0))
  assert_true(nearly_equal(s.reaction_at(0, Rz).unwrap(), 24.0))
  assert_true(m.solve(m.supports(), loads) is Err(Singular(_)))
}

///|
test "fully prescribed settlement transfers exact axial reaction" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.prescribe(1, X, 0.01).unwrap()
  supports.prescribe(1, Y, 0.0).unwrap()
  supports.prescribe(1, Rz, 0.0).unwrap()
  let s = m.solve(supports, m.load_case()).unwrap()
  assert_true(nearly_equal(s.reaction_at(0, X).unwrap(), -1.5))
  assert_true(nearly_equal(s.reaction_at(1, X).unwrap(), 1.5))
}
