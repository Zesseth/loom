Name:           arcd
Version:        1.0.0~beta12
Release:        1%{?dist}
%{?systemd_requires}
Summary:        Loom ARC backend daemon: your Roon library on this device, at home or away

License:        GPL-3.0-or-later AND Apache-2.0
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  redhat-rpm-config
BuildRequires:  systemd-rpm-macros
BuildRequires:  systemd-devel
BuildRequires:  nlohmann-json-devel
BuildRequires:  libsodium-devel
BuildRequires:  pkgconfig(libcurl)
# Both Fedora's ffmpeg-free-devel and RPM Fusion's ffmpeg-devel provide these.
BuildRequires:  pkgconfig(libavformat)
BuildRequires:  pkgconfig(libavcodec)
BuildRequires:  pkgconfig(libswresample)
BuildRequires:  pkgconfig(libavutil)
BuildRequires:  pipewire-devel
BuildRequires:  alsa-lib-devel
BuildRequires:  soxr-devel
BuildRequires:  libbs2b-devel
BuildRequires:  openssl-devel
BuildRequires:  zlib-devel

# Runtime library dependencies are generated automatically from ELF headers.
Requires:       xdg-utils
Suggests:       loom-arc
Suggests:       loom-cli

%description
arcd is the Loom ARC backend daemon. It signs in to your Roon account,
syncs your library, streams, downloads, decodes and plays over PipeWire
or straight to ALSA. Bit-perfect output, MUSE with presets per output,
parametric EQ, crossfeed, volume leveling and sample rate conversion.
ALAC and FLAC decode with Apple's and Xiph's own decoders.

%prep
%autosetup -n %{name}-%{version}

%build
export CFLAGS="%{optflags}" CXXFLAGS="%{optflags}" LDFLAGS="%{?build_ldflags}"
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
    -DLOOM_BUILD_DAEMON=OFF \
    -DLOOM_BUILD_ARC=ON \
    -DLOOM_BUILD_DMS_FRONTEND=OFF \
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
install -Dm644 third_party/alac/LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE.alac

%post
%systemd_user_post arcd.service

%preun
%systemd_user_preun arcd.service

%postun
%systemd_user_postun arcd.service

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/LICENSE.alac
%{_bindir}/arcd
%{_datadir}/applications/arcd.desktop
%{_userunitdir}/arcd.service

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
