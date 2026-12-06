#!/bin/bash

NFPM_VERSION=2.49.0
NFPM_ARCH=${NFPM_ARCH:-amd64}
if [ -z ${CONKY_VERSION} ]
then
  LATEST_TAG=$(git describe --tags $(git rev-list --tags --max-count=1))
  NUM_COMMITS_FROM_TAG=$(git rev-list ${LATEST_TAG}.. --count)
  VERSION=$(echo "${LATEST_TAG}" | awk -F. -v OFS=. '{$NF++;print}')-dev.${NUM_COMMITS_FROM_TAG}
else
  VERSION=${CONKY_VERSION}
fi

mkdir ../build
echo -n ${VERSION} > ../version
cd ../build
BASE_DIR="../run/usr"

cat >nfpm.yaml <<EOF
name: "conky"
arch: "${NFPM_ARCH}"
platform: "linux"
version: ${VERSION}
release: 1
section: "net"
priority: "optional"
maintainer: "DrBenson <Benson.Dr@gmail.com>"
description: |
  A system monitor for X originally based on the torsmo code. but more kickass.
  It just keeps on given'er. Yeah.
vendor: "conky"
homepage: "https://github.com/DrBenson/conky"
license: "AGPL-3.0"
provides:
  - conky
contents:
  - src: "${BASE_DIR}/etc/conky/*"
    dst: "/etc/conky"

  - src: "${BASE_DIR}/bin/conky"
    dst: "/usr/bin/conky"

  - src: "${BASE_DIR}/lib64/*"
    dst: "/usr/lib64"

  - src: "${BASE_DIR}/share/*"
    dst: "/usr/share"

rpm:
  compression: xz

deb:
  compression: xz

EOF

if [[ ! -f nfpm ]];then
  curl --retry 5 --retry-delay 2 --connect-timeout 10 -L -O \
    https://github.com/goreleaser/nfpm/releases/download/v${NFPM_VERSION}/nfpm_${NFPM_VERSION}_Linux_x86_64.tar.gz
  tar xvf nfpm_${NFPM_VERSION}_Linux_x86_64.tar.gz nfpm
  chmod 755 nfpm
fi
mkdir rpm
./nfpm -f nfpm.yaml pkg -p rpm -t rpm
mkdir deb
./nfpm -f nfpm.yaml pkg -p deb -t deb
