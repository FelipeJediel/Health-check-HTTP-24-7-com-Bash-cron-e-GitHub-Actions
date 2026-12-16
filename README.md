# 🔎 Monitor-Site-Bash

![Monitor do site](https://github.com/FelipeJediel/Monitor-Site-Bash/actions/workflows/monitor.yml/badge.svg)

**Monitoramento automático de site com alertas no Telegram, feito com Bash, cron e GitHub Actions.**

---

## 📌 Sobre o projeto

O **Monitor-Site-Bash** é um sistema de monitoramento de disponibilidade de sites. Ele verifica a cada 5 minutos se um site está no ar e envia um alerta no Telegram quando o site cai e quando volta a funcionar.

O projeto roda na nuvem pelo **GitHub Actions**, 24 horas por dia, sem depender de nenhum computador ligado. Ele também pode rodar localmente em qualquer Linux usando o **cron**, o agendador de tarefas nativo do sistema.

A cada execução, o script acessa o site com o **curl** e analisa o código de resposta HTTP. Com base nesse código, ele identifica se o site está funcionando ou se apresentou algum problema, como falta de resposta, página não encontrada ou erro no servidor.

Para não enviar mensagens repetidas, o script guarda o último estado do site e só dispara um alerta quando a situação muda.

## 🎯 Objetivo

Garantir que um site de agendamento fique sempre disponível para os clientes. Se o site sair do ar, o responsável fica sabendo na hora, sem depender de alguém reclamar.

O projeto foi criado para monitorar um site real de agendamento de um salão de beleza. Ele aplica na prática conceitos essenciais de **DevOps**: automação, agendamento de tarefas, monitoramento, alertas, CI/CD e gestão segura de credenciais.

## ⚙️ Como funciona

```
GitHub Actions (a cada 5 minutos)
        │
        ▼
   monitor.sh ──► curl acessa o site
        │
        ▼
  Código HTTP recebido
        │
        ├── 200 ──► ✅ Site no ar: registra e fica em silêncio
        │
        └── erro ──► 🚨 Site fora do ar: envia alerta no Telegram
                         (só quando o estado muda)
```

| Situação | O que acontece |
|----------|----------------|
| ✅ Site no ar | Registra no log e não envia mensagem |
| 🚨 Site caiu | Envia alerta com o código do erro, a data e a hora |
| 🔁 Site voltou | Envia aviso confirmando que normalizou |

## 📲 Exemplo de alerta

**Imagem da mensagem no Telegram:**

<p align="center"><img src="img/alerta-telegram.png" alt="Alerta no Telegram" width="350"></p>

Formato da mensagem:

```
🚨 O site caiu!
Código: 000 - Site não respondeu
Data: 15/12/2026
Hora: 22:55:03
```

Códigos identificados pelo script:

| Código | Significado |
|--------|-------------|
| 200 | Site funcionando |
| 000 | Site não respondeu |
| 404 | Página não encontrada |
| 5xx | Erro no servidor |

## 🛠️ Tecnologias

- **Bash**: lógica do monitoramento
- **curl**: requisições HTTP
- **GitHub Actions**: execução agendada na nuvem
- **cron**: execução agendada local (alternativa)
- **API de bots do Telegram**: envio dos alertas
- **Linux** (Ubuntu no WSL)

## 📁 Estrutura do projeto

```
Monitor-Site-Bash/
├── .github/
│   └── workflows/
│       └── monitor.yml   # Agendamento na nuvem (GitHub Actions)
├── img/
│   └── alerta-telegram.png
├── .env.example          # Modelo de configuração
├── .gitignore            # Arquivos que não vão para o GitHub
├── monitor.sh            # Script principal
└── README.md
```

## 🚀 Como usar

### Passo 1: criar o bot no Telegram

1. No Telegram, procure por **@BotFather** (tem o selo azul de verificado).
2. Envie `/newbot`.
3. Escolha um nome para o bot, por exemplo `Monitor do Meu Site`.
4. Escolha um nome de usuário que termine em `bot`, por exemplo `meusite_monitor_bot`.
5. O BotFather vai enviar um **token**. Guarde esse token e não compartilhe com ninguém.
6. Abra a conversa com o seu bot e envie qualquer mensagem, como "oi".

Para descobrir o seu **chat ID**, rode no terminal, trocando `SEU_TOKEN` pelo token do bot:

```bash
curl -s "https://api.telegram.org/botSEU_TOKEN/getUpdates" | grep -o '"chat":{"id":[0-9-]*'
```

O número que aparecer depois de `"id":` é o seu chat ID.

### Passo 2: escolher onde rodar

#### ☁️ Opção A: na nuvem com GitHub Actions (recomendado)

Funciona 24 horas por dia, sem precisar de computador ligado.

1. Faça um **fork** deste repositório.
2. No arquivo `monitor.sh`, troque o valor de `URL` pelo endereço do seu site.
3. No seu repositório, vá em **Settings → Secrets and variables → Actions → New repository secret** e crie dois secrets:
   - `TELEGRAM_TOKEN`: o token do bot
   - `TELEGRAM_CHAT_ID`: o seu chat ID
4. Na aba **Actions**, ative os workflows.
5. Para testar na hora, abra **Monitor do site** e clique em **Run workflow**.

> O GitHub pode atrasar alguns minutos para iniciar execuções agendadas. Se o repositório ficar 60 dias sem alterações, o agendamento é pausado e pode ser reativado na aba **Actions**.

#### 💻 Opção B: no seu computador com cron

1. Clone o repositório:
   ```bash
   git clone https://github.com/FelipeJediel/Monitor-Site-Bash.git ~/monitor
   cd ~/monitor
   ```
2. Crie o arquivo de configuração a partir do modelo e preencha o token e o chat ID:
   ```bash
   cp .env.example .env
   nano .env
   ```
3. Dê permissão de execução e teste:
   ```bash
   chmod +x monitor.sh
   ./monitor.sh
   cat monitor.log
   ```
4. Agende no cron com `crontab -e`, adicionando esta linha:
   ```
   */5 * * * * $HOME/monitor/monitor.sh
   ```

> **No WSL:** o cron pode não iniciar sozinho. Ligue com `sudo service cron start`.

## 🔒 Segurança

O token do bot **nunca fica no código**:

- **Na nuvem**, ele fica nos **Secrets** do GitHub, criptografado e invisível até para quem tem acesso ao repositório.
- **No computador**, ele fica no arquivo `.env`, que está no `.gitignore` e nunca é enviado para o GitHub.

## 📚 Aprendizados

- Automação de tarefas com **Bash**
- Agendamento com **cron**, tanto local quanto no GitHub Actions
- Monitoramento de disponibilidade por **códigos HTTP**
- Integração com **API externa** (Telegram)
- Controle de estado para evitar alertas repetidos
- Gestão segura de credenciais com `.env` e **Secrets**
- Versionamento com **Git** e **GitHub**

## 🔮 Próximos passos

- Monitorar mais de um site ao mesmo tempo
- Medir e registrar o tempo de resposta
- Gerar um relatório semanal de disponibilidade

---

Desenvolvido por **Felipe Jediel**.
