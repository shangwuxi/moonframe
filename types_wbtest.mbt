///|
test "material rejects invalid or overflowing rigidity" {
  assert_true(Section::new(0.0, 1.0, 1.0) is Err(_))
  assert_true(Section::new(1.0, -1.0, 1.0) is Err(_))
  assert_true(Section::new(1.0e308, 2.0, 1.0) is Err(_))
  let s = Section::new(200.0, 3.0, 4.0).unwrap()
  assert_true(nearly_equal(s.ea(), 600.0))
  assert_true(nearly_equal(s.ei(), 800.0))
  assert_false(nearly_equal(0.0, 1.0))
}
