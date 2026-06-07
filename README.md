# ☁️ AWS Local Sandbox: Infraestrutura Cloud Offline via Docker

> Ambiente de desenvolvimento AWS 100% local, gratuito, auto-suficiente e totalmente isolado.
> Simule serviços cloud avançados sem gastar um cêntimo e sem poluir o seu sistema operativo anfitrião (host).

---

## 💡 O que é o LocalStack?

O **LocalStack** é um emulador de cloud que corre localmente na sua máquina. Ele cria uma réplica dos principais serviços da Amazon Web Services (AWS) offline, permitindo que desenvolva e teste a sua infraestrutura e aplicações de forma rápida e segura, sem interagir com a conta cloud real.

### 🛠️ Serviços Disponíveis nesta Sandbox:

| Serviço | Uso no Mundo Real / Machine Learning |
| :--- | :--- |
| **S3** | Object storage local (Armazenamento de Datasets, Checkpoints e Modelos) |
| **SQS** | Filas de mensagens (Desacoplamento de tarefas pesadas e ingestão de dados) |
| **SNS** | Notificações / pub-sub (Alertas de fim de treino de modelos) |
| **DynamoDB** | NoSQL gerido (Registo de metadados, hiperparâmetros e logs rápidos) |
| **Lambda** | Funções serverless (Scripts de inferência leves ou gatilhos de dados) |
| **IAM** | Controlo de acesso (Criação de roles falsas para testes de segurança) |
| **CloudFormation** | Templates de Infraestrutura como Código (IaC) |
| **API Gateway** | REST/HTTP APIs (Exposição dos seus modelos localmente) |
| **Secrets Manager** | Gestão de segredos e credenciais (Chaves de APIs externas) |
| **SSM Parameter Store** | Configuração distribuída |
---

## 🏗️ Arquitetura do Ambiente

Esta infraestrutura utiliza um padrão de "Container como Executável Efêmero". É composta por dois pilares:

1. **`localstack` (O Servidor Emulador):** Roda a imagem oficial do LocalStack (fixada na versão `4.4.0` para garantir acesso gratuito e ilimitado), expondo todos os serviços falsos da AWS unificados na porta `4566`.
2. **`awslocal` (O Terminal Mágico):** Um container utilitário criado sob medida. Em vez de ficar a correr em background, o Docker invoca-o *on-demand*. Ele mapeia o diretório exato onde se encontra no seu computador (`pwd`), executa o comando na AWS falsa, devolve o resultado e destrói-se a si mesmo em milissegundos.
---

## 📂 Estrutura de Ficheiros

```text
workspace/
└── aws-cli-localstack/
    ├── docker-compose.yml    # Orquestra o emulador LocalStack
    ├── Dockerfile            # Receita da imagem do CLI (Ubuntu + AWS CLI + uv)
    └── README.md             # Documentação
```

---

## 🚀 Instalação e Setup Rápido (Apenas na 1ª vez)

Aceda à pasta do projeto e inicie a infraestrutura seguindo estes 3 passos simples:

**1. Suba o Emulador LocalStack (em background):**

```bash
docker compose up -d
```

**2. Construa a Imagem da Ferramenta CLI:**
*(Isso cria a ferramenta `awslocal` dentro do seu Docker)*

```bash
docker build -t awslocal .
```

**3. Ative o "Alias Mágico" Global:**
Abra o ficheiro de configuração do seu terminal (ex: `~/.zshrc` ou `~/.bashrc`) no seu computador e adicione esta linha no final:

```bash
alias awsl='docker run --rm -it --network container:aws-localstack -v "$(pwd):/workspace" -w /workspace awslocal'
```

Recarregue o terminal com `source ~/.zshrc`. A partir de agora, o comando `awsl` funciona globalmente na sua máquina!

---

## 📚 Cheat Sheet: Casos de Uso Testados

Aqui estão exemplos práticos do dia a dia, correndo diretamente a partir do seu terminal:

### 🪣 Amazon S3 (Armazenamento)

Faça o upload de ficheiros de qualquer pasta do seu computador para a cloud emulada:

```bash
# Criar um bucket (Make Bucket)
awsl s3 mb s3://meu-bucket-ml

# Criar um dataset local falso e enviar para a AWS (O mapeamento dinâmico atua aqui!)
echo "id,nome\n1,diogo" > teste.csv
awsl s3 cp teste.csv s3://meu-bucket-ml/

# Confirmar se o ficheiro está na nuvem
awsl s3 ls s3://meu-bucket-ml/
```

### 📨 Amazon SQS (Mensageria)

Crie filas para processamento assíncrono:

```bash
# Criar uma fila
awsl sqs create-queue --queue-name fila-grafos

# Listar todas as filas ativas
awsl sqs list-queues

# Enviar uma mensagem para a fila
awsl sqs send-message \
    --queue-url [http://sqs.us-east-1.localhost.localstack.cloud:4566/000000000000/fila-grafos](http://sqs.us-east-1.localhost.localstack.cloud:4566/000000000000/fila-grafos) \
    --message-body "Iniciando processamento do Grafo 01"
```

### 🗄️ Amazon DynamoDB (Bases de Dados NoSQL)

Registe e guarde informações sem instalar motores pesados de base de dados:

```bash
# Criar uma tabela
awsl dynamodb create-table \
    --table-name MetadadosModelos \
    --attribute-definitions AttributeName=ModeloId,AttributeType=S \
    --key-schema AttributeName=ModeloId,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

# Listar tabelas criadas
awsl dynamodb list-tables
```

---

## ⚠️ Manutenção e Dicas

* **Persistência de Dados:** O `docker-compose.yml` está configurado com um volume (`localstack_data`). Isso significa que os seus buckets S3, tabelas e filas sobreviverão mesmo se parar o emulador com `docker compose down`.
* **Reset Total (Limpeza):** Se quiser apagar toda a sua "AWS falsa" e recomeçar do zero (apagando os volumes), execute na pasta do projeto:

```bash
docker compose down -v
```
