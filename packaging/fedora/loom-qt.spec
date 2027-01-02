Name:           loom-qt
Version:        1.0.0~beta12
Release:        1%{?dist}
Summary:        Loom Roon remote, frontend for KDE Plasma and Plasma Mobile (Kirigami)

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  redhat-rpm-config
BuildRequires:  qt6-qtbase-devel >= 6.8
BuildRequires:  qt6-qtdeclarative-devel >= 6.8
BuildRequires:  kf6-kirigami-devel
BuildRequires:  kf6-kirigami-addons-devel
BuildRequires:  kf6-qqc2-desktop-style
BuildRequires:  kf6-kconfig-devel
BuildRequires:  kf6-kconfigwidgets-devel
BuildRequires:  kf6-kcolorscheme-devel
BuildRequires:  kf6-kiconthemes-devel
BuildRequires:  kf6-ki18n-devel
BuildRequires:  libglvnd-devel

Requires:       loomd%{?_isa} = %{version}-%{release}
# QML module imports are loaded at runtime, not ELF-linked: rpm's automatic
# dependency generation cannot see them, so they are listed explicitly.
Requires:       kf6-kirigami%{?_isa}
Requires:       kf6-kirigami-addons%{?_isa}
Requires:       kf6-qqc2-desktop-style
Requires:       qt6-qtdeclarative%{?_isa}
Requires:       qt6-qtsvg%{?_isa}
Recommends:     qt6-qtmultimedia%{?_isa}
Recommends:     qt6-qtwayland%{?_isa}

Provides:       loom-frontend

%description
Loom frontend for KDE Plasma and Plasma Mobile, built with Kirigami.
Follows Breeze and your color scheme, adapts to phones.

%prep
%autosetup -n %{name}-%{version}

%build
export CFLAGS="%{optflags}" CXXFLAGS="%{optflags}" LDFLAGS="%{?build_ldflags}"
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
    -DLOOM_BUILD_DAEMON=OFF \
    -DLOOM_BUILD_ARC=OFF \
    -DLOOM_BUILD_DMS_FRONTEND=OFF \
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=ON \
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
    -DLOOM_BUILD_CLI_FRONTEND=OFF \
    -DLOOM_BUILD_TUI_FRONTEND=OFF \
    -DLOOM_BUILD_TOOLS=OFF \
    -DLOOM_BUILD_TESTS=OFF
cmake --build build

%install
DESTDIR=%{buildroot} cmake --install build

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/loom-kirigami
%{_datadir}/applications/codes.noa.LoomKirigami.desktop

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
