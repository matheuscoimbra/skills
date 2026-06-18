# WebClient Basics - Fundamentos e Configuração

## O que é WebClient?

WebClient é o **cliente HTTP não-bloqueante e reativo** do Spring WebFlux. Ele substitui o RestTemplate (deprecated) e é construído sobre o Project Reactor e Netty.

### Características Principais

✅ **Non-blocking I/O** - Não bloqueia threads aguardando resposta  
✅ **Reactive Streams** - Baseado em Mono/Flux do Project Reactor  
✅ **Functional API** - Interface fluente e declarativa  
✅ **Backpressure** - Controle de fluxo built-in  
✅ **Connection Pooling** - Gerenciamento eficiente de conexões  
✅ **Thread-safe** - Imutável e seguro para uso concorrente  

## Instalação e Dependências

### Maven
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
    <version>3.5.0</version>
</dependency>
```

### Gradle
```gradle
implementation 'org.springframework.boot:spring-boot-starter-webflux:3.5.0'
```

**Nota**: `spring-boot-starter-webflux` inclui:
- spring-webflux
- reactor-core
- reactor-netty
- jackson-databind

## Criando WebClient Instances

### 1. Forma Mais Simples
```java
WebClient client = WebClient.create();
```
⚠️ **Não recomendado** - Sem configuração, sem base URL

### 2. Com Base URL
```java
WebClient client = WebClient.create("https://api.example.com");
```
✅ **Bom para início rápido**

### 3. Usando Builder (Recomendado)
```java
WebClient client = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultHeader(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
    .defaultHeader(HttpHeaders.ACCEPT, MediaType.APPLICATION_JSON_VALUE)
    .build();
```
✅ **Melhor prática** - Totalmente configurável

### 4. Spring Boot Auto-configuration (Melhor)
```java
@Configuration
public class WebClientConfig {
    
    @Bean
    public WebClient apiWebClient(WebClient.Builder builder) {
        return builder
            .baseUrl("https://api.example.com")
            .defaultHeader(HttpHeaders.USER_AGENT, "MyApp/1.0")
            .build();
    }
}

@Service
public class MyService {
    private final WebClient webClient;
    
    // Spring injeta o builder auto-configurado
    public MyService(WebClient.Builder builder) {
        this.webClient = builder
            .baseUrl("https://another-api.com")
            .build();
    }
}
```
✅ **Melhor prática Spring Boot** - Aproveita auto-configuration

## Configuração com Properties (Spring Boot 3.5+)

### application.yaml
```yaml
spring:
  webclient:
    # Timeout de conexão
    connect-timeout: 5s
    
    # Timeout de leitura
    read-timeout: 30s
    
    # Timeout de escrita
    write-timeout: 30s
    
    # Tamanho máximo do buffer de memória
    max-in-memory-size: 10MB
    
    # Seguir redirecionamentos (novo em 3.5)
    follow-redirects: true
```

### application.properties
```properties
spring.webclient.connect-timeout=5s
spring.webclient.read-timeout=30s
spring.webclient.write-timeout=30s
spring.webclient.max-in-memory-size=10MB
spring.webclient.follow-redirects=true
```

## Configuração Detalhada do Builder

### Headers Padrão
```java
WebClient client = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultHeader(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
    .defaultHeader(HttpHeaders.ACCEPT, MediaType.APPLICATION_JSON_VALUE)
    .defaultHeader(HttpHeaders.USER_AGENT, "MyApp/1.0")
    .defaultHeader("X-Custom-Header", "custom-value")
    .build();
```

### Cookies Padrão
```java
WebClient client = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultCookie("session", "abc123")
    .defaultCookie("preference", "dark-mode")
    .build();
```

### URI Variables Padrão
```java
WebClient client = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultUriVariables(Map.of(
        "version", "v1",
        "region", "us-east-1"
    ))
    .build();
```

### Configuração de Timeout (Forma Programática)
```java
import io.netty.channel.ChannelOption;
import io.netty.handler.timeout.ReadTimeoutHandler;
import io.netty.handler.timeout.WriteTimeoutHandler;
import reactor.netty.http.client.HttpClient;

@Bean
public WebClient webClientWithTimeout(WebClient.Builder builder) {
    HttpClient httpClient = HttpClient.create()
        // Timeout de conexão
        .option(ChannelOption.CONNECT_TIMEOUT_MILLIS, 5000)
        // Timeout de resposta
        .responseTimeout(Duration.ofSeconds(30))
        // Timeout de leitura e escrita
        .doOnConnected(conn -> conn
            .addHandlerLast(new ReadTimeoutHandler(30, TimeUnit.SECONDS))
            .addHandlerLast(new WriteTimeoutHandler(30, TimeUnit.SECONDS))
        );
    
    return builder
        .clientConnector(new ReactorClientHttpConnector(httpClient))
        .build();
}
```

**⚠️ Importante**: Diferença entre timeouts:
- **Connect Timeout**: Tempo para estabelecer conexão TCP
- **Response Timeout**: Tempo total desde envio até resposta completa
- **Read Timeout**: Tempo máximo entre leituras de dados
- **Write Timeout**: Tempo máximo entre escritas de dados

### Buffer de Memória
```java
WebClient client = WebClient.builder()
    .baseUrl("https://api.example.com")
    .codecs(configurer -> configurer
        .defaultCodecs()
        .maxInMemorySize(10 * 1024 * 1024) // 10MB
    )
    .build();
```

## ClientHttpConnectorBuilder (Spring Boot 3.5+)

Nova interface para customizações avançadas:

```java
@Bean
public WebClient advancedWebClient(ClientHttpConnectorBuilder connectorBuilder) {
    ClientHttpConnector connector = connectorBuilder
        .connectTimeout(Duration.ofSeconds(5))
        .readTimeout(Duration.ofSeconds(30))
        .build();
    
    return WebClient.builder()
        .clientConnector(connector)
        .build();
}
```

## Configuração de Connection Pool

```java
import reactor.netty.resources.ConnectionProvider;

@Bean
public WebClient webClientWithPool() {
    ConnectionProvider provider = ConnectionProvider.builder("custom-pool")
        .maxConnections(500)                    // Máximo de conexões
        .maxIdleTime(Duration.ofSeconds(20))    // Tempo idle antes de fechar
        .maxLifeTime(Duration.ofSeconds(60))    // Tempo máximo de vida
        .pendingAcquireTimeout(Duration.ofSeconds(45)) // Timeout para adquirir conexão
        .pendingAcquireMaxCount(1000)           // Máximo de requisições em fila
        .evictInBackground(Duration.ofSeconds(120))    // Limpeza periódica
        .build();
    
    HttpClient httpClient = HttpClient.create(provider);
    
    return WebClient.builder()
        .clientConnector(new ReactorClientHttpConnector(httpClient))
        .build();
}
```

### Parâmetros Importantes do Pool

| Parâmetro | Descrição | Default | Recomendação |
|-----------|-----------|---------|--------------|
| maxConnections | Total de conexões no pool | 500 | Ajustar baseado em carga |
| maxIdleTime | Tempo até conexão idle ser fechada | 20s | 20-60s |
| maxLifeTime | Tempo máximo de vida de uma conexão | Indefinido | 60-300s |
| pendingAcquireTimeout | Timeout para conseguir conexão do pool | 45s | 30-60s |
| pendingAcquireMaxCount | Máximo de requests aguardando conexão | -1 (ilimitado) | Definir limite |

## Follow Redirects (Spring Boot 3.5+)

```java
HttpClient httpClient = HttpClient.create()
    .followRedirect(true); // Habilitado por padrão no 3.5

WebClient client = WebClient.builder()
    .clientConnector(new ReactorClientHttpConnector(httpClient))
    .build();
```

**Mudança no 3.5**: Follow redirects agora está **habilitado por padrão**.

## WebClient Customizer

Para customização global de todos os WebClients:

```java
@Bean
public WebClientCustomizer globalCustomizer() {
    return webClientBuilder -> webClientBuilder
        .defaultHeader(HttpHeaders.USER_AGENT, "MyApp/1.0")
        .filter(ExchangeFilterFunction.ofRequestProcessor(request -> {
            // Log all requests
            logger.info("Request: {} {}", request.method(), request.url());
            return Mono.just(request);
        }));
}
```

## Exchange Filters

Filters interceptam requests/responses para cross-cutting concerns:

### Logging Filter
```java
WebClient client = WebClient.builder()
    .filter(ExchangeFilterFunction.ofRequestProcessor(request -> {
        logger.info(">>> Request: {} {}", request.method(), request.url());
        return Mono.just(request);
    }))
    .filter(ExchangeFilterFunction.ofResponseProcessor(response -> {
        logger.info("<<< Response: {}", response.statusCode());
        return Mono.just(response);
    }))
    .build();
```

### Authentication Filter
```java
WebClient client = WebClient.builder()
    .filter((request, next) -> {
        ClientRequest filtered = ClientRequest.from(request)
            .header(HttpHeaders.AUTHORIZATION, "Bearer " + getToken())
            .build();
        return next.exchange(filtered);
    })
    .build();
```

## Configuração de Codecs

### JSON Customization
```java
WebClient client = WebClient.builder()
    .codecs(configurer -> {
        ObjectMapper mapper = new ObjectMapper()
            .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false)
            .setSerializationInclusion(JsonInclude.Include.NON_NULL)
            .registerModule(new JavaTimeModule());
        
        configurer.defaultCodecs().jackson2JsonEncoder(
            new Jackson2JsonEncoder(mapper, MediaType.APPLICATION_JSON)
        );
        configurer.defaultCodecs().jackson2JsonDecoder(
            new Jackson2JsonDecoder(mapper, MediaType.APPLICATION_JSON)
        );
    })
    .build();
```

## Múltiplos WebClients

É comum ter múltiplos WebClients para diferentes APIs:

```java
@Configuration
public class WebClientConfig {
    
    @Bean
    @Qualifier("paymentApi")
    public WebClient paymentWebClient(WebClient.Builder builder) {
        return builder
            .baseUrl("https://payment-api.example.com")
            .defaultHeader("X-API-Key", paymentApiKey)
            .build();
    }
    
    @Bean
    @Qualifier("userApi")
    public WebClient userWebClient(WebClient.Builder builder) {
        return builder
            .baseUrl("https://user-api.example.com")
            .defaultHeader("X-API-Key", userApiKey)
            .build();
    }
}

@Service
public class PaymentService {
    private final WebClient webClient;
    
    public PaymentService(@Qualifier("paymentApi") WebClient webClient) {
        this.webClient = webClient;
    }
}
```

## Clone de Builder

Para criar variações de um WebClient:

```java
WebClient.Builder baseBuilder = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultHeader(HttpHeaders.USER_AGENT, "MyApp/1.0");

// Clone para criar variação
WebClient.Builder clonedBuilder = baseBuilder.clone();

WebClient publicApi = baseBuilder.build();
WebClient adminApi = clonedBuilder
    .defaultHeader("X-Admin-Token", adminToken)
    .build();
```

## Importante: Thread-Safety e Imutabilidade

✅ **WebClient é imutável e thread-safe**
```java
// Pode ser compartilhado entre threads
private final WebClient webClient;
```

✅ **Reutilize instâncias para compartilhar connection pool**
```java
// BOM: Uma instância, múltiplas requisições
@Service
public class MyService {
    private final WebClient webClient;
    
    public MyService(WebClient webClient) {
        this.webClient = webClient;
    }
    
    public Mono<User> getUser(String id) {
        return webClient.get()...
    }
}
```

❌ **NÃO crie nova instância para cada request**
```java
// RUIM: Cria novo pool para cada request
public Mono<User> getUser(String id) {
    WebClient client = WebClient.create(); // ❌ NÃO FAÇA ISSO
    return client.get()...
}
```

## Debugging

### Habilitar Logging Detalhado
```yaml
logging:
  level:
    org.springframework.web.reactive.function.client: DEBUG
    reactor.netty.http.client: DEBUG
```

### Wiretap (Log completo de HTTP)
```java
HttpClient httpClient = HttpClient.create()
    .wiretap(true); // Loga headers, body, etc.

WebClient client = WebClient.builder()
    .clientConnector(new ReactorClientHttpConnector(httpClient))
    .build();
```

⚠️ **Wiretap em produção**: Use com cuidado, pode logar dados sensíveis!

## Resumo de Melhores Práticas

✅ **DO**:
- Injete `WebClient.Builder` do Spring Boot
- Reutilize WebClient instances
- Configure timeouts sempre
- Use filters para cross-cutting concerns
- Defina connection pool adequado
- Use properties do Spring Boot 3.5+

❌ **DON'T**:
- Criar WebClient por request
- Esquecer timeouts
- Usar `.block()` em código reativo
- Logar dados sensíveis com wiretap
- Ignorar configuração do connection pool

## Próximos Passos

- Ver [webclient-requests.md](webclient-requests.md) para fazer requisições
- Ver [error-handling.md](error-handling.md) para tratar erros
- Ver [performance-optimization.md](performance-optimization.md) para otimizar
