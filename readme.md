<div align="center">

<img src="images/mascote.png" alt="Mascote do Baguncinha" width="220">

# BAGUNCINHA

### Site para fazer seu evento ficar mais divertido

![Status](https://img.shields.io/badge/status-em%20desenvolvimento-FF8A00?style=for-the-badge)
![Banco](https://img.shields.io/badge/banco-PostgreSQL-FF2E88?style=for-the-badge&logo=postgresql&logoColor=white)
![Instituição](https://img.shields.io/badge/Senac-São%20Leopoldo-2A1233?style=for-the-badge)

**Crie o evento, convide pelo link e saiba quem vai, tudo em um só lugar.**

[Sobre](#-sobre-o-projeto) •
[Funcionalidades](#-funcionalidades) •
[Telas](#-protótipos-de-telas) •
[Banco de dados](#-banco-de-dados) •
[Estrutura](#-estrutura-do-repositório) •
[Equipe](#-equipe)

</div>

---

## 🎉 Sobre o projeto

O **BAGUNCINHA** é um sistema para organizar eventos e festas. Ele permite que pessoas físicas e empresas planejem e gerenciem seus eventos **sem precisar desenvolver ou contratar um site próprio** para isso.

A ideia nasceu de uma dificuldade comum: organizar reuniões e eventos com muita gente por aplicativos de conversa, como o WhatsApp. Nesses grupos, informações importantes se perdem no meio das mensagens, ninguém sabe ao certo quem vai e quem não vai, e o organizador acaba perguntando a mesma coisa várias vezes.

O BAGUNCINHA centraliza tudo em um único ambiente, com uma interface simples de entender e de usar, para eventos de qualquer tamanho: da reunião entre amigos e família até a festa de fim de ano de uma empresa.

### Para quem é

| 👩‍💼 Evento de grande porte | 🍖 Evento de pequeno porte |
|---|---|
| Uma empresa com mais de 100 funcionários quer organizar a festa de fim de ano. Pelo WhatsApp, fica impossível controlar quem confirmou. | Uma pessoa quer organizar o próximo churrasco com os amigos, mas a maioria não responde e ninguém sabe quem leva o quê. |
| **No Baguncinha:** convite com link único, limite de participantes e relatório de quem confirmou presença. | **No Baguncinha:** resposta em um clique (Sim, Não ou Talvez) e lista do que cada um vai levar. |

---

## ✨ Funcionalidades

- 👤 Criação de conta, com login por e-mail ou Google
- 📅 Criação de evento com nome, descrição, data, horário, local e imagem
- 👥 Limite máximo de participantes
- 🔗 Convite com **link único** para cada convidado
- ✅ Resposta do convidado: **Sim**, **Não** ou **Talvez** (pode mudar depois)
- 📋 Relatório das pessoas que confirmaram presença
- 🧺 Lista de itens que cada participante vai levar
- 🎟️ Valor de ingresso para eventos pagos, com pagamento via **PIX**
- 📍 Recomendação de eventos pela localização do usuário
- 📱 Interface responsiva para computador, celular e tablet
- ❓ Seção de perguntas frequentes (FAQ)

> As funcionalidades acima são as previstas para o projeto. Veja a tabela de andamento abaixo para saber o que já está pronto.

### Andamento

| Etapa | Situação |
|---|---|
| Identidade visual e mascote | ✅ Pronto |
| Protótipos de telas | ✅ Pronto |
| Modelagem do banco de dados (conceitual, lógico e físico) | ✅ Pronto |
| Scripts SQL (tabelas, dados de teste e consultas) | ✅ Pronto |
| Artigo | 🚧 Em andamento |
| Implementação do sistema (front-end e back-end) | ⏳ A fazer |

---

## 🎨 Protótipos de telas

<div align="center">

| Login | Cadastro |
|:---:|:---:|
| <img src="images/login.png" alt="Protótipo da tela de login" width="420"> | <img src="images/register.png" alt="Protótipo da tela de cadastro" width="420"> |

</div>

Também já temos protótipos da **home**, da **criação de evento**, da **tela do convite** (onde o convidado escolhe comparecer ou não) e do **relatório de presença**.

---

## 🗄️ Banco de dados

O banco foi modelado para **PostgreSQL** e tem 3 tabelas:

| Tabela | Para que serve |
|---|---|
| `users` | Quem tem conta no sistema (organiza e/ou é convidado) |
| `events` | Os eventos criados pelos usuários |
| `invites` | O convite de um usuário para um evento, com o link único e a resposta |

Cada usuário pode organizar vários eventos (**1:N**), e a tabela `invites` liga usuários a eventos (**N:N**).

### Diagrama entidade-relacionamento

```mermaid
erDiagram
    USERS  ||--o{ EVENTS  : "organiza"
    USERS  ||--o{ INVITES : "recebe"
    EVENTS ||--o{ INVITES : "possui"

    USERS {
        serial id PK
        varchar name
        varchar document "CPF ou CNPJ, único"
        varchar email "único"
        date birth_date
        varchar password
        timestamp created_at
    }
    EVENTS {
        serial id PK
        int organizer_id FK
        varchar name
        date event_date
        time event_time
        varchar address
        varchar city
        varchar state
        varchar description
        varchar image
        int people_limit
        timestamp created_at
    }
    INVITES {
        serial id PK
        int event_id FK
        int guest_id FK
        varchar token "link único, único"
        varchar response "YES, NO ou MAYBE"
        timestamp sent_at
        timestamp responded_at
        boolean is_active
    }
```

### Regras de negócio no banco

<details>
<summary>Ver as regras garantidas pela estrutura do banco</summary>

| Regra | Como é garantida |
|---|---|
| Um e-mail só pode ter uma conta | `UNIQUE` em `users.email` |
| Todo evento tem nome, data, horário e local | `NOT NULL` nessas colunas |
| Cada convite tem um link único | `UNIQUE` em `invites.token` |
| O convidado só responde Sim, Não ou Talvez | `CHECK` em `invites.response` |
| Uma pessoa recebe um convite só por evento | `UNIQUE (event_id, guest_id)` |
| O limite de pessoas precisa ser maior que zero | `CHECK` em `events.people_limit` |
| Excluir o evento invalida os convites dele | `ON DELETE CASCADE` |
| O organizador pode remover um convidado | Coluna `is_active` em `invites` |

Regras como a data do evento não poder estar no passado e o prazo para alterar data e horário são validadas na aplicação, com consultas SQL de apoio no arquivo `04_queries.sql`.

</details>

---


## 👥 Equipe

Estudantes do curso **Técnico em Desenvolvimento de Sistemas**, no **Senac São Leopoldo (RS)**.

| Nome |
|---|
| Gabriel Hoffmann Führ |
| Tomas Enrique Rojas Zurita |
| Lohan Nunes Rodrigues |

---

<div align="center">

Feito com muita bagunça boa.

</div>