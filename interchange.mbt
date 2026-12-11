///|
/// A single complete solve request, imported without filesystem or network access.
pub struct Analysis {
  model : Model
  supports : Supports
  loads : LoadCase
}

///|
pub fn Analysis::solve(self : Analysis) -> Result[Solution, FrameError] {
  self.model.solve(self.supports, self.loads)
}

///|
/// JSON schema v1 uses fixed-size numeric tuples, rejecting extra fields, invalid
/// indexes, conflicting prescriptions and non-finite numbers. Input <= 1 MiB, depth128.
/// Required keys: version,nodes,members,supports,nodal,uniform,springs.
/// members: [start,end,E,A,I,releaseStart(0/1),releaseEnd(0/1)].
pub fn import_analysis(text : String) -> Result[Analysis, FrameError] {
  if text.length() > 1048576 {
    return Err(Limit("JSON input exceeds 1 MiB UTF-16 code units"))
  }
  let json = @json.parse(text[:], reject_duplicate_keys=true) catch {
    _ => return Err(Invalid("malformed, duplicate-key or overdeep JSON"))
  }
  let object = match json {
    Object(o) => o
    _ => return Err(Invalid("analysis must be a JSON object"))
  }
  let keys = [
    "version", "nodes", "members", "supports", "nodal", "uniform", "springs",
  ]
  if object.length() != keys.length() {
    return Err(Invalid("analysis has missing or unknown keys"))
  }
  for key in keys {
    if !object.contains(key) {
      return Err(Invalid("analysis missing required key"))
    }
  }
  match object.get("version") {
    Some(Number(1.0, ..)) => ()
    _ => return Err(Invalid("unsupported analysis schema version"))
  }
  let model = Model::new()
  let nodes = match json_rows(object.get("nodes"), 2, 128) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in nodes {
    match model.add_node(row[0], row[1]) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  let members = match json_rows(object.get("members"), 7, 512) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in members {
    let a = match index_number(row[0], model.node_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    let b = match index_number(row[1], model.node_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    let section = match Section::new(row[2], row[3], row[4]) {
      Ok(s) => s
      Err(e) => return Err(e)
    }
    if (row[5] != 0.0 && row[5] != 1.0) || (row[6] != 0.0 && row[6] != 1.0) {
      return Err(Invalid("release flags must be zero or one"))
    }
    let index = match model.add_member(a, b, section) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    match model.release(index, row[5] == 1.0, row[6] == 1.0) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  let supports = model.supports()
  let restraints = match json_rows(object.get("supports"), 3, 384) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in restraints {
    let node = match index_number(row[0], model.node_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    let dof = match dof_number(row[1]) {
      Ok(d) => d
      Err(e) => return Err(e)
    }
    match supports.prescribe(node, dof, row[2]) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  let springs = match json_rows(object.get("springs"), 3, 384) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in springs {
    let node = match index_number(row[0], model.node_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    let dof = match dof_number(row[1]) {
      Ok(d) => d
      Err(e) => return Err(e)
    }
    match model.add_spring(node, dof, row[2]) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  let loads = model.load_case()
  let nodal = match json_rows(object.get("nodal"), 4, 4096) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in nodal {
    let node = match index_number(row[0], model.node_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    match loads.add_nodal(node, row[1], row[2], row[3]) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  let uniform = match json_rows(object.get("uniform"), 3, 4096) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  for row in uniform {
    let index = match index_number(row[0], model.member_count()) {
      Ok(i) => i
      Err(e) => return Err(e)
    }
    match loads.add_uniform(index, row[1], row[2]) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  Ok({ model, supports, loads, })
}

///|
fn json_rows(
  value : Json?,
  width : Int32,
  limit : Int32,
) -> Result[Array[Array[Double]], FrameError] {
  let rows = match value {
    Some(Array(a)) => a
    _ => return Err(Invalid("schema field must be an array"))
  }
  if rows.length() > limit {
    return Err(Limit("schema row budget exceeded"))
  }
  let out : Array[Array[Double]] = []
  for row in rows {
    let values = match row {
      Array(a) => a
      _ => return Err(Invalid("schema row must be a numeric tuple"))
    }
    if values.length() != width {
      return Err(Invalid("schema tuple width mismatch"))
    }
    let numbers : Array[Double] = []
    for value in values {
      match value {
        Number(n, ..) => {
          if !finite(n) {
            return Err(Invalid("schema number must be finite"))
          }
          numbers.push(n)
        }
        _ => return Err(Invalid("schema tuple requires numbers"))
      }
    }
    out.push(numbers)
  }
  Ok(out)
}

///|
fn index_number(number : Double, count : Int32) -> Result[Int32, FrameError] {
  if !finite(number) || number < 0.0 || number >= count.to_double() {
    return Err(Invalid("schema index out of range"))
  }
  let index = number.to_int()
  if index.to_double() != number {
    return Err(Invalid("schema index must be integral"))
  }
  Ok(index)
}

///|
fn dof_number(number : Double) -> Result[Dof, FrameError] {
  match number {
    0.0 => Ok(X)
    1.0 => Ok(Y)
    2.0 => Ok(Rz)
    _ => Err(Invalid("DOF must be 0, 1 or 2"))
  }
}

///|
/// JSON schema v1; object key ordering is not part of the public contract.
/// Exports accumulated loads, not the sequence in which a caller added them.
pub fn export_analysis(
  model : Model,
  supports : Supports,
  loads : LoadCase,
) -> Result[String, FrameError] {
  match model.effective_loads(loads) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  if supports.size != model.node_count() * 3 {
    return Err(Invalid("support topology mismatch"))
  }
  let nodes : Array[Json] = model.nodes.map(p => {
    Json::array([Json::number(p.x), Json::number(p.y)])
  })
  let members : Array[Json] = model.members.map(b => {
    Json::array([
      Json::number(b.start.to_double()),
      Json::number(b.end.to_double()),
      Json::number(b.section.young),
      Json::number(b.section.area),
      Json::number(b.section.inertia),
      Json::number(if b.release_start { 1.0 } else { 0.0 }),
      Json::number(if b.release_end { 1.0 } else { 0.0 }),
    ])
  })
  let restraints : Array[Json] = supports.values.map(p => {
    Json::array([
      Json::number((p.0 / 3).to_double()),
      Json::number((p.0 % 3).to_double()),
      Json::number(p.1),
    ])
  })
  let springs : Array[Json] = model.springs.map(p => {
    Json::array([
      Json::number((p.0 / 3).to_double()),
      Json::number((p.0 % 3).to_double()),
      Json::number(p.1),
    ])
  })
  let nodal : Array[Json] = []
  for node in 0..<model.node_count() {
    let i = node * 3
    if loads.forces[i] != 0.0 ||
      loads.forces[i + 1] != 0.0 ||
      loads.forces[i + 2] != 0.0 {
      nodal.push(
        Json::array([
          Json::number(node.to_double()),
          Json::number(loads.forces[i]),
          Json::number(loads.forces[i + 1]),
          Json::number(loads.forces[i + 2]),
        ]),
      )
    }
  }
  let uniform : Array[Json] = []
  for index in 0..<loads.uniform.length() {
    let q = loads.uniform[index]
    if q.0 != 0.0 || q.1 != 0.0 {
      uniform.push(
        Json::array([
          Json::number(index.to_double()),
          Json::number(q.0),
          Json::number(q.1),
        ]),
      )
    }
  }
  let output = Json::object({
    "version": Json::number(1.0),
    "nodes": Json::array(nodes),
    "members": Json::array(members),
    "supports": Json::array(restraints),
    "nodal": Json::array(nodal),
    "uniform": Json::array(uniform),
    "springs": Json::array(springs),
  })
  Ok(output.stringify())
}
