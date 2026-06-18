# Error Handling - Tratamento de Erros

## Tipos de Erros no WebClient

### 1. Erros de Conectividade
- Timeout de conexão
- Host unreachable
- SSL/TLS errors
- DNS resolution failures

### 2. Erros HTTP (4xx e 5xx)
- 400 Bad Request
- 401 Unauthorized
- 403 Forbidden
- 404 Not Found
- 429 Too Many Requests
- 500 Internal Server Error
- 503 Service Unavailable

### 3. Erros de Desserialização
- JSON inválido
- Campos faltando
- Tipo incompatível

## Tratamento Padrão com retrieve()

Por padrão, `retrieve()` lança exceção para status 4xx e 5xx:

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class);
// Lança WebClientResponseException para 4xx/5xx
```

## onStatus() - Tratamento Customizado

### Tratando Erro Específico
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .onStatus(HttpStatus::is4xxClientError, clientResponse ->
        clientResponse.bodyToMono(String.class)
            .flatMap(errorBody -> 
                Mono.error(new CustomClientException(errorBody))
            )
    )
    .onStatus(HttpStatus::is5xxServerError, clientResponse ->
        clientResponse.bodyToMono(String.class)
            .flatMap(errorBody -> 
                Mono.error(new CustomServerException(errorBody))
            )
    )
    .bodyToMono(User.class);
```

### Tratando Status Específicos
```java
Mono<User> user = webClient.get()
    .uri("/users/{id}", userId)
    .retrieve()
    .onStatus(status -> status == HttpStatus.NOT_FOUND,
        response -> Mono.error(new UserNotFoundException(userId))
    )
    .onStatus(status -> status == HttpStatus.UNAUTHORIZED,
        response -> Mono.error(new UnauthorizedException())
    )
    .onStatus(status -> status == HttpStatus.TOO_MANY_REQUESTS,
        response -> response.bodyToMono(String.class)
            .flatMap(body -> Mono.error(new RateLimitException(body)))
    )
    .bodyToMono(User.class);
```

### Tratamento com Response Headers
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .onStatus(HttpStatus::is5xxServerError, response -> {
        String requestId = response.headers()
            .asHttpHeaders()
            .getFirst("X-Request-Id");
        
        return response.bodyToMono(ErrorResponse.class)
            .flatMap(errorResponse -> 
                Mono.error(new ServerException(
                    errorResponse.getMessage(), 
                    requestId
                ))
            );
    })
    .bodyToMono(User.class);
```

## onErrorResume() - Recuperação de Erros

### Valor Padrão em Caso de Erro
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .onErrorResume(WebClientResponseException.NotFound.class,
        ex -> Mono.just(User.DEFAULT_USER)
    );
```

### Fallback para Serviço Alternativo
```java
public Mono<User> getUserWithFallback(String userId) {
    return webClient.get()
        .uri("/users/{id}", userId)
        .retrieve()
        .bodyToMono(User.class)
        .onErrorResume(WebClientException.class, ex -> {
            logger.warn("Primary service failed, trying fallback", ex);
            return fallbackWebClient.get()
                .uri("/users/{id}", userId)
                .retrieve()
                .bodyToMono(User.class);
        });
}
```

### Retry com Fallback
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.fixedDelay(3, Duration.ofSeconds(1)))
    .onErrorResume(ex -> {
        logger.error("Failed after retries", ex);
        return Mono.just(User.GUEST_USER);
    });
```

## onErrorReturn() - Retorno Simples

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .onErrorReturn(
        WebClientResponseException.NotFound.class,
        User.ANONYMOUS_USER
    );
```

## onErrorMap() - Transformar Exceção

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .onErrorMap(WebClientResponseException.class, ex -> {
        if (ex.getStatusCode() == HttpStatus.NOT_FOUND) {
            return new UserNotFoundException("User not found");
        } else if (ex.getStatusCode() == HttpStatus.UNAUTHORIZED) {
            return new AuthenticationException("Invalid credentials");
        }
        return new ApiException("API error: " + ex.getMessage());
    });
```

## doOnError() - Side Effect (Logging)

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .doOnError(WebClientResponseException.class, ex -> {
        logger.error("HTTP Error {}: {}", 
            ex.getStatusCode(), 
            ex.getResponseBodyAsString()
        );
    })
    .doOnError(WebClientException.class, ex -> {
        logger.error("WebClient Error", ex);
    });
```

## Tratamento com exchangeToMono()

### Controle Total da Resposta
```java
Mono<User> user = webClient.get()
    .uri("/users/{id}", userId)
    .exchangeToMono(response -> {
        HttpStatus status = response.statusCode();
        
        if (status.is2xxSuccessful()) {
            return response.bodyToMono(User.class);
        } else if (status == HttpStatus.NOT_FOUND) {
            return response.releaseBody()
                .then(Mono.error(new UserNotFoundException(userId)));
        } else if (status.is4xxClientError()) {
            return response.bodyToMono(ErrorResponse.class)
                .flatMap(error -> Mono.error(
                    new ClientException(error.getMessage())
                ));
        } else if (status.is5xxServerError()) {
            return response.bodyToMono(ErrorResponse.class)
                .flatMap(error -> Mono.error(
                    new ServerException(error.getMessage())
                ));
        }
        
        // Caso padrão
        return response.createException()
            .flatMap(Mono::error);
    });
```

⚠️ **Importante**: Sempre consuma ou libere o body com `exchangeToMono()`!

## Retry Strategies

### Retry Simples
```java
import reactor.util.retry.Retry;

Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.fixedDelay(3, Duration.ofSeconds(2)));
```

### Retry com Backoff Exponencial
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.backoff(5, Duration.ofSeconds(1))
        .maxBackoff(Duration.ofSeconds(10))
        .jitter(0.5)  // Randomização para evitar thundering herd
    );
```

### Retry Condicional
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.fixedDelay(3, Duration.ofSeconds(2))
        .filter(throwable -> {
            // Retry apenas para erros transitórios
            if (throwable instanceof WebClientResponseException) {
                WebClientResponseException ex = (WebClientResponseException) throwable;
                // Retry para 503 e 429
                return ex.getStatusCode() == HttpStatus.SERVICE_UNAVAILABLE ||
                       ex.getStatusCode() == HttpStatus.TOO_MANY_REQUESTS;
            }
            // Retry para timeout
            return throwable instanceof TimeoutException;
        })
        .doBeforeRetry(signal -> 
            logger.warn("Retrying after failure: {}", signal.failure().getMessage())
        )
    );
```

### Retry com Rate Limit
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .retryWhen(Retry.fixedDelay(3, Duration.ofSeconds(2))
        .filter(throwable -> {
            if (throwable instanceof WebClientResponseException.TooManyRequests) {
                WebClientResponseException.TooManyRequests ex = 
                    (WebClientResponseException.TooManyRequests) throwable;
                
                // Verificar header Retry-After
                String retryAfter = ex.getHeaders().getFirst("Retry-After");
                if (retryAfter != null) {
                    // Aguardar tempo indicado pelo servidor
                    long seconds = Long.parseLong(retryAfter);
                    return seconds <= 60; // Retry se menor que 1 minuto
                }
            }
            return false;
        })
    );
```

## Timeout Handling

### Timeout na Configuração Global
```java
HttpClient httpClient = HttpClient.create()
    .responseTimeout(Duration.ofSeconds(10));

WebClient client = WebClient.builder()
    .clientConnector(new ReactorClientHttpConnector(httpClient))
    .build();
```

### Timeout por Requisição
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .timeout(Duration.ofSeconds(5))
    .onErrorResume(TimeoutException.class, ex -> {
        logger.error("Request timed out");
        return Mono.error(new ServiceTimeoutException());
    });
```

### Timeout com Fallback
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .timeout(Duration.ofSeconds(5), Mono.just(User.CACHED_USER));
```

## Exceptions Hierarchy

```
WebClientException (base)
├── WebClientRequestException (problemas ao enviar)
│   ├── WebClientConnectionException
│   └── WebClientSslException
└── WebClientResponseException (status code errors)
    ├── WebClientResponseException.BadRequest (400)
    ├── WebClientResponseException.Unauthorized (401)
    ├── WebClientResponseException.Forbidden (403)
    ├── WebClientResponseException.NotFound (404)
    ├── WebClientResponseException.Conflict (409)
    ├── WebClientResponseException.TooManyRequests (429)
    ├── WebClientResponseException.InternalServerError (500)
    ├── WebClientResponseException.BadGateway (502)
    ├── WebClientResponseException.ServiceUnavailable (503)
    └── WebClientResponseException.GatewayTimeout (504)
```

## Tratamento por Tipo de Exceção

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .onErrorResume(WebClientResponseException.NotFound.class, ex -> {
        logger.warn("User not found: {}", userId);
        return Mono.empty();
    })
    .onErrorResume(WebClientResponseException.Unauthorized.class, ex -> {
        logger.error("Unauthorized access");
        return Mono.error(new AuthenticationException());
    })
    .onErrorResume(WebClientConnectionException.class, ex -> {
        logger.error("Connection failed", ex);
        return getCachedUser(userId);
    })
    .onErrorResume(TimeoutException.class, ex -> {
        logger.error("Request timeout");
        return Mono.error(new ServiceTimeoutException());
    });
```

## Extraindo Informações do Erro

### Response Body de Erro
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .onStatus(HttpStatus::is4xxClientError, response -> 
        response.bodyToMono(ErrorDetails.class)
            .flatMap(errorDetails -> 
                Mono.error(new ApiException(
                    errorDetails.getCode(),
                    errorDetails.getMessage(),
                    errorDetails.getDetails()
                ))
            )
    )
    .bodyToMono(User.class);
```

### Headers de Erro
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .onStatus(HttpStatus::is5xxServerError, response -> {
        String requestId = response.headers()
            .asHttpHeaders()
            .getFirst("X-Request-Id");
        String correlationId = response.headers()
            .asHttpHeaders()
            .getFirst("X-Correlation-Id");
        
        return Mono.error(new ServerException(
            String.format("Server error (Request: %s, Correlation: %s)", 
                requestId, correlationId)
        ));
    })
    .bodyToMono(User.class);
```

### Status Code e Raw Body
```java
.onErrorResume(WebClientResponseException.class, ex -> {
    int statusCode = ex.getStatusCode().value();
    String responseBody = ex.getResponseBodyAsString();
    HttpHeaders headers = ex.getHeaders();
    
    logger.error("HTTP Error {} - Body: {} - Headers: {}", 
        statusCode, responseBody, headers);
    
    return Mono.error(new ApiException(statusCode, responseBody));
});
```

## Error Response DTO

```java
@Data
public class ErrorResponse {
    private String code;
    private String message;
    private String details;
    private Long timestamp;
    private String path;
    
    // Getters/Setters
}

// Uso:
.onStatus(HttpStatus::is4xxClientError, response ->
    response.bodyToMono(ErrorResponse.class)
        .flatMap(error -> Mono.error(new ApiException(error)))
)
```

## Circuit Breaker Pattern

### Com Resilience4j
```java
import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.reactor.circuitbreaker.operator.CircuitBreakerOperator;

@Service
public class UserService {
    private final WebClient webClient;
    private final CircuitBreaker circuitBreaker;
    
    public Mono<User> getUser(String userId) {
        return webClient.get()
            .uri("/users/{id}", userId)
            .retrieve()
            .bodyToMono(User.class)
            .transformDeferred(CircuitBreakerOperator.of(circuitBreaker))
            .onErrorResume(CallNotPermittedException.class, ex -> {
                logger.warn("Circuit breaker is OPEN");
                return getCachedUser(userId);
            });
    }
}
```

### Configuração do Circuit Breaker
```java
@Configuration
public class Resilience4jConfig {
    
    @Bean
    public CircuitBreaker apiCircuitBreaker() {
        CircuitBreakerConfig config = CircuitBreakerConfig.custom()
            .failureRateThreshold(50)                    // 50% de falhas
            .waitDurationInOpenState(Duration.ofSeconds(30))  // Aguardar 30s
            .slidingWindowSize(10)                       // Últimas 10 chamadas
            .minimumNumberOfCalls(5)                     // Mínimo 5 chamadas
            .build();
        
        return CircuitBreaker.of("apiCircuitBreaker", config);
    }
}
```

## Combinando Estratégias

```java
public Mono<User> getResilientUser(String userId) {
    return webClient.get()
        .uri("/users/{id}", userId)
        .retrieve()
        .onStatus(HttpStatus::is4xxClientError, this::handleClientError)
        .onStatus(HttpStatus::is5xxServerError, this::handleServerError)
        .bodyToMono(User.class)
        .timeout(Duration.ofSeconds(5))
        .retryWhen(Retry.backoff(3, Duration.ofSeconds(1))
            .filter(this::isRetryableException)
            .doBeforeRetry(signal -> 
                logger.warn("Retrying request, attempt: {}", signal.totalRetries() + 1)
            )
        )
        .transformDeferred(CircuitBreakerOperator.of(circuitBreaker))
        .onErrorResume(this::handleFinalError);
}

private boolean isRetryableException(Throwable ex) {
    if (ex instanceof WebClientResponseException) {
        HttpStatus status = ((WebClientResponseException) ex).getStatusCode();
        return status == HttpStatus.SERVICE_UNAVAILABLE ||
               status == HttpStatus.TOO_MANY_REQUESTS ||
               status == HttpStatus.GATEWAY_TIMEOUT;
    }
    return ex instanceof TimeoutException || 
           ex instanceof WebClientConnectionException;
}

private Mono<User> handleFinalError(Throwable ex) {
    logger.error("All attempts failed", ex);
    return getCachedUser(userId)
        .switchIfEmpty(Mono.just(User.GUEST_USER));
}
```

## Logging de Erros

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .doOnError(WebClientException.class, ex -> {
        Map<String, Object> errorContext = new HashMap<>();
        errorContext.put("uri", "/users/123");
        errorContext.put("method", "GET");
        errorContext.put("timestamp", Instant.now());
        
        if (ex instanceof WebClientResponseException) {
            WebClientResponseException wcre = (WebClientResponseException) ex;
            errorContext.put("statusCode", wcre.getStatusCode().value());
            errorContext.put("responseBody", wcre.getResponseBodyAsString());
        }
        
        logger.error("WebClient error: {}", errorContext, ex);
    });
```

## Best Practices

✅ **DO**:
- Use `onStatus()` para tratamento específico por status code
- Configure retry apenas para erros transitórios (5xx, timeout)
- Implemente circuit breaker para proteger sistemas
- Log erros com contexto suficiente (request ID, correlation ID)
- Use fallbacks quando possível
- Configure timeouts sempre
- Libere resources com `exchangeToMono()`

❌ **DON'T**:
- Retry erros 4xx (são permanentes)
- Ignorar erros silenciosamente
- Usar retry infinito
- Esquecer de limitar número de retries
- Logar stack traces completas em produção
- Expor detalhes internos ao cliente

## Próximos Passos

- Ver [resilience-patterns.md](resilience-patterns.md) para padrões avançados
- Ver [monitoring.md](monitoring.md) para observabilidade de erros
- Ver [testing.md](testing.md) para testar cenários de erro
