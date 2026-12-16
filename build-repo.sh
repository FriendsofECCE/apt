#!/bin/sh
# Usage: build-repo.sh <trixie|noble|resolute> <dir>
# Builds and signs a flat apt repository from the .deb files in <dir>.
# Needs apt-ftparchive and gpg; the signing key must already be imported.
set -eu
distro=$1
dir=$2
fpr=B9B40271567E5725AF99E3A17A53973904214C3E

cd "$dir"
rm -f Packages Packages.gz Release InRelease Release.gpg
apt-ftparchive packages . > Packages
gzip -9nk Packages
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=ECCE \
    -o APT::FTPArchive::Release::Label=ECCE \
    -o APT::FTPArchive::Release::Suite="$distro" \
    -o APT::FTPArchive::Release::Codename="$distro" \
    -o APT::FTPArchive::Release::Architectures=amd64 \
    -o APT::FTPArchive::Release::Description="ECCE ($distro)" \
    release . > Release
gpg --batch --yes --local-user "$fpr" --clearsign -o InRelease Release
gpg --batch --yes --local-user "$fpr" --armor --detach-sign -o Release.gpg Release
