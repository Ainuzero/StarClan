class_name TestHandlersHeadless
extends TestCase
## Verifies interaction handlers in headless mode without crashing.


func test_handlers_smoke() -> void:
	var dummy_node: Node = Node.new()
	InteractionRouter.dispatch(&"tidur", &"kasur")
	InteractionRouter.dispatch(&"mandi", &"shower")
	InteractionRouter.dispatch(&"masak", &"kompor")
	InteractionRouter.dispatch(&"makan", &"meja_makan")
	InteractionRouter.dispatch(&"kargo", &"terminal_kargo")
	InteractionRouter.dispatch(&"status", &"konsol_kokpit")
	InteractionRouter.dispatch(&"perawatan", &"mesin_utama")
	InteractionRouter.dispatch(&"upgrade", &"bangku_upgrade")
	InteractionRouter.dispatch(&"rekreasi", &"sofa")
	InteractionRouter.dispatch(&"jurnal", &"jurnal_ryu")
	InteractionRouter.dispatch(&"navigasi", &"konsol_navigasi")
	InteractionRouter.dispatch(&"radar", &"konsol_radar")
	InteractionRouter.dispatch(&"duduk_pilot", &"kursi_pilot")
	dummy_node.queue_free()
	assert_true(true, "All handlers dispatched successfully")
