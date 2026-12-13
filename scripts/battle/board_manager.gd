class_name BoardManager
extends Node

## Presentation-independent grid. Dimensions are configurable until original
## board constraints are verified; 3x3 is only the current prototype default.
signal unit_placed(unit: Node, cell: Vector2i)
signal unit_removed(unit: Node, cell: Vector2i)
signal board_changed

@export_range(1, 8, 1) var columns: int = 3
@export_range(1, 8, 1) var rows: int = 3
var _cells: Dictionary = {}

func is_valid_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < columns and cell.y >= 0 and cell.y < rows

func is_empty(cell: Vector2i) -> bool:
	return is_valid_cell(cell) and not _cells.has(cell)

func get_unit(cell: Vector2i) -> Node:
	return _cells.get(cell) as Node

func place_unit(unit: Node, cell: Vector2i) -> bool:
	if unit == null or not is_empty(cell):
		return false
	_cells[cell] = unit
	unit_placed.emit(unit, cell)
	board_changed.emit()
	return true

func remove_unit(cell: Vector2i) -> Node:
	if not _cells.has(cell):
		return null
	var unit: Node = _cells[cell]
	_cells.erase(cell)
	unit_removed.emit(unit, cell)
	board_changed.emit()
	return unit

func get_adjacent_cells(cell: Vector2i, include_diagonals: bool = false) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var directions: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	if include_diagonals:
		directions.append_array([Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)])
	for direction: Vector2i in directions:
		var candidate: Vector2i = cell + direction
		if is_valid_cell(candidate):
			result.append(candidate)
	return result

func get_units_in_row(row_index: int) -> Array[Node]:
	var result: Array[Node] = []
	if row_index < 0 or row_index >= rows:
		return result
	for x in range(columns):
		var unit: Node = get_unit(Vector2i(x, row_index))
		if unit != null:
			result.append(unit)
	return result

func get_occupied_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for key: Variant in _cells.keys():
		result.append(key as Vector2i)
	return result

func clear_board() -> void:
	_cells.clear()
	board_changed.emit()
