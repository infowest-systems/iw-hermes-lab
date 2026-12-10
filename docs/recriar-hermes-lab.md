# Runbook para recriar o Hermes Lab em uma VM nova

## Instruções para a IA executora

Execute na VM de destino, com Ubuntu 24.04 LTS x86_64 e uma conta de operador com sudo. Confirme o destino com o responsável antes da primeira alteração. Execute os blocos em ordem, no mesmo Bash, interrompa a etapa se um comando falhar e registre os comandos e resultados sem credenciais. Use a conta de operador para o Hermes e sudo apenas nas operações de sistema.

O inventário de 10 de dezembro de 2026 identifica duas camadas. A primeira é o Hermes com gateway Telegram de usuário. A segunda contém serviços customizados do lab e exige um pacote de instalação com procedência e configuração confirmadas. Prossiga com a primeira camada se faltarem insumos para a segunda e reporte o que ficou pendente. Use um bot novo e estado inicial vazio.

## 1. Conferir a VM e instalar a base

```bash
set -euo pipefail
. /etc/os-release
test "$ID" = ubuntu
test "$VERSION_ID" = 24.04
test "$(uname -m)" = x86_64
test "$(id -u)" -ne 0
hostnamectl --static
id
df -h /
timedatectl status
sudo -v
```

Confira o hostname com o destino autorizado. Depois instale a base e registre as versões. Use os pacotes atualizados do Ubuntu 24.04.

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl git jq python3 python3-venv openssh-client
dpkg-query -W systemd ca-certificates curl git jq python3 python3-venv openssh-client
```

## 2. Instalar Hermes e dependências do Telegram

A revisão observada foi `d923a5eb487a17c0a68801bba9ef0f56c81040a8`. O gateway usava Python 3.14.7 e o inventário registrou uv 0.12.3. Disponibilize um binário uv 0.12.3 obtido de uma distribuição confiável para Linux x86_64, verificado contra o checksum oficial, e coloque-o no PATH do operador. Se a revisão ou o runtime estiverem indisponíveis, registre o erro e solicite a fonte ou versão substituta antes de alterar o baseline.

```bash
uv --version | awk '$1 == "uv" && $2 == "0.12.3" { found = 1 } END { exit !found }'
hermes_source="$HOME/.local/src/hermes-agent"
hermes_revision=d923a5eb487a17c0a68801bba9ef0f56c81040a8
hermes_upstream=https://github.com/NousResearch/hermes-agent.git
install -d -m 0755 "$HOME/.local/src"
if ! test -e "$hermes_source"; then
  git clone "$hermes_upstream" "$hermes_source"
fi
test "$(git -C "$hermes_source" remote get-url origin)" = "$hermes_upstream"
test -z "$(git -C "$hermes_source" status --porcelain)"
git -C "$hermes_source" fetch origin "$hermes_revision"
git -C "$hermes_source" checkout --detach "$hermes_revision"
test "$(git -C "$hermes_source" rev-parse HEAD)" = "$hermes_revision"

uv python install 3.14.7
uv sync --project "$hermes_source" --locked --python 3.14.7 --no-dev --extra telegram
hermes_cli="$hermes_source/.venv/bin/hermes"
"$hermes_source/.venv/bin/python" --version
"$hermes_cli" --help
"$hermes_cli" gateway --help
```

Instalação proposta a partir do lockfile da revisão. Compare o conjunto instalado com o inventário se o objetivo for reproduzir também os extras opcionais.

## 3. Configurar e testar o gateway

Rode os assistentes na sessão interativa do operador. Configure o provedor de modelo, um bot Telegram dedicado à VM e os usuários autorizados. Solicite ao operador que insira as credenciais diretamente na VM. Se os assistentes oferecerem migração, selecione uma instalação nova. Confirme que apenas este gateway usa o bot.

```bash
umask 077
"$hermes_cli" setup
"$hermes_cli" gateway setup
"$hermes_cli" gateway install
"$hermes_cli" gateway start
systemctl --user show hermes-gateway.service \
  -p ActiveState -p SubState -p UnitFileState -p FragmentPath
systemctl --user is-active --quiet hermes-gateway.service
```

A sequência usa as opções da CLI para o serviço de usuário. Se a revisão instalada indicar opções diferentes, consulte `gateway --help` e siga a documentação local da mesma revisão. Para iniciar o gateway também fora de uma sessão do operador, após validar o bot, execute:

```bash
sudo loginctl enable-linger "$(id -un)"
systemctl --user enable hermes-gateway.service
loginctl show-user "$(id -un)" -p Linger
systemctl --user is-enabled hermes-gateway.service
```

Envie uma mensagem de teste do usuário autorizado no Telegram e confirme a resposta. Examine erros localmente com `journalctl --user -u hermes-gateway.service -n 30 --no-pager` e registre apenas o resultado sanitizado.

## 4. Instalar a camada customizada do lab

Antes desta etapa, obtenha um pacote revisado com controller, relay, dispatcher, signer, health e plugin Factory Tasks 0.2.2, de acordo com o escopo escolhido. Se o escopo incluir Card15, Operação15, cadastro ou timers, inclua seus artefatos no mesmo manifesto. Exija os checksums, dependências fixadas, as units e drop-ins efetivos sanitizados, o mapeamento de contas/grupos, os paths de IPC e o esquema de configuração. O inventário registra ZIPs sem manifesto de dependências e configurações efetivas inacessíveis. Use o pacote correspondente à implantação confirmada. A presença de uma pasta local de preview não comprova que ela corresponde ao serviço ativo.

Para cada artefato, confira o manifesto de um fornecedor confiável. Em uma sessão de instalação, defina `LAB_BUNDLE` como o caminho absoluto da pasta de distribuição já extraída e revisada:

```bash
: "${LAB_BUNDLE:?Defina LAB_BUNDLE com o caminho da distribuição aprovada}"
test -f "$LAB_BUNDLE/SHA256SUMS"
(cd "$LAB_BUNDLE" && sha256sum --check --strict SHA256SUMS)
```

1. Crie as contas e grupos especificados, mantendo as contas de serviço separadas e com shell `/usr/sbin/nologin`. Use `getent passwd`, `getent group` e `id` para conferir o mapeamento. Os UID/GID numéricos da VM de origem são referência.
2. Instale código e configurações nos destinos do manifesto com `install`, definindo dono, grupo e modo explícitos. Crie os diretórios de estado e IPC novos conforme as units ou as regras tmpfiles revisadas. Preserve a configuração local em uma reexecução.
3. Instale cada serviço no runtime indicado no pacote. O controller e o gateway têm conjuntos Python distintos. Instale Docker rootless e Node apenas para os perfis que dependem deles.
4. Provisione credenciais novas nos mecanismos definidos pelas units. Confirme que o plugin é carregado pelo gateway selecionado em uma configuração de teste.
5. Compare a configuração efetiva das units instaladas com o manifesto. Aplique o bloco abaixo somente após instalar as quatro units correspondentes e seus drop-ins e conferir que os serviços e sockets de destino pertencem à VM nova.

```bash
sudo systemd-analyze verify \
  hermes-lab-controller.service hermes-lab-relay.service \
  hermes-lab-approval-dispatcher.service hermes-lab-approval-signer.service
sudo systemctl daemon-reload
for unit in hermes-lab-controller.service hermes-lab-relay.service \
  hermes-lab-approval-dispatcher.service hermes-lab-approval-signer.service; do
  systemctl show "$unit" -p User -p Group -p Requires -p After -p DropInPaths
done
```

Após conferir contas, dependências, credenciais e destinos, inicie e valide em ordem:

```bash
for unit in hermes-lab-controller.service hermes-lab-relay.service \
  hermes-lab-approval-dispatcher.service hermes-lab-approval-signer.service; do
  sudo systemctl start "$unit"
  systemctl is-active --quiet "$unit"
done
```

Se um serviço falhar, localize a falha no journal e interrompa a cadeia. Em seguida, use o manifesto do pacote para ativar health e os serviços opcionais. Para os timers, valide primeiro os serviços oneshot com recursos de teste. Configure o boot com base nas dependências verificadas. A VM original tinha unidades ativas porém desabilitadas e um gateway isolado habilitado porém inativo.

## 5. Aceitar a réplica e registrar a execução

- Confirme a versão Python, a revisão Hermes, o estado do gateway e uma resposta no Telegram.
- Na camada customizada, confira sockets e permissões, saúde dos serviços e testes de integração com identidades e recursos novos.
- Reexecute as etapas aplicáveis e confirme que configurações locais e credenciais permanecem intactas. Reinicie a VM em janela autorizada e confirme que as unidades previstas e o gateway voltam.
- Registre duração por etapa, versões, verificações, falhas e pendências. Classifique o resultado como **gateway validado**, **lab parcial** ou **lab completo validado** conforme o que foi efetivamente instalado e testado.

Este runbook foi elaborado a partir do inventário e da revisão local do código. A execução ponta a ponta em uma VM nova ainda precisa ser validada.
