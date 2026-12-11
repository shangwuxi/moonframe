///|
test "released rotations recover member slope rather than constrained joint rotation" {
  let m = cantilever_model()
  m.release(0, true, true).unwrap()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(1).unwrap()
  let loads = m.load_case()
  loads.add_uniform(0, 0.0, -6.0).unwrap()
  let s = m.solve(supports, loads).unwrap()
  let f = s.member_end_forces(0).unwrap()
  assert_true(nearly_equal(f[2], 0.0))
  assert_true(nearly_equal(f[5], 0.0))
  assert_true(nearly_equal(f[1], 6.0))
  assert_true(
    nearly_equal(
      s.deflection(0, 1.0).unwrap().transverse,
      -5.0 * 6.0 * 16.0 / (384.0 * 400.0),
    ),
  )
  assert_true(
    nearly_equal(
      s.deflection(0, 0.0).unwrap().rotation,
      -6.0 * 8.0 / (24.0 * 400.0),
    ),
  )
  assert_true(nearly_equal(s.displacement_at(0, Rz).unwrap(), 0.0))
}
