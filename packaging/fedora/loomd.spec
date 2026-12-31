Name:           loomd
Version:        1.0.0~beta9
Release:        1%{?dist}
Summary:        Loom Roon remote backend daemon with built-in RAAT audio output

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  systemd-devel
BuildRequires:  nlohmann-json-devel
BuildRequires:  alsa-lib-devel
BuildRequires:  pipewire-devel
BuildRequires:  taglib-devel
BuildRequires:  libjpeg-turbo-devel
BuildRequires:  libpng-devel
BuildRequires:  giflib-devel
BuildRequires:  libtiff-devel
BuildRequires:  libwebp-devel
BuildRequires:  openssl-devel

Requires:       systemd-libs
Requires:       alsa-lib
Requires:       pipewire-libs
Requires:       taglib
Requires:       libjpeg-turbo
Requires:       libpng
Requires:       giflib
Requires:       libtiff
Requires:       libwebp
Requires:       openssl-libs
Requires:       libgcc
Requires:       glibc

Recommends:     loom-gtk
Recommends:     loom-qt
Recommends:     loom-cli
Recommends:     loom-tui

%description
Loom is a native Linux remote for Roon. loomd is the headless backend
daemon: it finds the Core, keeps the session, serves frontends over a
Unix socket, exposes MPRIS, and can be a Roon audio output itself
(built-in RAAT endpoint, ALSA or PipeWire, RAATflector for Tailscale
and other L3 VPNs).

%prep
%autosetup -n %{name}-%{version}

%build
# Build bundled libraat-endpoint.so (in third_party/raat-endpoint): ALSA + PipeWire, RAATflector
make -C third_party/raat-endpoint/src lib PIPEWIRE=1 RAATFLECTOR=1

%cmake -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DLOOM_BUILD_DAEMON=ON \
    -DLOOM_BUILD_ARC=OFF \
    -DLOOM_BUILD_DMS_FRONTEND=OFF \
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=OFF \
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
    -DLOOM_BUILD_CLI_FRONTEND=OFF \
    -DLOOM_BUILD_TUI_FRONTEND=OFF \
    -DLOOM_BUILD_TOOLS=OFF \
    -DLOOM_BUILD_TESTS=OFF \
    -DLOOM_ENABLE_RAAT_ENDPOINT=ON \
    -DRAAT_ENDPOINT_DIR="%{_builddir}/%{name}-%{version}/third_party/raat-endpoint/src"
%cmake_build

readelf -d %{_builddir}/src/daemon2/loomd | grep -q 'NEEDED.*libraat-endpoint.so' || {
    echo 'loomd is not linked against libraat-endpoint.so' >&2; exit 1;
}
! readelf -d %{_builddir}/src/daemon2/loomd | grep -q 'NEEDED.*libQt6' || {
    echo 'loomd links Qt' >&2; exit 1;
}

%install
%cmake_install

install -Dm755 third_party/raat-endpoint/src/build/host/libraat-endpoint.so \
    %{buildroot}%{_libdir}/libraat-endpoint.so
install -Dm644 third_party/raat-endpoint/src/raat_endpoint.h \
    %{buildroot}%{_includedir}/raat_endpoint.h

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/loomd
%{_libdir}/libraat-endpoint.so
%{_includedir}/raat_endpoint.h
%{_datadir}/applications/loomd-open.desktop
%{_datadir}/icons/hicolor/scalable/apps/codes.noa.Loom.svg
%{_datadir}/licenses/loomd/LICENSE.lucide
%{_userunitdir}/loomd.service

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
