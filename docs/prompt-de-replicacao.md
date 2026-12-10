# Replicação do Hermes Lab em outra VM

## Instrução para o Hermes no Telegram

Execute o levantamento, produza a documentação e prepare um instalador reproduzível para recriar o Hermes Lab em uma VM limpa. Use o histórico de configuração ao qual você tem acesso e confronte-o com o estado atual da VM de origem. Faça a coleta em modo somente leitura. Registre lacunas e continue o trabalho que puder concluir.

### 1. Levantar o ambiente

- Consulte o histórico disponível no Telegram e no Hermes, os repositórios, commits, scripts e documentação local. Para cada item importante, registre a fonte e a versão ou revisão.
- Identifique requisitos da VM, distribuição, arquitetura, pacotes e versões, contas de serviço, diretórios e permissões, unidades e timers do systemd, plugins, gateway Telegram, transcrição de áudio, contratos e isolamento multiprojetos, índices Graphify, integrações GitHub e dependências externas.
- Confirme o que está ativo pela configuração efetiva e pelos serviços em execução. Registre candidatos, configurações antigas e divergências que afetam o escopo da réplica.
- Para credenciais e dados operacionais, documente apenas os nomes das variáveis, a forma de provisionamento e quem precisa fornecê-los. Exclua valores de tokens, chaves, backups brutos, logs com dados sensíveis e identificadores privados dos arquivos destinados ao GitHub.

### 2. Medir e decompor o trabalho

- Estime os tokens de entrada e saída por fase para duas abordagens: reconstrução assistida por IA a partir do histórico e execução do instalador pronto com eventual assistência de IA. Informe o modelo, o método de contagem, o total e as premissas. Use métricas reais da API quando disponíveis. Identifique estimativas e registre limites para o histórico que você não conseguiu acessar.
- Estime o tempo de preparação da VM, instalação, provisionamento de credenciais, configuração e verificação. Separe tempo ativo, espera externa e tempo total. Informe a faixa esperada, a referência de hardware e rede e quais tempos foram cronometrados.
- Liste tarefas e subtarefas em ordem de execução. Para cada uma, inclua dependências, se é manual ou automatizada, estimativas e critério de conclusão. Feche os totais considerando as etapas que podem ocorrer em paralelo.

### 3. Criar os artefatos de replicação

- Atualize o índice, o inventário sanitizado, as estimativas, os runbooks da VM e do Lab multiprojetos e o registro de validação. Mantenha instruções específicas para Telegram por voz e para regenerar a memória com Graphify.
- Gere `replicar-hermes-lab.sh` e documente como obtê-lo, quais parâmetros fornecer e como reexecutá-lo. Use as versões e revisões confirmadas. Faça o script verificar pré-requisitos, apresentar erros claros, preservar configurações locais em reexecuções e receber segredos externamente. Inclua um modo de pré-verificação sem alterações.
- Valide a sintaxe e a pré-verificação. Se houver uma VM descartável autorizada, execute a instalação, repita o script e valide os serviços, o funcionamento do gateway e um fluxo de teste autorizado das integrações. Registre resultados e duração observada. Sem VM de teste, indique explicitamente que a instalação completa e a paridade ainda precisam de validação.

### 4. Publicar e entregar

- Use o repositório GitHub `iw-hermes-lab` no proprietário confirmado para o lab. Se já existir, preserve o conteúdo e a visibilidade. O repositório atual é público por decisão do responsável. Publique somente material revisado para distribuição pública.
- Revise os arquivos destinados ao GitHub antes de publicar. Mantenha os Markdown e o instalador no repositório principal. Quando a wiki estiver inicializada, publique nela o índice e os guias solicitados, com links para os arquivos versionados. Verifique o conteúdo publicado e relate se o destino da wiki estiver indisponível.
- Responda no Telegram com os links da wiki e do script, os hashes dos commits, os totais de tokens por abordagem, a faixa de tempo, os testes executados e as pendências.

Considere a tarefa concluída quando os artefatos estiverem disponíveis nos destinos solicitados e a resposta do Telegram indicar o nível de validação alcançado e as lacunas restantes.
