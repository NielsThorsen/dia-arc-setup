# Dia Arc Setup (DiaTweaks)

Personal configuration for the [Dia](https://www.diabrowser.com) browser using [DiaTweaks](https://github.com/JaceThings/DiaTweaks) — no AI, an Arc-style floating `⌘T` command bar with a smooth fade-in, a visible top toolbar with permanent Split View button, and Arc-style tab/sidebar shortcuts.

## Contents

- [`diatweaks-config.json`](diatweaks-config.json) – Full export of all built-in DiaTweaks toggles and settings.
- [`local/HideEmptyCommandBarPrompts.m`](local/HideEmptyCommandBarPrompts.m) – Local tweak that hides Dia's built-in empty-state AI prompt suggestions when `⌘T` is empty, while keeping real suggestions as soon as you start typing.
- [`local/SmoothCommandBarFade.m`](local/SmoothCommandBarFade.m) – Local tweak that adds a smooth `0.18s` ease-out fade and subtle scale-in animation to the `⌘T` command bar and backdrop blur.
- [`install.sh`](install.sh) – One-step setup script to restore everything on a Mac (installs DiaTweaks if needed, compiles local tweaks, and imports the config).

## Key Tweaks Enabled

### No AI
- **Turn Off AI** (`turnOffAI`) – Disables all AI features in Dia and blocks Dia's AI servers.
- **Compact Command Bar** (`compactCommandBar` + `compactCommandBarWithChat`) – Collapses the command bar into a single clean line without the dictation/chat bar.
- **Hide Setup Suggestions** (`hideSetupSuggestions`) & **Hide Empty Command Bar Prompts** (local) – Removes onboarding and empty-state AI prompt suggestions from the command bar.

### Arc-Style `⌘T` & Toolbar
- **Open New Tabs in Command Bar** (`commandBar`) + **Hide New Tab Until Opened** (`commandBarHideTab`) – `⌘T` opens a floating command bar over the current page without creating a visible tab in the sidebar until you pick a result.
- **Smooth Command Bar Fade** (local) – Smooth fade-in and subtle scale animation for `⌘T`.
- **Always Show Address Field** (`showAddressField`) – Keeps the top toolbar's address bar along with the **Split View**, bookmark, and site buttons permanently visible without hovering.
- **App Icon** (`appIcon`: `AppIconClassic`) – Uses the Classic Dia app icon.

### Sidebar, Tabs & Links (Arc-Style)
- **Pin Tab Shortcut** (`⌘D`), **Collapse Pinned Tabs**, **Close/Minus Button on Pinned Tabs**, **Unload Pinned Splits** (`⌘W`), **Open ⌘-Clicked Links as Regular Tabs**
- **Open Sidebar Instantly**, **Translucent Sidebar**
- **Open New Tabs Next to Current**, **Undo Closing a Tab** (`⌘Z`), **Hide Sleeping Tabs**
- **Little Dia** (Little Arc), **Peek from Pinned Tabs**, **Show Peek Indicator on Tabs**

## Restore on a Mac

Requirements: macOS 14+ (Apple Silicon), Dia in `/Applications/Dia.app`, and Apple Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/NielsThorsen/dia-arc-setup.git
./dia-arc-setup/install.sh
```

After running the script:
1. Relaunch Dia (`⌘Q` and reopen).
2. In **Dia → Settings → Advanced**, set **Address Bar** to **Prefer Search Engine**.
