///|
test "pivoting scaling and immutable input" {
  let a = [0.0, 2.0, 1.0, 3.0]
  let x = solve_dense(a, [4.0, 7.0]).unwrap()
  assert_true(nearly_equal(x[0], 1.0))
  assert_true(nearly_equal(x[1], 2.0))
  assert_eq(a[0], 0.0)
  let y = solve_dense([1.0e-12, 0.0, 0.0, 1.0e12], [2.0e-12, 3.0e12]).unwrap()
  assert_true(nearly_equal(y[0], 2.0))
  assert_true(nearly_equal(y[1], 3.0))
  assert_true(solve_dense([1.0, 1.0, 1.0, 1.0], [0.0, 0.0]) is Err(Singular(_)))
  assert_true(solve_dense([1.0], [1.0, 2.0]) is Err(_))
  assert_eq(solve_dense([], []).unwrap().length(), 0)
}
