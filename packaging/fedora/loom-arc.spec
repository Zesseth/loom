Name:           loom-arc
Version:        1.0.0~beta9
Release:        1%{?dist}
Summary:        Loom ARC launcher entries for Loom frontends

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch

Requires:       arcd
Recommends:     loom-gtk
Recommends:     loom-qt
Recommends:     loom-tui

%description
Loom ARC launcher entries: one per frontend. The entries appear in the
application launcher only while the corresponding frontend is installed.
Use "Loom ARC" to play your Roon library on this device, at home or away.

%prep
%autosetup -n %{name}-%{version}

%build
# Nothing to build: this package only ships desktop entries and a trigger script.

%install
install -Dm644 -t %{buildroot}%{_datadir}/loom-arc/applications codes.noa.*.Arc.desktop
install -Dm755 packaging/fedora/loom-arc-entries %{buildroot}%{_datadir}/loom-arc/loom-arc-entries
install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

# RPM file triggers: update launcher entries when frontends are installed/removed
mkdir -p %{buildroot}%{_datadir}/loom-arc
cat > %{buildroot}%{_datadir}/loom-arc/loom-arc.files <<'EOF'
/usr/bin/loom-gtk
/usr/bin/loom-kirigami
/usr/bin/loom-tui
EOF

%transfiletriggerin -- %{_datadir}/loom-arc/loom-arc.files
%{_datadir}/loom-arc/loom-arc-entries install

%transfiletriggerun -- %{_datadir}/loom-arc/loom-arc.files
%{_datadir}/loom-arc/loom-arc-entries remove

%transfiletriggerpostun -- %{_datadir}/loom-arc/loom-arc.files
%{_datadir}/loom-arc/loom-arc-entries install

%files
%license %{_licensedir}/%{name}/LICENSE
%dir %{_datadir}/loom-arc
%{_datadir}/loom-arc/applications/
%{_datadir}/loom-arc/loom-arc-entries
%{_datadir}/loom-arc/loom-arc.files

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
