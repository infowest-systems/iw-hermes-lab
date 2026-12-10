# Estimativas iniciais

Estimativas de planejamento baseadas no inventário de 10 de dezembro de 2026. Os tempos representam trabalho sequencial em uma VM Ubuntu 24.04 x86_64 com acesso administrativo, rede funcional e acesso às fontes. Nenhuma etapa foi cronometrada. Esperas por acesso, credenciais e empacotamento de fontes customizadas estão fora das faixas.

| Etapa | Tempo estimado | Dependência |
| --- | ---: | --- |
| Selecionar baseline e revisar fontes | 45–120 min | Inventário e acesso às fontes |
| Provisionar VM, pacotes, contas e diretórios | 30–75 min | Baseline |
| Instalar runtimes, Hermes e componentes | 30–90 min | VM e manifesto |
| Provisionar credenciais e ativar serviços | 30–90 min | Componentes instalados |
| Testar integrações, reexecutar e reiniciar | 45–120 min | Serviços ativos e recursos de teste |
| **Total sequencial** | **3 h–8 h 15 min** | |

O custo em tokens depende do modelo e do histórico incluído. Como referência de planejamento, o relatório principal tem cerca de 42 kB. Uma aproximação de 3–4 bytes por token dá 10,5–14 mil tokens para uma leitura integral desse arquivo. Isso não inclui os demais anexos, o histórico, as chamadas repetidas ou a resposta.

| Abordagem | Entrada estimada | Saída estimada | Total |
| --- | ---: | ---: | ---: |
| Reconstrução assistida com trechos do inventário, versões, unidades e revisão do guia | 18–35 mil | 4–10 mil | 22–45 mil |
| Execução de instalador pronto, sem IA | 0 | 0 | 0 |
| Execução de instalador pronto com diagnóstico pontual por IA | 2–6 mil | 0,5–2 mil | 2,5–8 mil |

As faixas acima são aproximações sem tokenizer ou telemetria de um modelo específico. Em um ensaio, registre o modelo, some tokens de entrada e saída por chamada e conte novamente o contexto reenviado. Registre separadamente dados em cache quando o provedor os reportar.

## Medição no primeiro ensaio

As faixas de tempo cobrem a implantação de referência com insumos disponíveis. Cronometre separadamente a validação multiprojetos, a transcrição e a geração do grafo. O custo da extração semântica do Graphify depende do corpus e do backend e permanece fora do total estimado.

| Fase assistida | Entrada estimada | Saída estimada |
| --- | ---: | ---: |
| Inventário, fontes e escopo | 10–18 mil | 1–3 mil |
| Configuração, comandos e revisão | 5–11 mil | 2–4 mil |
| Diagnóstico, validação e registro | 3–6 mil | 1–3 mil |

A cada fase, registre tempo ativo e tempo aguardando máquina, rede ou credenciais. Registre a data de início e a de término para apurar o tempo corrido quando houver etapas em paralelo. Os limites acima são premissas de orçamento, sujeitos à contagem observada em um ensaio.
