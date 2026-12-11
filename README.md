# PROJECT: LAST SIGNAL — Android Prototype

A small Godot 4.5 3D survival-horror prototype designed for Android testing.

## Prototype features

- First-person 3D movement.
- Desktop keyboard and mouse controls.
- Android touch movement buttons and right-side swipe camera look.
- A small blockout village with houses, trees, road, fog and gate.
- A collectible note that activates the pursuer.
- A simple pursuing enemy and catch condition.
- Objective HUD and win/lose states.
- GitHub Actions workflow to export a debug APK.

## Controls

### Desktop
- W / A / S / D: Move
- Mouse: Look
- E: Collect the note
- Shift: Sprint
- Esc: Release mouse
- R: Restart after ending

### Android
- Left-side buttons: Move
- Drag on the right side of the screen: Look
- E button: Collect the note
- RUN button: Sprint

## Open in Godot

1. Install Godot 4.5 Standard (not .NET).
2. Import this folder by selecting `project.godot`.
3. Open `main.tscn` and press Play.
4. For Android, use the GitHub Actions workflow included in `.github/workflows/android-apk.yml`.

## Build APK using GitHub Actions

1. Create a new GitHub repository.
2. Upload the contents of this folder to the repository root. Do not upload the outer ZIP folder as a nested directory.
3. Ensure the default branch is named `main`.
4. Open the repository's **Actions** tab.
5. Select **Build Android APK**.
6. Press **Run workflow** (or wait for the workflow triggered by a code push).
7. Open the completed workflow run.
8. Under **Artifacts**, download `LAST-SIGNAL-Android-APK`.
9. Extract the downloaded artifact ZIP and install `last_signal_prototype.apk` on your Android phone.

The workflow produces a debug APK for testing. It is not a Play Store release build.

## Important limitations

This is a playable mechanics prototype, not the complete LAST SIGNAL story or a production-ready horror game. The village uses primitive blockout geometry, the enemy uses direct pursuit rather than navigation/pathfinding, and there are no final character models, animations, voice acting, save system, or cinematic sequences.

The workflow uses a community-maintained Godot CI Docker image pinned to Godot 4.5. If that image tag is unavailable or changes, update the workflow image and matching project version together.

## Project layout

```text
project.godot
main.tscn
export_presets.cfg
scripts/
  main.gd
  player.gd
  entity.gd
.github/
  workflows/
    android-apk.yml
```
