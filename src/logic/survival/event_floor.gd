class_name EventFloor
extends RefCounted
## Protects vital ship stats from fatal drop on non-risky event choices.

const DEFAULT_FLOOR: float = 5.0


static func clamp_loss(current_val: float, loss_amount: float, floor_min: float = DEFAULT_FLOOR) -> float:
	var abs_loss: float = absf(loss_amount)
	if current_val <= floor_min:
		return 0.0
	var max_allowed_loss: float = maxf(0.0, current_val - floor_min)
	return minf(abs_loss, max_allowed_loss)
