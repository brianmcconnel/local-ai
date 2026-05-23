#!/bin/bash
echo "══════════════════════════════════════════════"
echo "📋 Ollama Models Helper"
echo "══════════════════════════════════════════════"
echo

echo "✅ Currently installed models:"
ollama list | tail -n +2 || echo "   (none yet)"

echo
echo "🔍 Popular coding / reasoning models you can pull right now:"

cat << MODELS
• mistral-small:7b          (excellent balance, fast on 4060)
• llama3.3:8b               (strong all-rounder)
• gemma2:9b                 (great reasoning)
• gemma2:27b                (bigger but still usable quantized)
• phi4:14b                  (Microsoft - very good at coding)
• devstral:24b              (Mistral coding specialist - try Q4)
• codestral:22b             (strong code-focused)
• qwen2.5-coder:7b          (if you allow Chinese-origin)
MODELS

echo
echo "💡 Quick commands:"
echo "   pull-and-config-opencode mistral-small:7b llama3.3:8b"
echo "   ollama pull gemma2:9b"
echo
echo "🌐 Full library: https://ollama.com/library"
echo "   Search: https://ollama.com/search"
echo "══════════════════════════════════════════════"
EOF

chmod +x /usr/local/bin/ollama-models
echo "✅ Script installed! Run: ollama-models"
