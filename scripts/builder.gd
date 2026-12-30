extends RefCounted

# Balok dengan tabrakan. Warna transparan (alpha 0) = dinding tak terlihat.
static func box(parent: Node, pos: Vector3, size: Vector3, color := Color(0, 0, 0, 0)) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	if color.a > 0.0:
		body.add_child(mesh(size, color))
	parent.add_child(body)
	return body


static func mesh(size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	box_mesh.material = material
	node.mesh = box_mesh
	return node


static func label(parent: Node, text: String, pos: Vector3) -> Label3D:
	var node := Label3D.new()
	node.text = text
	node.position = pos
	node.font_size = 96
	node.outline_size = 24
	node.pixel_size = 0.006
	node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	node.no_depth_test = true
	parent.add_child(node)
	return node
