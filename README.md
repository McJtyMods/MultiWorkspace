# MultiWorkspace for Minecraft 26.4 / Fabric

Use JDK 25 and the root wrapper. This branch uses Gradle 9.8.0, Loom 1.19.7, Fabric Loader 0.20.1 and Fabric API 0.169.4+26.4.
The One Probe, Lost Cities and In Control can run together or independently.

## Quick start

Check out the `26.4_fabric` branch of each mod you want to load. Put The One
Probe in `TheOneProbe/`, Lost Cities in `LostCities/` and In Control in
`InControl/`. Run these commands from the workspace root, skipping builds
for absent checkouts.

```sh
python3 tools/configure-gradle-home.py
./gradlew projects
./gradlew :TheOneProbe:build :TheOneProbe:apiJar
./gradlew :LostCities:build :LostCities:apiJar
./gradlew :InControl:build
./gradlew :workspace:classes
./gradlew :workspace:runClient
```

Each mod writes its jars to its own `build/libs/` directory.
To check In Control, enter a world with commands enabled, run
`/incontrol debug`, summon a mob and look at it while pressing **I**.
Edit the JSON rules in `config/incontrol/` under the run directory and
use `/incontrol reload` to apply them.

To check Lost Cities, open **Create New World → More → Cities** and choose
`onlycities`. Regenerate its block tags with `./gradlew :LostCities:runDatagen`.
Use `./gradlew :workspace:runServer` for the dedicated server.

Import the root `build.gradle` into IntelliJ. Reload Gradle after adding mods.
Use `./gradlew :workspace:ideaSyncTask` to generate the combined **Client** and
**Server** configurations. The root name `26_4_fabric` matches IntelliJ's module
naming. Loom loads the included main source sets directly.

Run `./gradlew :TheOneProbe:runClientGameTest` with a graphical display for
the probe, networking, command screens, blacklist and boat preview checks.

## Adding a port

1. Put each `26.4_fabric` checkout in its own directory under the workspace root,
   such as `McJtyLib/`. Each mod keeps its own Git repository. If the nested
   checkout is missing, Gradle also checks the sibling path `../McJtyLib_fabric`.
   For a different location use `-Pmod.McJtyLib=/path/to/checkout`.
2. Run `./gradlew projects` and look for the logical project name, for example
   `:McJtyLib`. Settings include known checkouts with a `build.gradle` and skip
   missing ones. For a new mod name update `settings.gradle`, `co.sh` and `.gitignore`.
3. Build the new project and `:workspace:classes`, then test the combined client.
   Use `./gradlew :McJtyLib:dependencyInsight --configuration compileClasspath --dependency theoneprobe`
   to verify that `top()` selects `project :TheOneProbe`.
4. Also check the standalone build with the corresponding Maven dependencies.

The optional `./co.sh` clones available `26.4_fabric` branches into the workspace root.
It skips existing checkouts and unavailable branches. A legacy `Trinkets` checkout
is used only when `FancyTrinkets` is absent.

## Shared build settings

Mods using `gradletools.gradle` should check `-Pgradletools_path`, the integrated
root, the parent `../gradletools.gradle`, `../Multi_fabric/gradletools.gradle` and their standalone
local script before using the [remote branch](https://raw.githubusercontent.com/McJtyMods/MultiWorkspace/26.4_fabric/gradletools.gradle).
That fallback requires the branch to be published. The One Probe keeps its own
standalone build settings.

The workspace includes all local mod outputs automatically. Declare dependencies
in the consuming mod. The helpers `top()`, `mcjtylib()`, `rftoolsbase()`,
`lostcities()`, `hologui()` and `ariente()` select included projects first.
When the dependency is absent, use a compatible standalone artifact. For
unpublished ports provide the corresponding version property when an artifact
is available, for example `-Pmcjtylib_version=<version>`.

The One Probe's mod version is `26.4-17.0.0-fabric`. The default standalone
Maven coordinate assumes the first Jenkins build,
`mcjty.theoneprobe:theoneprobe:26.4-17.0.0-fabric-1`. Override the artifact
version with `-Ptop_version=<version>`. Keep the Jenkins suffix out of mod
dependency declarations.

`mc()` adds Minecraft, Fabric Loader and Fabric API. `config()` supplies
Forge Config API Port 26.4.2 and `energy()` bundles Team Reborn Energy 5.0.0.
Use `runDatagen` on mods with a data generation entrypoint.

The development runtime defaults to JEI 32.5.0.12. To use Reliable Recipe
Viewer 9.0.4, run `./gradlew -PrrvRuntime :workspace:runClient` or pass the
same property to `:workspace:runServer`. The workspace excludes transitive
JEI runtime dependencies in that mode. Standalone mods using
`mcjtylib(mcjtylib_rrv_version)` can specify `-Pmcjtylib_rrv_version=<version>`
or use the standard `mcjtylib_version` fallback.

## Gradle cache isolation

The workspace wrappers default to `./.gradle-user-home`, keeping this Minecraft
version and loader's assets, NeoGradle/Loom caches, dependencies, and daemons
separate from other workspaces. An explicit `GRADLE_USER_HOME` or
`--gradle-user-home` is supported, but must belong to this same target. The
`.minecraft-target` marker rejects reuse by another version or loader, including
through symlinks. The shared `~/.gradle` home is rejected before project setup.
Keep private cache directories separate; do not symlink their mutable contents.
NeoGradle library-list cache keys include the home and checkout paths so moving
to a new home regenerates lists containing absolute dependency paths.

Install the home guard for standalone builds after checkout or recreating the
private home:

```sh
python3 tools/configure-gradle-home.py
```

In each IntelliJ project, open **Settings > Build, Execution, Deployment >
Build Tools > Gradle** and set **Gradle user home** to the absolute
`.gradle-user-home` path printed by the helper. Click **Apply**, then reload all
Gradle projects to regenerate the Minecraft run configurations before launching.
The field sits above the per-Gradle-build settings and applies to all Gradle
builds linked in the current IntelliJ project/window. Open different Minecraft
workspaces as separate IntelliJ projects, each with its own home. IntelliJ stores
this value per IDE project, but also updates an application default that projects
without their own value can inherit. Set each workspace's home explicitly; the
target guard rejects an incorrectly inherited home. Setting
`serviceDirectoryPath` in `.idea/gradle.xml` is ignored
by current IntelliJ versions. The helper prepares the home and prints these
instructions. IntelliJ does not execute the `gradlew` shell script. Old
Application configurations still reference old absolute cache paths until
regenerated.

For standalone mod builds, use this workspace's wrapper with `-p /path/to/mod`,
or use the mod's wrapper with
`--gradle-user-home /path/to/workspace/.gradle-user-home`. The installed init
script also checks standalone and IDE builds using that home. CI should allocate
one Gradle user home per Minecraft version and loader (or per checkout). A fresh
home downloads its own dependencies; do not copy old NeoGradle execution caches
or generated absolute-path library lists into it. User-level `gradle.properties`
and credentials are not copied; supply any required settings separately.
When porting the workspace, update `minecraftTarget` in
`gradle/gradle-home.init.gradle` and use a fresh home for the new target.
Preserve the wrapper customizations when upgrading Gradle.
