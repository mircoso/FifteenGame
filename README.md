# Fifteen Game

Sliding-puzzle game (3×3, 4×4, 5×5) for Android and iOS, built with .NET MAUI on .NET 10.

## Structure

| Project | What it holds |
|---|---|
| `src/Fifteengame.Core` | Game logic with no UI dependency: board, moves, shuffle, game session, high scores, settings |
| `src/Fifteengame.App` | .NET MAUI app: pages, view models (CommunityToolkit.Mvvm), AdMob (Plugin.MauiMTAdmob) |
| `tests/Fifteengame.Core.Tests` | xUnit tests for the game logic |

## Prerequisites

- .NET SDK 10
- `dotnet workload install maui-android` (plus `maui-ios` and a Mac for iOS)
- Android SDK (installed with Visual Studio, or via `dotnet build -t:InstallAndroidDependencies`)

## Common commands

```bash
dotnet test tests/Fifteengame.Core.Tests
```

```bash
dotnet build src/Fifteengame.App -f net10.0-android
```

```bash
dotnet build src/Fifteengame.App -f net10.0-android -t:Run
```

iOS is included automatically when building on macOS, or with `-p:IncludeIos=true` from Windows paired to a Mac.

## Ads

Debug builds use Google's public test ad units; Release builds use the real ones
(`src/Fifteengame.App/Services/AdConfig.cs`). The AdMob application ids are also in
`Platforms/Android/AndroidManifest.xml` and `Platforms/iOS/Info.plist`.

The GDPR consent form (UMP) required for EU users is only available with a
Plugin.MauiMTAdmob license.
