# AGENTS.md

## Workspace

- This is the Fabric 26.4 MultiWorkSpace. Use Java 25, Gradle 9.8.0 and Fabric Loom 1.19.7.
- Check out each mod inside this root in a directory such as `TheOneProbe/`. Root settings prefer nested repositories and fall back to sibling `*_fabric` checkouts. Each mod must also build standalone. Override checkout paths with `-Pmod.<Name>=<path>`.
- Shared behavior lives in `gradletools.gradle`. Check for an explicit `gradletools_path`, the integrated root script, `../gradletools.gradle`, `../Multi_fabric/gradletools.gradle` and a standalone local script before using the matching remote Fabric branch. Keep local copies excluded from Git.
- `workspace/build.gradle` collects every included mod through Loom mod source sets and implementation dependencies; it has no dummy mod entrypoint.
- Keep `generateRunConfig` enabled for workspace runs; Loom disables IDE generation for subprojects by default. Use the dot-free Gradle root name `26_4_fabric` to match IntelliJ module names. `:workspace:ideaSyncTask` generates the combined `Client` and `Server` configurations.
- Dependency helpers and aggregate runs always prefer included local checkouts of McJtyLib, RFToolsBase, TheOneProbe, and other mods. Published artifacts are standalone fallbacks.
- `rftoolsbase()` uses the included local port until a Jenkins artifact exists. When porting Power and XNet, preserve standalone support for the adjacent `RFToolsBase/` checkout.

## Fabric conventions

- Use separate `ModInitializer` and `ClientModInitializer` entrypoints in `fabric.mod.json`.
- Register native registries during common initialization. McJtyLib deferred register helpers use `register()` without event bus arguments.
- Use Fabric block/item lookups, attachments, events, extended menus and transfer transactions. GUI slot helpers are library-owned APIs; automation uses native Fabric Storage and Team Reborn EnergyStorage.
- Forge Config API Port provides the TOML config API. Use its Fabric v6 API and `fuzs.forgeconfigapiport.fabric.fml.config.ModConfig`. The config spec still uses `net.neoforged.neoforge.common.ModConfigSpec`.
- Separate server and client payload receivers. TOP discovers plugins via the `theoneprobe` entrypoint.
- Datagen uses Fabric's `DataGeneratorEntrypoint`, `FabricPackOutput` and registry lookup future. Generated resources remain under `src/generated/resources`.
- Only include Fabric ports; this workspace does not convert other sibling mods automatically.
- Use `ModHoloGui/`, `Ariente/` and `ArienteWorld/` for those ports. Their development runs load the included class directories. The opt-in tutorial harness belongs in `ArienteWorld/tools/`.

## Checks

- `./gradlew :TheOneProbe:build :TheOneProbe:apiJar :workspace:classes`
- `./gradlew :TheOneProbe:runClientGameTest` needs a graphical display.

### Additional checks as mods are ported

- `./gradlew :McJtyLib:build :RFToolsUtility:build :workspace:classes`
- `./gradlew -PtransferTests :McJtyLib:runTransferTest` runs item/fluid transaction checks in Fabric and exits.
- `./gradlew -PtransferTests :McJtyLib:runDatagenTest` checks recipe, advancement, loot and model generation.
- `./gradlew -PtransferTests -PclientTests :McJtyLib:runClient` checks pipelines, SDL input and text focus, then exits.
- `./gradlew :workspace:runClient` and `:workspace:runServer` cover game behavior.
- `./gradlew :<Mod>:runDatagen` requires that mod's datagen entrypoint.
- Do not publish or push without the user's instruction. The user's staging preference includes additions, modifications and deletions; do not add a copied shared script to McJtyLib.

- Use `RFToolsUtility/` for the utility port. Run `./gradlew -PutilityPortTests :RFToolsUtility:runClientGameTest` for its native transfer, module installation, recipe and menu checks.
