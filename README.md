# Dia Arc Setup (DiaTweaks)

Personlig opsætning til [Dia](https://www.diabrowser.com) med [DiaTweaks](https://github.com/JaceThings/DiaTweaks) — uden AI, med Arc-lignende `⌘T`-kommandolinje, blød fade-in, fast top-toolbar med synlig Split View-knap og Arc-genveje.

## Indhold

- [`diatweaks-config.json`](diatweaks-config.json) – Komplet eksport af alle indbyggede DiaTweaks-indstillinger.
- [`local/HideEmptyCommandBarPrompts.m`](local/HideEmptyCommandBarPrompts.m) – Local tweak der skjuler Dias indbyggede AI-forslag, når `⌘T`-feltet er tomt (uden at påvirke rigtige forslag når du skriver).
- [`local/SmoothCommandBarFade.m`](local/SmoothCommandBarFade.m) – Local tweak der giver `⌘T`-kommandolinjen og baggrundssløringen en blød `0,18s` ease-out fade-in og diskret skalering.
- [`install.sh`](install.sh) – Gendanner hele opsætningen på en ny Mac (installerer DiaTweaks hvis den mangler, bygger local tweaks og importerer konfigurationen).

## Aktive hovedændringer

### Ingen AI
- **Turn Off AI** (`turnOffAI`) – Slår al AI fra i Dia og blokerer AI-serverne.
- **Compact Command Bar** (`compactCommandBar` + `compactCommandBarWithChat`) – Én kompakt kommandolinje uden mikrofon/chat-række.
- **Hide Setup Suggestions** (`hideSetupSuggestions`) & **Hide Empty Command Bar Prompts** (local) – Ingen setup- eller AI-prompt-forslag i kommandolinjen.

### Arc-lignende `⌘T` & navigation
- **Open New Tabs in Command Bar** (`commandBar`) + **Hide New Tab Until Opened** (`commandBarHideTab`) – `⌘T` åbner en svævende kommandolinje uden at oprette en fane i sidebaren, før du vælger et resultat.
- **Smooth Command Bar Fade** (local) – Blød fade-in og skalering på `⌘T`.
- **Always Show Address Field** (`showAddressField`) – Holder top-toolbarens adressefelt samt **Split View**-, bogmærke- og sideknapperne synlige hele tiden.

### Sidebar, faner & links (Arc-stil)
- **Pin Tab Shortcut** (`⌘D`), **Collapse Pinned Tabs**, **Close/Minus Button on Pinned Tabs**, **Unload Pinned Splits** (`⌘W`), **Open ⌘-Clicked Links as Regular Tabs**
- **Open Sidebar Instantly**, **Translucent Sidebar**
- **Open New Tabs Next to Current**, **Undo Closing a Tab** (`⌘Z`), **Hide Sleeping Tabs**
- **Little Dia** (Little Arc), **Peek from Pinned Tabs**, **Show Peek Indicator on Tabs**

## Gendan på en Mac

Krav: macOS 14+ (Apple Silicon), Dia i `/Applications/Dia.app` og Xcode Command Line Tools (`xcode-select --install`).

```sh
./install.sh
```

Husk derefter at:
1. Genstarte Dia (`⌘Q` og åbne igen).
2. Sætte **Dia → Settings → Advanced → Address Bar** til **Prefer Search Engine**.
