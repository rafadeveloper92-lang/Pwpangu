# Pangu World

Jogo mobile (Android APK) em **Godot 4.3**, inspirado no estilo clássico de Perfect World: raças, classes, combate e **voo**.

> Projeto original (`Pwpangu`). Não redistribui client, server ou source proprietários da Perfect World.

## Rodar no PC

1. Instale Godot 4.3
2. Abra esta pasta no editor
3. Pressione **F5**

Controles desktop: WASD, mouse (capture opcional), J/ataque, 1/2 skills, F voo, Space pulo.

## Controles Android

- Joystick esquerdo: mover
- Área direita: olhar
- ATK / Skill / Cura
- Voo / Pulo / ↑↓ altitude

## Build APK

Veja [docs/BUILD_APK.md](docs/BUILD_APK.md) ou:

```bash
./tools/build_apk.sh
```

Package: `com.pwpangu.world`

## Estrutura

```
scenes/     boot, menu, criação, mundo, player, HUD touch
scripts/    autoloads, combate, UI, mundo
android/    debug.keystore
tools/      build_apk.sh
```

## Próximos passos naturais

- Servidor autoritativo (ENet/WebSocket) para multiplayer
- Importar arte **própria** ou licensed (não assets oficiais PW)
- Quest system, inventário, cidades e mounts
