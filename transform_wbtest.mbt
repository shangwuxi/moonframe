///|
test "rotated stiffness preserves virtual-work energy" {
  let axis = Axis::between(
    Point::new(0.0, 0.0).unwrap(),
    Point::new(3.0, 4.0).unwrap(),
  ).unwrap()
  let stiff = element_stiffness(axis, Section::new(10.0, 2.0, 3.0).unwrap()).unwrap()
  let global = rotate_stiffness(axis, stiff).unwrap()
  let u = [0.1, 0.2, 0.3, -0.1, -0.2, -0.3]
  let v = axis.local_vector(u).unwrap()
  let mut e1 = 0.0
  let mut e2 = 0.0
  for i in 0..<6 {
    for j in 0..<6 {
      e1 += u[i] * global[i * 6 + j] * u[j]
      e2 += v[i] * stiff[i * 6 + j] * v[j]
      assert_true(nearly_equal(global[i * 6 + j], global[j * 6 + i]))
    }
  }
  assert_true(nearly_equal(e1, e2))
  assert_true(rotate_stiffness(axis, []) is Err(_))
}
