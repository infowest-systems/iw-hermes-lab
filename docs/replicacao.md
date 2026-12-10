# Replicar o Hermes Lab

Para executar a implantação com comandos, use o [runbook da VM](recriar-hermes-lab.md) e o [runbook multiprojetos](recriar-hermes-lab-multiprojetos.md).

## 1. Fixar o escopo e as fontes

1. Use o inventário de 10 de dezembro de 2026 como referência. Selecione o gateway, o modo de instalação, os plugins, o controller e as integrações necessários. O inventário encontrou variantes instaladas em paralelo.
2. Registre para cada componente a origem, a revisão ou versão, o checksum e as dependências. Para componentes customizados sem origem confirmada ou sem manifesto, obtenha um pacote reproduzível e revise a configuração efetiva em formato sanitizado.
3. Registre quais unidades devem subir no boot e a cadeia de dependências. Compare essa decisão com os estados ativo e habilitado observados na origem.

**Aceite.** Há um manifesto de versões, fontes e serviços com as lacunas resolvidas para o escopo escolhido.

## 2. Provisionar o sistema

1. Crie uma VM Ubuntu 24.04 LTS x86_64. Verifique arquitetura e distribuição com `uname -m` e `cat /etc/os-release`.
2. Confira armazenamento, resolução DNS e sincronização do relógio com `df -h`, `getent hosts` para os domínios autorizados e `timedatectl status`.
3. Instale os pacotes-base aprovados para Git, SSH, TLS, Python, ambientes virtuais e jq. Registre versões instaladas com `dpkg-query`.
4. Crie contas e grupos de serviço com os privilégios requeridos. Confirme as identidades com `getent passwd` e `id`. Prepare os diretórios de código, configuração, estado e sockets com os donos e modos definidos no manifesto. Inicialize os diretórios de estado vazios.

**Aceite.** A VM atende ao manifesto e cada serviço consegue acessar os diretórios de que precisa.

## 3. Instalar runtimes e componentes

1. Instale as versões aprovadas de Python e dos runtimes adicionais usados pelos componentes escolhidos. Instale Node e Docker rootless somente quando o escopo depender deles. Para Docker rootless, confirme as faixas subuid e subgid da conta e o funcionamento do socket dela.
2. Instale o Hermes em um ambiente novo a partir da revisão confirmada. Fixe o caminho do executável e do runtime nas unidades.
3. Instale plugins, bridge, controller, relay e outros componentes selecionados a partir de pacotes revisados. Valide hashes e execute os testes offline disponíveis.
4. Prepare unidades e drop-ins de acordo com as dependências reais. Execute `systemd-analyze verify` sobre os arquivos antes de ativá-los.

**Aceite.** Os componentes são localizáveis sob as contas corretas, os testes offline passam e as unidades são válidas.

## 4. Provisionar credenciais e ativar

1. Gere novas credenciais no provedor de cada integração. Injete-as no mecanismo de credenciais definido para cada serviço. Use um bot de teste com sua própria identidade e configure apenas um gateway como consumidor desse bot.
2. Ative os serviços na ordem das dependências confirmadas. Valide primeiro controller e IPC, depois relay e gateway, conforme os componentes instalados.
3. Verifique estado e logs das unidades com `systemctl status` e `journalctl -u`. Para unidades de usuário, faça as verificações no contexto da conta correspondente.
4. Faça um teste de mensagem no Telegram. Para integrações adicionais, use recursos de teste e valide as permissões antes da ativação de timers.

**Aceite.** O gateway responde com a identidade nova e os serviços e integrações selecionados funcionam no ambiente de teste.

## 5. Verificar reexecução e reinício

1. Reexecute o procedimento de instalação e confirme que configurações e credenciais provisionadas são preservadas.
2. Reinicie a VM de teste. Confirme o retorno das unidades previstas, os timers, sockets e a resposta do gateway.
3. Compare o inventário resultante com o manifesto. Registre diferenças aceitas, duração por etapa, evidências dos testes e como reverter a instalação.
4. Atualize este guia com os comandos testados e vincule o instalador quando ele puder ser executado de ponta a ponta.

**Aceite.** A instalação está documentada e foi repetida com sucesso em uma VM limpa.
