# src/server -> ServerScriptService.Server

Owner: luau-engineer. One system per ModuleScript, one bootstrap script.

```
Main.server.luau          builds assets and world, then starts Net, PlotService, CafeService, CatService, DataService
World/
  AssetRegistry.luau      ReplicatedStorage.Assets access: clone(name), a plain block if missing
  Layout.luau             pure numbers: plot placement, spots, anchors, tables, area spawn and lure points
  WorldBuilder.luau       builds workspace.World (ground, street, 8 plots, alley, park, gate, spawn)
Services/
  Net.luau                creates RemoteEvents, rate limits client calls, fire/toast helpers
  DataService.luau        ProfileStore sessions, migration, settle on leave, offline gain, PolicyService cache
  PlotService.luau        plot assignment and release
  CafeService.luau        income sync, placement, sell, upgrades, decor, lures inventory, offline claim
  CatService.luau         stray spawning, GrabBegin/GrabEnd, carry and check-in, lures at lure spots
Util/
  Guard.luau              remote argument validators
  RateLimiter.luau        token bucket per key
Vendor/
  ProfileStore.luau       MadStudioRoblox/ProfileStore (Apache-2.0, text in ProfileStore.LICENSE.md; the "(MIT)" in its line 2 is our own wrong note), header changed to --!nonstrict only
```
