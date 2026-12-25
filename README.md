<p align="center"><img src="docs/icon.png" width="112" alt=""></p>
<h1 align="center">Portbar</h1>
<p align="center"><b>Which project is on which port? Look up.</b></p>

<p align="center"><img src="docs/demo.gif" width="860" alt="Animation: the panel lists four ports with their project names, and the forgotten one is stopped"></p>

Portbar lists the ports your projects are listening on, with the name of the folder each one was started in. Open one in the browser, or stop it when you forgot it was running.

It asks for no permissions.

## Install

```sh
brew tap iiy9/portbar https://github.com/iiy9/portbar
brew install iiy9/portbar/portbar
portbar
```

The last command copies Portbar to `/Applications` and opens it. Run it again after an update.

Homebrew builds Portbar on your Mac, which needs Xcode or its Command Line Tools, version 27 on macOS 27. There is no ready-made download, because the app is not notarized by Apple.

To build it without Homebrew:

```sh
git clone https://github.com/iiy9/portbar
cd portbar
./build.sh install
```

Requires macOS 26 or later and Apple silicon. Tested on macOS 27.

## Use

- **Click the icon** to see the open ports. The list updates while it is open.
- **Safari icon** opens `http://localhost:<port>`.
- **Stop** asks once more, then ends the process. The process gets a normal quit signal, so it can clean up.
- **System** also shows ports opened by macOS itself.

## Limits

- Only your own processes are listed. Servers started with `sudo` are not.
- Only TCP ports are listed.
- A process that ignores the quit signal keeps running. Portbar never forces it.
- Servers inside Docker show up as Docker, not as your project.

## Uninstall

Turn off **Start at login**, then:

```sh
portbar uninstall
brew uninstall portbar
```

## Files

| File | What it does |
|---|---|
| `Sources/Ports.swift` | Finds the ports and their projects |
| `Sources/MenuApp.swift` | The menu bar icon, shared by this family |
| `Sources/Panel.swift` | The panel |
| `build.sh` | Build and install |
| `Tools/demo.sh` | Redraws the animation above, from the real panel and made-up data |

## More from this family

<p align="center">
  <a href="https://github.com/iiy9/tuckbar"><img src="https://raw.githubusercontent.com/iiy9/tuckbar/main/docs/card.png" width="32%" alt="Tuckbar: hide menu bar icons, or group them behind one"></a>
  <a href="https://github.com/iiy9/clipbar"><img src="https://raw.githubusercontent.com/iiy9/clipbar/main/docs/card.png" width="32%" alt="Clipbar: find what you copied five copies ago"></a>
  <a href="https://github.com/iiy9/cambar"><img src="https://raw.githubusercontent.com/iiy9/cambar/main/docs/card.png" width="32%" alt="Cambar: check yourself before the call"></a>
</p>

Too many icons now? Tuckbar puts them behind one.

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

[MIT license](LICENSE)
