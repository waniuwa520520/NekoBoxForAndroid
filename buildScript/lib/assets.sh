#!/bin/bash

set -e

DIR=app/src/main/assets/sing-box
rm -rf $DIR
mkdir -p $DIR
cd $DIR

get_latest_release() {
  local auth=()
  if [ -n "$GITHUB_TOKEN" ]; then
    auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
  fi
  curl --silent "${auth[@]}" "https://api.github.com/repos/$1/releases/latest" | # Get latest release from GitHub api
    grep '"tag_name":' |                                            # Get tag line
    sed -E 's/.*"([^"]+)".*/\1/'                                    # Pluck JSON value
}

####
VERSION_GEOIP=`get_latest_release "SagerNet/sing-geoip"`
echo VERSION_GEOIP=$VERSION_GEOIP
[ -n "$VERSION_GEOIP" ] || { echo "ERROR: could not resolve latest release of SagerNet/sing-geoip (GitHub API rate limit?)" >&2; exit 1; }
echo -n $VERSION_GEOIP > geoip.version.txt
curl -fLSsO https://github.com/SagerNet/sing-geoip/releases/download/$VERSION_GEOIP/geoip.db
xz -9 geoip.db

####
VERSION_GEOSITE=`get_latest_release "SagerNet/sing-geosite"`
echo VERSION_GEOSITE=$VERSION_GEOSITE
[ -n "$VERSION_GEOSITE" ] || { echo "ERROR: could not resolve latest release of SagerNet/sing-geosite (GitHub API rate limit?)" >&2; exit 1; }
echo -n $VERSION_GEOSITE > geosite.version.txt
curl -fLSsO https://github.com/SagerNet/sing-geosite/releases/download/$VERSION_GEOSITE/geosite.db
xz -9 geosite.db
