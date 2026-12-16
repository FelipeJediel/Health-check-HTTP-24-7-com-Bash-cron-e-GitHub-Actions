# 🔎 Monitor-Site-Bash

**Monitoramento automático de site com alerta no Telegram, feito só com ferramentas nativas do Linux.**

## Sobre o projeto

O **Monitor-Site-Bash** é um sistema de monitoramento de disponibilidade de sites construído inteiramente com recursos nativos do Linux. Ele usa o **cron**, o agendador de tarefas do sistema, para executar um script em **Bash** a cada 5 minutos, de forma automática e sem nenhuma intervenção manual.

A cada execução, o script acessa o site com o **curl** e analisa o código de resposta HTTP. Com base nesse código, ele identifica se o site está funcionando normalmente ou se apresentou algum problema, como falta de resposta, página não encontrada ou erro no servidor. Cada verificação é registrada em um arquivo de log com data e hora, o que gera um histórico completo da disponibilidade do site.

Quando o site sai do ar, o sistema envia um alerta imediato no **Telegram**, informando o código do erro, o significado dele, a data e a hora da queda. Quando o site volta a funcionar, um novo aviso confirma a normalização. Para não enviar mensagens repetidas, o script guarda o último estado do site e só dispara um alerta quando a situação muda.

O token do bot fica em um arquivo de configuração separado, fora do código e fora do repositório. Isso segue boas práticas de segurança no tratamento de credenciais.

## Objetivo

Garantir que um site de agendamento fique sempre disponível para os clientes. Se o site sair do ar, o responsável fica sabendo na hora, sem depender de alguém reclamar.

O projeto foi criado para monitorar um site real de agendamento de um salão de beleza. Ele aplica na prática conceitos essenciais de **DevOps**: automação de tarefas, agendamento com cron, monitoramento de serviços, registro de logs, alertas e gestão segura de credenciais.

## Resumo

- ✅ **Site no ar:** registra no log e fica em silêncio.
- 🚨 **Site caiu:** envia um alerta no Telegram com o código do erro, a data e a hora.
- 🔁 **Site voltou:** envia outro aviso confirmando que normalizou.

Tudo isso sem nenhum serviço pago: apenas Bash, cron, curl e a API gratuita de bots do Telegram.

## Como funciona

1. O **cron** executa o script a cada 5 minutos.
2. O script usa o **curl** para acessar o site e pegar o código HTTP.
3. O resultado é registrado em `monitor.log`.
4. Se o estado mudar (caiu ou voltou), o script envia uma mensagem pela **API do Telegram**.

O último estado fica salvo em um arquivo. Assim o alerta só é enviado quando algo muda, e não a cada execução.

## Exemplo de alerta

**Imagem da mensagem no Telegram:**

<p align="center"><img src="img/alerta-telegram.png" alt="Alerta no Telegram" width="350"></p>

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
git clone https://github.com/FelipeJediel/Monitor-Site-Bash.git ~/monitor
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
