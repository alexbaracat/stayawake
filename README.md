# StayAwake

A tiny macOS menu bar app that keeps your Mac awake, built on the `caffeinate` command.

The cup in the menu bar is **green** when your Mac is being kept awake and **grey** when it is free to sleep.

## Features

| Button | What it does | `caffeinate` flag |
| --- | --- | --- |
| 👁 **Awake** | Turns sleep prevention on or off (blocks idle sleep) | `-i` |
| 🖥 **Screen** | Also keeps the display on (off by default) | `-d` |
| 🔌 **Power** | Also blocks system sleep while plugged in (on by default) | `-s` |

The Screen and Power options apply while Awake is on. If the app quits or crashes, `caffeinate` exits too.

## Requirements

- macOS 13 or later
- Apple's Command Line Tools (full Xcode is not needed): `xcode-select --install`

## Install

```bash
git clone https://github.com/alexbaracat/stayawake.git
cd stayawake
bash build.sh
```

This builds the app, installs it to `~/Applications/StayAwake.app` and opens it. There is no Dock icon or window: look for the cup at the top right of your screen.

## Update

```bash
git pull
pkill StayAwake
bash build.sh
```

## Uninstall

```bash
pkill StayAwake
rm -rf ~/Applications/StayAwake.app
```

## Check that it is working

While Awake is on:

```bash
pmset -g assertions | grep caffeinate
```

## Limitations

StayAwake cannot keep a MacBook awake with the lid closed and no external display. It also cannot prevent a shutdown, a dead battery or a restart for a macOS update.
