{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  cmake,
  ninja,
  qt6,
  kdePackages,
  libsm,
  libxcursor,
  libxtst,
  libxft,
}:
let
  version = "6.3.6";
in stdenv.mkDerivation {
  pname = "unplasma-workspace";
  inherit version;

  src = fetchFromGitHub {
    owner = "KDE";
    repo = "plasma-workspace";
    rev = "v${version}";
    hash = "sha256-Xi1ipQgK6BuUeggm5nfLryZhmRqq6HrYYvF9e8jo/As=";
  };

  # TODO this should probably be a patch file
  postPatch = ''
    cp -r ${./patches}/* ./
  '';

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    pkg-config
    cmake
    ninja
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    libsm
    libxcursor
    libxtst
    libxft
  ] ++ (with kdePackages; [
    qt5compat
    qtlocation
    qtwayland
    qqc2-breeze-style
  ]);

  propagatedBuildInputs = with kdePackages; [ # TODO some of these are probably not necessary
    extra-cmake-modules
    kdeclarative
    kded
    kidletime
    kirigami-addons
    knewstuff
    knotifyconfig
    kparts
    krunner
    kstatusnotifieritem
    ksvg
    ktexteditor
    kunitconversion
    libplasma
    plasma-wayland-protocols
    prison
  ];
  strictDeps = true;

  dontFixCmake = true;
  cmakeFlags = [ "-DQT_MAJOR_VERSION=6" ];

  separateDebugInfo = true;

  env.LANG = "C.UTF-8";

  qtWrapperArgs = [ "--inherit-argv0" ];

  meta = {
    description = "Selected components of plasma-workspace";
    homepage = "https://invent.kde.org/plasma/plasma-workspace";
    license = [
      "BSD-2-Clause"
      "BSD-3-Clause"
      "CC0-1.0"
      "GPL-2.0-only"
      "GPL-2.0-or-later"
      "GPL-3.0-only"
      "GPL-3.0-or-later"
      "LGPL-2.0-only"
      "LGPL-2.0-or-later"
      "LGPL-2.1-only"
      "LGPL-2.1-or-later"
      "LGPL-3.0-only"
      "LGPL-3.0-or-later"
      "LicenseRef-KDE-Accepted-GPL"
      "LicenseRef-KDE-Accepted-LGPL"
      "MIT"
      "None"
    ];
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
  };
}
