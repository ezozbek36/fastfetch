{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  name = "fastfetch-dev-shell";

  nativeBuildInputs = with pkgs; [
    cmake
    pkg-config
    python3
  ];

  buildInputs = with pkgs; [
    # Core
    zlib

    # Platform specific (Linux)
    dbus
    libdrm
    libpulseaudio

    # X11 Dependencies (grouped under xorg)
    xorg.libxcb
    xorg.libX11
    xorg.libXrandr

    # Wayland
    wayland
    wayland-protocols

    # Hardware/System detection
    pciutils
    lm_sensors
    mesa
    vulkan-loader
    vulkan-headers

    # Optional features
    imagemagick
    chafa
    sqlite
    rpm
    dconf
    ocl-icd
    opencl-headers
    libglvnd
  ];

  shellHook = ''
    echo "Welcome to the fastfetch development environment!"
    echo "To build: mkdir -p build && cd build && cmake .. && cmake --build ."
  '';
}
