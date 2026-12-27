Name:           mandown
Version:        1.16.0
Release:        1%{?dist}
Summary:        Man-page inspired Markdown pager

# Release builds do not ship separate debug-symbol packages.
%global debug_package %{nil}

License:        GPL-3.0-or-later AND MIT
URL:            https://github.com/Titor8115/mandown
Source0:        %{url}/archive/refs/tags/v%{version}.tar.gz#/%{name}-%{version}.tar.gz

BuildRequires:  gcc
BuildRequires:  make
BuildRequires:  gperf
BuildRequires:  ncurses-devel
BuildRequires:  libxml2-devel
BuildRequires:  libconfig-devel

%description
Mandown renders Markdown and a subset of HTML as a paged, man-page style
document in the terminal.  The mdn command supports scrolling, hyperlink
inspection and a configurable colour scheme.

%prep
%autosetup -n %{name}-%{version}

%build
make %{?_smp_mflags} PREFIX=%{_prefix} CONFIGDIR=%{_builddir}/%{name}-config \
    PKG_CONFIG=

%install
make install-bin DESTDIR=%{buildroot} PREFIX=%{_prefix} \
    CONFIGDIR=%{_builddir}/%{name}-config PKG_CONFIG=
strip %{buildroot}%{_bindir}/mdn

%files
%license LICENSE
%doc README.md mdnrc
%{_bindir}/mdn

%changelog
* Sun Dec 27 2026 Gravis - 1.16.0-1
- Initial RPM packaging.
