///|
test "combination agrees with displacement superposition" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let a = m.load_case()
  a.add_nodal(1, 0.0, -10.0, 0.0).unwrap()
  let b = m.load_case()
  b.add_uniform(0, 0.0, -2.0).unwrap()
  let sa = m.solve(supports, a).unwrap()
  let sb = m.solve(supports, b).unwrap()
  let load = combine([(1.2, a), (-0.5, b)]).unwrap()
  let sc = m.solve(supports, load).unwrap()
  for i in 0..<6 {
    assert_true(
      nearly_equal(
        sc.displacements()[i],
        1.2 * sa.displacements()[i] - 0.5 * sb.displacements()[i],
      ),
    )
  }
  assert_true(combine([]) is Err(_))
  assert_eq(a.nodal_vector()[4], -10.0)
}
