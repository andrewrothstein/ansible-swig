#!/usr/bin/env sh
set -e
MIRROR=https://downloads.sourceforge.net/project/swig/swig

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl_ver () {
    ver=$1
    file="swig-${ver}.tar.gz"
    lfile="${DIR}/${file}"
    # https://downloads.sourceforge.net/project/swig/swig/swig-4.5.1/swig-4.5.1.tar.gz
    url="${MIRROR}/swig-${ver}/${file}"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    # sourceforge can answer 200 with an html page: insist on a gzip tarball
    if ! gzip -t "$lfile" 2>/dev/null; then
        echo "not a gzip archive: ${url}" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi

    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-4.5.1}"; do
    dl_ver "$v"
done
