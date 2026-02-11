#!/bin/bash
# Sync Obsidian vault → Quartz content
# Only copies files with "publish: true" in frontmatter

VAULT_PATH="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/My Notes"
CONTENT_PATH="$(dirname "$0")/content"

# Clean content directory (keep .gitkeep)
find "$CONTENT_PATH" -type f -not -name '.gitkeep' -delete
find "$CONTENT_PATH" -type d -empty -not -path "$CONTENT_PATH" -delete

echo "Scanning vault for publishable notes..."

count=0
while IFS= read -r -d '' file; do
  # Check if file has publish: true in frontmatter
  if head -20 "$file" | grep -q "^publish: true"; then
    # Get relative path from vault
    rel_path="${file#$VAULT_PATH/}"
    dest="$CONTENT_PATH/$rel_path"

    # Create directory structure
    mkdir -p "$(dirname "$dest")"

    # Copy file
    cp "$file" "$dest"
    echo "  + $rel_path"
    count=$((count + 1))
  fi
done < <(find "$VAULT_PATH" -name "*.md" -not -path "*/.obsidian/*" -not -path "*/Excalidraw/*" -print0)

echo ""
echo "Synced $count files to content/"
