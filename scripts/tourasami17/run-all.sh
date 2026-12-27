#!/usr/bin/env bash
# TouraSami sequence owner Sami Slman Toura
set -e
for s in scripts/tourasami17/*.sh; do echo "== $s"; bash "$s"; done
echo TOURASAMI_SEQUENCE_OK
