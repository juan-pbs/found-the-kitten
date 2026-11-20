extends RefCounted

const CELL := 64


static func tile(sheet: Texture2D, index: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	@warning_ignore("integer_division")
	var columns := sheet.get_width() / CELL
	texture.atlas = sheet
	@warning_ignore("integer_division")
	texture.region = Rect2((index % columns) * CELL, (index / columns) * CELL, CELL, CELL)
	texture.filter_clip = true
	return texture
