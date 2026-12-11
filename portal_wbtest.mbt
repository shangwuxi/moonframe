///|
test "independent quadrature Cholesky portal fixture 1" {
  let m = Model::new()
  for (x, y) in [(0.0, 0.0), (0.0, 3.0), (4.0, 3.0), (4.0, 0.0)] {
    ignore(m.add_node(x, y).unwrap())
  }
  let section = Section::new(210000.0, 20.0, 80.0).unwrap()
  for (a, b) in [(0, 1), (1, 2), (3, 2)] {
    ignore(m.add_member(a, b, section).unwrap())
  }
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(3).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 10.0, 0.0, 0.0).unwrap()
  load.add_nodal(2, 0.0, -20.0, 0.0).unwrap()
  let sol = m.solve(supports, load).unwrap()
  let expected_u = [
    0.0, 0.0, 0.0, 5.095361624379482e-06, -2.008928571428569e-06, -2.674693188086046e-06,
    3.275174089906235e-06, -1.2276785714285716e-05, -2.0128068119139564e-06, 0.0,
    0.0, 0.0,
  ]
  let expected_r = [
    -8.08880308880309, 2.8124999999999964, 27.111486486486488, -8.881784197001252e-15,
    -1.7763568394002505e-15, 0.0, 0.0, 7.105427357601002e-15, 0.0, -1.9111969111969138,
    17.187500000000004, 14.138513513513526,
  ]
  for i in 0..<12 {
    assert_true(nearly_equal(sol.displacements()[i], expected_u[i]))
    assert_true(nearly_equal(sol.reaction_vector()[i], expected_r[i]))
  }
}

///|
test "independent quadrature Cholesky portal fixture 2" {
  let m = Model::new()
  for (x, y) in [(0.0, 0.0), (0.0, 3.0), (4.0, 3.0), (4.0, 0.0)] {
    ignore(m.add_node(x, y).unwrap())
  }
  let section = Section::new(2100.0, 20.0, 80.0).unwrap()
  for (a, b) in [(0, 1), (1, 2), (3, 2)] {
    ignore(m.add_member(a, b, section).unwrap())
  }
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(3).unwrap()
  let load = m.load_case()
  load.add_nodal(1, -7.0, 0.0, 0.0).unwrap()
  load.add_nodal(2, 0.0, -15.0, 0.0).unwrap()
  let sol = m.solve(supports, load).unwrap()
  let expected_u = [
    0.0, 0.0, 0.0, -7.121742277992343e-06, -0.0003254464285714288, -4.580719111969108e-05,
    0.00012029138513513505, -0.000745982142857143, -9.213923745173741e-05, 0.0, 0.0,
    0.0,
  ]
  let expected_r = [
    5.662162162162163, 4.556250000000002, -5.928040540540545, -8.881784197001252e-16,
    1.7763568394002505e-15, 1.7763568394002505e-15, 0.0, -1.7763568394002505e-15,
    0.0, 1.3378378378378386, 10.44375, 3.153040540540534,
  ]
  for i in 0..<12 {
    assert_true(nearly_equal(sol.displacements()[i], expected_u[i]))
    assert_true(nearly_equal(sol.reaction_vector()[i], expected_r[i]))
  }
}

///|
test "independent quadrature Cholesky portal fixture 3" {
  let m = Model::new()
  for (x, y) in [(0.0, 0.0), (0.0, 3.0), (4.0, 3.0), (4.0, 0.0)] {
    ignore(m.add_node(x, y).unwrap())
  }
  let section = Section::new(21000000.0, 20.0, 80.0).unwrap()
  for (a, b) in [(0, 1), (1, 2), (3, 2)] {
    ignore(m.add_member(a, b, section).unwrap())
  }
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(3).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 21.0, 0.0, 0.0).unwrap()
  load.add_nodal(2, 0.0, -3.0, 0.0).unwrap()
  let sol = m.solve(supports, load).unwrap()
  let expected_u = [
    0.0, 0.0, 0.0, 5.99936655405405e-08, 2.0491071428571418e-08, -2.482927123552122e-08,
    2.1769727316602302e-08, -4.191964285714284e-08, -1.0929657335907332e-08, 0.0,
    0.0, 0.0,
  ]
  let expected_r = [
    -16.986486486486477, -2.8687499999999986, 39.384121621621595, -1.4210854715202004e-14,
    1.7763568394002505e-15, 7.105427357601002e-15, -1.7763568394002505e-15, 1.7763568394002505e-15,
    -7.105427357601002e-15, -4.0135135135135105, 5.868749999999998, 12.14087837837837,
  ]
  for i in 0..<12 {
    assert_true(nearly_equal(sol.displacements()[i], expected_u[i]))
    assert_true(nearly_equal(sol.reaction_vector()[i], expected_r[i]))
  }
}

///|
test "independent quadrature Cholesky portal fixture 4" {
  let m = Model::new()
  for (x, y) in [(0.0, 0.0), (0.0, 3.0), (4.0, 3.0), (4.0, 0.0)] {
    ignore(m.add_node(x, y).unwrap())
  }
  let section = Section::new(210000.0, 20.0, 80.0).unwrap()
  for (a, b) in [(0, 1), (1, 2), (3, 2)] {
    ignore(m.add_member(a, b, section).unwrap())
  }
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.fixed(3).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 0.0, 0.0, 0.0).unwrap()
  load.add_nodal(2, 0.0, -30.0, 0.0).unwrap()
  let sol = m.solve(supports, load).unwrap()
  let expected_u = [
    0.0, 0.0, 0.0, 3.6160714285714314e-06, -4.821428571428568e-06, -2.410714285714288e-06,
    3.6160714285714322e-06, -1.6607142857142865e-05, -2.410714285714288e-06, 0.0,
    0.0, 0.0,
  ]
  let expected_r = [
    3.552713678800501e-15, 6.749999999999995, 13.500000000000007, -7.549516567451064e-15,
    1.0658141036401503e-14, 3.552713678800501e-15, 0.0, -1.7763568394002505e-14,
    1.4210854715202004e-14, -3.552713678800501e-15, 23.25000000000001, 13.500000000000021,
  ]
  for i in 0..<12 {
    assert_true(nearly_equal(sol.displacements()[i], expected_u[i]))
    assert_true(nearly_equal(sol.reaction_vector()[i], expected_r[i]))
  }
}
