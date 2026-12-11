///|
test "double-hinged member condensation preserves resultant and zero moments" {
  let axis = axis_test(2.0)
  let k = element_stiffness(axis, Section::new(100.0, 3.0, 4.0).unwrap()).unwrap()
  let f = uniform_vector(axis, 0.0, -6.0).unwrap()
  let (kc, fc) = condense_rotations(k, f, true, true).unwrap()
  assert_true(nearly_equal(fc[1], -6.0))
  assert_true(nearly_equal(fc[4], -6.0))
  assert_eq(fc[2], 0.0)
  assert_eq(fc[5], 0.0)
  for i in 0..<6 {
    assert_eq(kc[2 * 6 + i], 0.0)
    assert_eq(kc[5 * 6 + i], 0.0)
  }
  let m = cantilever_model()
  m.release(0, false, true).unwrap()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.prescribe(1, Rz, 0.0).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  assert_true(nearly_equal(s.displacement_at(1, Y).unwrap(), -0.08))
}
