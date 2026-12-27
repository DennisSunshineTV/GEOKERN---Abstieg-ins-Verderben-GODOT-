extends LevelPlan
## Level 44 „Herz der Erde“: der äußere Reaktorring. Felstunnel, Ringstege um den goldenen
## Kernstrahl, zerstörte Brücken, Saal des Kernavatars. Daneben steht zum ersten Mal die
## Maschine GEOKERN.

const HEART := Color(1.0, 0.72, 0.30)
const INNER := 9.0
const OUTER := 15.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 20, Vector3(0, 0, 18), -56.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.82, 0.80, 0.80)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.72
	baker.min_sky = 0.42
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.14, 0.12, 0.10, 0.40)

	_mouth()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.deck(34, 2.0, 6.0)
	var core := route.ring(INNER, OUTER, PI * 0.5, -1.0)
	_core(core)
	route.support = LevelRoute.Support.PIER
	route.deck(12)
	route.stairs(-2.85)
	route.platform(20, 20, 1)
	route.checkpoint()
	_control_ring()
	route.support = LevelRoute.Support.NONE
	_shattered(5)
	route.support = LevelRoute.Support.PIER
	route.platform(16, 16, 1)
	route.checkpoint()
	route.stairs(3.8)
	route.broken_deck(34, 3)
	route.support = LevelRoute.Support.NONE
	var second := route.ring(5.6, 9.6, -PI * 0.5 + PI, 1.0)
	_side_reactor(second)
	route.support = LevelRoute.Support.PIER
	route.deck(14)
	route.platform(16, 16, 0)
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	_shattered(4)
	route.support = LevelRoute.Support.PIER
	route.platform(14, 18, 0)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.4), 0.0, 11.0, 10.0, 0.9, HEART, LIGHT, HEART)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 15.0, -20, -4), 0.0, Vector3(13, 46, 9), HEART, LIGHT)
	g.pop()
	route.tunnel(26, LevelIndustry.chamfer(9, 8.2, 2.4), 4.0, HEART)
	route.checkpoint(-2.0)
	_arena()
	_place_machine(core + Vector3(112.0, 14.0, -70.0))
	_heart(core)
	_finish(baker)


## Tunnelausgang im Fels mit Blick auf den Kern (Bild 1).
func _mouth() -> void:
	route.platform(26, 20, 0, 0.0, false)
	var profile := LevelIndustry.arch(9.0, 5.6, 20)
	g.push(route.position, route.yaw)
	g.push(Vector3(0, 0, 26))
	works.tunnel(profile, 14, 4.6, 0.6, LIGHT, AMBER, Surface.ARMOR)
	works.shell(profile, 1.3, 14)
	g.push(Vector3(0, 0, -14), PI)
	works.frame(profile, 2.0, 1.0, 2.2, LIGHT, Surface.ARMOR)
	g.pop()
	g.pop()
	g.box(Surface.ARMOR, Vector3(0, 7, 26.6), Vector3(20, 17, 0.8), 0.1, true, DARK)
	kit.boulder(Vector3(-17, -6, 13), Vector3(14, 38, 26), route.stone, 3)
	kit.boulder(Vector3(17, -10, 14), Vector3(13, 26, 24), route.stone, 3)
	kit.rubble(Vector3(-5.5, 0, 6), 2.4, 10, 0.7)
	kit.rubble(Vector3(6.0, 0, 13), 2.0, 8, 0.6)
	kit.crate_stack(Vector3(-6.4, 0, 19), 0.3)
	kit.bollard(Vector3(8.6, 0, 1.6))
	kit.bollard(Vector3(-8.6, 0, 1.6))
	works.grate(Vector3(0, 0, 13), Vector2(5, 16))
	g.pop()


## Kernturm im goldenen Strahl, darum Riesenringe und schräge Pfeiler.
func _core(center: Vector3) -> void:
	mantle.lift_column(center, INNER + 0.02, route.base, center.y + 24.0, HEART, 15, 9.0)
	mantle.torus(Surface.ARMOR, center + Vector3.DOWN * 1.8, OUTER - 0.6, 1.3, LIGHT, 40)
	mantle.energy_column(center + Vector3.UP * 24.0, 5.0, 60.0, HEART, 420.0)
	for k in 3:
		mantle.orbit_ring(center + Vector3.UP * (13.0 + k * 13.0), 24.0 - k * 4.0, 0.05 * (k - 1), k * 1.1, HEART, 26)
	mantle.orbit_ring(center + Vector3.DOWN * 18.0, 22.0, 0.0, 0.0, HEART, 26)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		mantle.buttress(center + LevelGeometry.polar(36.0, a, -56.0), center + LevelGeometry.polar(17.0, a, 58.0), Vector2(5, 6), Vector2(3, 4), atan2(-cos(a), -sin(a)), DARK * 1.5, false)
	for k in 14:
		var a := TAU * k / 14.0
		mantle.lightning(center + LevelGeometry.polar(4.0, a, 26.0 + k * 1.6), center + LevelGeometry.polar(22.0 - k * 0.5, a + 0.6, 14.0 + (k % 3) * 13.0), HEART, 2.0, 0.2)


## Steuerplattform mit Konsolenkranz (Bild 2).
func _control_ring() -> void:
	g.push(route.position, route.yaw)
	for k in 3:
		var a := PI + 0.25 + k * 0.4
		kit.console(Vector3(0, 0, 10) + LevelGeometry.polar(7.4, a), atan2(-cos(a), -sin(a)), 2.4, HEART)
	kit.floor_cable([Vector3(-7, 0, 14), Vector3(-5, 0, 16), Vector3(-7.5, 0, 17.5), Vector3(-5, 0, 18.5)], 0.09)
	kit.paint_ring(Vector3(0, 0, 10), 4.0, 0.3, 0, TAU, HAZARD)
	g.pop()


## Schwebende Reste zerstörter Stege.
func _shattered(count: int) -> void:
	for k in count:
		route.gap(2.15, [0.3, -0.4, 0.5, -0.3, 0.2][k % 5])
		var before := route.position
		route.slab([5.0, 4.2, 4.6, 5.4, 4.4][k % 5])
		g.push(before, route.yaw)
		for m in 5:
			var x := g.random.randf_range(-2.0, 2.0)
			g.tube(Surface.STEEL, [Vector3(x, -0.3, 0.1), Vector3(x, -0.5, 0.8), Vector3(x + 0.3, -1.2, 1.1)], 0.05, 5, LevelIndustry.RUST)
			kit.cable(Vector3(x, -0.5, -0.4), Vector3(x * 0.4, -3.4, -2.0), 0.4, 0.05)
		g.pop()
	route.gap(2.1)


func _side_reactor(center: Vector3) -> void:
	mantle.lift_column(center, 5.62, route.base, center.y + 18.0, HEART, 12, 8.0)
	mantle.coil(center + Vector3.UP * 19.0, 3.0, 12.0, HEART, 6)
	for k in 6:
		var a := TAU * k / 6.0
		mantle.lightning(center + LevelGeometry.polar(3.0, a, 30.0), center + LevelGeometry.polar(13.0, a + 0.7, 22.0 + 3.0 * (k % 2)), HEART, 1.8, 0.18)


func _heart(core: Vector3) -> void:
	var box := mantle.enclose(route, 50.0, 128.0, Surface.MAGMA, 0.15, 12.0, Color(0.82, 0.78, 0.76), -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base, HEART, 300.0, 36.0)
	for k in 5:
		g.add_lamp(core + LevelGeometry.polar(18.0, k * 1.3, -40.0 + k * 9.0), HEART, 320.0, 48.0)
	var wide := box.grow(28.0)
	_scatter(wide, 8, 21.0, 28.0, func(spot: Vector3, yaw: float) -> void:
		mantle.bastion(spot, yaw, Vector3(14, g.random.randf_range(76.0, 100.0), 13), HEART, LIGHT * 0.9, 0.55))
	_scatter(wide, 6, 18.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(52.0, 84.0)
		depths.mesa(spot + Vector3.UP * height, 8.0, height + 3.0, roundi(spot.x), route.stone, 1.05, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 8.0, yaw, 4.6, height, HEART))


## Thronsaal unter dem Kernstrahl (Bild 3).
func _arena() -> void:
	var center := route.arena(38.0)
	g.push(center, route.yaw)
	mantle.arena_floor(38.0, HEART, true)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(30, -54), Vector2(40, -6), Vector2(40, 1.2)], 40, DARK * 1.3)
	mantle.rampart(38.6, 8.0, 12.0, LIGHT, HEART, HEART, 0)
	mantle.arena_props(38.0, 6, HEART)
	for k in 12:
		var a := PI * 0.5 + TAU * (k + 0.5) / 12.0
		mantle.buttress(LevelGeometry.polar(44.0, a, -10), LevelGeometry.polar(26.0, a, 42), Vector2(4, 5.6), Vector2(3, 4), atan2(-cos(a), -sin(a)), DARK * 1.5, false)
	for k in 3:
		mantle.orbit_ring(Vector3(0, 20 + k * 9.0, -20), 21.0 - k * 4.0, 0.0, k * 0.7, HEART, 26)
	mantle.energy_column(Vector3(0, 9.0, -28), 3.4, 56.0, HEART, 420.0)
	for k in 10:
		var a := TAU * k / 10.0
		mantle.lightning(Vector3(0, 14.0 + k * 2.6, -28) + LevelGeometry.polar(2.0, a), Vector3(0, 20 + (k % 3) * 9.0, -20) + LevelGeometry.polar(19.0 - (k % 3) * 4.0, a + 0.5), HEART, 1.8, 0.2)
	_throne(Vector3(0, 0, -28))
	for k in 5:
		var a := PI * 0.5 + (0.32 if k < 3 else -0.32) + (k % 3) * (0.16 if k < 3 else -0.16)
		kit.rubble(LevelGeometry.polar(33.0, a), 2.6, 10, 1.0)
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.82, 0.56), 460.0, 60.0)
	g.pop()


## Altar der Zentralmaschine.
func _throne(position: Vector3) -> void:
	g.push(position)
	for k in 3:
		g.box(Surface.ARMOR, Vector3(0, 0.5 + k * 1.0, -k * 0.6), Vector3(16 - k * 3.0, 1.0, 11 - k * 2.0), 0.15, true, LIGHT if k % 2 else DARK * 1.4)
	kit.stairs(Vector3(0, 0, 5.5 + 5 * 0.34), 0.0, 4.0, 0.95, 0.34, Surface.PLATES, false)
	mantle.gate(Vector3(0, 3.0, 0.8), 0.0, 3.6, 4.2, 1.0, HEART)
	g.quad(Surface.GLOW, Vector3(-1.8, 3.0, -0.4), Vector3(1.8, 3.0, -0.4), Vector3(1.8, 7.2, -0.4), Vector3(-1.8, 7.2, -0.4), Color(HEART * 0.8, 1.0), 9.0)
	for x: float in [-1.0, 1.0]:
		mantle.buttress(Vector3(x * 5.4, 2.0, -1), Vector3(x * 4.0, 10.0, -1.6), Vector2(2.6, 3.0), Vector2(1.4, 1.8), 0.0, LIGHT)
		mantle.buttress(Vector3(x * 8.8, 0, 1), Vector3(x * 7.8, 5.0, 0.4), Vector2(2.4, 3.0), Vector2(1.2, 1.8), 0.0, DARK * 1.4)
		kit.light_strip(Vector3(x * 5.2, 3.4, 0.54), Vector3(x * 4.4, 8.0, 0.0), Vector3(0, 0.1, 1), HEART, 14.0, 0.5, 20.0)
	mantle.lathe(Surface.ARMOR, Vector3(0, 8.4, -1), [Vector2(4.4, 0), Vector2(4.8, 0.8), Vector2(3.6, 1.6), Vector2(2.4, 1.6)], 20, LIGHT)
	g.add_lamp(Vector3(0, 5, 4.0), HEART, 160.0, 26.0)
	g.pop()
