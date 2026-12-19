# MultiWorkspace for Minecraft 26.4 / NeoForge

Use JDK 25 and the root wrapper. This branch uses Gradle 9.2.1, NeoGradle 7.1.39 and NeoForge 26.4.0.34-beta.
The One Probe, Lost Cities and In Control can run together or independently.

## Quick start

Check out the `26.4_neo` branch of each mod you want to load. Put The One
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
`onlycities`. Regenerate its block tags with `./gradlew :LostCities:runServerData`.
Use `./gradlew :workspace:runServer` for the dedicated server.

Open the root `build.gradle` in IntelliJ and reload Gradle after adding mods.
Select **Workspace: Client**. NeoGradle loads each mod through `modSource`.
Keep the coordinator out of `MOD_CLASSES` and filter out the built jars of
included mods. The workspace configures the SDK before IntelliJ captures asset
arguments so the launch uses the resolved asset index and directory.

## Adding a port

1. Put each `26.4_neo` checkout in its own directory under the workspace root,
   such as `McJtyLib/`. Each mod keeps its own Git repository. If the nested
   checkout is missing, Gradle also checks the sibling path `../McJtyLib_neo`.
   For a different location use `-Pmod.McJtyLib=/path/to/checkout`.
2. Run `./gradlew projects` and look for the logical project name, for example
   `:McJtyLib`. Settings include known checkouts with a `build.gradle` and skip
   missing ones. For a new mod name update `settings.gradle`, `co.sh` and `.gitignore`.
3. Build the new project and `:workspace:classes`, then test the combined client.
   Use `./gradlew :McJtyLib:dependencyInsight --configuration compileClasspath --dependency theoneprobe`
   to verify that `top()` selects `project :TheOneProbe`.
4. Also check the standalone build with the corresponding Maven dependencies.

The optional `./co.sh` clones available `26.4_neo` branches into the workspace root.
It skips existing checkouts and unavailable branches. A legacy `Trinkets` checkout
is used only when `FancyTrinkets` is absent.

## Shared build settings

Mods using `gradletools.gradle` should check `-Pgradletools_path`, the integrated
root, the parent `../gradletools.gradle`, `../Multi_neo/gradletools.gradle` and their standalone
local script before using the [remote branch](https://raw.githubusercontent.com/McJtyMods/MultiWorkspace/26.4_neo/gradletools.gradle).
That fallback requires the branch to be published. The One Probe keeps its own
standalone build settings.

The workspace includes all local mod outputs automatically. Declare dependencies
in the consuming mod. The helpers `top()`, `mcjtylib()`, `rftoolsbase()`,
`lostcities()`, `hologui()` and `ariente()` select included projects first.
When the dependency is absent, use a compatible standalone artifact. For
unpublished ports provide the corresponding version property when an artifact
is available, for example `-Pmcjtylib_version=<version>`.

The One Probe's mod version is `26.4_neo-17.0.0`. The default standalone
Maven coordinate assumes the first Jenkins build,
`mcjty.theoneprobe:theoneprobe:26.4_neo-17.0.0-1`. Override the artifact
version with `-Ptop_version=<version>`. Keep the Jenkins suffix out of mod
dependency declarations.

`mc()` adds NeoForge, `jei()` supplies JEI 32.5.0.12 and `sereneseasons()`
uses 26.4-26.1.2.0.13. Set compatible versions explicitly for Curios, Patchouli
and Game Stages. Check for `runClientData` and `runServerData` on individual
mods with data providers.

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
