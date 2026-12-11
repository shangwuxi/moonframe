///|
test "all nonfinite public inputs are rejected without changing state" {
  let nan = 0.0 / 0.0
  let inf = 1.0 / 0.0
  let m = cantilever_model()
  assert_true(m.add_node(nan, 0.0) is Err(_))
  assert_true(m.add_node(inf, 0.0) is Err(_))
  assert_eq(m.node_count(), 2)
  assert_true(Section::new(nan, 1.0, 1.0) is Err(_))
  assert_true(Section::new(1.0, inf, 1.0) is Err(_))
  let load = m.load_case()
  assert_true(load.add_nodal(0, nan, 0.0, 0.0) is Err(_))
  assert_eq(load.nodal_vector(), [0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
  assert_true(load.add_uniform(0, 0.0, inf) is Err(_))
  assert_eq(load.uniform, [(0.0, 0.0)])
  assert_true(load.scaled(nan) is Err(_))
  assert_true(m.supports().prescribe(0, Y, nan) is Err(_))
  assert_true(m.add_spring(0, Y, inf) is Err(_))
  assert_true(solve_dense([1.0], [nan]) is Err(_))
}

///|
test "resource caps are enforced and boundary failure is atomic" {
  let m = Model::new()
  for i in 0..<128 {
    ignore(m.add_node(i.to_double(), 0.0).unwrap())
  }
  assert_true(m.add_node(129.0, 0.0) is Err(Limit(_)))
  assert_eq(m.node_count(), 128)
  let section = Section::new(1.0, 1.0, 1.0).unwrap()
  for _ in 0..<512 {
    ignore(m.add_member(0, 1, section).unwrap())
  }
  assert_true(m.add_member(0, 1, section) is Err(Limit(_)))
  assert_eq(m.member_count(), 512)
  assert_true(solve_dense([], Array::make(385, 0.0)) is Err(Limit(_)))
}

///|
test "solve snapshots survive later model and load edits" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let load = m.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  let original = s.member_end_forces(0).unwrap()
  m.release(0, true, true).unwrap()
  load.add_uniform(0, 0.0, -100.0).unwrap()
  let result = s.displacements()
  result[4] = 999.0
  assert_true(nearly_equal(s.displacement_at(1, Y).unwrap(), -0.08))
  assert_eq(s.member_end_forces(0).unwrap(), original)
  ignore(m.add_node(3.0, 0.0).unwrap())
  assert_true(m.solve(supports, load) is Err(_))
}

///|
test "uniform axial load and rigid-body settlement analytical fields" {
  let m = cantilever_model()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 3.0, 0.0).unwrap()
  let s = m.solve(supports, load).unwrap()
  assert_true(nearly_equal(s.displacement_at(1, X).unwrap(), 3.0 * 4.0 / 600.0))
  assert_true(
    nearly_equal(s.deflection(0, 1.0).unwrap().axial, 3.0 * 1.0 * 3.0 / 600.0),
  )
  assert_true(nearly_equal(s.section_force(0, 2.0).unwrap().axial, 0.0))
  let fixed = m.supports()
  for node in [0, 1] {
    fixed.prescribe(node, X, 0.03).unwrap()
    fixed.prescribe(node, Y, -0.02).unwrap()
    fixed.prescribe(node, Rz, 0.0).unwrap()
  }
  let rigid = m.solve(fixed, m.load_case()).unwrap()
  for value in rigid.reaction_vector() {
    assert_true(nearly_equal(value, 0.0))
  }
}

///|
test "rotated cantilever is objective under coordinate rotation" {
  for (c, s) in [(0.6, 0.8), (0.0, 1.0), (-0.8, 0.6)] {
    let m = Model::new()
    ignore(m.add_node(0.0, 0.0).unwrap())
    ignore(m.add_node(2.0 * c, 2.0 * s).unwrap())
    ignore(m.add_member(0, 1, Section::new(100.0, 3.0, 4.0).unwrap()).unwrap())
    let supports = m.supports()
    supports.fixed(0).unwrap()
    let load = m.load_case()
    load.add_nodal(1, 12.0 * s, -12.0 * c, 0.0).unwrap()
    let solution = m.solve(supports, load).unwrap()
    assert_true(nearly_equal(solution.displacement_at(1, X).unwrap(), 0.08 * s))
    assert_true(
      nearly_equal(solution.displacement_at(1, Y).unwrap(), -0.08 * c),
    )
    let e = solution.equilibrium().unwrap()
    assert_true(nearly_equal(e.force_x, 0.0))
    assert_true(nearly_equal(e.force_y, 0.0))
    assert_true(nearly_equal(e.moment_origin, 0.0))
  }
}

///|
test "empty dense systems still validate matrix dimensions" {
  assert_eq(solve_dense([], []), Ok([]))
  assert_true(solve_dense([1.0], []) is Err(Invalid(_)))
  assert_true(solve_dense([0.0 / 0.0], []) is Err(Invalid(_)))
}
