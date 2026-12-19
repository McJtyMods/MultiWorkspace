#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
loader=fabric
branch=26.3_$loader
repos=(
    "Hazardous=https://github.com/McJtyMods/Hazardous"
    "DeepResonance=https://github.com/McJtyMods/DeepResonance"
    "FancyTrinkets=https://github.com/McJtyMods/FancyTrinkets"
    "LostCities=https://github.com/McJtyMods/LostCities"
    "LostWorlds=https://github.com/McJtyMods/LostWorlds"
    "McJtyLib=https://github.com/McJtyMods/McJtyLib"
    "MeeCreeps=https://github.com/McJtyMods/MeeCreeps"
    "ModXNet=https://github.com/McJtyMods/XNet"
    "NotEnoughWands=https://github.com/romelo333/notenoughwands1.8.8"
    "Nice=https://github.com/McJtyMods/Nice"
    "Restrictions=https://github.com/McJtyMods/Restrictions"
    "RFToolsBase=https://github.com/McJtyMods/RFToolsBase"
    "RFToolsBuilder=https://github.com/McJtyMods/RFToolsBuilder"
    "RFToolsControl=https://github.com/McJtyMods/RFToolsControl"
    "RFToolsDimensions=https://github.com/McJtyMods/RFToolsDimensions"
    "RFToolsPower=https://github.com/McJtyMods/RFToolsPower"
    "RFToolsStorage=https://github.com/McJtyMods/RFToolsStorage"
    "RFToolsUtility=https://github.com/McJtyMods/RFToolsUtility"
    "SignTastic=https://github.com/McJtyMods/SignTastic"
    "InControl=https://github.com/McJtyMods/InControl"
    "LostSouls=https://github.com/McJtyMods/LostSouls"
    "Radar=https://github.com/McJtyMods/LostRadar"
    "InteractionWheel=https://github.com/McJtyMods/InteractionWheel"
    "ModHoloGui=https://github.com/McJtyMods/HoloGui"
    "Ariente=https://github.com/McJtyMods/Ariente"
    "ArienteWorld=https://github.com/McJtyMods/ArienteWorld"
    "TheOneProbe=https://github.com/McJtyMods/TheOneProbe"
)

for entry in "${repos[@]}"; do
    name=${entry%%=*}
    url=${entry#*=}
    if [[ -e "$name" || -e "../${name}_${loader}" ]]; then
        printf 'Keeping existing checkout: %s\n' "$name"
        continue
    fi
    if [[ "$name" == FancyTrinkets && ( -e Trinkets || -e "../Trinkets_${loader}" ) ]]; then
        continue
    fi
    if git ls-remote --exit-code --heads "$url" "$branch" >/dev/null; then
        git clone --branch "$branch" --single-branch "$url" "$name"
    else
        printf 'Skipping %s: %s is unavailable\n' "$name" "$branch"
    fi
done
