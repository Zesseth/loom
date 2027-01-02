Name:           loom-tui
Version:        1.0.0~beta12
Release:        1%{?dist}
Summary:        Loom Roon remote, terminal frontend with cover art

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.28
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  redhat-rpm-config
BuildRequires:  systemd-devel
BuildRequires:  nlohmann-json-devel
BuildRequires:  pkgconfig(chafa)
BuildRequires:  pkgconfig(libturbojpeg)
BuildRequires:  glib2-devel

Requires:       loomd%{?_isa} = %{version}-%{release}

%description
Full-screen terminal app with cover art over the Kitty graphics protocol
(Kitty, Ghostty, WezTerm, Konsole), iTerm2 inline images or sixel, and
Unicode blocks everywhere else.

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
    -DLOOM_BUILD_KIRIGAMI_FRONTEND=OFF \
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
    -DLOOM_BUILD_CLI_FRONTEND=OFF \
    -DLOOM_BUILD_TUI_FRONTEND=ON \
    -DLOOM_BUILD_TOOLS=OFF \
    -DLOOM_BUILD_TESTS=OFF
cmake --build build

%install
DESTDIR=%{buildroot} cmake --install build

install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/loom-tui
%{_mandir}/man1/loom-tui.1*
%{_datadir}/applications/codes.noa.LoomTui.desktop

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
