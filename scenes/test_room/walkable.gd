extends NavigationRegion3D
## Where enemies can walk. Worked out from the room when it opens, so that it
## can't fall behind a changed room. Its steps in height are small, because
## characters can't climb a ledge.


func _ready() -> void:
	NavigationServer3D.map_set_cell_height(get_navigation_map(), navigation_mesh.cell_height)
	bake_navigation_mesh(false)
