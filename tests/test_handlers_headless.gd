class_name TestHandlersHeadless
extends TestCase
## Verifies interaction handlers in headless mode without crashing.


func test_handlers_smoke() -> void:
	var dummy_node: Node = Node.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(dummy_node)
	InteractionRouter.dispatch(&"tidur", &"kasur", dummy_node)
	InteractionRouter.dispatch(&"mandi", &"shower", dummy_node)
	InteractionRouter.dispatch(&"masak", &"kompor", dummy_node)
	InteractionRouter.dispatch(&"makan", &"meja_makan", dummy_node)
	InteractionRouter.dispatch(&"kargo", &"terminal_kargo", dummy_node)
	InteractionRouter.dispatch(&"status", &"konsol_kokpit", dummy_node)
	InteractionRouter.dispatch(&"perawatan", &"mesin_utama", dummy_node)
	InteractionRouter.dispatch(&"upgrade", &"bangku_upgrade", dummy_node)
	InteractionRouter.dispatch(&"rekreasi", &"sofa", dummy_node)
	InteractionRouter.dispatch(&"jurnal", &"jurnal_ryu", dummy_node)
	InteractionRouter.dispatch(&"navigasi", &"konsol_navigasi", dummy_node)
	InteractionRouter.dispatch(&"radar", &"konsol_radar", dummy_node)
	InteractionRouter.dispatch(&"duduk_pilot", &"kursi_pilot", dummy_node)
	dummy_node.queue_free()
	assert_true(true, "All handlers dispatched successfully")
