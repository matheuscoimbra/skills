# Best Practices - Padrões e Práticas Recomendadas

## Configuração e Inicialização

### ✅ Injete WebClient.Builder Auto-configurado
```java
@Service
public class UserService {
    private final WebClient webClient;
    
    // Spring Boot injeta builder pré-configurado
    public UserService(WebClient.Builder builder) {
        this.webClient = builder
            .baseUrl("https://api.example.com")
            .build();
    }
}
```

### ✅ Reutilize Instâncias de WebClient
```java
// BOM: Uma instância, compartilha connection pool
@Configuration
public class WebClientConfig {
    @Bean
    public WebClient userApiClient(WebClient.Builder builder) {
        return builder.baseUrl("https://user-api.com").build();
    }
}

// RUIM: Nova instância por request
public Mono<User> getUser(String id) {
    WebClient client = WebClient.create();  // ❌ Não faça isso!
    return client.get()...
}
```

### ✅ Configure Timeouts Sempre
```java
@Bean
public WebClient webClient(WebClient.Builder builder) {
    HttpClient httpClient = HttpClient.create()
        .option(ChannelOption.CONNECT_TIMEOUT_MILLIS, 5000)
        .responseTimeout(Duration.ofSeconds(30));
    
    return builder
        .clientConnector(new ReactorClientHttpConnector(httpClient))
        .build();
}
```

### ✅ Use Properties do Spring Boot 3.5+
```yaml
spring:
  webclient:
    connect-timeout: 5s
    read-timeout: 30s
    follow-redirects: true
    max-in-memory-size: 10MB
```

## Requisições HTTP

### ✅ Use UriBuilder para URIs Complexas
```java
// BOM
Mono<List<Product>> products = webClient.get()
    .uri(uriBuilder -> uriBuilder
        .path("/products")
        .queryParam("category", category)
        .queryParam("page", page)
        .build())
    .retrieve()
    .bodyToFlux(Product.class)
    .collectList();

// RUIM
Mono<List<Product>> products = webClient.get()
    .uri("/products?category=" + category + "&page=" + page)  // ❌
    .retrieve()...
```

### ✅ Retorne Mono/Flux de Serviços
```java
// BOM
@Service
public class UserService {
    public Mono<User> getUser(String id) {
        return webClient.get()
            .uri("/users/{id}", id)
            .retrieve()
            .bodyToMono(User.class);
    }
}

// RUIM
@Service
public class UserService {
    public User getUser(String id) {
        return webClient.get()
            .uri("/users/{id}", id)
            .retrieve()
            .bodyToMono(User.class)
            .block();  // ❌ Bloqueante!
    }
}
```

### ✅ Use retrieve() por Padrão
```java
// BOM: retrieve() para casos comuns
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class);

// Use exchange() apenas quando precisar de controle total
Mono<User> user = webClient.get()
    .uri("/users/123")
    .exchangeToMono(response -> {
        // Lembre-se: DEVE consumir ou liberar body!
        if (response.statusCode().is2xxSuccessful()) {
            return response.bodyToMono(User.class);
        }
        return response.releaseBody()
            .then(Mono.error(new CustomException()));
    });
```

## Tratamento de Erros

### ✅ Configure onStatus() para Erros Esperados
```java
Mono<User> user = webClient.get()
    .uri("/users/{id}", userId)
    .retrieve()
    .onStatus(HttpStatus::is4xxClientError, response -> 
        response.bodyToMono(ErrorResponse.class)
            .flatMap(error -> Mono.error(new ClientException(error)))
    )
    .onStatus(HttpStatus::is5xxServerError, response ->
        Mono.error(new ServerException("Server error"))
    )
    .bodyToMono(User.class);
```

### ✅ Implemente Retry para Erros Transitórios
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.backoff(3, Duration.ofSeconds(1))
        .filter(ex -> {
            // Retry apenas para erros transitórios
            if (ex instanceof WebClientResponseException) {
                HttpStatus status = ((WebClientResponseException) ex).getStatusCode();
                return status == HttpStatus.SERVICE_UNAVAILABLE ||
                       status == HttpStatus.TOO_MANY_REQUESTS;
            }
            return ex instanceof TimeoutException;
        })
    );
```

### ✅ Use Fallbacks Quando Apropriado
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .onErrorResume(WebClientException.class, ex -> {
        logger.warn("Primary service failed, using fallback", ex);
        return getCachedUser(userId)
            .switchIfEmpty(Mono.just(User.GUEST_USER));
    });
```

### ✅ Não Retry Erros 4xx
```java
// BOM: Apenas retry erros transitórios (5xx, timeout)
.retryWhen(Retry.fixedDelay(3, Duration.ofSeconds(2))
    .filter(ex -> {
        if (ex instanceof WebClientResponseException) {
            return ((WebClientResponseException) ex).getStatusCode().is5xxServerError();
        }
        return false;
    })
)

// RUIM: Retry tudo (inclui 4xx que são permanentes)
.retry(3)  // ❌
```

## Operadores Reativos

### ✅ Use flatMap para Operações Assíncronas
```java
// BOM
Flux<Order> orders = Flux.fromIterable(userIds)
    .flatMap(userId -> webClient.get()
        .uri("/users/{id}/orders", userId)
        .retrieve()
        .bodyToFlux(Order.class)
    );

// RUIM
Flux<Order> orders = Flux.fromIterable(userIds)
    .map(userId -> webClient.get()  // ❌ map retorna Mono, não Order!
        .uri("/users/{id}/orders", userId)
        .retrieve()
        .bodyToMono(Order.class)
    );
```

### ✅ Limite Concorrência
```java
// BOM: Controla número de requests simultâneos
Flux<User> users = Flux.fromIterable(userIds)
    .flatMap(
        id -> getUserById(id),
        8  // Máximo 8 requisições concorrentes
    );

// RUIM: Todas executam em paralelo (pode sobrecarregar)
Flux<User> users = Flux.fromIterable(userIds)
    .flatMap(id -> getUserById(id));  // ❌ Sem limite!
```

### ✅ Use Operadores Apropriados
```java
// map: transformação síncrona
Flux<String> names = users.map(User::getName);

// flatMap: transformação assíncrona
Flux<Order> orders = users.flatMap(user -> getOrders(user.getId()));

// filter: filtrar elementos
Flux<User> activeUsers = users.filter(User::isActive);

// zipWith: combinar dois streams
Flux<UserProfile> profiles = users.zipWith(profiles, 
    (user, profile) -> new UserProfile(user, profile)
);
```

### ✅ Prefira switchIfEmpty a hasElement().flatMap()
```java
// BOM
Mono<User> user = getUserFromCache(userId)
    .switchIfEmpty(getUserFromApi(userId));

// RUIM
Mono<User> user = getUserFromCache(userId)
    .hasElement()
    .flatMap(exists -> exists ? 
        getUserFromCache(userId) :  // ❌ Busca duas vezes!
        getUserFromApi(userId)
    );
```

## Threading e Schedulers

### ✅ Use subscribeOn para Operações Blocking
```java
// BOM: Isola código blocking
Mono<User> user = Mono.fromCallable(() -> jdbcTemplate.queryForObject(...))
    .subscribeOn(Schedulers.boundedElastic());

// RUIM: Blocking no event loop
Mono<User> user = Mono.fromCallable(() -> jdbcTemplate.queryForObject(...));  // ❌
```

### ✅ Use Schedulers Apropriados
```java
// I/O bound (network, database, file)
.subscribeOn(Schedulers.boundedElastic())

// CPU intensive
.publishOn(Schedulers.parallel())

// Evite criar schedulers customizados sem necessidade
```

## Performance

### ✅ Configure Connection Pool
```java
ConnectionProvider provider = ConnectionProvider.builder("custom")
    .maxConnections(500)
    .maxIdleTime(Duration.ofSeconds(20))
    .maxLifeTime(Duration.ofSeconds(60))
    .pendingAcquireTimeout(Duration.ofSeconds(45))
    .build();

HttpClient httpClient = HttpClient.create(provider);
```

### ✅ Use Backpressure
```java
// BOM: Controla fluxo de dados
Flux<User> users = getAllUsers()
    .limitRate(100);  // Requisita 100 por vez

// Para fast consumer, não precisa
Flux<User> users = getAllUsers()
    .map(User::getName);  // Transformação rápida
```

### ✅ Prefira Streaming para Grandes Volumes
```java
// BOM: Processa stream
Flux<User> users = webClient.get()
    .uri("/users")
    .retrieve()
    .bodyToFlux(User.class)
    .flatMap(this::processUser);

// RUIM: Carrega tudo na memória
Mono<List<User>> users = webClient.get()
    .uri("/users")
    .retrieve()
    .bodyToFlux(User.class)
    .collectList();  // ❌ Pode explodir memória!
```

## Logging e Debugging

### ✅ Use doOnNext/doOnError para Side Effects
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .doOnNext(u -> logger.info("Fetched user: {}", u.getName()))
    .doOnError(ex -> logger.error("Failed to fetch user", ex));
```

### ✅ Use log() para Debug
```java
// Debug completo do stream
Flux<User> users = getAllUsers()
    .log()  // Loga subscription, next, complete, error
    .map(User::getName);
```

### ✅ Configure Logging Apropriado
```yaml
logging:
  level:
    org.springframework.web.reactive.function.client: DEBUG  # WebClient
    reactor.netty.http.client: DEBUG  # Netty HTTP
```

## Testabilidade

### ✅ Torne WebClient Injetável
```java
@Service
public class UserService {
    private final WebClient webClient;
    
    // Facilita mock em testes
    public UserService(WebClient webClient) {
        this.webClient = webClient;
    }
}
```

### ✅ Use WebTestClient para Testes
```java
@Test
void testGetUser() {
    webTestClient.get()
        .uri("/api/users/123")
        .exchange()
        .expectStatus().isOk()
        .expectBody(User.class)
        .value(user -> {
            assertThat(user.getName()).isEqualTo("John");
        });
}
```

### ✅ Use StepVerifier para Testar Reativos
```java
@Test
void testUserService() {
    Mono<User> user = userService.getUser("123");
    
    StepVerifier.create(user)
        .expectNextMatches(u -> u.getName().equals("John"))
        .verifyComplete();
}
```

## Segurança

### ✅ Não Logue Dados Sensíveis
```java
// BOM
.doOnNext(user -> logger.info("Processing user ID: {}", user.getId()))

// RUIM
.doOnNext(user -> logger.info("User: {}", user))  // ❌ Pode ter senha/token!
```

### ✅ Use Filters para Autenticação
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

### ✅ Configure SSL/TLS Apropriadamente
```java
SslContext sslContext = SslContextBuilder
    .forClient()
    .trustManager(InsecureTrustManagerFactory.INSTANCE)  // ⚠️ Apenas dev!
    .build();

HttpClient httpClient = HttpClient.create()
    .secure(sslContextSpec -> sslContextSpec.sslContext(sslContext));
```

## Memory Management

### ✅ Libere Resources com exchangeToMono
```java
// BOM: Sempre consome ou libera body
Mono<User> user = webClient.get()
    .uri("/users/123")
    .exchangeToMono(response -> {
        if (response.statusCode().is2xxSuccessful()) {
            return response.bodyToMono(User.class);
        }
        // IMPORTANTE: Libera body se não consumir
        return response.releaseBody()
            .then(Mono.error(new Exception()));
    });
```

### ✅ Configure Max In-Memory Size
```java
WebClient client = WebClient.builder()
    .codecs(configurer -> configurer
        .defaultCodecs()
        .maxInMemorySize(10 * 1024 * 1024)  // 10MB
    )
    .build();
```

### ✅ Use buffer() para Controlar Memória
```java
// BOM: Processa em lotes
Flux<List<User>> batches = getAllUsers()
    .buffer(100)  // Lotes de 100
    .flatMap(this::processBatch);

// RUIM: Tudo na memória
Mono<List<User>> all = getAllUsers()
    .collectList();  // ❌ Pode explodir memória!
```

## Padrões de Integração

### ✅ Use Circuit Breaker
```java
@Bean
public WebClient resilientWebClient(WebClient.Builder builder, 
                                     CircuitBreaker circuitBreaker) {
    return builder
        .filter((request, next) -> 
            Mono.defer(() -> next.exchange(request))
                .transformDeferred(CircuitBreakerOperator.of(circuitBreaker))
        )
        .build();
}
```

### ✅ Implemente Health Checks
```java
@Component
public class ApiHealthIndicator implements ReactiveHealthIndicator {
    private final WebClient webClient;
    
    @Override
    public Mono<Health> health() {
        return webClient.get()
            .uri("/health")
            .retrieve()
            .bodyToMono(String.class)
            .map(response -> Health.up().build())
            .onErrorResume(ex -> 
                Mono.just(Health.down().withException(ex).build())
            )
            .timeout(Duration.ofSeconds(3));
    }
}
```

### ✅ Use Metrics e Tracing
```java
WebClient client = WebClient.builder()
    .filter(new MetricsWebClientFilterFunction(
        meterRegistry,
        new DefaultWebClientExchangeTagsProvider(),
        "http.client.requests",
        AutoTimer.ENABLED
    ))
    .build();
```

## Checklist de Code Review

### Configuração
- [ ] WebClient é reutilizado (não criado por request)
- [ ] Timeouts estão configurados
- [ ] Connection pool está otimizado
- [ ] Base URL está configurada
- [ ] Headers padrão estão definidos

### Requisições
- [ ] URIs usam UriBuilder para parâmetros
- [ ] Métodos HTTP corretos (GET, POST, etc)
- [ ] Content-Type apropriado
- [ ] Retorna Mono/Flux (não bloqueia com .block())

### Tratamento de Erros
- [ ] onStatus() configurado para erros esperados
- [ ] Retry apenas para erros transitórios
- [ ] Fallbacks implementados onde apropriado
- [ ] Logging de erros com contexto
- [ ] Circuit breaker para proteção

### Performance
- [ ] Concorrência limitada em flatMap
- [ ] Backpressure configurado se necessário
- [ ] Streaming usado para grandes volumes
- [ ] Operadores corretos (map vs flatMap)

### Testabilidade
- [ ] WebClient é injetável
- [ ] Testes com StepVerifier
- [ ] Mocks apropriados
- [ ] Testes de timeout
- [ ] Testes de erro

## Anti-Patterns Comuns

### ❌ Criar WebClient por Request
```java
// RUIM
public Mono<User> getUser(String id) {
    WebClient client = WebClient.create("https://api.com");  // ❌
    return client.get()...
}
```

### ❌ Usar block() em Código Reativo
```java
// RUIM
@GetMapping("/users/{id}")
public User getUser(@PathVariable String id) {
    return webClient.get()
        .uri("/users/{id}", id)
        .retrieve()
        .bodyToMono(User.class)
        .block();  // ❌ Bloqueante!
}
```

### ❌ Esquecer Timeouts
```java
// RUIM - Pode ficar pendurado indefinidamente
WebClient client = WebClient.builder()
    .baseUrl("https://api.com")
    .build();  // ❌ Sem timeout!
```

### ❌ Retry sem Filtro
```java
// RUIM - Retry até 404!
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retry(3);  // ❌ Retry tudo, incluindo 404
```

### ❌ Não Liberar Body com exchange()
```java
// RUIM - Memory leak!
Mono<User> user = webClient.get()
    .uri("/users/123")
    .exchangeToMono(response -> {
        if (response.statusCode().is2xxSuccessful()) {
            return response.bodyToMono(User.class);
        }
        // ❌ Esqueceu de liberar body!
        return Mono.error(new Exception());
    });
```

## Resumo Final

### Sempre Faça
1. Configure timeouts
2. Reutilize WebClient instances
3. Retorne Mono/Flux de serviços
4. Implemente retry para erros transitórios
5. Use operadores apropriados
6. Configure error handling
7. Limite concorrência
8. Log com contexto apropriado

### Nunca Faça
1. `.block()` em código reativo
2. Criar WebClient por request
3. Retry erros 4xx
4. Esquecer de consumir body com `exchange()`
5. Ignorar configuração de connection pool
6. Misturar código blocking sem `subscribeOn()`
7. Logar dados sensíveis
8. Ignorar timeouts

## Próximos Passos

- Ver [performance-optimization.md](performance-optimization.md) para otimizações avançadas
- Ver [testing.md](testing.md) para estratégias de teste
- Ver [monitoring.md](monitoring.md) para observabilidade
