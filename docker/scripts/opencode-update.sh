#!/bin/bash
set -e

CONFIG_DIR="$HOME/.config/opencode"
CONFIG_FILE="$CONFIG_DIR/opencode.json"

echo "=== Updating OpenCode models from Ollama API ==="

# 1. Get current models from Ollama API
echo "Fetching current models from Ollama..."
MODELS=$(curl -s http://ollama:11434/api/tags | jq -r '.models[].name' 2>/dev/null || echo "")

if [ -z "$MODELS" ]; then
  echo "No models found. Pulling gemma4:latest..."
  exit 1337
fi

echo "✅ Found models:"
echo "$MODELS" | tr ' ' '\n' | sed 's/^/   • /'

# 2. Read existing config (if exists)
if [ -f "$CONFIG_FILE" ]; then
  echo "📖 Reading existing configuration..."
  # Keep everything except the models section
  cp "$CONFIG_FILE" "$CONFIG_FILE.bak"
else
  echo "No existing config found. Creating new one..."
  cat > "$CONFIG_FILE" << EOC
{
  "\$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": {
        "baseURL": "http://ollama:11434/v1"
      },
      "models": {}
    }
  },
  "model": "ollama/gemma4:latest",
  "temperature": 0.7,
  "maxTokens": 8192
}
EOC
fi

# 3. Build new models JSON
MODELS_JSON="{"
first=true
for model in $MODELS; do
  if [ "$first" = true ]; then
    first=false
  else
    MODELS_JSON+=","
  fi
  MODELS_JSON+="
    \"$model\": {
      \"name\": \"$model\",
      \"tools\": true
    }"
done
MODELS_JSON+="
  }"

# 4. Update only the models section using jq (best tool for this)
if command -v jq >/dev/null 2>&1; then
  jq --argjson newmodels "$MODELS_JSON" '
    .provider.ollama.models = $newmodels
  ' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
else
  # Fallback if jq not installed
  echo "⚠️  jq not found. Using basic replacement (less robust)."
  sed -i '/"models":/,/}/c\    "models": '"$MODELS_JSON"'' "$CONFIG_FILE"
fi

echo
echo "✅ Successfully updated models in OpenCode config!"
echo "📁 $CONFIG_FILE"
echo "🔹 Default model remains: $(jq -r '.model' "$CONFIG_FILE" 2>/dev/null || echo "gemma4:latest")"
