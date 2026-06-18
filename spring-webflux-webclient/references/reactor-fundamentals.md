# Reactor Fundamentals - Mono, Flux e Operadores

## O que é Project Reactor?

Project Reactor é a biblioteca de programação reativa que fundamenta o Spring WebFlux. Implementa a especificação **Reactive Streams** e fornece dois tipos principais: **Mono** e **Flux**.

## Mono vs Flux

### Mono<T> - 0 ou 1 elemento
```
Mono = Optional + CompletableFuture (async)

[0] → empty()
[1] → just(value)
```

**Use Mono quando**:
- Single result (buscar 1 usuário)
- Void operations (delete, update sem retorno)
- Optional results (pode ou não existir)

### Flux<T> - 0 a N elementos
```
Flux = Stream (async + backpressure)

[0] → empty()
[1,2,3,...,N] → just(1,2,3,...,N)
```

**Use Flux quando**:
- Multiple results (listar usuários)
- Streaming data (eventos, SSE)
- Collections (List, Set transformados)

## Criando Publishers

### Mono

#### Mono.just() - Valor único
```java
Mono<String> mono = Mono.just("Hello");
```

#### Mono.empty() - Vazio
```java
Mono<String> empty = Mono.empty();
```

#### Mono.error() - Erro
```java
Mono<String> error = Mono.error(new RuntimeException("Error!"));
```

#### Mono.fromCallable() - Lazy
```java
Mono<String> lazy = Mono.fromCallable(() -> {
    // Executado apenas quando subscribe()
    return expensiveOperation();
});
```

#### Mono.fromSupplier() - Lazy Supplier
```java
Mono<String> supplier = Mono.fromSupplier(() -> getValue());
```

#### Mono.defer() - Lazy Creation
```java
Mono<String> deferred = Mono.defer(() -> {
    // Mono criado apenas no subscribe
    if (condition) {
        return Mono.just("value");
    } else {
        return Mono.empty();
    }
});
```

#### Mono.fromFuture() - CompletableFuture
```java
CompletableFuture<String> future = CompletableFuture.supplyAsync(() -> "value");
Mono<String> mono = Mono.fromFuture(future);
```

### Flux

#### Flux.just() - Valores fixos
```java
Flux<Integer> flux = Flux.just(1, 2, 3, 4, 5);
```

#### Flux.fromIterable() - Collection
```java
List<String> list = List.of("a", "b", "c");
Flux<String> flux = Flux.fromIterable(list);
```

#### Flux.fromArray() - Array
```java
String[] array = {"a", "b", "c"};
Flux<String> flux = Flux.fromArray(array);
```

#### Flux.range() - Sequência numérica
```java
Flux<Integer> numbers = Flux.range(1, 10); // 1 a 10
```

#### Flux.interval() - Eventos periódicos
```java
Flux<Long> ticks = Flux.interval(Duration.ofSeconds(1)); // 0, 1, 2, 3...
```

#### Flux.empty() - Vazio
```java
Flux<String> empty = Flux.empty();
```

#### Flux.error() - Erro
```java
Flux<String> error = Flux.error(new RuntimeException("Error!"));
```

#### Flux.generate() - Programático
```java
Flux<Integer> generated = Flux.generate(
    () -> 0,  // Estado inicial
    (state, sink) -> {
        sink.next(state);
        if (state == 10) {
            sink.complete();
        }
        return state + 1;
    }
);
```

#### Flux.create() - Assíncrono
```java
Flux<String> created = Flux.create(sink -> {
    eventListener.onEvent(event -> sink.next(event));
    eventListener.onComplete(() -> sink.complete());
    eventListener.onError(error -> sink.error(error));
});
```

## Subscription (Consumindo Publishers)

### subscribe() - Básico
```java
Mono<String> mono = Mono.just("Hello");
mono.subscribe();  // Dispara execução, não faz nada com resultado
```

### subscribe(Consumer) - Com valor
```java
mono.subscribe(
    value -> System.out.println("Got: " + value)
);
```

### subscribe(Consumer, Consumer) - Valor e erro
```java
mono.subscribe(
    value -> System.out.println("Got: " + value),
    error -> System.err.println("Error: " + error)
);
```

### subscribe(Consumer, Consumer, Runnable) - Completo
```java
mono.subscribe(
    value -> System.out.println("Got: " + value),
    error -> System.err.println("Error: " + error),
    () -> System.out.println("Completed!")
);
```

### block() - Síncrono (EVITE!)
```java
// ⚠️ Bloqueia thread atual!
String value = mono.block();

// Com timeout
String value = mono.block(Duration.ofSeconds(5));
```

⚠️ **NUNCA use block() em código reativo!** Apenas em testes ou inicialização.

### blockOptional() - Para Mono
```java
Optional<String> value = mono.blockOptional();
```

## Operadores de Transformação

### map() - Transformar cada elemento
```java
Flux<Integer> numbers = Flux.just(1, 2, 3, 4, 5);
Flux<Integer> doubled = numbers.map(n -> n * 2);
// 2, 4, 6, 8, 10
```

### flatMap() - Transformar em Publisher
```java
Flux<String> userIds = Flux.just("1", "2", "3");
Flux<User> users = userIds.flatMap(id -> 
    webClient.get()
        .uri("/users/{id}", id)
        .retrieve()
        .bodyToMono(User.class)
);
```

**flatMap vs map**:
- `map`: T → R (síncrono)
- `flatMap`: T → Publisher<R> (assíncrono)

### flatMapSequential() - Mantém ordem
```java
Flux<User> users = userIds.flatMapSequential(id -> getUserById(id));
// Executado concorrente MAS resultado em ordem
```

### flatMapMany() - Mono → Flux
```java
Mono<User> user = getUserById("1");
Flux<Order> orders = user.flatMapMany(u -> 
    getOrdersByUser(u.getId())
);
```

### concatMap() - Sequencial (não concorrente)
```java
Flux<User> users = userIds.concatMap(id -> getUserById(id));
// Executa um por vez, em ordem
```

### switchMap() - Cancela anteriores
```java
Flux<String> searches = Flux.just("sp", "spr", "spri", "sprin", "spring");
Flux<SearchResult> results = searches
    .switchMap(query -> searchApi(query));
// Só o último (spring) é processado
```

### cast() - Type casting
```java
Flux<Object> objects = Flux.just("a", "b", "c");
Flux<String> strings = objects.cast(String.class);
```

### transform() - Composição
```java
Function<Flux<String>, Flux<String>> filterAndMap = 
    flux -> flux
        .filter(s -> s.length() > 2)
        .map(String::toUpperCase);

Flux<String> result = Flux.just("a", "ab", "abc")
    .transform(filterAndMap);
// ABC
```

## Operadores de Filtro

### filter() - Filtrar elementos
```java
Flux<Integer> numbers = Flux.range(1, 10);
Flux<Integer> evens = numbers.filter(n -> n % 2 == 0);
// 2, 4, 6, 8, 10
```

### filterWhen() - Filtro assíncrono
```java
Flux<User> users = getAllUsers();
Flux<User> activeUsers = users.filterWhen(user ->
    checkIfActive(user.getId())  // Retorna Mono<Boolean>
);
```

### distinct() - Remover duplicados
```java
Flux<Integer> numbers = Flux.just(1, 2, 2, 3, 3, 3);
Flux<Integer> unique = numbers.distinct();
// 1, 2, 3
```

### distinctUntilChanged() - Consecutivos diferentes
```java
Flux<Integer> numbers = Flux.just(1, 1, 2, 2, 3, 1);
Flux<Integer> result = numbers.distinctUntilChanged();
// 1, 2, 3, 1
```

### take() - Primeiros N elementos
```java
Flux<Integer> numbers = Flux.range(1, 100);
Flux<Integer> first5 = numbers.take(5);
// 1, 2, 3, 4, 5
```

### takeLast() - Últimos N elementos
```java
Flux<Integer> last5 = numbers.takeLast(5);
```

### takeWhile() - Até condição
```java
Flux<Integer> result = numbers.takeWhile(n -> n < 5);
// 1, 2, 3, 4
```

### skip() - Pular primeiros N
```java
Flux<Integer> result = numbers.skip(5);
// 6, 7, 8, ...
```

### skipLast() - Pular últimos N
```java
Flux<Integer> result = numbers.skipLast(3);
```

### skipWhile() - Pular enquanto condição
```java
Flux<Integer> result = numbers.skipWhile(n -> n < 5);
// 5, 6, 7, ...
```

## Operadores de Combinação

### zip() - Combinar em tuplas
```java
Mono<User> user = getUserById("1");
Mono<Profile> profile = getProfileById("1");
Mono<Orders> orders = getOrdersById("1");

Mono<UserDashboard> dashboard = Mono.zip(user, profile, orders)
    .map(tuple -> new UserDashboard(
        tuple.getT1(),  // User
        tuple.getT2(),  // Profile
        tuple.getT3()   // Orders
    ));
```

### zipWith() - Combinar com outro Publisher
```java
Flux<String> names = Flux.just("Alice", "Bob");
Flux<Integer> ages = Flux.just(30, 25);

Flux<Person> persons = names.zipWith(ages, (name, age) -> 
    new Person(name, age)
);
```

### merge() - Intercalar streams
```java
Flux<String> flux1 = Flux.just("a", "b", "c");
Flux<String> flux2 = Flux.just("1", "2", "3");

Flux<String> merged = Flux.merge(flux1, flux2);
// Ordem não garantida: a, 1, b, 2, c, 3 (ou diferente)
```

### mergeSequential() - Merge em ordem
```java
Flux<String> merged = Flux.mergeSequential(flux1, flux2);
// a, b, c, 1, 2, 3
```

### concat() - Concatenar sequencialmente
```java
Flux<String> concat = Flux.concat(flux1, flux2);
// a, b, c (completa), depois 1, 2, 3
```

### concatWith() - Concatenar com outro
```java
Flux<String> result = flux1.concatWith(flux2);
```

### combineLatest() - Último valor de cada
```java
Flux<String> combined = Flux.combineLatest(
    flux1, flux2,
    (v1, v2) -> v1 + v2
);
```

## Operadores de Tratamento de Erro

Ver detalhes em [error-handling.md](error-handling.md)

### onErrorReturn() - Valor padrão
```java
Mono<String> result = mono
    .onErrorReturn("default");
```

### onErrorResume() - Publisher alternativo
```java
Mono<User> result = mono
    .onErrorResume(ex -> Mono.just(User.GUEST));
```

### onErrorMap() - Transformar erro
```java
Mono<User> result = mono
    .onErrorMap(ex -> new CustomException(ex));
```

### onErrorContinue() - Continuar em Flux
```java
Flux<Integer> result = flux
    .map(this::process)
    .onErrorContinue((error, value) -> {
        logger.error("Error processing {}: {}", value, error);
    });
```

### retry() - Tentar novamente
```java
Mono<User> result = mono.retry(3);
```

### retryWhen() - Retry condicional
```java
Mono<User> result = mono
    .retryWhen(Retry.backoff(3, Duration.ofSeconds(1)));
```

## Operadores de Side Effects

### doOnNext() - Ao receber elemento
```java
Flux<User> users = flux
    .doOnNext(user -> logger.info("Processing: {}", user.getName()));
```

### doOnError() - Ao ocorrer erro
```java
Mono<User> user = mono
    .doOnError(error -> logger.error("Failed", error));
```

### doOnComplete() - Ao completar
```java
Flux<User> users = flux
    .doOnComplete(() -> logger.info("Stream completed"));
```

### doOnSubscribe() - Ao se inscrever
```java
Mono<User> user = mono
    .doOnSubscribe(sub -> logger.info("Subscribed"));
```

### doOnCancel() - Ao cancelar
```java
Mono<User> user = mono
    .doOnCancel(() -> logger.info("Cancelled"));
```

### doFinally() - Sempre executado
```java
Mono<User> user = mono
    .doFinally(signalType -> {
        logger.info("Finished: {}", signalType);
        // signalType: CANCEL, ON_COMPLETE, ON_ERROR
    });
```

### log() - Logging reativo
```java
Flux<User> users = flux
    .log()  // Loga todos os eventos
    .map(user -> user.getName());
```

## Operadores de Coleta

### collectList() - Flux → Mono<List>
```java
Flux<User> users = getAllUsers();
Mono<List<User>> userList = users.collectList();
```

### collectMap() - Flux → Mono<Map>
```java
Mono<Map<String, User>> userMap = users
    .collectMap(User::getId);
```

### collectMultimap() - Valores múltiplos
```java
Mono<Map<String, Collection<User>>> byRole = users
    .collectMultimap(User::getRole);
```

### collect() - Collector customizado
```java
Mono<Set<User>> userSet = users
    .collect(Collectors.toSet());
```

### reduce() - Acumular
```java
Flux<Integer> numbers = Flux.range(1, 10);
Mono<Integer> sum = numbers.reduce(0, (acc, n) -> acc + n);
// 55
```

### count() - Contar elementos
```java
Mono<Long> count = flux.count();
```

## Operadores de Tempo

### delayElements() - Delay entre elementos
```java
Flux<Integer> delayed = Flux.range(1, 5)
    .delayElements(Duration.ofSeconds(1));
```

### timeout() - Timeout
```java
Mono<User> user = mono
    .timeout(Duration.ofSeconds(5));
```

### buffer() - Agrupar em lotes
```java
Flux<List<Integer>> batches = Flux.range(1, 100)
    .buffer(10);  // Lotes de 10
```

### bufferTimeout() - Buffer por tempo ou tamanho
```java
Flux<List<Event>> batches = eventFlux
    .bufferTimeout(100, Duration.ofSeconds(5));
```

### window() - Janelas de tempo
```java
Flux<Flux<Integer>> windows = Flux.range(1, 100)
    .window(Duration.ofSeconds(1));
```

## Operadores de Controle de Fluxo

### limitRate() - Backpressure
```java
Flux<User> users = getAllUsers()
    .limitRate(10);  // Requisita 10 por vez
```

### sample() - Amostragem
```java
Flux<Event> sampled = eventFlux
    .sample(Duration.ofSeconds(1));  // 1 por segundo
```

### throttleFirst() - Primeiro em janela
```java
Flux<Click> clicks = clickFlux
    .sampleFirst(Duration.ofSeconds(1));  // Ignora cliques dentro de 1s
```

## Conversões Mono ↔ Flux

### Mono → Flux
```java
Mono<String> mono = Mono.just("value");
Flux<String> flux = mono.flux();
```

### Flux → Mono
```java
Flux<String> flux = Flux.just("a", "b", "c");

Mono<String> first = flux.next();  // Primeiro elemento
Mono<List<String>> list = flux.collectList();  // Todos em lista
Mono<String> reduced = flux.reduce((a, b) -> a + b);  // Reduzir
```

## Context (Dados Contextuais)

```java
Mono<User> user = webClient.get()
    .uri("/users/me")
    .retrieve()
    .bodyToMono(User.class)
    .contextWrite(Context.of("userId", "123", "traceId", "abc"));

// Acessar no filter:
.filter((request, next) -> 
    Mono.deferContextual(ctx -> {
        String userId = ctx.get("userId");
        // usar userId
        return next.exchange(request);
    })
)
```

## Schedulers (Threading)

### subscribeOn() - Onde executa source
```java
Mono<User> user = Mono.fromCallable(() -> blockingDbCall())
    .subscribeOn(Schedulers.boundedElastic());  // Thread separada
```

### publishOn() - Onde executam operadores seguintes
```java
Flux<User> users = flux
    .map(this::heavyOperation)
    .publishOn(Schedulers.parallel())  // Operadores seguintes em parallel
    .map(this::lightOperation);
```

### Tipos de Schedulers:
- **Schedulers.immediate()**: Thread atual
- **Schedulers.single()**: Uma thread reutilizável
- **Schedulers.parallel()**: Pool fixo (CPU cores)
- **Schedulers.boundedElastic()**: Pool elástico para I/O
- **Schedulers.fromExecutor()**: Executor customizado

⚠️ **Importante**: Use `boundedElastic()` para operações blocking!

## Best Practices

✅ **DO**:
- Use `Mono` para single result
- Use `Flux` para streams
- Use `flatMap` para operações assíncronas
- Use `map` para transformações síncronas
- Configure backpressure com `limitRate()`
- Use operadores corretos (concat vs merge vs zip)

❌ **DON'T**:
- Use `.block()` em código reativo
- Esqueça de `subscribe()` (nada acontece)
- Misture código blocking sem `subscribeOn()`
- Ignore cancelamento de streams
- Crie Schedulers desnecessários

## Próximos Passos

- Ver [webclient-responses.md](webclient-responses.md) para aplicar operadores
- Ver [performance-optimization.md](performance-optimization.md) para otimizar streams
- Ver [testing.md](testing.md) para testar código reativo
