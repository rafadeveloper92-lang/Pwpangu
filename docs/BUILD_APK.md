# Build APK — Pangu World (Godot 4.3)

## Requisitos

- Godot **4.3.stable** (mesmo número dos export templates)
- Android SDK (`platform-tools`, `platforms;android-34`, `build-tools;34.0.0`)
- JDK 17+ (OpenJDK funciona)
- Keystore de debug em `android/debug.keystore` (já incluso no repo)

## Configuração rápida

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
```

No editor Godot: **Editor → Editor Settings → Export → Android → Android SDK Path**.

## Export via script

```bash
chmod +x tools/build_apk.sh
./tools/build_apk.sh
```

Saída: `build/pangu-debug.apk`

## Export no editor

1. Abra o projeto no Godot 4.3
2. **Project → Export → Android**
3. Preset `Android` (package `com.pwpangu.world`)
4. Export Project → `build/pangu-debug.apk`

## Instalar no celular

```bash
adb install -r build/pangu-debug.apk
```

## Release (loja)

1. Gere um keystore de release (não versionar a senha)
2. Preencha `keystore/release*` no preset Android
3. Exporte **release** / AAB se for Play Store

## Nota sobre assets do Perfect World original

Este repositório **não** inclui client/server/source proprietários da Perfect World.
O jogo é uma base original inspirada no estilo (voo, raças, combate), feita do zero no Godot para Android.
