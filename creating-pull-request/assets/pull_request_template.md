## Classificacao

**Tipo:** `tipo(escopo): assunto`

- **tipo**: `feat|fix|docs|style|refactor|perf|test|chore` *(obrigatorio)*
- **escopo**: `${GIT_BRANCH_NAME}` *(obrigatorio)*
- **assunto**: Descricao breve da mudanca *(opcional)*
---

## Descricao

<!-- Descreva brevemente o que foi implementado/alterado -->

**Resumo das mudancas:**
-
-
-

**Contexto/Motivacao:**
<!-- Por que essa mudanca foi necessaria? -->

---

## Links e Referencias

**Jira:** https://{{company_name}}.atlassian.net/browse/{{BRANCH-NAME}}

**Links relacionados:**
<!-- Adicione links para: chamados de banco, seguranca, documentacao tecnica, etc. -->
- [ ] Chamado de banco:
- [ ] Chamado de seguranca:
- [ ] Documentacao:

---

## Tipo de Mudanca

- [ ] **Bug fix** - Correcao que resolve um problema sem quebrar funcionalidade existente
- [ ] **Nova feature** - Funcionalidade que adiciona uma capacidade ao sistema
- [ ] **Breaking change** - Mudanca que quebra compatibilidade com versao anterior
- [ ] **Refatoracao** - Melhoria de codigo sem alterar comportamento
- [ ] **Configuracao** - Mudancas em configuracao, properties, Docker, etc.
- [ ] **Performance** - Melhoria de performance sem alterar funcionalidade
- [ ] **Documentacao** - Apenas mudancas na documentacao

---

## Checklist

### Checklist de Desenvolvimento

- [ ] Rodei todos os testes localmente? Teste unitario, End2End, de Integracao...
- [ ] Revisei meu proprio codigo linha por linha
- [ ] Logs estao consistentes? Level correto? Info, Debug, Warn e Error
- [ ] Verifiquei se nao ha dados sensiveis expostos? Senhas, campos nao cifrados no banco
- [ ] Criei as variaveis externas necessarias? Secret, kflag...
- [ ] Os chamados necessarios foram executados? Banco, SQS, Seguranca...

---

## Impacto e Consideracoes

### **Performance**
<!-- Ha impacto na performance? Como foi mitigado? -->

### **Compatibilidade**
<!-- Ha quebras de compatibilidade? Plano de migracao? -->

### **Rollback**
<!-- Como fazer rollback se necessario? -->

---

## Para o Revisor

**Pontos de atencao:**
<!-- Destaque pontos especificos que o revisor deve focar -->

**Duvidas/Discussoes:**
<!-- Pontos que precisam de discussao ou validacao -->

---

## Exemplo de PR

```markdown
## Classificacao

`refactor(PROJ-0001): optimize async operations and fix typos in campaign logic`

---

## Descricao

**Resumo das mudancas:**
- Introduced reusable methods for cleaner code in discount and simulation logic
- Replaced stream filters with pre-indexed maps for better performance
- Improved variable naming and removed redundant logger statements
- Restructured validation to enhance readability and maintainability
- Updated deployment values for resource-based autoscaling and enforced max cache time
- Optimized async operations in VariableService using virtual threads

**Contexto/Motivacao:**
This refactoring improves code maintainability, performance, and readability by consolidating common patterns, optimizing data access patterns, and leveraging Java 21 virtual threads for better async execution.

---

## Links e Referencias

**Jira:** https://acme.atlassian.net/browse/PROJ-0001

**Links relacionados:**
- [ ] Chamado de banco: N/A
- [ ] Chamado de seguranca: N/A
- [ ] Documentacao: N/A

---

## Tipo de Mudanca

- [ ] **Bug fix** - Correcao que resolve um problema sem quebrar funcionalidade existente
- [ ] **Nova feature** - Funcionalidade que adiciona uma capacidade ao sistema
- [ ] **Breaking change** - Mudanca que quebra compatibilidade com versao anterior
- [x] **Refatoracao** - Melhoria de codigo sem alterar comportamento
- [ ] **Configuracao** - Mudancas em configuracao, properties, Docker, etc.
- [x] **Performance** - Melhoria de performance sem alterar funcionalidade
- [ ] **Documentacao** - Apenas mudancas na documentacao

---

## Checklist

### Checklist de Desenvolvimento

- [x] Rodei todos os testes localmente? Teste unitario, End2End, de Integracao...
- [x] Revisei meu proprio codigo linha por linha
- [ ] Logs estao consistentes? Level correto? Info, Debug, Warn e Error
- [ ] Verifiquei se nao ha dados sensiveis expostos? Senhas, campos nao cifrados no banco
- [ ] Criei as variaveis externas necessarias? Secret, kflag...
- [ ] Os chamados necessarios foram executados? Banco, SQS, Seguranca...

---

## Impacto e Consideracoes

### **Performance**
Improved performance through:
- Pre-indexed maps replacing stream filters for O(1) lookups instead of O(n)
- Virtual threads in VariableService for better async execution
- Optimized cache configuration with max time enforcement

### **Compatibilidade**
No breaking changes - internal refactoring only. All public APIs remain the same.

### **Rollback**
Standard rollback procedure - revert to previous version if needed. No database migrations or external dependencies changed.

---

## Para o Revisor

**Pontos de atencao:**
- Review the reusable methods in PersonDiscountUseCase and SimulatePersonDiscountUseCase
- Check the virtual thread implementation in VariableService
- Validate the map-based optimization replaces stream operations correctly

**Duvidas/Discussoes:**
- Confirm cache configuration changes align with infrastructure requirements
```
