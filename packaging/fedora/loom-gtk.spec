Name:           loom-gtk
Version:        1.0.0~beta9
Release:        1%{?dist}
Summary:        Loom Roon remote, frontend for GNOME (GTK4 / libadwaita)

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gtk4-devel
BuildRequires:  libadwaita-devel
BuildRequires:  json-glib-devel
BuildRequires:  libsoup3-devel
BuildRequires:  glib2-devel

Requires:       loomd
Requires:       gtk4
Requires:       libadwaita
Requires:       json-glib
Requires:       libsoup3
Requires:       glib2

Provides:       loom-frontend

%description
Loom frontend for GNOME, built with GTK4 and libadwaita. No Qt at all.
Follows your system theme and adapts to your desktop.

%prep
%autosetup -n %{name}-%{version}

%build
%cmake -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DLOOM_BUILD_DAEMON=OFF \
    -DLOOM_BUILD_ARC=OFF \
    -DLOOM_BUILD_DMS_FRONTEND=OFF \
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=OFF \
    -DLOOM_BUILD_GTK_FRONTEND=ON \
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
%{_bindir}/loom-gtk
%{_datadir}/applications/codes.noa.LoomGtk.desktop
%{_datadir}/applications/codes.noa.LoomGtk.Arc.desktop

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
