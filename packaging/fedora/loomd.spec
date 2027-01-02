Name:           loomd
Version:        1.0.0~beta12
Release:        1%{?dist}
%{?systemd_requires}
Summary:        Loom Roon remote backend daemon with built-in RAAT audio output

License:        GPL-3.0-or-later AND ISC AND MIT
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  make
BuildRequires:  pkgconf-pkg-config
BuildRequires:  redhat-rpm-config
BuildRequires:  systemd-rpm-macros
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

# Runtime library dependencies are generated automatically from ELF headers.
Suggests:       loom-dms
Suggests:       loom-gtk
Suggests:       loom-qt
Suggests:       loom-cli
Suggests:       loom-tui

%description
Loom is a native Linux remote for Roon. loomd is the headless backend
daemon: it finds the Core, keeps the session, serves frontends over a
Unix socket, exposes MPRIS, and can be a Roon audio output itself
(built-in RAAT endpoint, ALSA or PipeWire, RAATflector for Tailscale
and other L3 VPNs).

%prep
%autosetup -n %{name}-%{version}

%build
export CFLAGS="%{optflags}" CXXFLAGS="%{optflags}" LDFLAGS="%{?build_ldflags}"
# Build bundled libraat-endpoint.so (vendored in third_party/raat-endpoint):
# ALSA + PipeWire backends, RAATflector client.
make -C third_party/raat-endpoint/src %{?_smp_mflags} OPT="%{optflags}" PIPEWIRE=1 RAATFLECTOR=1 lib

# Explicit cmake commands (not the %%cmake macro) so build paths are deterministic.
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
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
    -DRAAT_ENDPOINT_DIR="$PWD/third_party/raat-endpoint/src"
cmake --build build

readelf -d build/src/daemon2/loomd | grep -q 'NEEDED.*libraat-endpoint.so' || {
    echo 'loomd is not linked against libraat-endpoint.so' >&2; exit 1;
}
! readelf -d build/src/daemon2/loomd | grep -q 'NEEDED.*libQt6' || {
    echo 'loomd links Qt' >&2; exit 1;
}

%install
DESTDIR=%{buildroot} cmake --install build

install -Dm755 third_party/raat-endpoint/src/build/host/libraat-endpoint.so \
    %{buildroot}%{_libdir}/libraat-endpoint.so
install -Dm644 third_party/raat-endpoint/src/raat_endpoint.h \
    %{buildroot}%{_includedir}/raat_endpoint.h
install -Dm644 third_party/raat-endpoint/src/third_party/cjson/LICENSE \
    %{buildroot}%{_licensedir}/%{name}/LICENSE.cjson

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%post
%systemd_user_post loomd.service

%preun
%systemd_user_preun loomd.service

%postun
%systemd_user_postun loomd.service

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/LICENSE.cjson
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
