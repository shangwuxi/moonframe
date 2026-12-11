///|
fn main {
  let model = @moonframe.Model::new()
  for (x, y) in [(0.0, 0.0), (0.0, 3.0), (4.0, 3.0), (4.0, 0.0)] {
    ignore(model.add_node(x, y).unwrap())
  }
  let section = @moonframe.Section::new(210000.0, 20.0, 80.0).unwrap()
  for (a, b) in [(0, 1), (1, 2), (3, 2)] {
    ignore(model.add_member(a, b, section).unwrap())
  }
  let supports = model.supports()
  supports.fixed(0).unwrap()
  supports.fixed(3).unwrap()
  let load = model.load_case()
  load.add_nodal(1, 10.0, 0.0, 0.0).unwrap()
  load.add_uniform_global(1, 0.0, -5.0).unwrap()
  let encoded = @moonframe.export_analysis(model, supports, load).unwrap()
  let decoded = @moonframe.import_analysis(encoded).unwrap()
  let solution = decoded.solve().unwrap()
  let end = solution.member_end_forces(1).unwrap()
  let diagram = solution.deflection_diagram(1, 20).unwrap()
  if end.length() != 6 || diagram.length() != 21 {
    abort("CAD output shape mismatch")
  }
  if solution.equilibrium().unwrap().max_free_residual > 1.0e-8 {
    abort("CAD residual mismatch")
  }
  println(
    "cad: JSON model roundtrip; portal solved; 21 beam displacement samples",
  )
}
