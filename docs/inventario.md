# Inventário de referência

Resumo da coleta de 10 de dezembro de 2026. O manifesto do arquivo entregue para a análise continha sete hashes conferidos. A configuração STT foi conferida separadamente no perfil do gateway de usuário.

| Camada | Referência observada | Evidência ou limite |
| --- | --- | --- |
| Host | Ubuntu 24.04.5 LTS x86_64, systemd 255, Python de sistema 3.12.3 | Relatório de base e lista de pacotes |
| Hermes | Revisão `d923a5eb487a17c0a68801bba9ef0f56c81040a8`, runtime Python 3.14.7, uv 0.12.3 | Metadados de instalação e checkout |
| Telegram | Gateway de usuário e STT local `small`, idioma `pt`, faster-whisper 1.2.1 | Snapshot das units, configuração STT e distribuições Python |
| Projetos | Contratos Bridge v3 do plugin Factory Tasks 0.2.2, broker de cadastro, Discovery e Observer | Manifests locais e propriedades das units |
| Aprovação e execução | Controller, relay, dispatcher, signer, health e componentes de Operação15 | Snapshot e índices de pacotes. Configuração efetiva e origem de partes customizadas precisam ser confirmadas |
| Memória | Graphify `graphifyy 0.9.100`, instalado como ferramenta uv | Versão e metadados. Cobertura de um grafo anterior ainda desconhecida |

O material bruto inclui evidências operacionais da VM de origem e deve permanecer no armazenamento autorizado. A reprodução usa pacotes verificados, configuração sanitizada e estado novo.
