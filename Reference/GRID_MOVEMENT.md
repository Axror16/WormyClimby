# Grid movement on a 40 x 40 brick grid — reference notes

Not wired into the project. Nothing in `Scenes/` was changed.

---

## Answer to "did you change anything?"

One file was added: `Assets/Wall_40.png` — a rebuilt copy of your brick texture with a
clean 40 x 40 grid. Your original `CrapAssets/Wall.png` is untouched. No scripts, no scenes,
no `project.godot` changes.

The rebuilt texture is **1000 x 600** = 25 bricks wide x 15 bricks tall, with **exactly 4 px of
mortar** at x = 0, 40, 80, ... and y = 0, 40, 80, ...

So the whole game grid is now:

```
CELL       = 40.0        # px per brick
MORTAR     = 4.0         # px of grout
COLS       = 25          # bricks across
ROWS       = 15          # bricks down
ORIGIN     = (0, 0)      # top-left of the image
```

---

## The one idea: two coordinate spaces

Keep these separate and everything is easy.

| Space | What it is | Example |
|---|---|---|
| **Brick cell** | which brick. Integer `Vector2i(col, row)`. | `Vector2i(3, 7)` = 4th brick across, 8th down |
| **Pixel** | where to draw. `Vector2`. | `Vector2(140, 300)` |

One conversion each way. That is the entire maths.

```gdscript
const CELL   := 40.0
const MORTAR := 4.0

# brick cell -> pixel centre of that brick
func cell_to_px(cell: Vector2i) -> Vector2:
    return Vector2(cell.x, cell.y) * CELL + Vector2(CELL, CELL) * 0.5

# pixel -> brick cell (floor division; works for negatives too)
func px_to_cell(px: Vector2) -> Vector2i:
    return Vector2i(int(floor(px.x / CELL)), int(floor(px.y / CELL)))
```

Note `int(floor(x / CELL))` rather than `int(x / CELL)`. `int()` truncates toward zero, so
for negative coordinates it rounds the wrong way and you get a 2-cell-wide seam bug at x = 0.
`floor` is correct everywhere.

---

## Movement model: lerp between cell centres

Do **not** move the player by `position += direction * speed * delta`. That drifts off-grid
after a few hundred frames because of float accumulation, and you will never get it back.

Instead the player holds a **target cell** and slides toward that cell's centre:

```gdscript
extends Node2D

const CELL := 40.0

var cell: Vector2i = Vector2i(5, 7)     # logical position, always a whole cell
var target_px: Vector2 = Vector2.ZERO   # pixel we are sliding toward
var moving := false
var speed := 240.0                      # px per second

func _ready() -> void:
    target_px = cell_to_px(cell)
    position = target_px

func cell_to_px(c: Vector2i) -> Vector2:
    return Vector2(c) * CELL + Vector2(CELL, CELL) * 0.5

func _process(delta: float) -> void:
    if moving:
        position = position.move_toward(target_px, speed * delta)
        if position.is_equal_approx(target_px):
            position = target_px          # snap: kills the drift for good
            moving = false
    else:
        var dir := _read_input()
        if dir != Vector2i.ZERO:
            _try_step(dir)

func _read_input() -> Vector2i:
    if Input.is_action_pressed("ui_right"): return Vector2i(1, 0)
    if Input.is_action_pressed("ui_left"):  return Vector2i(-1, 0)
    if Input.is_action_pressed("ui_down"):  return Vector2i(0, 1)
    if Input.is_action_pressed("ui_up"):    return Vector2i(0, -1)
    return Vector2i.ZERO

func _try_step(dir: Vector2i) -> void:
    var next := cell + dir
    if not in_bounds(next):
        return
    cell = next
    target_px = cell_to_px(cell)
    moving = true

func in_bounds(c: Vector2i) -> bool:
    return c.x >= 0 and c.x < 25 and c.y >= 0 and c.y < 15
```

**Why this is the right shape:**

- `cell` is the truth. It is always exactly a `Vector2i`, so it can never drift.
- `position` is a *rendering* of `cell`, sliding between two exact pixel values.
- The snap on arrival (`position = target_px`) means the float error is discarded once per
  step instead of accumulating.
- `speed` is in px/sec, so changing `CELL` or `speed` never breaks the logic.

---

## WASD input

`ui_up` / `ui_down` / `ui_left` / `ui_right` are built into every Godot project and are
already bound to the arrow keys **and** to WASD in the default `InputMap`. So the code above
works with WASD with no project settings at all.

If you want to confirm or rebind it: **Project → Project Settings → Input Map**, look for
`ui_up`, etc. To make your own actions instead, add `move_up`, `move_down`, `move_left`,
`move_right` and swap the action names in `_read_input()`.

### The input-feel trap

`Input.is_action_pressed()` is *level*-triggered: it stays true while held. With the code
above, holding D means you step once, finish the step, immediately step again — which is
what you want for a worm that crawls continuously. Good.

But if you want **one press = one step** (turn-based feel), use `is_action_just_pressed()`
instead, or buffer the input:

```gdscript
var buffered_dir := Vector2i.ZERO

func _unhandled_input(event: InputEvent) -> void:
    # last press wins; held keys do not repeat
    if event.is_action_pressed("ui_right"): buffered_dir = Vector2i(1, 0)
    elif event.is_action_pressed("ui_left"): buffered_dir = Vector2i(-1, 0)
    elif event.is_action_pressed("ui_down"): buffered_dir = Vector2i(0, 1)
    elif event.is_action_pressed("ui_up"):   buffered_dir = Vector2i(0, -1)

# then in _process, when not moving and buffered_dir != ZERO:
#     _try_step(buffered_dir)
#     buffered_dir = Vector2i.ZERO
```

Buffering is the important half: if the player presses a direction 0.1 s before the current
step finishes, a naive `is_action_pressed` check can miss it entirely and the control feels
sticky. Store the last press and consume it on arrival. Every grid game does this.

---

## Restricting movement to the grout

Two different games hide behind "walk on the grout", and the code differs.

### Option A — brick-to-brick (you occupy bricks, grout is the border)

Simplest. The player is *in* a brick cell; moving crosses the mortar between two bricks.
Nothing special is needed: any orthogonal neighbour is legal, and you're done. This is what
the snippet above does.

Use this if the worm is a fat body that sits on bricks.

### Option B — grout-line walking (you occupy the mortar lines)

The player is *on* a grout line, and can only turn at intersections. Now you need the lattice.

A grout intersection sits at every brick corner: pixel `(40c, 40r)` for integer `c, r`.
There are 26 x 16 = 416 of them. The player is at an intersection, and a step moves along
one 40 px segment to a neighbouring intersection.

```gdscript
# Player state becomes an intersection, not a brick
var node := Vector2i(4, 6)                 # intersection index

func node_to_px(n: Vector2i) -> Vector2:
    return Vector2(n) * CELL               # intersections sit on the 40px lattice, no +0.5

func node_in_bounds(n: Vector2i) -> bool:
    return n.x >= 0 and n.x <= 25 and n.y >= 0 and n.y <= 15
```

The extra rule that makes it feel like grout rather than a chessboard: **you can only turn
where grout actually runs**. Horizontal grout runs along every row line, so horizontal steps
are always legal. Vertical grout only exists where two bricks of the same row meet, and with
running bond that is every *other* column, offset per row.

```gdscript
# true if there is vertical grout at intersection column n.x on the brick row below line n.y
func has_vertical_grout(n: Vector2i) -> bool:
    # brick row r sits between grout lines r and r+1
    var r := n.y
    # odd rows are shifted half a brick, so their vertical joints are at odd columns
    var parity := r % 2
    return (n.x % 2) == parity
```

Then a step is legal if it is horizontal, or if it is vertical and `has_vertical_grout()`
is true. Everything else is blocked — which is what gives the wall its texture and stops it
feeling like a plain chessboard.

If you go with Option B, tell me and I'll write the real lattice builder — the parity rule
above is the 80% version, and the exact offsets need to match whichever row the texture
actually puts its half-brick shift on.

---

## Drawing the grid on top, for debugging

Paste this into a throwaway node to *see* the lattice over your wall. Keep it in the project
while you build, then delete it.

```gdscript
extends Node2D

const CELL := 40.0
const COLS := 25
const ROWS := 15

func _draw() -> void:
    # brick cells
    for c in COLS:
        for r in ROWS:
            var p := Vector2(c, r) * CELL
            draw_rect(Rect2(p, Vector2(CELL, CELL)), Color(1, 0, 0, 0.25), false, 1.0)
    # intersections
    for c in COLS + 1:
        for r in ROWS + 1:
            draw_circle(Vector2(c, r) * CELL, 2.0, Color(0, 1, 1, 0.9))
```

`_draw()` only runs once; call `queue_redraw()` if anything changes.

---

## Checklist when it feels wrong

| Symptom | Cause |
|---|---|
| Player drifts off the mortar after a while | using `position += dir * speed * delta` instead of snapping to the cell |
| A 2-cell seam appears at x = 0 | `int(x / CELL)` instead of `int(floor(x / CELL))` |
| Movement feels sticky / missed inputs | no input buffer; use `is_action_just_pressed` + a stored `buffered_dir` |
| Player can step outside the wall | missing `in_bounds()` check |
| Steps look uneven at different framerates | `speed * delta` on the *cell* count rather than the pixel distance |
| Grid doesn't line up with the bricks | you're still on `CrapAssets/Wall.png` (39 px, 3 px mortar) — switch to `Assets/Wall_40.png` |
