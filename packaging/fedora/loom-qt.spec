Name:           loom-qt
Version:        1.0.0~beta9
Release:        1%{?dist}
Summary:        Loom Roon remote, frontend for KDE Plasma and Plasma Mobile (Kirigami)

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  qt6-qtbase-devel >= 6.8
BuildRequires:  qt6-qtdeclarative-devel >= 6.8
BuildRequires:  kf6-kirigami-devel
BuildRequires:  kf6-kirigami-addons-devel
BuildRequires:  kf6-qqc2-desktop-style-devel
BuildRequires:  kf6-kconfig-devel
BuildRequires:  kf6-kconfigwidgets-devel
BuildRequires:  kf6-kcolorscheme-devel
BuildRequires:  kf6-kiconthemes-devel
BuildRequires:  libglvnd-devel

Requires:       loomd
Requires:       qt6-qtbase >= 6.8
Requires:       qt6-qtdeclarative >= 6.8
Requires:       kf6-kirigami
Requires:       kf6-kirigami-addons
Requires:       kf6-qqc2-desktop-style
Requires:       kf6-kconfig
Requires:       kf6-kconfigwidgets
Requires:       kf6-kcolorscheme
Requires:       kf6-kiconthemes

Recommends:     qt6-qtmultimedia

Provides:       loom-frontend

%description
Loom frontend for KDE Plasma and Plasma Mobile, built with Kirigami.
Follows Breeze and your color scheme, adapts to phones.

%prep
%autosetup -n %{name}-%{version}

%build
%cmake -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DLOOM_BUILD_DAEMON=OFF \
    -DLOOM_BUILD_ARC=OFF \
    -DLOOM_BUILD_DMS_FRONTEND=OFF \
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=ON \
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
    -DLOOM_BUILD_CLI_FRONTEND=OFF \
    -DLOOM_BUILD_TUI_FRONTEND=OFF \
    -DLOOM_BUILD_TOOLS=OFF \
    -DLOOM_BUILD_TESTS=OFF
%cmake_build

%install
%cmake_install

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/loom-kirigami
%{_datadir}/applications/codes.noa.LoomKirigami.desktop
%{_datadir}/applications/codes.noa.LoomKirigami.Arc.desktop

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
