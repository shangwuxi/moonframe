///|
test "fixed-fixed distributed load recovers exact end actions" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(1).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 4.0, -6.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  let f = s.member_end_forces(0).unwrap()
  assert_true(nearly_equal(f[0], -4.0))
  assert_true(nearly_equal(f[1], 6.0))
  assert_true(nearly_equal(f[2], 2.0))
  assert_true(nearly_equal(f[5], -2.0))
  assert_true(s.member_end_forces(2) is Err(_))
}
