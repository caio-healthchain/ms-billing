# MS Billing - Lazarus Billing Microservice

Microsserviço responsável pelo gerenciamento completo de faturamento médico do sistema Lazarus, incluindo contas médicas, itens de cobrança, pagamentos, ajustes e regras de cobertura de convênios.

## 🏗️ Arquitetura

### Padrões Implementados
- **CQRS (Command Query Responsibility Segregation)**
  - PostgreSQL para operações de escrita (commands)
  - MongoDB/Cosmos DB para operações de leitura (queries)
- **Event Sourcing** com Kafka/Azure Service Bus
- **Domain-Driven Design (DDD)**
- **Clean Architecture**

### Tecnologias
- **Node.js** + **TypeScript**
- **Express.js** para API REST
- **Prisma** para PostgreSQL (write operations)
- **Mongoose** para MongoDB/Cosmos DB (read operations)
- **Redis** para cache
- **Kafka/Azure Service Bus** para mensageria
- **Joi** para validação
- **Swagger** para documentação
- **Winston** para logging

## 📊 Entidades Principais

### 1. Billing Account (Conta Médica)
- Conta principal de faturamento por paciente
- Vinculada a convênio e plano de saúde
- Controle de status e valores totais
- Auditoria completa de alterações

### 2. Billing Item (Item de Cobrança)
- Itens individuais da conta (procedimentos, materiais, medicamentos)
- Aplicação automática de regras de cobertura
- Cálculo de valores cobertos e não cobertos
- Categorização por tipo de item

### 3. Payment (Pagamento)
- Registro de pagamentos recebidos
- Múltiplos métodos de pagamento
- Controle de status e processamento
- Conciliação automática com contas

### 4. Adjustment (Ajuste)
- Sistema de ajustes com aprovação
- Descontos, acréscimos, baixas e correções
- Workflow de aprovação por hierarquia
- Justificativas obrigatórias

### 5. Coverage Rule (Regra de Cobertura)
- Regras de cobertura por convênio e plano
- Condições complexas de aplicação
- Percentuais de cobertura variáveis
- Vigência e validade das regras

## 🚀 Funcionalidades

### Gestão de Contas Médicas
- ✅ CRUD completo de contas médicas
- ✅ Geração automática de números de conta
- ✅ Controle de status com transições válidas
- ✅ Cálculo automático de saldos
- ✅ Busca por paciente, convênio, período
- ✅ Estatísticas e relatórios

### Gestão de Itens de Cobrança
- ✅ Adição de itens com aplicação automática de cobertura
- ✅ Cálculo automático de valores cobertos/não cobertos
- ✅ Categorização por tipo (procedimento, material, etc.)
- ✅ Vinculação com procedimentos e materiais
- ✅ Auditoria de alterações

### Gestão de Pagamentos
- ✅ Registro de pagamentos por múltiplos métodos
- ✅ Processamento automático de pagamentos
- ✅ Atualização automática de saldos
- ✅ Controle de status de pagamento
- ✅ Conciliação com contas médicas

### Sistema de Ajustes
- ✅ Criação de ajustes com justificativa
- ✅ Workflow de aprovação hierárquico
- ✅ Aplicação automática após aprovação
- ✅ Diferentes tipos de ajuste
- ✅ Auditoria completa do processo

### Regras de Cobertura
- ✅ Definição de regras por convênio/plano
- ✅ Condições complexas de aplicação
- ✅ Aplicação automática em itens de cobrança
- ✅ Controle de vigência
- ✅ Hierarquia de regras (mais específica primeiro)

## 📋 API Endpoints

### Billing Accounts (25+ endpoints)
```
POST   /api/v1/billing/accounts                    # Criar conta
GET    /api/v1/billing/accounts                    # Listar contas
GET    /api/v1/billing/accounts/:id                # Buscar por ID
PUT    /api/v1/billing/accounts/:id                # Atualizar conta
DELETE /api/v1/billing/accounts/:id                # Deletar conta
GET    /api/v1/billing/accounts/patient/:id        # Por paciente
GET    /api/v1/billing/accounts/insurance/:id      # Por convênio
GET    /api/v1/billing/accounts/statistics         # Estatísticas
```

### Billing Items
```
POST   /api/v1/billing/items                       # Criar item
GET    /api/v1/billing/items                       # Listar itens
PUT    /api/v1/billing/items/:id                   # Atualizar item
GET    /api/v1/billing/items/account/:id           # Por conta
```

### Payments
```
POST   /api/v1/billing/payments                    # Criar pagamento
GET    /api/v1/billing/payments                    # Listar pagamentos
PUT    /api/v1/billing/payments/:id                # Atualizar pagamento
PATCH  /api/v1/billing/payments/:id/process        # Processar pagamento
GET    /api/v1/billing/payments/account/:id        # Por conta
```

### Adjustments
```
POST   /api/v1/billing/adjustments                 # Criar ajuste
GET    /api/v1/billing/adjustments                 # Listar ajustes
PATCH  /api/v1/billing/adjustments/:id/approve     # Aprovar ajuste
PATCH  /api/v1/billing/adjustments/:id/reject      # Rejeitar ajuste
GET    /api/v1/billing/adjustments/account/:id     # Por conta
```

### Coverage Rules
```
POST   /api/v1/billing/coverage-rules              # Criar regra
GET    /api/v1/billing/coverage-rules              # Listar regras
GET    /api/v1/billing/coverage-rules/:id          # Buscar por ID
PUT    /api/v1/billing/coverage-rules/:id          # Atualizar regra
```

## 🔐 Segurança e Autorização

### Roles e Permissões
- **admin**: Acesso total a todas as funcionalidades
- **director**: Aprovação de ajustes, criação de regras
- **analyst**: Gestão de contas, itens e pagamentos
- **auditor**: Visualização e auditoria (somente leitura)
- **doctor**: Visualização de contas de seus pacientes

### Validações
- **JWT Authentication** obrigatório
- **Validação Joi** robusta em todos os endpoints
- **Rate limiting** por IP
- **Sanitização** de dados de entrada
- **Logs de auditoria** completos

## ☁️ Configuração Azure

### Serviços Utilizados
- **Azure Database for PostgreSQL** (write operations)
- **Azure Cosmos DB** (MongoDB API - read operations)
- **Azure Cache for Redis** (cache)
- **Azure Service Bus** (mensageria)
- **Azure Application Insights** (monitoramento)
- **Azure Container Instances/AKS** (deployment)

### Variáveis de Ambiente
```bash
# Serviço
NODE_ENV=production
PORT=3003
SERVICE_NAME=ms-billing

# JWT
JWT_SECRET=your-jwt-secret
JWT_EXPIRES_IN=24h

# PostgreSQL (Azure Database)
POSTGRES_HOST=lazarus-postgres.postgres.database.azure.com
POSTGRES_PORT=5432
POSTGRES_DB=lazarus_billing
POSTGRES_USER=lazarus_admin
POSTGRES_PASSWORD=your-password
DATABASE_URL=postgresql://user:pass@host:5432/db

# MongoDB/Cosmos DB
MONGODB_URI=mongodb://lazarus-cosmos:key@lazarus-cosmos.mongo.cosmos.azure.com:10255/lazarus_billing?ssl=true&replicaSet=globaldb&retrywrites=false&maxIdleTimeMS=120000&appName=@lazarus-cosmos@

# Redis (Azure Cache)
REDIS_HOST=lazarus-redis.redis.cache.windows.net
REDIS_PORT=6380
REDIS_PASSWORD=your-redis-password
REDIS_TLS=true

# Azure Service Bus
AZURE_SERVICE_BUS_CONNECTION_STRING=Endpoint=sb://lazarus-servicebus.servicebus.windows.net/;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=your-key

# Application Insights
APPINSIGHTS_INSTRUMENTATIONKEY=your-instrumentation-key

# Features
USE_COSMOS_DB=true
USE_MONGODB_ATLAS=false
USE_SERVICE_BUS=true
USE_KAFKA=false

# Azure
AZURE_LOCATION=East US
AZURE_RESOURCE_GROUP=lazarus-rg
```

## 🚀 Como Executar

### Desenvolvimento Local
```bash
# Instalar dependências
npm install

# Configurar variáveis de ambiente
cp .env.example .env
# Editar .env com suas configurações

# Executar migrations do Prisma
npx prisma migrate dev

# Executar em modo desenvolvimento
npm run dev

# Executar testes
npm test

# Build para produção
npm run build

# Executar em produção
npm start
```

### Docker
```bash
# Build da imagem
docker build -t lazarus-billing .

# Executar container
docker run -p 3003:3003 --env-file .env lazarus-billing
```

### Azure Deployment
```bash
# Deploy via Azure CLI
az webapp up --name lazarus-billing --resource-group lazarus-rg --location "East US"

# Ou via Docker
az acr build --registry lazarusregistry --image billing:latest .
az container create --resource-group lazarus-rg --name billing --image lazarusregistry.azurecr.io/billing:latest
```

## 📊 Monitoramento

### Health Checks
- `GET /health` - Status geral do serviço
- `GET /health/detailed` - Status detalhado de dependências

### Métricas
- Tempo de resposta das APIs
- Taxa de erro por endpoint
- Uso de memória e CPU
- Conexões de banco de dados
- Throughput de mensagens

### Logs
- Todas as operações são logadas
- Logs estruturados em JSON
- Integração com Azure Application Insights
- Níveis: ERROR, WARN, INFO, DEBUG

## 🔄 Integração com Outros Microsserviços

### MS Patients
- Validação de existência de pacientes
- Busca de informações de convênio

### MS Procedures
- Vinculação de itens de cobrança com procedimentos
- Aplicação de regras específicas por procedimento

### MS Audit
- Envio de eventos de auditoria
- Logs de todas as alterações

### MS Rules Engine
- Aplicação de regras de negócio complexas
- Validações automáticas

## 📈 Roadmap

### Próximas Funcionalidades
- [ ] Relatórios avançados (aging, DRE, etc.)
- [ ] Integração com gateways de pagamento
- [ ] Conciliação bancária automática
- [ ] Faturamento TISS
- [ ] Integração com ANS
- [ ] Dashboard em tempo real
- [ ] Alertas automáticos
- [ ] Exportação para sistemas contábeis

### Melhorias Técnicas
- [ ] Cache distribuído avançado
- [ ] Otimização de queries
- [ ] Testes automatizados completos
- [ ] CI/CD pipeline
- [ ] Monitoring avançado
- [ ] Backup automático
- [ ] Disaster recovery

## 📞 Suporte

Para dúvidas ou problemas:
- **Email**: dev@lazarus.com
- **Documentação**: http://localhost:3003/api-docs
- **Health Check**: http://localhost:3003/health

---

**Versão**: 1.0.0  
**Última Atualização**: Setembro 2025  
**Desenvolvido por**: Lazarus Team

