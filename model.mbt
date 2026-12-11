///|
/// A member stores validated geometry and section values, not caller-owned arrays.
#derive(Debug)
pub struct Member {
  start : Int32
  end : Int32
  axis : Axis
  section : Section
  release_start : Bool
  release_end : Bool
}

///|
/// Mutable builder with bounded topology. Solves later snapshot all model arrays.
pub struct Model {
  priv nodes : Array[Point]
  priv members : Array[Member]
  priv springs : Array[(Int32, Double)]
}

///|
pub fn Model::new() -> Model {
  { nodes: [], members: [], springs: [], }
}

///|
pub fn Model::node_count(self : Model) -> Int32 {
  self.nodes.length()
}

///|
pub fn Model::member_count(self : Model) -> Int32 {
  self.members.length()
}

///|
pub fn Model::add_node(
  self : Model,
  x : Double,
  y : Double,
) -> Result[Int32, FrameError] {
  if self.nodes.length() >= 128 {
    return Err(Limit("at most 128 nodes"))
  }
  let point = match Point::new(x, y) {
    Ok(p) => p
    Err(e) => return Err(e)
  }
  let index = self.nodes.length()
  self.nodes.push(point)
  Ok(index)
}

///|
pub fn Model::node(self : Model, index : Int32) -> Result[Point, FrameError] {
  if index < 0 || index >= self.nodes.length() {
    Err(Invalid("node index out of range"))
  } else {
    Ok(self.nodes[index])
  }
}

///|
pub fn Model::get_member(
  self : Model,
  index : Int32,
) -> Result[Member, FrameError] {
  if index < 0 || index >= self.members.length() {
    Err(Invalid("member index out of range"))
  } else {
    Ok(self.members[index])
  }
}

///|
pub fn Model::add_member(
  self : Model,
  start : Int32,
  end : Int32,
  section : Section,
) -> Result[Int32, FrameError] {
  if self.members.length() >= 512 {
    return Err(Limit("at most 512 members"))
  }
  let p = match self.node(start) {
    Ok(p) => p
    Err(e) => return Err(e)
  }
  let q = match self.node(end) {
    Ok(q) => q
    Err(e) => return Err(e)
  }
  let axis = match Axis::between(p, q) {
    Ok(a) => a
    Err(e) => return Err(e)
  }
  match element_stiffness(axis, section) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let index = self.members.length()
  self.members.push({
    start,
    end,
    axis,
    section,
    release_start: false,
    release_end: false,
  })
  Ok(index)
}

///|
pub fn Member::dofs(self : Member) -> Array[Int32] {
  [
    self.start * 3,
    self.start * 3 + 1,
    self.start * 3 + 2,
    self.end * 3,
    self.end * 3 + 1,
    self.end * 3 + 2,
  ]
}
