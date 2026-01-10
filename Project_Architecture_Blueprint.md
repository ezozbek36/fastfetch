# Project Architecture Blueprint

Generated on: 2026-01-10

This blueprint analyzes the Fastfetch codebase to serve as a definitive reference for maintaining architectural consistency.

## 1. Architecture Detection and Analysis

- Project Type: Auto-detected as a C CLI application using CMake, targeting multiple OSes (Linux, BSDs, macOS, Windows, Android, Haiku, SunOS, GNU) with platform-conditional features.
- Build System: CMake with extensive platform configuration, options, and generated assets. See [CMakeLists.txt](CMakeLists.txt).
- Dependencies: Optional runtime integrations via pkg-config (DBus, GIO, Wayland, XRandR/XCB, DRM, OpenCL, EGL/GLX, PulseAudio, SQLite3, ImageMagick, libelf, libzfs, DirectX headers for WSL). JSON parsing via embedded or system `yyjson`. Threads via `pthread` or Win32 threads when enabled.
- Framework/Patterns: Modular detection and printing via `libfastfetch` (common impl), a module registry for features, and a single binary `fastfetch` orchestrating modules. Secondary binary `flashfetch` optional.
- Configuration: Configurable via JSONC, embedded help/structure assets, and user presets.

Architectural Pattern (Auto-detected): Layered + Modular (plugin-like) monolithic CLI. Layers include entrypoint, configuration/options, detection modules, formatting/printing, and common utilities.

## 2. Architectural Overview

- Guiding Principles:
  - Portability across OSes via conditional compilation and optional dependencies.
  - Performance and low footprint using C and selective library linkage (`BINARY_LINK_TYPE` supports `dlopen`, `dynamic`, `static`).
  - Clear separation between detection (data acquisition) and presentation (formatting/printing).
  - Generated assets to minimize runtime I/O (logos, help text).
- Architectural Boundaries:
  - Entrypoint and CLI orchestration in [src/fastfetch.c](src/fastfetch.c).
  - Core APIs and common utilities in [src/common](src/common).
  - Detection features organized under [src/detection](src/detection).
  - User-facing modules and their metadata under [src/modules](src/modules).
  - Logos and presentation assets under [src/logo](src/logo).
  - Options and parsing helpers under [src/options](src/options).
- Hybrid Patterns:
  - Layered structure with modular registration (`FFModuleBaseInfo`) acting as a plugin-like registry.

## 3. Architecture Visualization (Textual)

- Subsystems:
  - Entrypoint/CLI: parses commands, prints help, lists modules/presets.
  - Configuration: JSONC parsing, defaults, embedding help/structure.
  - Detection: OS/platform hardware/software information gathering.
  - Formatting/Printing: Rendering configurable outputs and logos.
  - Common Utilities: Strings, buffers, lists, IO, path, time, networking.
- Dependency Direction:
  - `fastfetch` → `libfastfetch` common impl → detection modules → system libs.
  - Modules depend on common abstractions; printing depends on module outputs.
- Data Flow:
  - CLI/options → config load/merge → module execution → data structs → formatting → output.

## 4. Core Architectural Components

- Entrypoint (`fastfetch`):
  - Purpose: Command handling, help generation, preset/logo listing, kicking off module execution.
  - Internal Structure: Command parsing, format help (`printCommandFormatHelp*`), listing functions.
  - Interaction: Consumes module registry (`ffModuleInfos`), uses config state, emits formatted output.
  - Evolution: New commands and help topics via JSON data and small CLI routines.

- Configuration & Options:
  - Purpose: Parse JSONC configs and CLI flags.
  - Internal Structure: `jsonconfig.c`, `option.c`, `commandoption.c` implementations in [src/common/impl](src/common/impl).
  - Interaction: Produces `instance.config` and flags read by modules and printing.
  - Evolution: Add new flags/types via help JSON and option parsers.

- Module Registry & Modules:
  - Purpose: Define feature modules (CPU, GPU, memory, OS, etc.) with print formatting.
  - Internal Structure: `FFModuleBaseInfo`, format args, `ffModuleInfos` arrays; module folders under [src/modules](src/modules) like `cpu/`, `gpu/`, `os/`, etc., with common header [src/modules/modules.h](src/modules/modules.h).
  - Interaction: Entrypoint iterates registry to provide help, modules consume detection APIs and formatting.
  - Evolution: Add module folder, metadata, detection hooks, and optional format variables.

- Detection Layer:
  - Purpose: Platform-specific information acquisition (DBus, kernel, Wayland/X11, OpenCL/Vulkan, etc.).
  - Internal Structure: Organized under [src/detection](src/detection) per domain.
  - Interaction: Called by modules; uses common utilities and optional system libs.
  - Evolution: Extend per-OS adapters and feature probes.

- Formatting & Printing:
  - Purpose: Format outputs according to configurable templates.
  - Internal Structure: `printing.c`, `format.c`, `logo` subcomponents for ASCII/Chafa/ImageMagick fallback.
  - Interaction: Consumes module data, renders to terminal respecting `pipe`/TTY styles.
  - Evolution: New format variables and rendering backends.

- Common Utilities Library (`libfastfetch`):
  - Purpose: Shared implementations (buffers, lists, io, networking, parsing, time, percentage, path, etc.).
  - Internal Structure: See `LIBFASTFETCH_SRC` in [CMakeLists.txt](CMakeLists.txt) mapping to [src/common/impl](src/common/impl).
  - Interaction: Used across detection/modules/printing.
  - Evolution: Add utility impls and headers under [src/common](src/common).

## 5. Architectural Layers and Dependencies

- Layers: Entrypoint → Configuration/Options → Modules/Detection → Formatting/Printing → Terminal.
- Rules:
  - Modules do not bypass common utilities; detection encapsulates platform-specific calls.
  - Formatting reads from module outputs; config drives behavior.
- Abstractions:
  - `FFstrbuf`, `FFlist`, and helpers enforce safe memory and string handling.
  - `FFModuleBaseInfo` decouples module metadata from implementation.
- Violations/Cycles:
  - None evident in core design; registry mitigates tight coupling.
- Dependency Injection:
  - Via global `instance` config/state (lightweight DI) and module metadata-driven formatting variables.

## 6. Data Architecture

- Domain Model:
  - Structs per module/detection domain (CPU, GPU, OS, memory, packages, etc.).
- Relationships:
  - Aggregation by module outputs; no persistent DB.
- Data Access Patterns:
  - System-level APIs, files under `/proc`, `/sys`, `/etc`, DBus/GIO, pkg managers.
- Transformation/Mapping:
  - Normalization into structs, then formatted strings.
- Caching:
  - Limited in-process caching (e.g., state in `instance.state`). No external cache.
- Validation:
  - Input validation via JSONC parsing and option enums; runtime checks on detected values.

## 7. Cross-Cutting Concerns Implementation

- Authentication & Authorization:
  - Not applicable; local system queries with OS permissions.
- Error Handling & Resilience:
  - Defensive checks, optional feature flags, platform guards; graceful fallbacks when libs unavailable.
- Logging & Monitoring:
  - User-facing messages and help; no telemetry.
- Validation:
  - CLI/JSON config validation; enums/options resolved against known sets.
- Configuration Management:
  - Sources: JSONC config files, CLI flags, embedded help/structure; environment-specific defaults via CMake options and generated headers.

## 8. Service Communication Patterns

- Boundaries:
  - Single-process CLI; no microservices.
- Protocols:
  - Local IPC via DBus when enabled; other platform APIs.
- Sync vs Async:
  - Primarily synchronous CLI execution.
- API Versioning:
  - N/A for external services; internal CLI options evolve via help JSON.
- Service Discovery:
  - N/A, optional pkg manager detection lists.
- Resilience:
  - Feature-flag gating and presence checks for libraries.

## 9. Technology-Specific Architectural Patterns

- Python (build-time): Scripts for manpage and ids generation in [scripts](scripts/).
- C/CMake: Generated headers from `.in` files, `logo_builtin.h` creation from ASCII sources, strict compiler warnings and optional LTO/ASAN.
- Shell completions: Bash/Fish/Zsh in [completions](completions).
- Debian packaging assets in [debian](debian).

## 10. Implementation Patterns

- Interface Design:
  - Module metadata via `FFModuleBaseInfo` and `FFModuleFormatArg`; registry arrays `ffModuleInfos` by initial letter.
- Service Implementation:
  - Modules with lifecycle driven by entrypoint; composition via common utilities.
- Repository (Data Acquisition) Patterns:
  - Detection functions act like repositories; read platform sources and return structured data.
- Controller/API Patterns:
  - CLI handlers in [src/fastfetch.c](src/fastfetch.c) manage commands, usage, help, and printing flows.
- Domain Model:
  - Structs for system info, value objects for formatting tokens and buffers.

## 11. Testing Architecture

- Strategies:
  - Unit tests focused on utilities and formatting in [tests](tests): `color.c`, `duration.c`, `format.c`, `list.c`, `strbuf.c`.
- Boundaries:
  - Unit tests for common layer; integration of detection is environment-dependent.
- Doubles/Mocking:
  - Minimal; deterministic tests for utility functions.
- Data Strategies:
  - Static inputs and outputs for formatting and buffer behaviors.
- Tools:
  - CMake `BUILD_TESTS` option to build test executables.

## 12. Deployment Architecture

- Topology:
  - Single CLI binaries `fastfetch` and optional `flashfetch`.
- Environment Adaptations:
  - Platform flags for target dirs (ROOT/USR/HOME/ETC) and install prefix adjustments.
- Runtime Dependencies:
  - Optional libs resolved via pkg-config; execution degrades gracefully if unavailable.
- Configuration Management:
  - Generated files: `fastfetch_config.h`, `fastfetch_datatext.h`, `logo_builtin.h`, `fastfetch.1`.
- Containerization/Orchestration:
  - Not directly provided; can be packaged via distro systems.
- Cloud Services:
  - N/A.

## 13. Extension and Evolution Patterns

- Feature Addition:
  - Create a new module under [src/modules](src/modules) with metadata in `modules.h`/`modules.c`.
  - Implement detection under [src/detection](src/detection) leveraging common utilities.
  - Add format args if needed and update help JSON for CLI flags.
  - Ensure CMake includes new source files (often auto via globs or `LIBFASTFETCH_SRC`).
- Modification:
  - Maintain backward-compatible format variable names and CLI options.
  - Guard platform-specific changes behind feature flags or compile-time options.
- Integration:
  - Use adapters around external libs (DBus, ImageMagick, OpenCL/Vulkan) and keep detection isolated from printing.

## 14. Architectural Pattern Examples

- Layer Separation Example (Entrypoint → Modules):
  - Iteration over module registry to build format help in [src/fastfetch.c](src/fastfetch.c), decoupled from module implementations.

- Component Communication Example (Config Parsing):
  - JSONC parsing with `yyjson_read_file`/`yyjson_read_fp` and error handling, producing config state used by modules, in [src/fastfetch.c](src/fastfetch.c).

- Extension Point Example (Logos and Help Assets):
  - CMake generates `logo_builtin.h` from ASCII assets and embeds help/structure via `configure_file` and Python minification. See [CMakeLists.txt](CMakeLists.txt).

## 15. Architectural Decision Records

- Style: Monolithic CLI with modular registry
  - Context: Need fast, portable system info tool with minimal runtime deps.
  - Alternatives: Multi-binary or microservices out of scope for CLI.
  - Consequences: Simpler deployment; careful coordination of module boundaries.

- Build System: CMake with generated assets
  - Context: Cross-platform compilation and install paths.
  - Alternatives: Meson, Autotools.
  - Consequences: Strong portability and asset generation; complexity in options.

- Dependencies: Optional integration via pkg-config
  - Context: Feature breadth across diverse OS environments.
  - Alternatives: Hard dependencies.
  - Consequences: Graceful degradation; increased conditional code paths.

- Linking Strategy: `BINARY_LINK_TYPE` (`dlopen`, `dynamic`, `static`)
  - Context: Flexibility in packaging.
  - Consequences: Configurable footprint and compatibility.

## 16. Architecture Governance

- Consistency:
  - Strict warning flags and error checks in CMake enforce code quality.
  - Common utilities standardize buffers, strings, and IO.
- Automated Checks:
  - Compiler warnings, ASAN in debug builds, optional LTO in release.
- Reviews/Docs:
  - Manpage generation; Wiki references for formatting and configuration.

## 17. Blueprint for New Development

- Development Workflow:
  - Start: Define module goal and detection sources.
  - Create: Module folder + metadata; detection functions; update help/config.
  - Integrate: Ensure formatting variables and printing templates.
  - Test: Add unit tests for utilities/formatting if affected; manual verification for detection.

- Implementation Templates:
  - Module metadata via `FFModuleBaseInfo` with `name`, `description`, and `formatArgs`.
  - Common headers in [src/common](src/common); new impls in [src/common/impl](src/common/impl).

- Common Pitfalls:
  - Direct platform calls from printing layer (avoid; use detection layer).
  - Unchecked optional dependencies (guard via pkg-config and compile-time flags).
  - Breaking format strings or CLI flags; document changes.
