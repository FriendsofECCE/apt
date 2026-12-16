#!/bin/sh
# Usage: update.sh [ECCE tag]   (env: GH_TOKEN, GITHUB_REPOSITORY)
# Refreshes the apt releases "trixie", "noble" and "resolute" from an ECCE release.
# A release with no package for a suite (ECCE builds Ubuntu on 26.04 since
# 9.7.0, so none for noble) leaves that suite at the version it has.
# Default: latest non-prerelease. Skips the work if the VERSION asset
# already names that tag, unless FORCE=1.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=FriendsofECCE/ECCE
apt=${GITHUB_REPOSITORY:-FriendsofECCE/apt}
tag=${1:-}

if [ -z "$tag" ]; then
    tag=$(gh release list -R "$src" -L 50 --json tagName,isPrerelease,isDraft \
        -q '[.[] | select(.isPrerelease==false and .isDraft==false)][0].tagName')
fi
[ -n "$tag" ] || { echo "no ECCE release found" >&2; exit 1; }
ver=${tag#v}
echo "ECCE release: $tag"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for distro in trixie noble resolute; do
    if ! gh release view "$distro" -R "$apt" >/dev/null 2>&1; then
        gh release create "$distro" -R "$apt" \
            --title "apt repository: $distro (not a version)" \
            --notes "Flat apt repository for $distro, rebuilt from the latest ECCE release. Not a version; see the README for how to use it." \
            --target main
    fi
    d=$work/$distro
    mkdir "$d"
    cur=$(gh release download "$distro" -R "$apt" -p VERSION -O - 2>/dev/null || true)
    if [ "$cur" = "$tag" ] && [ "${FORCE:-}" != 1 ]; then
        echo "$distro already at $tag"
        continue
    fi

    case $distro in
        trixie)   sfx= ;;
        noble)    sfx=_ubuntu24.04 ;;
        resolute) sfx=_ubuntu26.04 ;;
    esac
    pat1="ecce-client_${ver}${sfx}_amd64.deb"; pat2="ecce-server_${ver}${sfx}_amd64.deb"
    if ! gh release view "$tag" -R "$src" --json assets -q '.assets[].name' | grep -qx "$pat1"; then
        echo "$distro: $tag has no $pat1; $distro stays at ${cur:-nothing}"
        continue
    fi
    gh release download "$tag" -R "$src" -p "$pat1" -p "$pat2" -D "$d"
    cp "$here/ecce.asc" "$d/ecce.asc"
    printf '%s' "$tag" > "$d/VERSION"
    "$here/build-repo.sh" "$distro" "$d"

    # Replace old assets only after the new set is built and signed.
    for a in $(gh release view "$distro" -R "$apt" --json assets -q '.assets[].name'); do
        gh release delete-asset "$distro" "$a" -R "$apt" -y
    done
    gh release upload "$distro" -R "$apt" "$d"/*
    gh release edit "$distro" -R "$apt" \
        --title "apt repository: $distro (not a version; ECCE $ver)" \
        --notes "Flat apt repository for $distro, currently ECCE $ver. Not a version; see the README for how to use it."
done
