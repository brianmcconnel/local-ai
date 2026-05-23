#!/bin/bash
set -e

CONFIG_DIR="$HOME/.config/opencode"
CONFIG_FILE="$CONFIG_DIR/opencode.json"
mkdir -p "$CONFIG_DIR"

echo "=== Ollama + OpenCode Config Updater ==="

# If no models provided → use all installed models
if [ $# -eq 0 ]; then
  echo "No models specified → fetching all installed models..."
  MODELS=$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}' | grep -v '^NAME' || echo "")
  
  if [ -z "$MODELS" ]; then
    echo "⚠️  No models found. Pulling recommended ones..."
    ollama pull gemma4:latest
    ollama pull llama3.1:8b
    MODELS="gemma4:latest llama3.1:8b"
  fi
else
  echo "=== Pulling requested models ==="
  for model in "$@"; do
    echo "→ Pulling $model ..."
    ollama pull "$model"
  done
  MODELS="$@"
fi

echo "=== Updating OpenCode configuration ==="

# Build models JSON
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

# Create config (Default = gemma4:latest)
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
      "models": $MODELS_JSON
    }
  },
  "model": "ollama/gemma4:latest",
  "temperature": 0.7,
  "maxTokens": 8192
}
EOC

echo "✅ Done! Config updated at $CONFIG_FILE"
echo "   Default model  : gemma4:latest"
echo "   Models included: $(echo $MODELS | wc -w)"
echo
echo "Run: opencode   (or restart if already running)"


