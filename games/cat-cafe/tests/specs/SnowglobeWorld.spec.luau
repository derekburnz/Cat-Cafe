--!strict
-- server World/SnowglobeWorld: where Snowglobe Village stands, where a trip in lands and where the globe stands in the
-- Town Square (snowglobe-village-spec section 3).
return function()
	local ServerScriptService = game:GetService("ServerScriptService")
	local SnowglobeWorld = require(ServerScriptService.Server.World.SnowglobeWorld) :: any
	local HarvestWorld = require(ServerScriptService.Server.World.HarvestWorld) :: any
	local Layout = require(ServerScriptService.Server.World.Layout) :: any

	local function flat(at: Vector3): number
		local offset = at - SnowglobeWorld.CENTER
		return math.sqrt(offset.X * offset.X + offset.Z * offset.Z)
	end

	describe("SnowglobeWorld", function()
		it("stands far from every other area and from Harvest Hollow", function()
			for id, spec in Layout.areas do
				local reach = math.max(spec.halfWidth or 0, spec.halfDepth or 0) + 130
				local apart = Vector3.new(
					(spec.center.x :: number) - SnowglobeWorld.CENTER.X,
					0,
					(spec.center.z :: number) - SnowglobeWorld.CENTER.Z
				)
				if apart.Magnitude <= reach then
					error(
						string.format(
							"Snowglobe Village is %.0f studs from %s",
							apart.Magnitude,
							tostring(id)
						)
					)
				end
			end
			expect((HarvestWorld.CENTER - SnowglobeWorld.CENTER).Magnitude > 400).to.equal(true)
		end)

		it(
			"has the set's 12 snowflakes and 14 stray spots, all inside the barrier ring and over the Floor",
			function()
				expect(SnowglobeWorld.flakeCount).to.equal(12)
				expect(#SnowglobeWorld.flakes).to.equal(12)
				expect(#SnowglobeWorld.spawns).to.equal(14)
				local size = SnowglobeWorld.FLOOR_SIZE
				expect(size.X >= 128 and size.Z >= 128 and size.Y > 0).to.equal(true)
				local all = table.clone(SnowglobeWorld.spawns)
				for _, at in SnowglobeWorld.flakes do
					table.insert(all, at)
				end
				table.insert(all, SnowglobeWorld.nook)
				for _, at in all do
					expect(SnowglobeWorld.inArea(at)).to.equal(true)
					expect(flat(at) < SnowglobeWorld.BARRIER_RADIUS - 2).to.equal(true)
				end
			end
		)

		it("keeps every roam box inside the barrier's inner face", function()
			for _, box in SnowglobeWorld.roamBoxes do
				for _, corner in
					{
						{ box.x1, box.z1 },
						{ box.x1, box.z2 },
						{ box.x2, box.z1 },
						{ box.x2, box.z2 },
					}
				do
					local r = math.sqrt(corner[1] * corner[1] + corner[2] * corner[2])
					expect(r < SnowglobeWorld.BARRIER_RADIUS - 3).to.equal(true)
				end
			end
		end)

		it("lands a trip on the player spawn inside the ring, facing into the village", function()
			local landing = SnowglobeWorld.landingPoint()
			expect(SnowglobeWorld.inArea(landing)).to.equal(true)
			expect(landing.Y > SnowglobeWorld.CENTER.Y).to.equal(true)
			expect(SnowglobeWorld.front(math.pi).Z > 0.99).to.equal(true) -- landing()'s turn
			for _, spot in SnowglobeWorld.spawns do
				expect((spot - landing).Magnitude > 8).to.equal(true) -- no stray spot under the landing
			end
			expect(SnowglobeWorld.inArea(Vector3.new(0, 0, 0))).to.equal(false)
		end)

		it("turns the Gift Stall to face the lamp lane", function()
			local look = SnowglobeWorld.front(SnowglobeWorld.stallYaw)
			expect(look.X > 0.99).to.equal(true)
		end)

		it("puts the globe and the board at the lane's two ends, facing the cannon", function()
			-- #5725: off every station's front; the globe's back (12.8 behind) clear of the garden wall at 67.5
			local at = SnowglobeWorld.PORTAL_AT
			expect(math.abs(at.Z) < 1).to.equal(true)
			expect(at.X + 12.8 < 67.5).to.equal(true)
			local toCannon = (Vector3.new(0, at.Y, 0) - at).Unit
			expect(SnowglobeWorld.front(SnowglobeWorld.portalYaw()):Dot(toCannon) > 0.99).to.equal(
				true
			)
			local board = SnowglobeWorld.ADVENT_AT
			expect(math.abs(board.Z) < 1).to.equal(true)
			expect(board.X < -54 and board.X - 2 > -67.5).to.equal(true)
			local toCannonB = (Vector3.new(0, board.Y, 0) - board).Unit
			expect(SnowglobeWorld.front(SnowglobeWorld.adventYaw()):Dot(toCannonB) > 0.99).to.equal(
				true
			)
			expect(#SnowglobeWorld.MAKE_ROOM).to.equal(3)
		end)

		it("knows which square props stand on the globe's and the board's spots", function()
			-- #5725: makeRoom walks the square's descendants (its props sit in AreaWhole Chunks by then) with this test
			expect(SnowglobeWorld.inTheWay("CatCafe_Square_GardenMid", 60.75, 0)).to.equal(true)
			expect(SnowglobeWorld.inTheWay("CatCafe_Square_GardenMid", -60.75, 0)).to.equal(true)
			expect(SnowglobeWorld.inTheWay("CatCafe_Square_BuntingShort", 53, 0)).to.equal(true)
			expect(SnowglobeWorld.inTheWay("CatCafe_Square_BuntingShort", -53, 0)).to.equal(false)
			expect(SnowglobeWorld.inTheWay("CatCafe_Square_Garden", 60.75, 21.5)).to.equal(false)
			expect(SnowglobeWorld.inTheWay("Chunk", 60.75, 0)).to.equal(false)
		end)
	end)
end
