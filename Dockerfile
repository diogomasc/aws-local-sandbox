# Container Utilitário: Ubuntu + AWS CLI v2 + awslocal
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. Instalar dependências
RUN apt-get update && apt-get install -y \
    curl unzip python3 bash \
    && rm -rf /var/lib/apt/lists/*

# 2. Instalar AWS CLI v2 oficial
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip ./aws

# 3. Instalar uv e awslocal
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:$PATH"
RUN uv tool install awscli-local --quiet

# 4. Configurar Variáveis de Ambiente e Credenciais Dummy
ENV AWS_ACCESS_KEY_ID=test
ENV AWS_SECRET_ACCESS_KEY=test
ENV AWS_DEFAULT_REGION=us-east-1
ENV AWS_PAGER=""

# 5. Transforma o container no próprio comando awslocal
ENTRYPOINT ["awslocal"]
