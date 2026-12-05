# Dia Arc Setup (DiaTweaks)

Personal configuration for the [Dia](https://www.diabrowser.com) browser using [DiaTweaks](https://github.com/JaceThings/DiaTweaks) — no AI, a cozy frosted-glass floating `⌘T` & `⌘L` command bar with smooth fade-in, instant switch-to-tab on Enter/click, a visible top toolbar with permanent Split View button, Classic app icon, and Arc-style tab/sidebar shortcuts.

## Contents

- [`diatweaks-config.json`](diatweaks-config.json) – Full export of all built-in DiaTweaks toggles and settings (including the Classic app icon).
- [`patches/diatweaks-custom.patch`](patches/diatweaks-custom.patch) – Small source patch for DiaTweaks that:
  - Lifts `⌘L` (and clicking the address bar) into the centered floating command bar with a smooth fade-in even while the top toolbar is visible.
  - Fixes `NewTabNextToCurrent` so switching to an existing/pinned tab from the command bar doesn't bounce focus back to the previous tab.
- [`local/HideEmptyCommandBarPrompts.m`](local/HideEmptyCommandBarPrompts.m) – Hides Dia's built-in empty-state AI prompt suggestions when `⌘T` is empty, while keeping real suggestions as soon as you start typing.
- [`local/SmoothCommandBarFade.m`](local/SmoothCommandBarFade.m) – Adds a smooth `0.18s` ease-out fade and subtle scale-in animation to the `⌘T` command bar and backdrop blur.
- [`local/CozyCommandBar.m`](local/CozyCommandBar.m) – Styles the floating `⌘T` and `⌘L` command bar with frosted glass (`NSVisualEffectView`), `22pt` continuous squircle corners, and a warm subtle rim highlight.
- [`local/SwitchToTabOnEnter.m`](local/SwitchToTabOnEnter.m) – Switches directly to existing or pinned tabs on plain `Enter` or click in the command bar instead of requiring `⌘ + Enter` (and updates the hint to `Switch to tab`).
- [`local/HideAddressBarChatToggle.m`](local/HideAddressBarChatToggle.m) – Hides the `Google / Chat` switcher button in the address bar and removes `Chat` from its dropdown menu.
- [`install.sh`](install.sh) – One-step setup script to restore everything on a Mac (clones DiaTweaks, applies the custom patch, builds DiaTweaks and local tweaks, and imports the config).

## Key Tweaks Enabled

### No AI
- **Turn Off AI** (`turnOffAI`) – Disables all AI features in Dia and blocks Dia's AI servers.
- **Hide Address Bar Chat Toggle** (local) – Removes the `Google / Chat` dropdown from the top address bar.
- **Compact Command Bar** (`compactCommandBar` + `compactCommandBarWithChat`) – Collapses the command bar into a single clean line without the dictation/chat bar.
- **Hide Setup Suggestions** (`hideSetupSuggestions`) & **Hide Empty Command Bar Prompts** (local) – Removes onboarding and empty-state AI prompt suggestions from the command bar.

### Arc-Style `⌘T`, `⌘L` & Toolbar
- **Open New Tabs in Command Bar** (`commandBar`) + **Hide New Tab Until Opened** (`commandBarHideTab`) – `⌘T` opens a floating command bar over the current page without creating a visible tab in the sidebar until you pick a result.
- **Centered `⌘L`** (custom patch) – `⌘L` opens in the same centered floating command bar as `⌘T`, even with the top toolbar enabled.
- **Cozy Command Bar** & **Smooth Command Bar Fade** (local) – Frosted glass, `22pt` squircle corners, warm rim highlight, and smooth `0.18s` fade-in.
- **Switch to Tab on Enter** (local) + **NewTabNextToCurrent fix** (custom patch) – Plain `Enter` or click switches directly to open/pinned tabs without bouncing back.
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
