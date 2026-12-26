# ArkanoidOS Official Playbooks
[![Releases](https://img.shields.io/github/v/release/jointhearkanoid/playbook.svg)](https://github.com/jointhearkanoid/playbook/releases)
[![License](https://img.shields.io/static/v1?label=LICENSE&message=CC%20BY-SA&logo=creativecommons)](https://creativecommons.org/licenses/by-sa/4.0/)
[![Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/arkanoidoscommunity)

ArkanoidOS is a customized version of Windows, which aims to a very simple objective: being a fast and lightweight but, at the same time, highly customizable, attractive, version-wide, portable, feature-rich and user-oriented operating system. It aspires to provide an user-oriented and modular-like experience for all kinds of PCs, from extreme low-end PCs to the most highest end PCs. Now compatible with [AME Wizard](https://ameliorated.io).

We're so grateful with [Revision Project](https://revi.cc) for licensing their Playbooks under the Creative Commons CC BY-SA 4.0 License and for making such amazing Playbooks as (kind of) a replacement for ISOs. Without them, and their amazing work behind the Playbooks, our own Playbooks would have never came to life, so... be sure going to support them! [Revision Project](https://revi.cc) - [ReviOS Official & Verified Playbooks](https://github.com/meetrevision/playbook)

ArkanoidOS's Playbooks are forks of [Revision Project's ReviOS Official & Verified Playbooks](https://github.com/meetrevision/playbook)

## Features

- Easy to use, just drag and drop the playbook into [AME Wizard](https://ameliorated.io)
- Removes bloatware, unnecessary system components, configures a very useful Extended Context Menu, personalizes your system automatically
- Optimizes your system for performance and improved privacy

For more detailed information, see our documentation [here](https://docs.arkanoidos.com/).

## Editions

| | Lite | + (Plus) | Pro | VIP |
|---|---|---|---|---|
| Made for | Low-end PCs | Mid to high-end PCs | Windows 10 and 11 Enterprise LTSC | Patrons, one custom build each |
| Windows 10 builds | `17763` `18362` `18363` `19041` to `19045` | `19043` `19044` `19045` | `17763` `19044` | Same as Plus |
| Windows 11 builds | `22000` `22621` `22631` `26100` `26200` `26300` (21H2 to 26H2) | `22000` `22621` `22631` `26100` `26200` `26300` (21H2 to 26H2) | `26100` (LTSC 2024) | Same as Plus |

Any other build, by now, **is not** supported by HELIOS Tech Labs. See [docs/EDICIONES.md](docs/EDICIONES.md) for everything each edition keeps, removes and adds.

## Getting Started

To use ArkanoidOS's Playbook on your computer, follow these steps:

1. Download [AME Wizard](https://ameliorated.io) and our playbook from [releases](https://github.com/jointhearkanoid/playbook/releases)
2. Run the AME Wizard
3. Drag and drop the downloaded playbook into the drag box
4. Follow the on-screen instructions

## Building

You need Windows and [7-Zip](https://www.7-zip.org/).

```powershell
.\construir.ps1                  # Lite, Plus and Pro, into dist\
.\construir.ps1 -Edicion lite    # just one
.\construir.ps1 -Mecenas juan    # a Patron's VIP build, see mecenas/LEEME.md
```

`src/comun` holds everything the editions share. `src/ediciones/<edition>` holds its `playbook.conf` (options, supported builds) and its `main.yml` (which tasks run, in what order). The script checks every edition before packing it and stops on the first one with errors.

## Branches and tags

The `lite`, `plus` and `arkos-pro` branches hold the files of each edition's Playbook. Every version is tagged `<version>-<edition>`, and this shared source `<version>-fuente`.

## Testing

Try every build in a virtual machine first. [docs/PRUEBAS.md](docs/PRUEBAS.md) has the steps, and `pruebas/Comprobar.ps1` checks the result.

## Documentation

See our documentation for more information:

- [Playbook](https://docs.arkanoidos.com/)
- [Installing Windows](https://docs.arkanoidos.com/)
- [Updating and applying patches to ArkanoidOS through Playbooks](https://docs.arkanoidos.com/)
- [Frequently Asked Questions](https://docs.arkanoidos.com/)

## License

Since version 15.1, the ArkanoidOS Playbooks are licensed under [Attribution-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-sa/4.0/). Earlier versions keep the license they were published with, Attribution-NonCommercial-ShareAlike 4.0.

They include modified parts of the [ReviOS Playbook](https://github.com/meetrevision/playbook) by Revision, used under CC BY-SA 4.0. ArkanoidOS isn't affiliated with or endorsed by Revision. See [CREDITOS.txt](CREDITOS.txt) for what comes from it and what changed.
