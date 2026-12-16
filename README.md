# 🔎 Monitor de Site com Shell Script + Cron + Telegram

Script em Bash que verifica a cada 5 minutos se um site está no ar e envia um alerta no Telegram quando ele cai e quando volta.

Criado para monitorar um site real de agendamento de um salão de beleza.

## Como funciona

1. O **cron** executa o script a cada 5 minutos.
2. O script usa o **curl** para acessar o site e pegar o código HTTP.
3. O resultado é registrado em `monitor.log`.
4. Se o estado mudar (caiu ou voltou), o script envia uma mensagem pela **API do Telegram**.

O script guarda o último estado em um arquivo para avisar só quando algo muda, sem enviar mensagem a cada execução.

## Exemplo de alerta

```
🚨 O site caiu!
Código: 000 - Site não respondeu
Data: 15/12/2026
Hora: 22:55:03
```

| Código | Significado |
|--------|-------------|
| 200 | Site funcionando |
| 000 | Site não respondeu |
| 404 | Página não encontrada |
| 5xx | Erro no servidor |

## Tecnologias

- Bash
- cron
- curl
- API de bots do Telegram
- Linux (Ubuntu no WSL)

## Como usar

1. Clone o repositório:
   ```bash
   git clone https://github.com/SEU_USUARIO/monitor-site-bash.git ~/monitor
   cd ~/monitor
   ```
2. Crie um bot no Telegram com o @BotFather.
3. Copie o modelo de configuração e preencha com seus dados:
   ```bash
   cp .env.example .env
   nano .env
   ```
4. Dê permissão de execução e teste:
   ```bash
   chmod +x monitor.sh
   ./monitor.sh
   cat monitor.log
   ```
5. Agende no cron (`crontab -e`):
   ```
   */5 * * * * /home/SEU_USUARIO/monitor/monitor.sh
   ```

## Segurança

O token do bot fica em um arquivo `.env`, fora do código e ignorado pelo Git (`.gitignore`).

## Próximos passos

- Monitorar mais de um site
- Medir o tempo de resposta
- Rodar em um servidor na nuvem para funcionar 24h
