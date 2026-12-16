# ECCE apt repository

Signed apt repositories for the ECCE packages (`ecce-client`, `ecce-server`),
built from the latest FriendsofECCE/ECCE release. Each repository is a flat
apt repository held as the assets of a release of this repo:

- `trixie`: Debian 13 (trixie), amd64
- `resolute`: Ubuntu 26.04 (resolute), amd64
- `noble`: Ubuntu 24.04 (noble), amd64: ECCE 9.6.1, the last release built for 24.04

Only the latest ECCE release is kept; older packages are removed when a new
release is published. The releases here are repositories, not versions. For
older versions use the ECCE release page.

Signing key fingerprint: `B9B40271567E5725AF99E3A17A53973904214C3E`
(`ecce.asc` in this repo).

## Debian 13 (trixie)

    sudo apt install curl ca-certificates
    sudo install -d -m 0755 /etc/apt/keyrings
    sudo curl -fsSL -o /etc/apt/keyrings/ecce.asc https://github.com/FriendsofECCE/apt/releases/download/trixie/ecce.asc
    sudo tee /etc/apt/sources.list.d/ecce.sources <<'EOS'
    Types: deb
    URIs: https://github.com/FriendsofECCE/apt/releases/download/trixie
    Suites: ./
    Signed-By: /etc/apt/keyrings/ecce.asc
    EOS
    sudo apt update
    sudo apt install ecce-client      # and/or ecce-server

One-line equivalent of the sources file:

    echo 'deb [signed-by=/etc/apt/keyrings/ecce.asc] https://github.com/FriendsofECCE/apt/releases/download/trixie ./' | sudo tee /etc/apt/sources.list.d/ecce.list

## Ubuntu 26.04 (resolute)

Same steps with `resolute` in place of `trixie`:

    sudo apt install curl ca-certificates
    sudo install -d -m 0755 /etc/apt/keyrings
    sudo curl -fsSL -o /etc/apt/keyrings/ecce.asc https://github.com/FriendsofECCE/apt/releases/download/resolute/ecce.asc
    sudo tee /etc/apt/sources.list.d/ecce.sources <<'EOS'
    Types: deb
    URIs: https://github.com/FriendsofECCE/apt/releases/download/resolute
    Suites: ./
    Signed-By: /etc/apt/keyrings/ecce.asc
    EOS
    sudo apt update
    sudo apt install ecce-client      # and/or ecce-server

One-line equivalent of the sources file:

    echo 'deb [signed-by=/etc/apt/keyrings/ecce.asc] https://github.com/FriendsofECCE/apt/releases/download/resolute ./' | sudo tee /etc/apt/sources.list.d/ecce.list

## Ubuntu 24.04 (noble)

ECCE 9.6.1 is the last release built for Ubuntu 24.04; this suite stays at it. Same steps with `noble` in place of `trixie`:

    sudo apt install curl ca-certificates
    sudo install -d -m 0755 /etc/apt/keyrings
    sudo curl -fsSL -o /etc/apt/keyrings/ecce.asc https://github.com/FriendsofECCE/apt/releases/download/noble/ecce.asc
    sudo tee /etc/apt/sources.list.d/ecce.sources <<'EOS'
    Types: deb
    URIs: https://github.com/FriendsofECCE/apt/releases/download/noble
    Suites: ./
    Signed-By: /etc/apt/keyrings/ecce.asc
    EOS
    sudo apt update
    sudo apt install ecce-client      # and/or ecce-server

One-line equivalent of the sources file:

    echo 'deb [signed-by=/etc/apt/keyrings/ecce.asc] https://github.com/FriendsofECCE/apt/releases/download/noble ./' | sudo tee /etc/apt/sources.list.d/ecce.list

## How it is built

`.github/workflows/update.yml` runs daily and on demand
(`gh workflow run update.yml -R FriendsofECCE/apt -f tag=vX.Y.Z`). It calls
`update.sh`, which fetches the .deb files of the latest non-prerelease ECCE
release and `build-repo.sh`, which writes and signs `Packages`, `Release`,
`InRelease` and `Release.gpg`. The signing key is the Actions secret
`APT_SIGNING_KEY`.
