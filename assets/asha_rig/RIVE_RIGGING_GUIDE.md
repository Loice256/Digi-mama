# Asha Rive 2.5D Rigging & Integration Guide

## 1. Prepared Character Parts (Ready for Rive Editor Import)
All separated RGBA layers (exact `892 x 1024` canvas, zero seam gaps, reconstructed neck cap) are in `assets/asha_rig/`:
- `asha_source.png` — Original transparent 3D-rendered Asha reference
- `asha_head_hood.png` — Head + teal petal hood (pivot: `x=0.572, y=0.584`)
- `asha_body.png` — Torso + legs + reconstructed upper-neck cap (pivot: `x=0.555, y=0.957`)
- `asha_arm_wave.png` — Raised waving arm (pivot: `x=0.675, y=0.641`)
- `asha_arm_rest.png` — Resting arm (pivot: `x=0.439, y=0.656`)
- `asha_heart.png` — Yellow chest heart badge (pivot: `x=0.586, y=0.682`)
- `asha_rig_manifest.json` — Normalized pivots, eye/mouth bounds, and `AshaController` contract

## 2. Building `assets/rive/asha.riv` in Official Rive Editor
1. Open **Rive Editor** (Desktop app or https://editor.rive.app).
2. Create an Artboard (`892 x 1024`), drag in the 5 separated PNGs from `assets/asha_rig/` in Z-order:
   `asha_arm_rest` → `asha_arm_wave` → `asha_body` → `asha_heart` → `asha_head_hood`.
3. Convert each image to a **Mesh** and bind bones at the exact pivots in `asha_rig_manifest.json`.
4. Add a State Machine named **`AshaController`** with:
   - States: `Idle`, `Welcome`, `Listening`, `Thinking`, `Speaking`, `Happy`, `Celebrating`, `Encouraging`, `Reassuring`
   - Inputs: `isListening` (Boolean), `isSpeaking` (Boolean), `isThinking` (Boolean), `isHappy` (Boolean), `celebrate` (Trigger)
5. Export **For newest runtime** → save to `digimama_app/assets/rive/asha.riv`.

## 3. Enabling the Rive Flutter Runtime (When Online)
```bash
cd digimama_app
flutter pub add rive
```
Then bind `RiveAnimation.asset('assets/rive/asha.riv', stateMachines: ['AshaController'], ...)` inside `lib/features/asha/asha_mascot.dart` using the existing `AshaController` inputs — zero screen code needs to change.
