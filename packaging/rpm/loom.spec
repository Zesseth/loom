# Loom for Fedora (COPR) and openSUSE (OBS). One source package, one binary package per program, as on Arch.
# Sources: packaging/source/make-source.sh. A release changes `tag` and Version, and drops the patches it already has.
%global tag 1.0.0-beta.11

# loom-gtk needs libadwaita 1.9. openSUSE Leap 16 has 1.7: no loom-gtk there, the Flatpak runs.
%if 0%{?suse_version} && 0%{?suse_version} < 1699
%bcond_with gtk
%else
%bcond_without gtk
%endif

# Link-time optimisation takes gigabytes for the Qt frontends' generated code, for nothing measurable.
%global _lto_cflags %{nil}

Name:           loom
Version:        1.0.0~beta11
Release:        1%{?dist}
Summary:        Unofficial Roon remote for Linux
License:        GPL-3.0-or-later AND LGPL-3.0-only AND Apache-2.0 AND MIT AND ISC AND OFL-1.1
URL:            https://github.com/noas-slopware/loom
Source0:        %{url}/releases/download/v%{tag}/loom-%{tag}.tar.xz
Patch0:         gtk-libadwaita-1.9.patch
Patch1:         arcd-dsf-without-planar-decoders.patch
Patch2:         arcd-pipewire-1.4.patch
Patch3:         gcc-14-range-for.patch

BuildRequires:  cmake >= 3.28
BuildRequires:  desktop-file-utils
BuildRequires:  gcc
BuildRequires:  gcc-c++
BuildRequires:  giflib-devel
BuildRequires:  make
BuildRequires:  systemd-rpm-macros
BuildRequires:  cmake(nlohmann_json) >= 3.11
BuildRequires:  cmake(KF6ColorScheme)
BuildRequires:  cmake(KF6Config)
BuildRequires:  cmake(KF6ConfigWidgets)
BuildRequires:  cmake(KF6I18n)
BuildRequires:  cmake(KF6IconThemes)
BuildRequires:  cmake(Qt6Core) >= 6.8
BuildRequires:  cmake(Qt6Gui)
BuildRequires:  cmake(Qt6Network)
BuildRequires:  cmake(Qt6Qml)
BuildRequires:  cmake(Qt6Quick)
BuildRequires:  cmake(Qt6QuickControls2)
BuildRequires:  cmake(Qt6ShaderTools)
BuildRequires:  cmake(Qt6Widgets)
BuildRequires:  pkgconfig(alsa)
BuildRequires:  pkgconfig(chafa)
BuildRequires:  pkgconfig(gl)
BuildRequires:  pkgconfig(libavcodec)
BuildRequires:  pkgconfig(libavformat)
BuildRequires:  pkgconfig(libavutil)
BuildRequires:  pkgconfig(libbs2b)
BuildRequires:  pkgconfig(libcurl)
BuildRequires:  pkgconfig(libjpeg)
BuildRequires:  pkgconfig(libpipewire-0.3)
BuildRequires:  pkgconfig(libpng)
BuildRequires:  pkgconfig(libsodium)
BuildRequires:  pkgconfig(libswresample)
BuildRequires:  pkgconfig(libsystemd)
BuildRequires:  pkgconfig(libtiff-4)
BuildRequires:  pkgconfig(libturbojpeg)
BuildRequires:  pkgconfig(libwebp)
BuildRequires:  pkgconfig(soxr)
BuildRequires:  pkgconfig(taglib)
BuildRequires:  pkgconfig(zlib)
%if 0%{?suse_version}
# by name: LibreSSL provides pkgconfig(openssl) too, and would share the process with the OpenSSL of libcurl
BuildRequires:  libopenssl-devel
BuildRequires:  ninja
%else
BuildRequires:  ninja-build
BuildRequires:  pkgconfig(openssl)
%endif
%if %{with gtk}
BuildRequires:  pkgconfig(gtk4)
BuildRequires:  pkgconfig(json-glib-1.0)
BuildRequires:  pkgconfig(libadwaita-1) >= 1.9
BuildRequires:  pkgconfig(libsoup-3.0)
%endif

%description
Loom is an unofficial Roon remote for Linux, with its own audio output. A small
daemon talks to your Roon Server; the frontends are made for Dux Modular Shell,
KDE Plasma, GNOME and the terminal.

%package -n loomd
Summary:        Loom's backend daemon, with built-in RAAT audio output
%{?systemd_requires}
Suggests:       loom-cli
# previews of PDF booklets
%if 0%{?suse_version}
Suggests:       poppler-tools
%else
Suggests:       poppler-utils
%endif

%description -n loomd
loomd talks to your Roon Server for the Loom frontends, and is a Roon audio
output itself (PipeWire and ALSA). Install a frontend with it: loom-qt for KDE
Plasma, loom-gtk for GNOME, loom-dms for Dux Modular Shell, loom-tui or loom-cli
for the terminal.

%package -n loom-cli
Summary:        Loom Roon remote, command line (loom)
Requires:       loomd%{?_isa} = %{version}-%{release}

%description -n loom-cli
The loom command: control Roon from a shell or a script.

%package -n loom-tui
Summary:        Loom Roon remote, terminal frontend with cover art
Requires:       loomd%{?_isa} = %{version}-%{release}

%description -n loom-tui
Loom in a terminal, with cover art in Kitty, Sixel, iTerm2 or Unicode blocks.

%if %{with gtk}
%package -n loom-gtk
Summary:        Loom Roon remote, frontend for GNOME
Requires:       loomd%{?_isa} = %{version}-%{release}

%description -n loom-gtk
Loom for GNOME, made with GTK 4 and libadwaita.
%endif

%package -n loom-qt
Summary:        Loom Roon remote, frontend for KDE Plasma and Plasma Mobile
Requires:       loomd%{?_isa} = %{version}-%{release}
Requires:       kf6-qqc2-desktop-style
%if 0%{?suse_version}
Requires:       kf6-kirigami-imports
Requires:       kirigami-addons6
Requires:       qt6-declarative-imports
Requires:       libQt6Svg6
Recommends:     qt6-multimedia-imports
Recommends:     qt6-wayland
%else
Requires:       kf6-kirigami%{?_isa}
Requires:       kf6-kirigami-addons%{?_isa}
Requires:       qt6-qtdeclarative%{?_isa}
Requires:       qt6-qtsvg%{?_isa}
Recommends:     qt6-qtmultimedia%{?_isa}
Recommends:     qt6-qtwayland%{?_isa}
%endif

%description -n loom-qt
Loom for KDE Plasma and Plasma Mobile, made with Kirigami.

%package -n loom-dms
Summary:        Loom Roon remote, frontend for Dux Modular Shell
Requires:       loomd%{?_isa} = %{version}-%{release}
%if 0%{?suse_version}
Requires:       qt6-declarative-imports
Requires:       qt6-multimedia-imports
Requires:       libQt6Svg6
Recommends:     qt6-wayland
%else
Requires:       qt6-qtdeclarative%{?_isa}
Requires:       qt6-qtmultimedia%{?_isa}
Requires:       qt6-qtsvg%{?_isa}
Recommends:     qt6-qtwayland%{?_isa}
%endif

%description -n loom-dms
Loom for Dux Modular Shell: Material 3 Expressive, in your shell's colours.

%package -n arcd
Summary:        Loom ARC's backend daemon
Requires:       xdg-utils
%{?systemd_requires}
Suggests:       loom-arc

%description -n arcd
arcd is a Roon ARC client: your Roon library on this device, at home or away.

%package -n loom-arc
Summary:        Loom ARC, the Loom frontends in ARC mode
BuildArch:      noarch
Requires:       arcd = %{version}-%{release}

%description -n loom-arc
Puts "Loom ARC" in the launcher for each Loom frontend that is installed.

%prep
%autosetup -p1 -n loom-%{tag}

%build
export CFLAGS="%{optflags}" CXXFLAGS="%{optflags}" LDFLAGS="%{?build_ldflags}"
# libraat-endpoint.so: ALSA and PipeWire outputs, RAATflector client
make -C raat-endpoint/src %{?_smp_mflags} OPT="%{optflags}" PIPEWIRE=1 RAATFLECTOR=1 lib
cmake -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
%if %{without gtk}
    -DLOOM_BUILD_GTK_FRONTEND=OFF \
%endif
    -DLOOM_BUILD_TESTS=OFF \
    -DRAAT_ENDPOINT_DIR="$PWD/raat-endpoint/src"
cmake --build build %{?_smp_mflags}

%install
DESTDIR=%{buildroot} cmake --install build
install -Dm755 raat-endpoint/src/build/host/libraat-endpoint.so %{buildroot}%{_libdir}/libraat-endpoint.so

# "Loom ARC" goes into the launcher only for installed frontends: loom-arc keeps the entries, its triggers place them.
install -d %{buildroot}%{_datadir}/loom-arc/applications
mv %{buildroot}%{_datadir}/applications/codes.noa.*.Arc.desktop %{buildroot}%{_datadir}/loom-arc/applications/
%if %{without gtk}
install -m644 codes.noa.LoomGtk.Arc.desktop %{buildroot}%{_datadir}/loom-arc/applications/
%endif
install -m755 packaging/arch/arcd/loom-arc-entries %{buildroot}%{_datadir}/loom-arc/loom-arc-entries
for e in Loom LoomGtk LoomKirigami LoomTui; do
    touch %{buildroot}%{_datadir}/applications/codes.noa.$e.Arc.desktop
done

# Licences, one name each
rm -r %{buildroot}%{_datadir}/licenses/loomd
install -d licenses
cp -p assets/icons/LICENSE.lucide third_party/alac/LICENSE licenses/
mv licenses/LICENSE licenses/LICENSE.alac
cp -p third_party/dux-qml-common/LICENSE licenses/LICENSE.dux-qml-common
cp -p src/frontends/dms/quickshell/LICENSE licenses/LICENSE.dux-qt-runtime
cp -p src/frontends/dms/LICENSE.dux-music licenses/
cp -p raat-endpoint/src/third_party/cjson/LICENSE licenses/LICENSE.cjson

%check
for f in %{buildroot}%{_datadir}/applications/*.desktop; do
    test ! -s "$f" || desktop-file-validate "$f"
done
# the audio output is in, and the daemons stay free of Qt
readelf -d %{buildroot}%{_bindir}/loomd | grep -q 'NEEDED.*libraat-endpoint.so'
! readelf -d %{buildroot}%{_bindir}/loomd %{buildroot}%{_bindir}/arcd | grep 'NEEDED.*libQt6'

%post -n loomd
%systemd_user_post loomd.service

%preun -n loomd
%systemd_user_preun loomd.service

%postun -n loomd
%systemd_user_postun loomd.service

%post -n arcd
%systemd_user_post arcd.service

%preun -n arcd
%systemd_user_preun arcd.service

%postun -n arcd
%systemd_user_postun arcd.service

# A frontend came or went, or loom-arc did while one was there.
%triggerin -n loom-arc -- loom-dms, loom-gtk, loom-qt, loom-tui
%{_datadir}/loom-arc/loom-arc-entries || :

%triggerpostun -n loom-arc -- loom-dms, loom-gtk, loom-qt, loom-tui
%{_datadir}/loom-arc/loom-arc-entries || :

%files -n loomd
%license LICENSE licenses/LICENSE.lucide licenses/LICENSE.cjson
%{_bindir}/loomd
%{_libdir}/libraat-endpoint.so
%{_userunitdir}/loomd.service
%{_datadir}/applications/loomd-open.desktop
%{_datadir}/icons/hicolor/scalable/apps/codes.noa.Loom.svg

%files -n loom-cli
%license LICENSE
%{_bindir}/loom
%{_mandir}/man1/loom.1*
%{_datadir}/bash-completion/completions/loom
%dir %{_datadir}/fish
%dir %{_datadir}/fish/vendor_completions.d
%{_datadir}/fish/vendor_completions.d/loom.fish
%dir %{_datadir}/zsh
%dir %{_datadir}/zsh/site-functions
%{_datadir}/zsh/site-functions/_loom

%files -n loom-tui
%license LICENSE
%{_bindir}/loom-tui
%{_mandir}/man1/loom-tui.1*
%{_datadir}/applications/codes.noa.LoomTui.desktop

%if %{with gtk}
%files -n loom-gtk
%license LICENSE
%{_bindir}/loom-gtk
%{_datadir}/applications/codes.noa.LoomGtk.desktop
%endif

%files -n loom-qt
%license LICENSE
%{_bindir}/loom-kirigami
%{_datadir}/applications/codes.noa.LoomKirigami.desktop

%files -n loom-dms
%license LICENSE licenses/LICENSE.dux-qml-common licenses/LICENSE.dux-qt-runtime licenses/LICENSE.dux-music
%{_bindir}/loom-dms
%{_datadir}/loom/
%{_datadir}/applications/codes.noa.Loom.desktop

%files -n arcd
%license LICENSE licenses/LICENSE.alac
%{_bindir}/arcd
%{_userunitdir}/arcd.service
%{_datadir}/applications/arcd.desktop

%files -n loom-arc
%license LICENSE
%{_datadir}/loom-arc/
%ghost %{_datadir}/applications/codes.noa.Loom.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomGtk.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomKirigami.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomTui.Arc.desktop

%changelog
* Fri Jan 01 2027 Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta11-1
- First package for Fedora and openSUSE
