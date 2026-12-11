///|
test "cantilever uniform load agrees with fourth-order beam solution" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 0.0, -6.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  assert_true(
    nearly_equal(s.displacement_at(1, Y).unwrap(), -6.0 * 16.0 / (8.0 * 400.0)),
  )
  assert_true(
    nearly_equal(s.displacement_at(1, Rz).unwrap(), -6.0 * 8.0 / (6.0 * 400.0)),
  )
  assert_true(nearly_equal(s.reaction_at(0, Y).unwrap(), 12.0))
  assert_true(nearly_equal(s.reaction_at(0, Rz).unwrap(), 12.0))
}
