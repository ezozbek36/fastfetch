# Technology Stack Blueprint

Generated on: 2026-01-10
Categorization: Technology Type
Output Format: Markdown
Depth Level: Comprehensive
Includes: Versions, Licenses, Diagrams, Usage Patterns, Conventions

## 1. Technology Identification Phase

- Project Type: Auto-detected — C-based cross-platform CLI application built with CMake.
- Languages Detected:
  - C (primary) with C11 standard; conditional C++17 for Windows/Haiku/DirectX headers.
  - Python (build-time scripts for manpage and data generation) in [scripts](scripts).
  - Shell (completion scripts in [completions](completions); packaging scripts in [debian](debian)).
  - CMake (build system) in [CMakeLists.txt](CMakeLists.txt).
- Build/Tooling:
  - CMake ≥ 3.12.0 (cmake_minimum_required). Strict compiler flags, optional LTO and ASAN.
  - pkg-config used for optional system libraries (DBus, GIO, Wayland, XRandR/XCB, DRM, OpenCL, EGL/GLX, PulseAudio, SQLite3, ImageMagick, libelf, libzfs, etc.).
- Versions:
  - Project version: 2.56.1 (see [CMakeLists.txt](CMakeLists.txt)).
  - C standard: 11; C++ standard: 17 (conditional).
  - 3rd-party embedded:
    - yyjson: 0.12.0 (MIT) — [src/3rdparty/yyjson/repo.json](src/3rdparty/yyjson/repo.json).
    - widecharwidth: Unicode 17 (Public domain) — [src/3rdparty/widecharwidth/repo.json](src/3rdparty/widecharwidth/repo.json).
    - AMD Display Library (ADL SDK): 17.1 (MIT) — [src/3rdparty/display-library/repo.json](src/3rdparty/display-library/repo.json).
- Licenses:
  - Project license: MIT — see [LICENSE](LICENSE).
  - Embedded 3rd-party licenses: yyjson (MIT embedded in source), widecharwidth (Public domain), ADL SDK (MIT embedded in source).

## 2. Core Technologies Analysis

### C/CMake (Primary)
- Role: Core implementation of CLI, detection modules, utilities, and formatting.
- Standards & Flags:
  - C11; optional C++17 for specific platforms (Windows/Haiku/WSL DirectX).
  - Strict warnings (`-Wall -Wextra -Wconversion`) and error-on-critical types (implicit function, incompatible pointer types).
- Build Options:
  - Feature flags (ENABLE_*) for optional subsystems (e.g., `ENABLE_VULKAN`, `ENABLE_DBUS`, `ENABLE_SQLITE3`).
  - Linking strategy (`BINARY_LINK_TYPE`: `dlopen`, `dynamic`, `static`).
  - Install target directories derived from OS (ROOT/USR/HOME/ETC), configurable via CMake cache.
- Organization:
  - Entrypoint and CLI: [src/fastfetch.c](src/fastfetch.c).
  - Common utilities (`libfastfetch` sources listed in CMake): [src/common](src/common) and [src/common/impl](src/common/impl).
  - Modules: [src/modules](src/modules) organized per domain (cpu, gpu, os, memory, packages, etc.).
  - Detection: [src/detection](src/detection) implementing platform queries.
  - Logos/Presentation: [src/logo](src/logo) and generated [logo_builtin.h](build/logo_builtin.h) during build.

### Python (Build-time)
- Role: Scripted generation for man page (`fastfetch.1`) and embedded data files (`pci.ids`, `amdgpu.ids`).
- Scripts: [scripts/gen-man.py](scripts/gen-man.py), [scripts/gen-pciids.py](scripts/gen-pciids.py), [scripts/gen-amdgpuids.py](scripts/gen-amdgpuids.py).
- Environment: Uses `Python_FOUND` CMake detection; gracefully degrades when unavailable.

### Shell & Packaging
- Shell completions: Bash/Fish/Zsh in [completions](completions).
- Debian packaging assets: [debian](debian) directory (control, rules, changelog templates).

### Optional System Libraries (via pkg-config)
- Graphics/Compute: Vulkan, OpenCL, EGL/GLX, ImageMagick.
- Display/Windowing: Wayland-client, XRandR, XCB-RANDR, DRM, ddcutil, ADL.
- System/IO: DBus, GIO, SQLite3, libelf, libzfs, PulseAudio.
- Networking: Common utilities and system APIs.
- Note: Versions resolved at build-time via pkg-config; not fixed in repository.

## 3. Implementation Patterns & Conventions

### Naming Conventions
- Types/structs: `FF*` prefix (e.g., `FFModuleBaseInfo`, `FFstrbuf`).
- Functions: `ff*` prefix (e.g., `ffStrbufCreateS`, `ffListFilesRecursively`).
- Modules: Lowercase folder names under `src/modules/` (e.g., `cpu`, `gpu`, `os`).
- Files: Domain-oriented C files in `impl` folders for shared utilities; headers in `src/common`.

### Code Organization
- Layered structure: Entrypoint → Config/Options → Detection/Modules → Formatting/Printing.
- Component boundaries: Modules consume detection and common utilities; formatting consumes module outputs.
- Generated assets: Headers from `.in` files; man page and logo data produced during build.

### Common Patterns
- Error handling: Defensive checks; feature flags control optional subsystems; graceful fallbacks.
- Logging/output: User-facing CLI output respecting pipe/TTY styles; help generated from embedded JSON.
- Configuration access: JSONC parsing using `yyjson` with `yyjson_read_file`/`yyjson_read_fp`; help and structure embedded via generated headers.
- Validation: Option enums and parsing functions; runtime sanity checks for detection values.
- Testing: Unit tests in [tests](tests) focused on utilities (buffers, formatting, duration, color).

## 4. Usage Examples

### API/CLI Handling
- Help and formatting variables extraction in [src/fastfetch.c](src/fastfetch.c) via `yyjson` and module registry (`ffModuleInfos`).

### Data Access (Detection)
- Pattern: Detection functions read platform sources (e.g., `/proc`, `/sys`, DBus, Wayland/X11) and normalize into structs consumed by modules.

### Service Layer (Modules)
- Pattern: Module implementations expose `FFModuleBaseInfo` metadata, support format args, and delegate detection to `src/detection`.

### UI/Printing
- Pattern: `printing.c` and `format.c` render outputs based on config and formatting variables; logo rendering from ASCII/Chafa/ImageMagick when available.

## 5. Technology Stack Map

### Core Framework Usage
- Primary: C + CMake; optional C++ for platform-specific needs.
- Embedded libs: `yyjson` for JSON parsing; `widecharwidth` for Unicode width; ADL SDK for display.
- Extensions: Optional system libraries detected via pkg-config; runtime presence governs features.

### Integration Points
- Config → CLI → Modules: Config state drives module execution and output formatting.
- Detection ↔ System libs: Feature-specific adapters (DBus, ImageMagick, OpenCL/Vulkan) guarded by flags.
- Build-time assets: Python scripts integrate with CMake to produce `fastfetch.1`, `fastfetch_pciids.c.inc`, `fastfetch_amdgpuids.c.inc`.

### Development Tooling
- IDE/editor: VS Code; CMake build tasks; optional `shell.nix` for environment provisioning.
- Analysis: Compiler warnings and ASAN in Debug; LTO in Release.
- Packaging: Debian rules and control files in [debian](debian).
- Testing: Unit tests in [tests](tests); `BUILD_TESTS` CMake option.

### Infrastructure
- Deployment: Single CLI binary `fastfetch` and optional `flashfetch`.
- Environments: Linux, BSDs, macOS, Windows, Android, Haiku, SunOS, GNU.
- Monitoring/logging: N/A beyond CLI outputs.

## 6. Technology-Specific Implementation Details

### C/CMake Details
- Dependency handling: Optional via compile-time flags and pkg-config checks; linking mode configurable (`BINARY_LINK_TYPE`).
- Generated headers: `fastfetch_config.h`, `fastfetch_datatext.h` from `.in` files; `logo_builtin.h` from ASCII sources.
- Compiler flags: Strict warnings; platform-specific linker flags (Windows subsystem versioning).

### Python Details
- Manpage generation: `scripts/gen-man.py` produces `fastfetch.1` (or uses `doc/fastfetch.1.in` if Python unavailable).
- Data embedding: `gen-pciids.py` and `gen-amdgpuids.py` produce C includes for embedded data.

## 7. Technology Relationship Diagrams

### Stack Diagram (Textual)
- CLI (fastfetch) → Common Utilities (libfastfetch) → Modules → Detection → System Libraries/OS APIs
- Build: CMake → Python scripts (generation) → Generated headers/assets → Binaries

### Dependency Flow
- Config/Options → Module execution → Detection functions → Optional system libs → Data structs → Formatting → Output

### Component Relationships
- Entrypoint uses module registry; modules consume detection; formatting consumes module results; common utilities shared across layers.

### Data Flow
- JSONC config/help → `yyjson` parsing → in-memory config → module outputs → formatted strings → terminal

## 8. Technology Decision Context
- Choice of C: Performance, minimal footprint, fine-grained control over system queries across OSes.
- CMake: Cross-platform build and install management; supports generated assets and feature flags.
- Optional system dependencies: Broader feature coverage with graceful degradation when libraries are absent.
- Embedded libraries: `yyjson` ensures predictable JSON parsing behavior and portability; `widecharwidth` for Unicode handling; ADL SDK for display info.
- Linking strategy: Configurable to meet distribution and packaging constraints (dynamic/static/dlopen).
