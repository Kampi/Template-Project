# ${PROJECT_NAME}

[![License](https://img.shields.io/badge/License-${LICENSE_BADGE}.svg)](${LICENSE_LINK})
[![Release](https://img.shields.io/github/v/release/${GIT_USER}/${GIT_REPO}?sort=semver)](${GIT_URL}/releases/latest)
[![PCB](${GIT_URL}/actions/workflows/hw-pcb.yaml/badge.svg)](${GIT_URL}/actions/workflows/hw-pcb.yaml)
[![Firmware](${GIT_URL}/actions/workflows/fw-platformio.yaml/badge.svg)](${GIT_URL}/actions/workflows/fw-platformio.yaml)
[![Documentation](https://img.shields.io/badge/Documentation-HTML-007ec6?longCache=true&style=flat&logo=asciidoctor&colorA=555555)](https://${GIT_USER}.github.io/${GIT_REPO}/)

## Table of Contents

- [${PROJECT_NAME}](#${PROJECT_NAME_ANCHOR})
  - [Table of Contents](#table-of-contents)
  - [About](#about)
  - [Directory Breakdown](#directory-breakdown)
  - [Ressources](#ressources)
  - [Maintainer](#maintainer)

## About

...

It is built with **KiCad** and integrates a full **CI/CD pipeline** using **KiBot**, ensuring reproducible outputs for documentation, manufacturing, and releases.

Key features:

- Open-source hardware design
- Automated generation of Gerber, BoM, and documentation via KiBot
- Workflow stages (DRAFT → PRELIMINARY → CHECKED → RELEASED) for structured releases
- Clear documentation and changelog to track progress
- Designed with collaboration and transparency in mind

Please check the [wiki](${GIT_URL}/wiki) for more information about the project.

## Directory Breakdown

- **`.github`**: GitHub related files
- **`.gitlab`**: GitLab related files
- **`.gitignore`**: Ignored files list
- **`3d-print`**: Project related files for 3D printer
- **`cad`**: Project related CAD files
- **`docs`**: Configuration of the project website (`pages.json`)
- **`firmware`**: Firmware directory
- **`${BOARD_NAME_LOWER}`**: KiCad project for the PCB
- **`scripts`**: Additional scripts for CI/CD etc.
- **`LICENSE`**: Project license
- **`README.md`**: Project overview

## Ressources

- [KiBot Template](https://github.com/nguyen-v/KDT_Hierarchical_KiBot)
- [KiCad Project Template](https://github.com/Kampi/Template-Project)

## Maintainer

- [${DESIGNER}](mailto:${EMAIL})
