extends Polygon2D


export var direction : Vector2


# Called when the node enters the scene tree for the first time.
func _ready():
	if direction.x > 0 and direction.y == 0:
		$LeftToRight.visible = true
	if direction.x < 0 and direction.y == 0:
		$RightToLeft.visible = true
	if direction.x == 0 and direction.y > 0:
		$UpToDown.visible = true
	if direction.x == 0 and direction.y < 0:
		$DownToUp.visible = true
