## Classification

**Type:** `type(scope): subject`

- **type**: `feat|fix|docs|style|refactor|perf|test|chore` *(required)*
- **scope**: `${GIT_BRANCH_NAME}` *(required)*
- **subject**: Brief description of the change *(optional)*
---

## Description

<!-- Briefly describe what was implemented/changed -->

**Summary of changes:**
-
-
-

**Context/Motivation:**
<!-- Why was this change necessary? -->

---

## Links and References

**Jira:** https://{{company_name}}.atlassian.net/browse/{{BRANCH-NAME}}

**Related links:**
<!-- Add links for: database tickets, security, technical documentation, etc. -->
- [ ] Database ticket:
- [ ] Security ticket:
- [ ] Documentation:

---

## Type of Change

- [ ] **Bug fix** - A fix that resolves an issue without breaking existing functionality
- [ ] **New feature** - Functionality that adds a capability to the system
- [ ] **Breaking change** - A change that breaks backward compatibility
- [ ] **Refactor** - Code improvement without changing behavior
- [ ] **Configuration** - Changes to config, properties, Docker, etc.
- [ ] **Performance** - Performance improvement without changing functionality
- [ ] **Documentation** - Documentation-only changes

---

## Checklist

### Development Checklist

- [ ] Did I run all tests locally? Unit, End-to-end, Integration tests...
- [ ] Did I review my own code line by line?
- [ ] Are logs consistent? Correct level — Info, Debug, Warn, Error
- [ ] Did I check for exposed sensitive data? Passwords, unencrypted DB fields
- [ ] Did I create the required external variables? Secrets, feature flags...
- [ ] Were the required tickets executed? Database, SQS, Security...

---

## Impact and Considerations

### **Performance**
<!-- Is there a performance impact? How was it mitigated? -->

### **Compatibility**
<!-- Are there breaking changes? Migration plan? -->

### **Rollback**
<!-- How to rollback if needed? -->

---

## For the Reviewer

**Attention points:**
<!-- Highlight specific points the reviewer should focus on -->

**Questions/Discussions:**
<!-- Points that need discussion or validation -->

---

## Example PR

```markdown
## Classification

`refactor(PROJ-0001): optimize async operations and fix typos in campaign logic`

---

## Description

**Summary of changes:**
- Introduced reusable methods for cleaner code in discount and simulation logic
- Replaced stream filters with pre-indexed maps for better performance
- Improved variable naming and removed redundant logger statements
- Restructured validation to enhance readability and maintainability
- Updated deployment values for resource-based autoscaling and enforced max cache time
- Optimized async operations in VariableService using virtual threads

**Context/Motivation:**
This refactoring improves code maintainability, performance, and readability by consolidating common patterns, optimizing data access patterns, and leveraging Java 21 virtual threads for better async execution.

---

## Links and References

**Jira:** https://acme.atlassian.net/browse/PROJ-0001

**Related links:**
- [ ] Database ticket: N/A
- [ ] Security ticket: N/A
- [ ] Documentation: N/A

---

## Type of Change

- [ ] **Bug fix** - A fix that resolves an issue without breaking existing functionality
- [ ] **New feature** - Functionality that adds a capability to the system
- [ ] **Breaking change** - A change that breaks backward compatibility
- [x] **Refactor** - Code improvement without changing behavior
- [ ] **Configuration** - Changes to config, properties, Docker, etc.
- [x] **Performance** - Performance improvement without changing functionality
- [ ] **Documentation** - Documentation-only changes

---

## Checklist

### Development Checklist

- [x] Did I run all tests locally? Unit, End-to-end, Integration tests...
- [x] Did I review my own code line by line?
- [ ] Are logs consistent? Correct level — Info, Debug, Warn, Error
- [ ] Did I check for exposed sensitive data? Passwords, unencrypted DB fields
- [ ] Did I create the required external variables? Secrets, feature flags...
- [ ] Were the required tickets executed? Database, SQS, Security...

---

## Impact and Considerations

### **Performance**
Improved performance through:
- Pre-indexed maps replacing stream filters for O(1) lookups instead of O(n)
- Virtual threads in VariableService for better async execution
- Optimized cache configuration with max time enforcement

### **Compatibility**
No breaking changes — internal refactoring only. All public APIs remain the same.

### **Rollback**
Standard rollback procedure — revert to previous version if needed. No database migrations or external dependencies changed.

---

## For the Reviewer

**Attention points:**
- Review the reusable methods in PersonDiscountUseCase and SimulatePersonDiscountUseCase
- Check the virtual thread implementation in VariableService
- Validate the map-based optimization replaces stream operations correctly

**Questions/Discussions:**
- Confirm cache configuration changes align with infrastructure requirements
```
