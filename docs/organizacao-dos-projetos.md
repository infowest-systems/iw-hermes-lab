# Organização dos projetos

A raiz dos projetos é `/home/iwadm/Work`. Crie ou clone cada projeto nessa raiz, como `/home/iwadm/Work/<nome-do-projeto>`. Ao clonar a partir do diretório de outro projeto, passe o caminho absoluto de destino. Mantenha os worktrees existentes vinculados aos respectivos repositórios dentro de `Work`.

No Linux, use `Work` com W maiúsculo. É proibido criar ou clonar checkouts permanentes de projetos dentro de `/home/iwadm/Work/hermes-factory`. Os diretórios `config/projects/` dos componentes da Factory guardam contratos de cadastro, e `hermes-factory/workspaces/` guarda áreas de execução gerenciadas pela Factory.

## Clonar um projeto

Passe o destino absoluto mesmo quando o terminal estiver aberto no diretório de outro repositório. Se o destino já existir, verifique o checkout com `git -C "$destino" status --short --branch` antes de reutilizá-lo.

```bash
git clone https://github.com/reginaldo-teixeira-it/infowest-site.git /home/iwadm/Work/infowest-site
```

Para um projeto novo, crie seu diretório diretamente em `/home/iwadm/Work` e inicialize o Git nele. Os diretórios temporários de execução da Factory seguem a configuração de isolamento do runner.
