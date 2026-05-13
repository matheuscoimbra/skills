---
name: creating-pull-request
description: |
    Automated PR creation following the project's pull request template, with interactive prompts for checklist items, related links, and Jira validation. TRIGGER when: user asks to create/open a pull request after committing changes; user requests a PR targeting a specific branch (e.g. develop, main); user types phrases like "create pull request", "create the pull request", "create PR", "open PR", "answer yourself the questions". AUTONOMOUS MODE: when user says "answer yourself the questions" or "responda você mesmo as perguntas", invoke this skill and derive all answers from git context (diff, commit messages, branch name) without calling AskUserQuestion. SKIP when: user only wants to commit, push, or review an existing PR without opening a new one.
compatibility: Requires git, GitHub CLI
metadata:
  author: matheus-coimbra
---

### Autonomous Mode

When user says "answer yourself the questions", "responda você mesmo as perguntas", or any equivalent instruction to avoid interactive prompts:

- **DO NOT** call `AskUserQuestion` at any step
- Derive all answers from git context:
  - **PR Type**: infer from commit message prefixes (`fix` → Bug fix, `feat` → Nova feature, `refactor` → Refatoração, etc.)
  - **Jira link**: extract ticket number from branch name and infer the Atlassian company name (see "Inferring company_name" below)
  - **Additional links**: default to "Nenhum adicional"
  - **Checklist**: mark "Testes rodados localmente" and "Código revisado linha por linha" as checked by default; omit items you cannot verify from context
  - **Impact**: default to no special impacts unless commit messages indicate otherwise
  - **Reviewer notes**: generate based on the most complex or risky changes detected in the diff
- Proceed directly to Step 5 (Generate PR Description) after completing Steps 1–2
- Still execute Step 6 (Create PR) normally

---

### Inferring `company_name`

The Jira URL has the form `https://{{company_name}}.atlassian.net/browse/{TICKET}`. The `company_name` is the Atlassian workspace subdomain (e.g. `acme` for `acme.atlassian.net`). Resolve it in this order — stop at the first match:

1. **Cached value**: read `~/.claude/.creating-pr-config` (a simple `KEY=VALUE` file). If `JIRA_COMPANY=...` is set, use it.
2. **Repository hints**: search the repo for an existing Atlassian reference:
   ```bash
   grep -rEo '[a-z0-9-]+\.atlassian\.net' \
     --include='*.md' --include='*.yml' --include='*.yaml' \
     --include='*.json' --include='*.properties' . | head -5
   ```
   If a single distinct subdomain appears, use it.
3. **Recent PR descriptions**: `gh pr list --state all --limit 20 --json body | grep -Eo '[a-z0-9-]+\.atlassian\.net'`. If a single subdomain dominates, use it.
4. **Ask the user once** (interactive mode only): "Qual é o subdomínio Atlassian da sua empresa? (ex: `acme` para `acme.atlassian.net`)". After receiving an answer, persist it:
   ```bash
   mkdir -p ~/.claude && echo "JIRA_COMPANY={value}" >> ~/.claude/.creating-pr-config
   ```
5. **Autonomous mode fallback**: if no value can be inferred and questions are disabled, leave the placeholder `{{company_name}}` literally in the PR body and warn the user in the post-creation summary so they can edit it.

---

### Detecting base branches

This skill uses two base branches:
- **Diff base** (Step 1): the branch your feature branched off from. Detect via `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`, falling back to checking `git rev-parse --verify main` then `master`.
- **PR base** (Step 6): the target branch for the PR. Default to the same default branch unless the repo follows gitflow (presence of a `develop` branch — check with `git rev-parse --verify develop` — in which case target `develop`).

Never hardcode `master` or `develop`.

---

### Workflow

#### Step 1: Gather Git Information

First, detect the **diff base** (see "Detecting base branches" above). Store it as `$BASE`.

1. Get current branch name: `git branch --show-current`
2. Get commit diff summary: `git diff $BASE...HEAD --stat`
3. Get recent commit messages: `git log $BASE..HEAD --oneline`
4. Check if changes are pushed: `git status -sb`

#### Step 2: Analyze Changes
1. Read the modified files to understand what was changed
2. Identify the type of change (bug fix, feature, refactor, etc.)
3. Extract key changes and their impact
4. Determine affected components

#### Step 3: Interactive Questions

Use the `AskUserQuestion` tool to collect information. Ask questions **one at a time** for better UX.

**Question 1: PR Type**
```
Question: "Qual o tipo de mudança deste PR?"
Options:
- Bug fix - Correção que resolve problema sem quebrar funcionalidade
- Nova feature - Funcionalidade que adiciona capacidade ao sistema
- Breaking change - Mudança que quebra compatibilidade
- Refatoração - Melhoria de código sem alterar comportamento
- Configuração - Mudanças em config, properties, Docker
- Performance - Melhoria de performance
- Documentação - Apenas mudanças na documentação
MultiSelect: false
```

**Question 2: Jira Link Validation**
```
Question: "O link do Jira está correto? https://{{company_name}}.atlassian.net/browse/{BRANCH-NAME}"
Options:
- Sim, está correto
- Não, vou fornecer o link correto
MultiSelect: false
```

If "Não", ask follow-up question:
```
Question: "Qual é o link correto do Jira?"
(Use free text from "Other" option)
```

**Question 3: Additional Links**
```
Question: "Deseja adicionar links relacionados? (Selecione todos que se aplicam)"
Options:
- Chamado de banco
- Chamado de segurança
- Documentação técnica
- Link de design/mockup
- Nenhum adicional
MultiSelect: true
```

For each selected option (except "Nenhum adicional"), ask:
```
Question: "Cole o link para: {tipo_de_link}"
(Use free text from "Other" option)
```

**Question 4: Development Checklist**
```
Question: "Marque os itens do checklist de desenvolvimento que se aplicam:"
Options:
- Testes rodados localmente (unitário, E2E, integração)
- Código revisado linha por linha
- Logs estão consistentes (level correto)
- Dados sensíveis verificados (sem exposição)
- Variáveis externas criadas (secrets, kflags)
- Chamados executados (banco, SQS, segurança)
MultiSelect: true
```

**Question 5: Impact Sections**
```
Question: "Há impactos especiais a documentar?"
Options:
- Performance - Há impacto na performance
- Compatibilidade - Há quebras de compatibilidade
- Rollback - Procedimento de rollback não-padrão
- Nenhum impacto especial
MultiSelect: true
```

For each selected impact, ask for details:
```
Question: "Descreva o impacto de {tipo_impacto}:"
(Use free text from "Other" option)
```

**Question 6: Reviewer Notes**
```
Question: "Deseja adicionar pontos de atenção para o revisor?"
Options:
- Sim, vou adicionar pontos específicos
- Não, o PR é autoexplicativo
MultiSelect: false
```

If "Sim", ask:
```
Question: "Descreva os pontos de atenção para o revisor:"
(Use free text from "Other" option)
```

#### Step 4: Generate PR Classification

Based on branch name and changes, generate classification in format:
```
{tipo}({escopo}): {assunto}
```

Examples:
- `feat(PROJ-729): add support for store name in payment processing`
- `fix(PROJ-814): enhance error handling and observability in webhook processing`
- `refactor(PROJ-901): simplify payment validation logic`
- `perf(PROJ-732): optimize database queries in order processing`

**tipo options:**
- `feat` - Nova funcionalidade
- `fix` - Correção de bug
- `docs` - Apenas documentação
- `style` - Formatação, lint
- `refactor` - Refatoração sem mudança de comportamento
- `perf` - Melhoria de performance
- `test` - Adição/correção de testes
- `chore` - Tarefas de manutenção, build, CI/CD

#### Step 5: Generate PR Description

Read [assets/pull_request_template.md](assets/pull_request_template.md) for the canonical template structure, section format, and a complete filled-out example. The PR body MUST follow this template exactly.

Build the PR body following that template exactly. Fill each section with data collected from Steps 1-4:

- **Classificacao**: `{tipo}({escopo}): {assunto}` from Step 4
- **Descricao**: Generate from git diff and commit messages. Be concise.
- **Links e Referencias**: Jira link + any additional links from user answers
- **Tipo de Mudanca**: Mark checkboxes based on user selection
- **Checklist**: Mark checkboxes based on user answers
- **Impacto e Consideracoes**: Content from user answers, or defaults ("Sem impacto", "100% compativel", "Rollback seguro")
- **Para o Revisor**: Content from user answers or "N/A"

Append at the end:

```markdown
## Arquivos Modificados

```
{output of git diff --stat}
```

### Detalhes Tecnicos

{analyze changed files and provide bullet list of key changes with line numbers}
```

#### Step 6: Create PR

1. Detect the **PR base** branch (see "Detecting base branches" above). Store it as `$PR_BASE`.
2. Verify branch is pushed: Check `git status -sb` shows tracking info
3. If not pushed, ask user: "Branch não está no remote. Deseja fazer push agora?"
4. If yes: `git push -u origin {branch-name}`
5. Create PR: `gh pr create --base $PR_BASE --title "{title}" --body "{body}"`
6. Return PR URL to user

#### Step 7: Post-Creation Summary

Provide clear summary:
```
✅ PR #{number} criado com sucesso!

**URL:** {pr_url}

**Resumo:**
- Tipo: {tipo}
- Arquivos modificados: {count}
- Checklist completado: {marked_items}/{total_items}

**Próximos passos:**
1. Revisar o PR no GitHub
2. Solicitar revisores apropriados
3. Aguardar CI/CD passar
4. Merge após aprovação
```

---

## Important Guidelines

### DO:
- ✅ Ask questions **one at a time** using `AskUserQuestion` tool
- ✅ Use multiSelect: true only when multiple selections make sense
- ✅ Provide clear, concise option labels in Portuguese
- ✅ Generate smart defaults based on git history and code analysis
- ✅ Include file paths and line numbers in technical details
- ✅ Use emojis consistently with template (🏷️, 📝, 🎯, 🔄, 🧪, 🔍, 📋, 📊)
- ✅ Verify branch is pushed before creating PR
- ✅ Handle errors gracefully (e.g., branch not found, gh CLI not authenticated)

### DON'T:
- ❌ Ask all questions at once (overwhelming)
- ❌ Use technical jargon in questions - keep it simple
- ❌ Skip analysis of changed files
- ❌ Create PR without user confirmation
- ❌ Forget to add commit signature if not present
- ❌ Include excessive verbosity in descriptions (template warns against it)

---

## Error Handling

**Branch not pushed:**
```
⚠️ A branch {branch-name} não está no remote.
Deseja fazer push agora? (git push -u origin {branch-name})
```

**No changes committed:**
```
❌ Não há commits para criar PR.
Por favor, commit suas mudanças primeiro.
```

**gh CLI not authenticated:**
```
❌ GitHub CLI não está autenticado.
Execute: gh auth login
```

**PR already exists:**
```
ℹ️ Já existe um PR para esta branch: {existing_pr_url}
Deseja atualizar a descrição?
```

---

## Example Usage

**User:** `/creating-pull-request` ou "Crie um PR para esta branch"

**Skill Flow:**
1. Analisa branch PROJ-814
2. Identifica mudanças em 2 arquivos (error handling)
3. Pergunta tipo de mudança → User seleciona "Bug fix"
4. Valida Jira link → User confirma
5. Pergunta links adicionais → User seleciona "Nenhum"
6. Pergunta checklist → User marca 5/6 items
7. Pergunta impactos → User seleciona "Nenhum impacto especial"
8. Pergunta pontos de atenção → User adiciona notas
9. Gera classificação: `fix(PROJ-814): enhance error handling`
10. Cria PR com descrição completa
11. Retorna URL do PR #39

---

## Tips for Better PRs

- **Be concise:** Template warns against excessive verbosity
- **Focus on why:** Explain motivation, not just what changed
- **Add context:** Help reviewers understand business impact
- **Highlight risks:** Call out potential issues proactively
- **Test thoroughly:** Mark checklist items honestly
- **Think about rollback:** Always have a plan B

