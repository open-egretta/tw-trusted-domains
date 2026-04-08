#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DATA_DIR="$REPO_ROOT/data"
OUTPUT="$REPO_ROOT/allow.txt"

CATEGORIES="gov edu telecom ecommerce convenience_store"

{
  echo "# =========================================="
  echo "# Taiwan Trusted Domains (台灣可信賴網域清單)"
  echo "# =========================================="

  for cat in $CATEGORIES; do
    file="$DATA_DIR/${cat}.json"
    [ -f "$file" ] || continue

    label=$(python3 -c "import json,sys; print(json.load(sys.stdin)['label'])" < "$file")
    cat_upper=$(echo "$cat" | tr '[:lower:]' '[:upper:]')

    echo ""
    echo "# --- $label ($cat_upper) ---"

    python3 -c "
import json, sys
data = json.load(sys.stdin)
cat_wc = data.get('wildcard', False)
for d in data['domains']:
    wc = d.get('wildcard', cat_wc)
    prefix = '*.' if wc else ''
    print(f'{prefix}{d[\"domain\"]}')
" < "$file"
  done
} > "$OUTPUT"

echo "Generated: $OUTPUT"
