Name:           loom-dms
Version:        1.0.0~beta12
Release:        1%{?dist}
Summary:        Loom Roon remote, frontend for Dux Modular Shell

License:        GPL-3.0-or-later AND LGPL-3.0-only AND Apache-2.0 AND MIT AND ISC AND OFL-1.1
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  redhat-rpm-config
BuildRequires:  qt6-qtbase-devel >= 6.8
BuildRequires:  qt6-qtdeclarative-devel >= 6.8
BuildRequires:  qt6-qtshadertools-devel
BuildRequires:  libglvnd-devel

Requires:       loomd%{?_isa} = %{version}-%{release}
Requires:       qt6-qtdeclarative%{?_isa}
Requires:       qt6-qtmultimedia%{?_isa}
Requires:       qt6-qtsvg%{?_isa}
Recommends:     qt6-qtwayland%{?_isa}

Provides:       loom-frontend

%description
Loom frontend for Dux Modular Shell: Material 3 Expressive, in your shell's
colours. Includes the dux QML runtime assets and fonts.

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
    -DLOOM_BUILD_DMS_FRONTEND=ON \
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=OFF \
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
    -DLOOM_BUILD_CLI_FRONTEND=OFF \
    -DLOOM_BUILD_TUI_FRONTEND=OFF \
    -DLOOM_BUILD_TOOLS=OFF \
    -DLOOM_BUILD_TESTS=OFF
cmake --build build

%install
DESTDIR=%{buildroot} cmake --install build

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE
install -Dm644 third_party/dux-qml-common/LICENSE \
    %{buildroot}%{_licensedir}/%{name}/LICENSE.dux-qml-common
install -Dm644 src/frontends/dms/quickshell/LICENSE \
    %{buildroot}%{_licensedir}/%{name}/LICENSE.dux-qt-runtime
install -Dm644 src/frontends/dms/LICENSE.dux-music \
    %{buildroot}%{_licensedir}/%{name}/LICENSE.dux-music

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/LICENSE.dux-qml-common
%license %{_licensedir}/%{name}/LICENSE.dux-qt-runtime
%license %{_licensedir}/%{name}/LICENSE.dux-music
%{_bindir}/loom-dms
%{_datadir}/loom/
%{_datadir}/applications/codes.noa.Loom.desktop

%changelog
* Fri Jan 01 2027 Jesse Lahtela <jesse@lahtela.email> - 1.0.0~beta12-1
- Initial Fedora RPM release
