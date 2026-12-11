///|
test "complete schema roundtrip and strict hostile-input rejection" {
  let m = cantilever_model()
  m.release(0, false, true).unwrap()
  m.add_spring(1, Y, 12.0).unwrap()
  let supports = m.supports()
  supports.fixed(0).unwrap()
  supports.prescribe(1, Rz, 0.0).unwrap()
  let load = m.load_case()
  load.add_uniform(0, 1.0, -4.0).unwrap()
  load.add_nodal(1, 2.0, -3.0, 0.0).unwrap()
  let text = export_analysis(m, supports, load).unwrap()
  let before = m.solve(supports, load).unwrap()
  let after = import_analysis(text).unwrap().solve().unwrap()
  for i in 0..<6 {
    assert_true(
      nearly_equal(before.displacements()[i], after.displacements()[i]),
    )
  }
  assert_true(import_analysis("{}") is Err(_))
  assert_true(import_analysis("{\"version\":1,\"version\":1}") is Err(_))
  assert_true(import_analysis("[]") is Err(_))
  assert_true(
    import_analysis(text.replace(old="\"version\":1", new="\"version\":2"))
    is Err(_),
  )
  assert_true(index_number(0.5, 2) is Err(_))
  assert_true(dof_number(3.0) is Err(_))
}
