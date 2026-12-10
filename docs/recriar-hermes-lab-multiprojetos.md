# Recriar o Hermes Lab multiprojetos

Use este runbook após o [runbook da VM](https://github.com/infowest-systems/iw-hermes-lab/blob/main/docs/recriar-hermes-lab.md). O objetivo é recriar a infraestrutura compartilhada e validar dois projetos de teste independentes, partindo de um cadastro vazio. Crie ou clone os checkouts dos projetos em [`/home/iwadm/Work/<nome-do-projeto>`](organizacao-dos-projetos.md).

## 1. Fixar o baseline e obter os insumos

Na VM nova, confirme que o Hermes responde pelo bot de teste. Separe os componentes abaixo por fonte, revisão, SHA-256, dependências e caminho de instalação.

| Componente | Baseline observado | Papel |
| --- | --- | --- |
| Hermes Gateway e Factory Tasks | Plugin 0.2.2 e carregador Bridge v3 | Comandos Telegram e resolução de contratos |
| Contratos v1 | Um YAML por projeto | Repositório, Project, triagem, branch e política |
| Cadastro Telegram | `hermes-projetos.service`, pacote `hermes-projetos-v1.zip` | Broker de cadastro, caso a interface de cadastro também seja necessária |
| Discovery e Observer | Entradas do Reservation Service e Orchestrator indicadas nos drop-ins efetivos | Descobrir e registrar observações |
| Aprovação, gate e runner | Controller, relay e Operação15 conforme implantação | Aprovação, controle de execução e workspace |
| Publicador | Instalado e inativo no inventário | Publicação remota quando provisionada separadamente |

Obtenha os pacotes limpos, seus manifestos e as units/drop-ins sanitizados. Use os caminhos da VM nova. O instalador do ZIP de cadastro observado tem verificações ligadas ao ambiente original. Obtenha uma versão portável, com conta, caminhos e dependências revisados, antes de instalar esse broker. Os contratos podem ser provisionados diretamente enquanto o broker estiver pendente. Inicie com credenciais novas, sem bancos, aprovações nem workspaces antigos.

## 2. Preparar o Bridge e os contratos

Use uma conta de operador sem privilégios administrativos para o processo do gateway. Em Bash, defina `BRIDGE_ROOT`, `TASKS_ROOT` e `HERMES_CLI` como caminhos absolutos dos componentes verificados. Siga o lockfile da distribuição do Bridge. O bloco abaixo usa o `requirements.txt` do Bridge v3 quando esse for o manifesto fornecido.

```bash
set -euo pipefail
: "${BRIDGE_ROOT:?Informe o diretório do Bridge v3}"
: "${TASKS_ROOT:?Informe o diretório do Factory Tasks 0.2.2}"
: "${HERMES_CLI:?Informe o caminho do executável Hermes}"
test -f "$BRIDGE_ROOT/bridge/validate_config.py"
test -f "$BRIDGE_ROOT/requirements.txt"
test -x "$HERMES_CLI"
python3 -m venv "$BRIDGE_ROOT/.venv"
"$BRIDGE_ROOT/.venv/bin/python" -m pip install -r "$BRIDGE_ROOT/requirements.txt"
install -d -m 0700 "$BRIDGE_ROOT/config/projects"
```

Prepare dois repositórios e dois GitHub Projects de teste sob o mesmo proprietário de seus respectivos repositórios. Use um contrato por projeto em `$BRIDGE_ROOT/config/projects`. Salve o exemplo como `canario-a.yaml` e faça outra cópia para `canario-b.yaml`, com ID, nome, alias, repositório e número do Project distintos. Ajuste os valores fictícios aos recursos reais de teste. Os campos de triagem devem corresponder às opções e labels reais.

```yaml
schema_version: 1
project:
  id: canario-a
  name: Canário A
  enabled: true
github:
  repository: dono-teste/canario-a
  project_owner: dono-teste
  project_number: 101
tasks:
  approved_status: Ready
  executor: Hermes
  environment: DEV
  required_labels: [factory-ready]
  excluded_labels: ['needs:triage']
  statuses:
    backlog: Backlog
    ready: Ready
    running: In Progress
    review: In Review
    blocked: Blocked
    done: Done
telegram:
  aliases: [canario-a]
  confirm_before_create: true
  new_task_status: Backlog
git:
  base_branch: main
  pull_request_target: main
  branch_prefix: factory-
hermes:
  profile: canario-a
  board: canario-a
  runner_user: hermes-lab-runner
  toolsets: [terminal]
workspace:
  exclude: ['.git', '.env', 'node_modules']
  reject_symlinks: true
validation:
  commands: ['git diff --check']
execution:
  enabled: false
  max_concurrent_tasks: 1
publication:
  enabled: false
  create_pull_request: false
  auto_merge: false
  require_human_review: true
```

Para o canário B, use seu próprio profile e board. Ajuste `runner_user` à conta provisionada e mantenha diretórios e estado separados por projeto. Valide os dois contratos antes de conectar o gateway.

```bash
(cd "$BRIDGE_ROOT" && .venv/bin/python -m bridge.validate_config config/projects)
(cd "$TASKS_ROOT" && python3 -m unittest discover -s tests -v)
"$HERMES_CLI" plugins doctor "$TASKS_ROOT/plugin" --ci
```

## 3. Validar Telegram e roteamento

1. Instale o plugin revisado seguindo as instruções da sua distribuição. Rode `"$HERMES_CLI" plugins show hermes-factory-tasks` e confirme o carregamento no gateway.
2. Use `/factorywhoami` no chat privado do bot de teste. Preencha a configuração a partir de `$TASKS_ROOT/config/config.example.json` com o caminho absoluto de `bridge_root`, os IDs autorizados e `write_enabled: false`. Instale-a em `~/.config/hermes-factory-tasks/config.json` com modo `0600` e diretório `0700`.
3. Para contas GitHub de leitura restritas aos recursos de teste, execute `(cd "$TASKS_ROOT" && python3 -m tools.preflight_readonly)`. Compare os IDs e as opções com cada contrato. Mantenha o publicador inativo durante o teste.
4. No chat privado autorizado, envie `/factorytask canario-a | Tarefa A | Validar roteamento A | P2` e repita com `canario-b`. Confira que os IDs de rascunho são distintos e estão associados aos projetos corretos. A confirmação com `/factoryconfirm ID` deve manter a criação no GitHub bloqueada. Teste também um slug inexistente e um usuário de teste fora da allowlist.

## 4. Transcrever áudio do Telegram para instruções do Hermes

A configuração do gateway de usuário do lab tem STT habilitado, com provider local, modelo Whisper `small` e idioma `pt`. O inventário registra `faster-whisper 1.2.1` no runtime do gateway. Replique essa configuração na conta que roda o gateway.

O instalador atual da VM já inclui os dois extras do gateway. Em instalações anteriores com uv, confira ou atualize os extras com o bloco abaixo. Se a instalação usa outro ambiente, instale o extra `stt-whisper` com o mecanismo da própria distribuição, no mesmo runtime do gateway.

```bash
hermes_source="${hermes_source:-$HOME/.local/src/hermes-agent}"
uv sync --project "$hermes_source" --locked --python 3.14.7 \
  --no-dev --extra telegram --extra stt-whisper
"$hermes_source/.venv/bin/python" -c 'from importlib.metadata import version; print(version("faster-whisper"))'
```

Edite o arquivo `config.yaml` do perfil do gateway. No gateway de usuário padrão, fica em `~/.hermes/config.yaml`. Incorpore os campos abaixo ao bloco `stt` existente, preservando o restante do arquivo:

```yaml
stt:
  enabled: true
  provider: local
  language: pt
  local:
    model: small
    language: pt
```

O primeiro áudio pode exigir baixar os pesos do modelo com a conta do gateway. Reinicie o gateway de usuário depois de salvar:

```bash
systemctl --user restart hermes-gateway.service
systemctl --user is-active --quiet hermes-gateway.service
```

O gateway fornece a transcrição ao agente como texto da mensagem. Isso permite pedir uma ação em português por voz, dentro das ferramentas e permissões do agente. O caminho inspecionado acrescenta a transcrição ao texto da mensagem. O despacho direto de comandos de barra ditados, como `/factorytask`, não foi confirmado. Para acionar o handler de barra, use o comando digitado até validar um roteamento específico para voz. Permissões de projeto, confirmações do plugin e aprovações de execução continuam aplicáveis.

1. No chat privado do bot de teste, envie uma nota de voz dizendo “Diga o nome do projeto canário A e consulte o estado da tarefa de teste, em modo leitura”. Confira se a resposta identifica o projeto certo e se a ação corresponde ao pedido.
2. Repita com o canário B. Depois peça por voz uma nova tarefa com a escrita desabilitada e confirme que nenhuma issue foi criada. Se o agente só explicar o comando de barra, registre que a interpretação da mensagem funcionou e valide o handler digitando o comando.
3. Se o bot não interpretar o áudio, confira o bloco `stt` do perfil, o runtime do serviço e o acesso aos pesos. Consulte localmente `journalctl --user -u hermes-gateway.service -n 50 --no-pager` e registre somente resultados sanitizados. Valide com uma nota de voz nova após a correção.

## 5. Instalar o broker, discovery e observer

Para o broker de cadastro, use a unit revisada da distribuição portável. Confira a conta, o socket e as dependências antes de iniciar. Verifique também se o cadastro produz contratos no mesmo diretório lido pelo Bridge.

```bash
sudo systemd-analyze verify hermes-projetos.service
sudo systemctl daemon-reload
systemctl show hermes-projetos.service -p User -p Group -p Requires -p After
sudo systemctl start hermes-projetos.service
systemctl is-active --quiet hermes-projetos.service
```

Para Discovery e Observer, instale as units de usuário e drop-ins correspondentes ao baseline confirmado. Configure credencial somente leitura para os canários, diretórios de infraestrutura explícitos e bancos novos. Revise os caminhos efetivos localmente e valide os serviços oneshot antes de iniciar os timers.

```bash
systemctl --user daemon-reload
systemctl --user show hermes-factory-discovery.service hermes-factory-observer.service \
  -p WorkingDirectory -p DropInPaths
for unit in hermes-factory-observer.service hermes-factory-discovery.service; do
  systemctl --user start "$unit"
  test "$(systemctl --user show "$unit" -p Result --value)" = success
done
```

Confira o estado produzido por projeto. Uma tarefa de A jamais deve aparecer em B. Repita a leitura e verifique que a mesma tarefa não gerou registro duplicado. Depois habilite a periodicidade, se prevista no perfil da VM:

```bash
systemctl --user enable --now hermes-factory-discovery.timer hermes-factory-observer.timer
systemctl --user list-timers --all 'hermes-factory-*'
```

## 6. Recriar a memória da configuração com Graphify

O inventário registra `graphifyy 0.9.100` instalado via uv, com Python 3.12.3. A presença da ferramenta foi confirmada. A existência de um grafo anterior que cubra toda a configuração ainda precisa ser confirmada. Trate os documentos e manifestos versionados como fonte de verdade e o grafo como índice consultável pela IA.

Na conta que roda o Hermes, com o uv no PATH conforme o runbook da VM, instale a versão inventariada e registre a skill:

```bash
uv tool install --python /usr/bin/python3 'graphifyy==0.9.100'
"$HOME/.local/bin/graphify" --version
"$HOME/.local/bin/graphify" hermes install
test -s "$HOME/.hermes/skills/graphify/SKILL.md"
```

O bloco usa o Python de sistema do Ubuntu 24.04 e o diretório padrão de binários do uv. Se a conta usar outro caminho, ajuste os comandos e o PATH do Hermes antes de abrir uma nova sessão.

1. Monte um corpus de infraestrutura em uma pasta dedicada. Comece com os runbooks versionados. Inclua o inventário revisado, manifestos de versões e hashes, units e drop-ins sanitizados, configuração STT, modelos de contratos, fluxo de cadastro e políticas de aprovação e isolamento. Documente a origem, a revisão e a data de cada fonte, além das configurações efetivas ainda ausentes.
2. Exclua credenciais, `.env`, bancos, históricos de chat e dados de projetos. Confira também os artefatos gerados antes de compartilhá-los, pois podem reproduzir texto e caminhos das fontes.
3. Abra o Hermes com o diretório de trabalho no corpus. Peça à IA para usar a skill Graphify e execute `/graphify .` no contexto da skill para a extração completa, incluindo Markdown. Confirme que foram gerados `graphify-out/graph.json` e `graphify-out/GRAPH_REPORT.md` no corpus.
4. Use o relatório e consulte o grafo a partir da mesma pasta:

```bash
test -s graphify-out/graph.json
test -s graphify-out/GRAPH_REPORT.md
graphify query "Telegram transcrição Whisper" --graph graphify-out/graph.json
graphify query "Bridge projetos discovery observer" --graph graphify-out/graph.json
```

Confira se os resultados apontam para os documentos corretos. Se a busca textual não encontrar um termo, use `--seed` com um arquivo ou nó presente no grafo. Confirme no documento de origem qualquer vínculo inferido pelo extrator. A cobertura esperada inclui provisionamento da VM, STT, roteamento multiprojetos, discovery, aprovação e isolamento. Registre tópicos ausentes antes de aceitar a memória como completa.

Em cada mudança da configuração, atualize primeiro o documento de origem e depois rode `/graphify . --update` na skill para reprocessar o corpus. Use `graphify save-result --help` se precisar registrar perguntas úteis e correções em `graphify-out/memory/`. Se encontrar um grafo anterior, mantenha uma cópia do corpus versionado e dos artefatos sanitizados que correspondam à mesma revisão. Em uma VM limpa, regenere a partir dessas fontes ou restaure a cópia verificada e repita as consultas.

## 7. Validar isolamento e registrar o resultado

- Provisione os componentes de aprovação e execução da distribuição revisada de acordo com o [runbook da VM](https://github.com/infowest-systems/iw-hermes-lab/blob/main/docs/recriar-hermes-lab.md). Os contratos v1 validam cadastro e triagem com execução e publicação desabilitadas. Use o fluxo de aprovação da implantação para qualquer teste de execução autorizado.
- Verifique que o workspace, a identidade e o repositório estão vinculados ao projeto e à tarefa. Para um canário autorizado, use apenas uma tarefa local inofensiva em workspace descartável. Registre o bloqueio de solicitações sem aprovação, com aprovação expirada ou vinculada a outro projeto.
- Compare os resultados depois de reiniciar a VM de teste. Registre versões e hashes, dois projetos validados, estado do broker, serviços e timers, duração e pendências. Para parar a descoberta, execute `systemctl --user disable --now hermes-factory-discovery.timer hermes-factory-observer.timer`. Preserve o estado de diagnóstico.
- Classifique o resultado como **multiprojetos em leitura** quando roteamento, isolamento de cadastro e discovery tiverem sido comprovados. Use **Lab multiprojetos validado** somente após comprovar também os componentes de cadastro e o fluxo de aprovação e execução que fazem parte do baseline.

O modelo YAML foi revisado contra o carregador Bridge v3. A instalação e os testes de integração ainda precisam ser executados em uma VM limpa com os pacotes customizados confirmados.
