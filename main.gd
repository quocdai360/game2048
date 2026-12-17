extends Control

const SIZE := 4
const CELL := 100
const GAP := 10
const BOARD_POS := Vector2(40, 120)

var grid: Array = []
var score := 0
var best := 0
var game_over := false
var touch_start := Vector2.ZERO

const COLORS := {
	0: Color("cdc1b4"), 2: Color("eee4da"), 4: Color("ede0c8"),
	8: Color("f2b179"), 16: Color("f59563"), 32: Color("f67c5f"),
	64: Color("f65e3b"), 128: Color("edcf72"), 256: Color("edcc61"),
	512: Color("edc850"), 1024: Color("edc53f"), 2048: Color("edc22e"),
}

func _ready() -> void:
	randomize()
	new_game()

func new_game() -> void:
	grid.clear()
	for y in SIZE:
		var row := []
		for x in SIZE:
			row.append(0)
		grid.append(row)
	score = 0
	game_over = false
	spawn()
	spawn()
	queue_redraw()

func spawn() -> void:
	var empties: Array[Vector2i] = []
	for y in SIZE:
		for x in SIZE:
			if grid[y][x] == 0:
				empties.append(Vector2i(x, y))
	if empties.is_empty():
		return
	var p: Vector2i = empties.pick_random()
	grid[p.y][p.x] = 2 if randf() < 0.9 else 4

func slide_line(line: Array) -> Array:
	var nums := line.filter(func(v): return v != 0)
	var out := []
	var i := 0
	while i < nums.size():
		if i + 1 < nums.size() and nums[i] == nums[i + 1]:
			out.append(nums[i] * 2)
			score += nums[i] * 2
			i += 2
		else:
			out.append(nums[i])
			i += 1
	while out.size() < SIZE:
		out.append(0)
	return out

func cell_pos(k: int, j: int, dir: Vector2i) -> Vector2i:
	if dir.x == -1: return Vector2i(j, k)
	if dir.x == 1: return Vector2i(SIZE - 1 - j, k)
	if dir.y == -1: return Vector2i(k, j)
	return Vector2i(k, SIZE - 1 - j)

func move(dir: Vector2i) -> void:
	if game_over:
		return
	var moved := false
	for k in SIZE:
		var line := []
		for j in SIZE:
			var p := cell_pos(k, j, dir)
			line.append(grid[p.y][p.x])
		var new_line := slide_line(line)
		for j in SIZE:
			var p := cell_pos(k, j, dir)
			if grid[p.y][p.x] != new_line[j]:
				moved = true
			grid[p.y][p.x] = new_line[j]
	if moved:
		spawn()
		best = max(best, score)
		if not can_move():
			game_over = true
		queue_redraw()

func can_move() -> bool:
	for y in SIZE:
		for x in SIZE:
			if grid[y][x] == 0:
				return true
			if x + 1 < SIZE and grid[y][x] == grid[y][x + 1]:
				return true
			if y + 1 < SIZE and grid[y][x] == grid[y + 1][x]:
				return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A: move(Vector2i.LEFT)
			KEY_RIGHT, KEY_D: move(Vector2i.RIGHT)
			KEY_UP, KEY_W: move(Vector2i.UP)
			KEY_DOWN, KEY_S: move(Vector2i.DOWN)
			KEY_R: new_game()
	elif event is InputEventScreenTouch:
		if event.pressed:
			touch_start = event.position
		else:
			var d: Vector2 = event.position - touch_start
			if d.length() < 30:
				if game_over:
					new_game()
			elif abs(d.x) > abs(d.y):
				move(Vector2i.RIGHT if d.x > 0 else Vector2i.LEFT)
			else:
				move(Vector2i.DOWN if d.y > 0 else Vector2i.UP)

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color("faf8ef"))
	draw_string(font, Vector2(40, 60), "2048", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color("776e65"))
	draw_string(font, Vector2(300, 50), "Điểm: %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("776e65"))
	draw_string(font, Vector2(300, 80), "Cao nhất: %d" % best, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("776e65"))
	draw_string(font, Vector2(40, 100), "Vuốt hoặc mũi tên/WASD, R để chơi lại", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("9c8f80"))

	var board_size := SIZE * CELL + (SIZE + 1) * GAP
	draw_rect(Rect2(BOARD_POS, Vector2(board_size, board_size)), Color("bbada0"))

	for y in SIZE:
		for x in SIZE:
			var v: int = grid[y][x]
			var pos := BOARD_POS + Vector2(GAP + x * (CELL + GAP), GAP + y * (CELL + GAP))
			var col: Color = COLORS.get(v, Color("3c3a32"))
			draw_rect(Rect2(pos, Vector2(CELL, CELL)), col)
			if v != 0:
				var fs := 44 if v < 100 else (36 if v < 1000 else 28)
				var txt_col := Color("776e65") if v <= 4 else Color.WHITE
				draw_string(font, pos + Vector2(0, CELL / 2.0 + fs / 3.0), str(v),
					HORIZONTAL_ALIGNMENT_CENTER, CELL, fs, txt_col)

	if game_over:
		draw_rect(Rect2(BOARD_POS, Vector2(board_size, board_size)), Color(1, 1, 1, 0.7))
		draw_string(font, BOARD_POS + Vector2(0, board_size / 2.0), "GAME OVER - chạm hoặc nhấn R",
			HORIZONTAL_ALIGNMENT_CENTER, board_size, 28, Color("776e65"))
