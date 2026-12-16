# 🔎 MonitorSiteBash

Script em Bash que verifica a cada 5 minutos se um site está no ar e envia um alerta no Telegram quando ele cai e quando volta.

Criado para monitorar um site real de agendamento de um salão de beleza.

![Alerta no Telegram](img/alerta-telegram.png)

## Como funciona

1. O **cron** executa o script a cada 5 minutos.
2. O script usa o **curl** para acessar o site e pegar o código HTTP.
3. O resultado é registrado em `monitor.log`.
4. Se o estado mudar (caiu ou voltou), o script envia uma mensagem pela **API do Telegram**.

O último estado fica salvo em um arquivo. Assim o alerta só é enviado quando algo muda, e não a cada execução.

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

### 1. Clonar o projeto

```bash
git clone https://github.com/GITHUB_USUARIO/MonitorSiteBash.git ~/monitor
cd ~/monitor
```

### 2. Criar o bot no Telegram

1. No Telegram, procure por **@BotFather** (tem o selo azul de verificado).
2. Envie `/newbot`.
3. Escolha um nome para o bot, por exemplo `Monitor do Meu Site`.
4. Escolha um nome de usuário que termine em `bot`, por exemplo `meusite_monitor_bot`.
5. O BotFather vai enviar um **token**. Guarde esse token e não compartilhe com ninguém.
6. Abra a conversa com o seu bot e envie qualquer mensagem, como "oi".

### 3. Configurar o token e o chat ID

Copie o modelo de configuração:

```bash
cp .env.example .env
nano .env
```

Coloque o seu token em `TOKEN`, salve (Ctrl+O, Enter) e saia (Ctrl+X).

Para descobrir o seu chat ID, rode:

```bash
source .env && curl -s "https://api.telegram.org/bot$TOKEN/getUpdates" | grep -o '"chat":{"id":[0-9-]*'
```

O número que aparecer depois de `"id":` é o seu chat ID. Coloque ele em `CHAT_ID` dentro do `.env`.

> Se não aparecer nada, envie outra mensagem para o bot e rode o comando de novo.

### 4. Ajustar o site monitorado

No arquivo `monitor.sh`, troque o valor de `URL` pelo endereço do seu site.

### 5. Testar

```bash
chmod +x monitor.sh
./monitor.sh
cat monitor.log
```

### 6. Agendar no cron

Abra o agendador:

```bash
crontab -e
```

Adicione esta linha no final:

```
*/5 * * * * $HOME/monitor/monitor.sh
```

> **No WSL:** o cron pode não iniciar sozinho. Ligue com `sudo service cron start`.

## Segurança

O token do bot fica no arquivo `.env`, fora do código. Esse arquivo está no `.gitignore` e nunca vai para o GitHub.

## Próximos passos

- Monitorar mais de um site
- Medir o tempo de resposta
- Rodar em um servidor na nuvem para funcionar 24h
