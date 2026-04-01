#!/bin/bash
# use-env.sh — swap all appsettings.Development.json files to a target environment
#
# Usage:
#   ./scripts/use-env.sh dev        # UAT dev databases (default)
#   ./scripts/use-env.sh local-qa   # Local Docker databases
#
# The canonical source files live in project/environments/.
# This script copies the right one to every appsettings.Development.json
# in the OMS repo that the API and tests read from.
#
# No user secrets, no hidden state — just files on disk you can inspect.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FACTORY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OMS_ROOT="${OMS_ROOT:-$(cd "$FACTORY_ROOT/../OforceMacroServices" && pwd)}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ENV="${1:-dev}"

case "$ENV" in
  dev)
    SOURCE="$FACTORY_ROOT/project/environments/appsettings.Development.json"
    LABEL="UAT dev"
    ;;
  local-qa)
    SOURCE="$FACTORY_ROOT/project/environments/appsettings.LocalQa.json"
    LABEL="local QA (localhost Docker)"
    ;;
  *)
    echo -e "${RED}Unknown environment: $ENV${NC}"
    echo "Usage: $0 [dev|local-qa]"
    exit 1
    ;;
esac

if [ ! -f "$SOURCE" ]; then
  echo -e "${RED}Source file not found: $SOURCE${NC}"
  exit 1
fi

if [ ! -d "$OMS_ROOT" ]; then
  echo -e "${RED}OMS repo not found at: $OMS_ROOT${NC}"
  echo "Set OMS_ROOT env var to override: OMS_ROOT=/path/to/OforceMacroServices $0 $ENV"
  exit 1
fi

echo -e "${YELLOW}Switching to environment: ${GREEN}${LABEL}${NC}"
echo "Source: $SOURCE"
echo "OMS root: $OMS_ROOT"
echo ""

# Destinations — every appsettings.Development.json that reads connection strings
DESTINATIONS=(
  "$OMS_ROOT/Servers/API/appsettings.Development.json"
  "$OMS_ROOT/Tests/APITest/appsettings.Development.json"
)

for DEST in "${DESTINATIONS[@]}"; do
  if [ -f "$DEST" ]; then
    cp "$SOURCE" "$DEST"
    echo -e "  ${GREEN}✓${NC} $DEST"
  else
    echo -e "  ${YELLOW}⚠${NC}  Skipped (not found): $DEST"
  fi
done

echo ""
echo -e "${GREEN}Done — environment is now: ${LABEL}${NC}"
echo ""
echo "To verify:"
echo "  cat $OMS_ROOT/Servers/API/appsettings.Development.json | grep -A2 ConnectionStrings"
