# WebClient Requests - Requisições HTTP

## Anatomia de uma Requisição

Todas as requisições seguem o padrão:
```java
webClient
    .method(HttpMethod)  // 1. Método HTTP
    .uri(...)            // 2. URI/Path
    .headers(...)        // 3. Headers (opcional)
    .cookies(...)        // 4. Cookies (opcional)
    .body(...)           // 5. Body (opcional, POST/PUT)
    .retrieve()          // 6. Executar e obter resposta
    .bodyToMono/Flux()   // 7. Converter resposta
```

## Métodos HTTP

### GET Request

#### GET Simples
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class);
```

#### GET com Query Parameters
```java
// Forma 1: Template
Mono<List<User>> users = webClient.get()
    .uri("/users?status={status}&page={page}", "active", 0)
    .retrieve()
    .bodyToFlux(User.class)
    .collectList();

// Forma 2: UriBuilder (Recomendado)
Mono<List<User>> users = webClient.get()
    .uri(uriBuilder -> uriBuilder
        .path("/users")
        .queryParam("status", "active")
        .queryParam("page", 0)
        .queryParam("size", 20)
        .build())
    .retrieve()
    .bodyToFlux(User.class)
    .collectList();

// Forma 3: Map de parâmetros
Map<String, String> params = Map.of(
    "status", "active",
    "page", "0"
);

Mono<List<User>> users = webClient.get()
    .uri(uriBuilder -> uriBuilder
        .path("/users")
        .queryParams(LinkedMultiValueMap.fromSingleValueMap(params))
        .build())
    .retrieve()
    .bodyToFlux(User.class)
    .collectList();
```

#### GET com Path Variables
```java
String userId = "user123";
String orderId = "order456";

Mono<Order> order = webClient.get()
    .uri("/users/{userId}/orders/{orderId}", userId, orderId)
    .retrieve()
    .bodyToMono(Order.class);
```

#### GET com Headers Customizados
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .header("X-Request-Id", UUID.randomUUID().toString())
    .header("X-Custom-Header", "custom-value")
    .headers(headers -> {
        headers.add("Another-Header", "value");
        headers.set(HttpHeaders.ACCEPT, MediaType.APPLICATION_JSON_VALUE);
    })
    .retrieve()
    .bodyToMono(User.class);
```

### POST Request

#### POST com JSON Body
```java
User newUser = new User("John", "john@example.com");

Mono<User> createdUser = webClient.post()
    .uri("/users")
    .contentType(MediaType.APPLICATION_JSON)
    .bodyValue(newUser)
    .retrieve()
    .bodyToMono(User.class);
```

#### POST com Mono/Flux
```java
Mono<User> userMono = getUserFromDatabase();

Mono<User> createdUser = webClient.post()
    .uri("/users")
    .contentType(MediaType.APPLICATION_JSON)
    .body(userMono, User.class)
    .retrieve()
    .bodyToMono(User.class);
```

#### POST com Form Data
```java
MultiValueMap<String, String> formData = new LinkedMultiValueMap<>();
formData.add("username", "john");
formData.add("password", "secret");

Mono<LoginResponse> response = webClient.post()
    .uri("/login")
    .contentType(MediaType.APPLICATION_FORM_URLENCODED)
    .bodyValue(formData)
    .retrieve()
    .bodyToMono(LoginResponse.class);
```

#### POST com Multipart (Upload de Arquivo)
```java
Resource fileResource = new FileSystemResource(new File("document.pdf"));

MultipartBodyBuilder builder = new MultipartBodyBuilder();
builder.part("file", fileResource);
builder.part("metadata", new FileMetadata("document.pdf", "application/pdf"));

Mono<UploadResponse> response = webClient.post()
    .uri("/upload")
    .contentType(MediaType.MULTIPART_FORM_DATA)
    .bodyValue(builder.build())
    .retrieve()
    .bodyToMono(UploadResponse.class);
```

#### POST com BodyInserters (API Antiga)
```java
User user = new User("John", "john@example.com");

Mono<User> createdUser = webClient.post()
    .uri("/users")
    .body(BodyInserters.fromValue(user))  // BodyInserters ainda funciona
    .retrieve()
    .bodyToMono(User.class);
```

### PUT Request

#### PUT para Update
```java
User updatedUser = new User("John Updated", "john@example.com");

Mono<User> result = webClient.put()
    .uri("/users/{id}", "123")
    .contentType(MediaType.APPLICATION_JSON)
    .bodyValue(updatedUser)
    .retrieve()
    .bodyToMono(User.class);
```

#### PUT com If-Match (Optimistic Locking)
```java
String etag = "\"v1.2.3\"";

Mono<User> result = webClient.put()
    .uri("/users/123")
    .header(HttpHeaders.IF_MATCH, etag)
    .contentType(MediaType.APPLICATION_JSON)
    .bodyValue(updatedUser)
    .retrieve()
    .bodyToMono(User.class);
```

### PATCH Request

```java
Map<String, Object> updates = Map.of(
    "email", "newemail@example.com",
    "phone", "+1234567890"
);

Mono<User> result = webClient.patch()
    .uri("/users/123")
    .contentType(MediaType.APPLICATION_JSON)
    .bodyValue(updates)
    .retrieve()
    .bodyToMono(User.class);
```

### DELETE Request

#### DELETE Simples
```java
Mono<Void> result = webClient.delete()
    .uri("/users/{id}", "123")
    .retrieve()
    .bodyToMono(Void.class);
```

#### DELETE com Body (Se API aceitar)
```java
DeleteRequest deleteRequest = new DeleteRequest("reason", "duplicate");

Mono<DeleteResponse> result = webClient.method(HttpMethod.DELETE)
    .uri("/users/123")
    .bodyValue(deleteRequest)
    .retrieve()
    .bodyToMono(DeleteResponse.class);
```

### HEAD Request

```java
Mono<Boolean> exists = webClient.head()
    .uri("/users/123")
    .exchangeToMono(response -> {
        boolean exists = response.statusCode().is2xxSuccessful();
        return response.releaseBody().thenReturn(exists);
    });
```

### OPTIONS Request

```java
Mono<List<HttpMethod>> allowedMethods = webClient.options()
    .uri("/users")
    .exchangeToMono(response -> {
        List<HttpMethod> methods = response.headers()
            .asHttpHeaders()
            .getAllow()
            .stream()
            .toList();
        return response.releaseBody().thenReturn(methods);
    });
```

## URI Building Avançado

### URI Dinâmico Complexo
```java
public Mono<List<Product>> searchProducts(ProductSearchRequest searchRequest) {
    return webClient.get()
        .uri(uriBuilder -> {
            UriBuilder builder = uriBuilder.path("/products");
            
            if (searchRequest.getCategory() != null) {
                builder.queryParam("category", searchRequest.getCategory());
            }
            if (searchRequest.getMinPrice() != null) {
                builder.queryParam("minPrice", searchRequest.getMinPrice());
            }
            if (searchRequest.getMaxPrice() != null) {
                builder.queryParam("maxPrice", searchRequest.getMaxPrice());
            }
            if (searchRequest.getTags() != null && !searchRequest.getTags().isEmpty()) {
                builder.queryParam("tags", String.join(",", searchRequest.getTags()));
            }
            
            builder.queryParam("page", searchRequest.getPage())
                   .queryParam("size", searchRequest.getSize());
            
            return builder.build();
        })
        .retrieve()
        .bodyToFlux(Product.class)
        .collectList();
}
```

### URI com Encoding
```java
String searchTerm = "Spring Boot & WebFlux";

Mono<List<Article>> results = webClient.get()
    .uri(uriBuilder -> uriBuilder
        .path("/search")
        .queryParam("q", searchTerm)  // Auto-encoded
        .build())
    .retrieve()
    .bodyToFlux(Article.class)
    .collectList();
```

### URI Absoluto (Override Base URL)
```java
Mono<ExternalData> data = webClient.get()
    .uri(URI.create("https://different-api.com/data"))  // Ignora baseUrl
    .retrieve()
    .bodyToMono(ExternalData.class);
```

## Trabalhando com Headers

### Accept Header
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .accept(MediaType.APPLICATION_JSON, MediaType.APPLICATION_XML)
    .retrieve()
    .bodyToMono(User.class);
```

### Authorization Header
```java
String token = "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...";

Mono<User> user = webClient.get()
    .uri("/users/123")
    .header(HttpHeaders.AUTHORIZATION, token)
    .retrieve()
    .bodyToMono(User.class);
```

### Custom Headers Múltiplos
```java
Mono<Response> response = webClient.post()
    .uri("/api/endpoint")
    .headers(headers -> {
        headers.setBearerAuth(getAccessToken());
        headers.set("X-Request-Id", UUID.randomUUID().toString());
        headers.set("X-Tenant-Id", getTenantId());
        headers.set("X-Trace-Id", getTraceId());
    })
    .bodyValue(request)
    .retrieve()
    .bodyToMono(Response.class);
```

### If-None-Match (Caching)
```java
String etag = "\"v1.2.3\"";

Mono<User> user = webClient.get()
    .uri("/users/123")
    .header(HttpHeaders.IF_NONE_MATCH, etag)
    .retrieve()
    .bodyToMono(User.class);
```

## Trabalhando com Cookies

### Cookie Individual
```java
Mono<Response> response = webClient.get()
    .uri("/api/data")
    .cookie("session", "abc123")
    .cookie("preference", "dark-mode")
    .retrieve()
    .bodyToMono(Response.class);
```

### Múltiplos Cookies
```java
Mono<Response> response = webClient.get()
    .uri("/api/data")
    .cookies(cookies -> {
        cookies.add("session", "abc123");
        cookies.add("preference", "dark-mode");
        cookies.add("language", "pt-BR");
    })
    .retrieve()
    .bodyToMono(Response.class);
```

## Attributes (Contexto da Requisição)

Útil para passar metadados entre filters:

```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .attribute("userId", "123")
    .attribute("operation", "READ_USER")
    .retrieve()
    .bodyToMono(User.class);

// No filter, você pode acessar:
webClientBuilder.filter((request, next) -> {
    String userId = request.attribute("userId").orElse("unknown");
    logger.info("Reading user: {}", userId);
    return next.exchange(request);
});
```

## Request Mutation (Modificando Request)

### Dentro de um Filter
```java
WebClient client = WebClient.builder()
    .filter((request, next) -> {
        ClientRequest modified = ClientRequest.from(request)
            .header("X-Request-Time", Instant.now().toString())
            .header("X-Request-Id", UUID.randomUUID().toString())
            .build();
        return next.exchange(modified);
    })
    .build();
```

## Streaming e Download

### Download de Arquivo Grande
```java
Mono<Void> downloadFile = webClient.get()
    .uri("/files/large-file.zip")
    .accept(MediaType.APPLICATION_OCTET_STREAM)
    .retrieve()
    .bodyToFlux(DataBuffer.class)
    .flatMap(dataBuffer -> {
        // Processar chunks do arquivo
        byte[] bytes = new byte[dataBuffer.readableByteCount()];
        dataBuffer.read(bytes);
        DataBufferUtils.release(dataBuffer);
        // Salvar bytes em arquivo
        return saveToFile(bytes);
    })
    .then();
```

### Server-Sent Events (SSE)
```java
Flux<ServerSentEvent<String>> eventStream = webClient.get()
    .uri("/stream/events")
    .accept(MediaType.TEXT_EVENT_STREAM)
    .retrieve()
    .bodyToFlux(new ParameterizedTypeReference<ServerSentEvent<String>>() {});

eventStream.subscribe(
    event -> logger.info("Received: {} - {}", event.id(), event.data()),
    error -> logger.error("Error: ", error),
    () -> logger.info("Stream completed")
);
```

## Requisições Concorrentes

### Parallel Requests
```java
Mono<User> userMono = webClient.get().uri("/users/123").retrieve().bodyToMono(User.class);
Mono<List<Order>> ordersMono = webClient.get().uri("/users/123/orders").retrieve().bodyToFlux(Order.class).collectList();
Mono<Profile> profileMono = webClient.get().uri("/users/123/profile").retrieve().bodyToMono(Profile.class);

// Executar em paralelo e combinar resultados
Mono<UserDashboard> dashboard = Mono.zip(userMono, ordersMono, profileMono)
    .map(tuple -> new UserDashboard(tuple.getT1(), tuple.getT2(), tuple.getT3()));
```

### Múltiplas Requisições do Mesmo Tipo
```java
List<String> userIds = List.of("user1", "user2", "user3", "user4");

Flux<User> users = Flux.fromIterable(userIds)
    .flatMap(userId -> webClient.get()
        .uri("/users/{id}", userId)
        .retrieve()
        .bodyToMono(User.class)
    );

// Limitar concorrência
Flux<User> usersLimited = Flux.fromIterable(userIds)
    .flatMap(userId -> webClient.get()
        .uri("/users/{id}", userId)
        .retrieve()
        .bodyToMono(User.class),
        4  // Máximo 4 requisições concorrentes
    );
```

## Tipos de Resposta

### Mono (0 ou 1 elemento)
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class);
```

### Flux (0 a N elementos)
```java
Flux<User> users = webClient.get()
    .uri("/users")
    .retrieve()
    .bodyToFlux(User.class);
```

### EntityResponse (Inclui Headers e Status)
```java
Mono<ResponseEntity<User>> response = webClient.get()
    .uri("/users/123")
    .retrieve()
    .toEntity(User.class);

response.subscribe(entity -> {
    HttpStatus status = entity.getStatusCode();
    HttpHeaders headers = entity.getHeaders();
    User body = entity.getBody();
});
```

### ResponseEntity para List
```java
Mono<ResponseEntity<List<User>>> response = webClient.get()
    .uri("/users")
    .retrieve()
    .toEntityList(User.class);
```

### Void (Sem corpo de resposta)
```java
Mono<Void> result = webClient.delete()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(Void.class);
```

### String (Texto puro)
```java
Mono<String> html = webClient.get()
    .uri("/page.html")
    .accept(MediaType.TEXT_HTML)
    .retrieve()
    .bodyToMono(String.class);
```

### Byte Array (Binário)
```java
Mono<byte[]> imageBytes = webClient.get()
    .uri("/images/logo.png")
    .accept(MediaType.IMAGE_PNG)
    .retrieve()
    .bodyToMono(byte[].class);
```

### Generic Types com ParameterizedTypeReference
```java
// Para tipos genéricos complexos
Mono<List<Map<String, Object>>> data = webClient.get()
    .uri("/complex-data")
    .retrieve()
    .bodyToMono(new ParameterizedTypeReference<List<Map<String, Object>>>() {});

Flux<Map<String, String>> stream = webClient.get()
    .uri("/stream")
    .retrieve()
    .bodyToFlux(new ParameterizedTypeReference<Map<String, String>>() {});
```

## Executando a Requisição

### subscribe() - Fire and Forget
```java
webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .subscribe(
        user -> logger.info("User: {}", user),
        error -> logger.error("Error: ", error)
    );
```

### block() - Síncrono (Evitar!)
```java
// ⚠️ Use APENAS em testes ou inicialização
User user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .block();  // Bloqueia thread!

// Com timeout
User user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .block(Duration.ofSeconds(5));
```

### Return Mono/Flux - Reativo (Recomendado)
```java
@Service
public class UserService {
    private final WebClient webClient;
    
    public Mono<User> getUser(String id) {
        return webClient.get()
            .uri("/users/{id}", id)
            .retrieve()
            .bodyToMono(User.class);
    }
    
    // Controller consome o Mono
}
```

## Request Modifiers

### Timeout por Request
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .timeout(Duration.ofSeconds(5));  // Timeout específico
```

### Request com Contexto
```java
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class)
    .contextWrite(Context.of("userId", "123"));
```

## Importante: Diferença retrieve() vs exchange()

### retrieve() - Recomendado
```java
// Mais simples, tratamento automático de status codes
Mono<User> user = webClient.get()
    .uri("/users/123")
    .retrieve()
    .bodyToMono(User.class);
```

### exchange() - Controle Total (Use com Cuidado!)
```java
// Você DEVE consumir ou liberar o body
Mono<User> user = webClient.get()
    .uri("/users/123")
    .exchangeToMono(response -> {
        if (response.statusCode().equals(HttpStatus.OK)) {
            return response.bodyToMono(User.class);
        } else {
            // IMPORTANTE: Liberar body se não for consumir
            return response.createException().flatMap(Mono::error);
        }
    });
```

⚠️ **Memory Leak Warning**: Com `exchange()`, você DEVE sempre consumir ou liberar o response body!

## Resumo de Melhores Práticas

✅ **DO**:
- Use `retrieve()` por padrão
- Use `UriBuilder` para URIs complexas
- Retorne `Mono/Flux` de métodos de serviço
- Configure timeouts apropriados
- Use `ParameterizedTypeReference` para generics
- Limite concorrência com `flatMap(mapper, concurrency)`

❌ **DON'T**:
- Use `.block()` em código reativo
- Esqueça de configurar timeouts
- Use `exchange()` sem consumir body
- Construa URIs concatenando strings
- Crie WebClient por request

## Próximos Passos

- Ver [webclient-responses.md](webclient-responses.md) para processar respostas
- Ver [error-handling.md](error-handling.md) para tratar erros
- Ver [reactor-fundamentals.md](reactor-fundamentals.md) para operadores avançados
