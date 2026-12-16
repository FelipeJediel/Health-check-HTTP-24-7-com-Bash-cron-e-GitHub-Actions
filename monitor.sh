#!/bin/bash
# Confere se o site está no ar e avisa no Telegram quando cair ou voltar

source "$HOME/monitor/.env"

URL="https://agenda-salao-lar-beleza.web.app/"
LOG="$HOME/monitor/monitor.log"
ESTADO="$HOME/monitor/.ultimo_estado"

STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")
DIA=$(date '+%d/%m/%Y')
HORA=$(date '+%H:%M:%S')
ANTERIOR=$(cat "$ESTADO" 2>/dev/null)

case "$STATUS" in
  200) DESCRICAO="Site funcionando" ;;
  000) DESCRICAO="Site não respondeu" ;;
  404) DESCRICAO="Página não encontrada" ;;
  5??) DESCRICAO="Erro no servidor" ;;
  *)   DESCRICAO="Erro desconhecido" ;;
esac

avisar() {
  curl -s -X POST "https://api.telegram.org/bot$TOKEN/sendMessage" \
    -d chat_id="$CHAT_ID" --data-urlencode text="$1" > /dev/null
}

if [ "$STATUS" = "200" ]; then
  echo "$DIA $HORA - OK (código $STATUS)" >> "$LOG"
  if [ "$ANTERIOR" = "FORA" ]; then
    avisar "✅ O site voltou ao ar!
Data: $DIA
Hora: $HORA"
  fi
  echo "OK" > "$ESTADO"
else
  echo "$DIA $HORA - FORA DO AR (código $STATUS - $DESCRICAO)" >> "$LOG"
  if [ "$ANTERIOR" != "FORA" ]; then
    avisar "🚨 O site caiu!
Código: $STATUS - $DESCRICAO
Data: $DIA
Hora: $HORA"
  fi
  echo "FORA" > "$ESTADO"
fi
