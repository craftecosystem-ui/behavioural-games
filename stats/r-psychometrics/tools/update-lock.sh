#!/usr/bin/env sh
# Regenerates stats/r-psychometrics/renv.lock inside the pinned base image (same digest as the Dockerfile).
# Usage: stats/r-psychometrics/tools/update-lock.sh   (optionally SHRIII_PPM_SNAPSHOT=YYYY-MM-DD, and
# SHRIII_PPM_CODENAME, the base image's Ubuntu codename, whose binaries Posit Package Manager serves)
# The package library is cached in the docker volume `shriii-rlib-lock` between runs.
set -eu
here="$(cd "$(dirname "$0")/.." && pwd)"
base="${SHRIII_R_BASE:-rocker/r-ver:4.6.2@sha256:b344cf44c8cfb787d9e091cb88a9694fbc771e7600edaa7b545030babfc05bf3}"
MSYS_NO_PATHCONV=1 docker run --rm \
  -e SHRIII_PPM_SNAPSHOT="${SHRIII_PPM_SNAPSHOT:-2026-12-11}" \
  -e SHRIII_PPM_CODENAME="${SHRIII_PPM_CODENAME:-resolute}" \
  -v shriii-rlib-lock:/tmp/shriii-lib \
  -v "$here:/proj" -w /proj "$base" sh -c '
    apt-get update -qq &&
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends $(cat /proj/tools/system-deps.txt) >/dev/null &&
    Rscript /proj/tools/update-lock.R'
