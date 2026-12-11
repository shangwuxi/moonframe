///|
test "axis rotation roundtrip and robust lengths" {
  let a = Axis::between(
    Point::new(1.0, 2.0).unwrap(),
    Point::new(4.0, 6.0).unwrap(),
  ).unwrap()
  assert_true(nearly_equal(a.length, 5.0))
  let v = [1.0, -2.0, 3.0, -4.0, 5.0, -6.0]
  let back = a.global_vector(a.local_vector(v).unwrap()).unwrap()
  for i in 0..<6 {
    assert_true(nearly_equal(v[i], back[i]))
  }
  assert_true(a.local_vector([1.0]) is Err(_))
  assert_true(
    Axis::between(Point::new(0.0, 0.0).unwrap(), Point::new(0.0, 0.0).unwrap())
    is Err(_),
  )
}
