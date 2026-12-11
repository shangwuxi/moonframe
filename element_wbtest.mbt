///|
fn axis_test(length : Double) -> Axis {
  Axis::between(Point::new(0.0, 0.0).unwrap(), Point::new(length, 0.0).unwrap()).unwrap()
}

///|
test "element energy rigid-body modes symmetry and axial response" {
  let k = element_stiffness(
    axis_test(2.0),
    Section::new(100.0, 3.0, 4.0).unwrap(),
  ).unwrap()
  for i in 0..<6 {
    for j in 0..<6 {
      assert_true(nearly_equal(k[i * 6 + j], k[j * 6 + i]))
    }
  }
  for
    v in [
      [1.0, 0.0, 0.0, 1.0, 0.0, 0.0],
      [0.0, 1.0, 0.0, 0.0, 1.0, 0.0],
      [0.0, 0.0, 1.0, 0.0, 2.0, 1.0],
    ] {
    for i in 0..<6 {
      let mut force = 0.0
      for j in 0..<6 {
        force += k[i * 6 + j] * v[j]
      }
      assert_true(nearly_equal(force, 0.0))
    }
  }
  assert_eq(k[0], 150.0)
  assert_eq(k[7], 600.0)
}
