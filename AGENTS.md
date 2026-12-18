# AGENTS.md

## Big picture
- This is the **NeoForge 26.4 MultiWorkspace**. Check out each mod inside this root in a directory such as `TheOneProbe/`. Root `settings.gradle` includes these nested repositories and the `workspace` aggregator. Sibling `*_neo` checkouts remain a fallback.
- Treat each top-level mod folder (`McJtyLib`, `RFToolsBase`, `RFToolsUtility`, `LostCities`, etc.) as a repo that should still build standalone. The root workspace is mainly for integrated development and debugging.
- Shared Gradle behavior lives in `gradletools.gradle`. Check for an explicit `gradletools_path`, the integrated root script, `../gradletools.gradle`, `../Multi_neo/gradletools.gradle` and a standalone local script before using the matching 26.4 remote copy. The One Probe is self-contained.
- `workspace/build.gradle` is the dev runtime hub: it adds every included mod as both `modSource` and `implementation`, so integrated playtesting uses the local checkouts.
- The workspace coordinator is excluded from NeoGradle's automatic mod sources. Its IDE and Gradle run classpaths filter out jars for included source mods; keep this filtering when changing run configuration to avoid invalid coordinator metadata and duplicate mod discovery.

## Dependency / architecture map
- `McJtyLib` is the common foundation library (`McJtyLib/README.md`, `McJtyLib/src/main/java/mcjty/lib/...`).
- RFTools-family mods generally layer as **`McJtyLib` -> `RFToolsBase` -> feature mod** (see `RFToolsUtility/build.gradle`, `RFToolsPower/build.gradle`, `RFToolsStorage/build.gradle`).
- Build dependencies are declared through helper functions from `gradletools.gradle` such as `mc()`, `mcjtylib()`, `rftoolsbase()`, `top()`, `jei()`, `patchouli()`, `curios()`, `lostcities()` instead of repeating Maven coordinates.
- Dependency helpers always prefer included local checkouts (including McJtyLib, RFToolsBase, and TheOneProbe); published Maven artifacts are standalone fallbacks.
- External integrations worth preserving: The One Probe API, JEI, Patchouli, Curios, and LostCities; publishing hooks for Modrinth/CurseForge are also centralized in `gradletools.gradle`.

## Code structure patterns to follow
- Mod entrypoints are intentionally thin. Follow the pattern in `RFToolsBase/src/main/java/mcjty/rftoolsbase/RFToolsBase.java`, `RFToolsUtility/.../RFToolsUtility.java`, and `LostCities/.../LostCities.java`:
  - register config,
  - initialize `setup/Registration`,
  - attach event listeners,
  - branch client-only listeners on `Dist`.
- Most feature work belongs in a **module class** implementing `mcjty.lib.modules.IModule`; mods collect them with `mcjty.lib.modules.Modules` (`McJtyLib/src/main/java/mcjty/lib/modules/Modules.java`). Add new gameplay areas by registering a module in the mod’s `setupModules(...)`, not by bloating the `@Mod` class.
- Central registries live in each mod’s `setup/Registration.java`. Use the existing `RBlockRegistry`, `DeferredBlocks`, `DeferredItems`, and `DeferredRegister` instances there rather than creating ad-hoc registries elsewhere.
- Data components and player/entity attachments are first-class patterns here (examples: `RFToolsBase/modules/*Module.java` and `RFToolsUtility/setup/Registration.java`). Prefer them over older NBT-only storage approaches when touching related systems.
- Creative-tab population is routed through the mod `setup` object plus `Registration.TAB`; examples are in `RFToolsBase/setup/Registration.java` and `RFToolsUtility/setup/Registration.java`.

## Data generation, assets, and networking
- Many mods include `src/generated/resources` in `sourceSets.main.resources`; generated assets are expected to be committed/used from there.
- Datagen is usually driven from the mod entrypoint via `GatherDataEvent` and delegated into modules with `mcjty.lib.datagen.DataGen` / `Dob` builders (see `RFToolsBase.java`, `RFToolsUtility.java`, `modules/crafting/CraftingModule.java`).
- Networking is standardized around NeoForge `PayloadRegistrar` with `.versioned("1.0").optional()` in `*Messages.java`, often wrapped by McJtyLib helper packets/typed commands (`McJtyLib/src/main/java/mcjty/lib/network/Networking.java`).

## Cross-mod communication to be aware of
- `RFToolsUtility` exposes IMC hooks for `getTeleportationManager` and `getScreenModuleRegistry` in `RFToolsUtility.java`.
- `LostCities` exposes IMC APIs through `ILostCities.GET_LOST_CITIES` / `GET_LOST_CITIES_PRE`; do not break those method strings or callback shapes.
- The One Probe is both a dependency and an API surface used by other mods; avoid changes that silently break `mcjty.theoneprobe.api` consumers.

## Developer workflow
- Preferred IDE setup comes from the root README: open the **root `build.gradle`** in IntelliJ, reload the Gradle projects, then use the generated run config for the `workspace` module.
- Command-line work should usually be run from the repo root with project-qualified tasks, for example:
  - `./gradlew :workspace:runClient`
  - `./gradlew :TheOneProbe:build :TheOneProbe:apiJar :workspace:classes`
  - `./gradlew :RFToolsUtility:build`
  - `./gradlew :RFToolsUtility:runClientData`
- Important environment note: current builds require **Java 25 to launch Gradle, and the scripts target Java toolchain 25** (`java.toolchain.languageVersion = 25`). A root `gradlew projects` run failed under Java 8 in this workspace, so fix `JAVA_HOME` first if Gradle dies early.
- For the McJtyLib port, keep the JUnit regression checks for transactions, NBT conversion, and model JSON. Run `:McJtyLib:test` or `:McJtyLib:portingRegression`, plus targeted builds, datagen, and `:workspace` game runs.
- Publishing tasks are conditional: `modrinth` needs `modrinth_token`, `curseforge` needs `curseforge_key`, and some modules publish to a local Maven repo when `local_maven` is set.

