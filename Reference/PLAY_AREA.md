# Play area and grid — current state

Numbers here are the source of truth. If the texture and the code disagree, the texture is wrong.

---

## Texture: `Assets/Wall_40.png`

| Property | Value |
|---|---|
| Size | **1000 x 644** |
| Bricks | **25 columns x 16 rows** |
| Brick pitch | **40 x 40 px** |
| Mortar | **4 px**, solid black |
| Grout lines | x = 0, 40, 80, ... 1000 (26 lines) — y = 0, 40, 80, ... 640 (17 lines) |
| Top-left | `(0, 0)` — the grout lines are flush with the image edge |

That is **16 rows of playable bricks** (up from 15), and the last grout line at y = 640 sits
at the bottom of the image so the bottom row of bricks is fully enclosed by mortar.

Vertical grout inside the brick field is *texture only* — it is not a rule. See "the bond
trap" below.

---

## Constants for the code

```gdscript
const CELL   := 40.0      # brick pitch
const MORTAR := 4.0       # grout thickness
const COLS   := 25
const ROWS   := 16        # 16 rows of playable bricks

const WALL_W := 1000.0    # COLS * CELL
const WALL_H := 644.0     # ROWS * CELL + MORTAR
```

## Conversions

```gdscript
# brick cell (integer) -> pixel centre of that brick
func cell_to_px(cell: Vector2i) -> Vector2:
    return Vector2(cell) * CELL + Vector2(CELL, CELL) * 0.5

# pixel -> brick cell  (floor, never truncate: int() rounds toward zero and breaks at x < 0)
func px_to_cell(px: Vector2) -> Vector2i:
    return Vector2i(int(floor(px.x / CELL)), int(floor(px.y / CELL)))

# grout intersection index -> pixel  (intersections sit ON the 40px lattice, no +0.5)
func joint_to_px(j: Vector2i) -> Vector2:
    return Vector2(j) * CELL
```

Bounds: cells `0 <= x < 25`, `0 <= y < 16`. Joints `0 <= x <= 25`, `0 <= y <= 16`.

---

## The bond trap (important)

The wall is drawn in **running bond** — alternate brick rows are offset by half a brick, so the
texture has vertical grout at two different x offsets depending on the row.

That is *visual*. It is **not** a movement rule. The collision grid is a plain 40 x 40
orthogonal grid across the whole wall.

Why it matters: if you derive "can I move up here?" from the texture's vertical grout, you get
an inconsistent lattice that changes every other row, and the player will feel like movement is
randomly blocked. Use the plain grid. The running bond stays as decoration.

If you later *want* the bond to matter (so the worm can only turn where real grout runs), that
is a deliberate mechanic, and it should be implemented as an explicit rule with its own parity
test — not inferred from the image.

---

## How the texture was made

`CrapAssets/Wall.png` is the original and is untouched. It is a 982 x 617 photo-ish texture
with a **39 px pitch and 3 px mortar**, and it does not tile cleanly at 40.

`Assets/Wall_40.png` was rebuilt from it:

1. Read the source brick faces at the real 39 px pitch, centre-cropped to 26 x 26 px each
   (well inside the mortar, so no black edge leaks in).
2. Rejected any face whose median brightness was below 70 or whose 5th-percentile brightness
   was below 55 — those were tiles that had caught part of a mortar line or a dark crease.
   That threw out 124 of 329.
3. Resampled the survivors to 32 x 32 and pasted each into a 40 x 40 cell with 4 px of black
   around it, cycling through a shuffled pool so neighbours differ.
4. Result: 25 x 16 cells, mortar exactly 4 px, every brick face clean.

Consequence to be aware of: the wall **repeats** — there are 128 distinct even-row faces and
77 distinct odd-row faces in the pool, so a brick will recur a few times across the wall. At
40 px that is invisible in play. If it ever bothers you, the fix is to generate the brick faces
procedurally instead of sampling them, which also lets you add cracked/loose brick variants for
level design.

---

## Window

`WALL_W` x `WALL_H` = 1000 x 644. Project settings use `canvas_items` stretch with
`expand`, so pick a base resolution that divides nicely — 1000 x 640 (the bottom 4 px of grout
is a border, so it can crop) or a 2x canvas at 2000 x 1288.
