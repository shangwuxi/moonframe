///|
test "signed pointwise envelope retains controlling case" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let a = m.solve(supports, load).unwrap()
  let b = m.solve(supports, load.scaled(-2.0).unwrap()).unwrap()
  let e = force_envelope([a, b], 0, [0.0, 1.0, 2.0]).unwrap()
  assert_true(nearly_equal(e[0].moment.minimum.value, -24.0))
  assert_true(nearly_equal(e[0].moment.maximum.value, 48.0))
  assert_eq(e[0].moment.minimum.case_index, 0)
  assert_eq(e[0].moment.maximum.case_index, 1)
  assert_true(force_envelope([], 0, []) is Err(_))
}
