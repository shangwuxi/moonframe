///|
test "public snapshot queries return isolated data" {
  let m = @moonframe.Model::new()
  ignore(m.add_node(0.0, 0.0).unwrap())
  ignore(m.add_node(2.0, 0.0).unwrap())
  ignore(
    m
    .add_member(0, 1, @moonframe.Section::new(100.0, 3.0, 4.0).unwrap())
    .unwrap(),
  )
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let entries = supports.entries()
  entries.clear()
  let loads = m.load_case()
  loads.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let vector = loads.nodal_vector()
  vector[4] = 1000.0
  let solution = m.solve(supports, loads).unwrap()
  let u = solution.displacements()
  u[4] = 999.0
  assert_true(
    @moonframe.nearly_equal(
      solution.displacement_at(1, @moonframe.Y).unwrap(),
      -0.08,
    ),
  )
}
