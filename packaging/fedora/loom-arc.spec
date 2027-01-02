Name:           loom-arc
Version:        1.0.0~beta12
Release:        1%{?dist}
Summary:        Loom ARC launcher entries for Loom frontends

License:        GPL-3.0-or-later
URL:            https://github.com/noas-slopware/loom
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch
BuildRequires:  redhat-rpm-config

Requires:       arcd = %{version}-%{release}
Suggests:       loom-dms
Suggests:       loom-gtk
Suggests:       loom-qt
Suggests:       loom-tui

%description
Loom ARC launcher entries: one per frontend. The entries appear in the
application launcher only while the corresponding frontend is installed.
Use "Loom ARC" to play your Roon library on this device, at home or away.

%prep
%autosetup -n %{name}-%{version}

%build
# Nothing to build: this package only ships desktop entries and a helper script.

%install
install -Dm644 -t %{buildroot}%{_datadir}/loom-arc/applications \
    codes.noa.Loom.Arc.desktop \
    codes.noa.LoomGtk.Arc.desktop \
    codes.noa.LoomKirigami.Arc.desktop \
    codes.noa.LoomTui.Arc.desktop
install -Dm755 packaging/fedora/loom-arc-entries \
    %{buildroot}%{_datadir}/loom-arc/loom-arc-entries
install -Dm644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

# Ghost entries are converged on the live system by the scriptlets below.
# RPM's desktop provides generator still reads them from the buildroot.
install -d %{buildroot}%{_datadir}/applications
for e in Loom LoomGtk LoomKirigami LoomTui; do
    touch %{buildroot}%{_datadir}/applications/codes.noa.$e.Arc.desktop
done

# Converge the launcher entries with the frontends currently installed.
# %post covers "loom-arc installed while frontends are already present";
# package triggers cover frontends being installed or removed later.
%post
%{_datadir}/loom-arc/loom-arc-entries install

%preun
if [ "$1" -eq 0 ]; then
    %{_datadir}/loom-arc/loom-arc-entries remove
fi

%triggerin -n loom-arc -- loom-dms, loom-gtk, loom-qt, loom-tui
%{_datadir}/loom-arc/loom-arc-entries install || :

%triggerpostun -n loom-arc -- loom-dms, loom-gtk, loom-qt, loom-tui
%{_datadir}/loom-arc/loom-arc-entries install || :

%files
%license %{_licensedir}/%{name}/LICENSE
%dir %{_datadir}/loom-arc
%{_datadir}/loom-arc/applications/
%{_datadir}/loom-arc/loom-arc-entries
%ghost %{_datadir}/applications/codes.noa.Loom.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomGtk.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomKirigami.Arc.desktop
%ghost %{_datadir}/applications/codes.noa.LoomTui.Arc.desktop

%changelog
* %(date "+%a %b %d %Y") Noa Himesaka <himesaka@noa.codes> - 1.0.0~beta9-1
- Initial Fedora RPM release
