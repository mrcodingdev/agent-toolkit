# Comparação de 13 candidatas com o hub

## Método

Li as instruções originais nos commits ligados abaixo, sem incorporar configurações, hooks ou outros componentes dos repositórios candidatos. Para cada comparação, apliquei os dois roteiros ao mesmo caso em uma simulação de mesa. Comparei as decisões e verificações previstas. As simulações foram conduzidas pelo mesmo avaliador, em leitura. Elas sustentam as adaptações pontuais abaixo. Uma escolha geral entre ferramentas exigiria execução independente e amostras adicionais.

Critérios comuns para incorporar uma prática: resolver uma omissão observável no caso, preservar as restrições do hub e caber na skill existente. Cada caso tem um resultado verificável descrito na última coluna.

## Documentos e diagramas

| Candidata e revisão | Caso e resultado da simulação | Decisão no hub |
|---|---|---|
| [PPT Master](https://github.com/hugohe3/ppt-master/blob/63a03673d5c3/skills/ppt-master/SKILL.md) | Um relatório fictício cita 24 de 30 pedidos no prazo em outubro e exclui cancelamentos. O fluxo original estrutura o argumento e as relações antes do desenho. OfficeCLI já pede gráfico adequado, slide editável e QA, mas permite montar a página sem explicitar o vínculo com a fonte. | O roteiro agora associa mensagem e fonte por slide e confere que 24 de 30, outubro e a exclusão aparecem corretamente. Se o gráfico precisar ser atualizado, verifica os dados editáveis no PPTX. |
| [Diagram Design](https://github.com/cathrynlavery/diagram-design/blob/b228c5d77794/skills/diagram-design/SKILL.md) | Fluxo de compra até o cupom, em figura para documento, com saída condicional. Archify prevê SVG e teste em escala. Diagram Design leva a conferir hierarquia e o significado de cada linha. A interação da versão HTML pode esconder a condição na versão exportada. | O Archify mantém o caminho interativo e agora exige que a figura estática ou sua legenda exponha direção e condição, legíveis no tamanho final. |

## Interface

Caso comum para as três comparações. Uma tela administrativa de pedidos tem estado vazio, erro de carregamento e um filtro usado também em outra tela. A equipe pediu refinamento em celular e preservação dos tokens existentes.

| Candidata e revisão | Resultado da simulação | Decisão no hub |
|---|---|---|
| [Taste](https://github.com/Leonxlnx/taste-skill/blob/d1a2bb41d927/skills/taste-skill/SKILL.md) | O fluxo original dá mais estrutura a um teste visual no navegador. A revisão local já testa responsividade e estados. Comparar capturas com dados ou tela diferentes dificulta detectar uma regressão no filtro. | Em `web-quality-skills`, o antes e depois usa os mesmos casos, dados, dimensões e tema. |
| [Impeccable](https://github.com/pbakaus/impeccable/blob/9e460a87ef33/.agents/skills/impeccable/SKILL.md) | Distinguir uma tela para operar de uma página para persuadir orienta decisões diferentes de hierarquia. A engenharia frontend local já preserva o design system e cobre estados. | Em `frontend-ui-engineering`, identificar o propósito da superfície antes de redesenhar e preservar a identidade no refinamento. No caso, o filtro continua fácil de localizar e usar. |
| [UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/b73ee96f8d4f/.claude/skills/ui-ux-pro-max/SKILL.md) | O padrão global com exceções por página distingue o que muda localmente. O hub já tem três camadas de tokens. Faltava pedir uma checagem explícita do filtro compartilhado fora da tela alterada. | A referência de `design-system` agora registra motivo e escopo da exceção, e manda conferir a tela alterada e outra que consome o token. |

## Engenharia e retomada

Caso comum para os métodos. Em um fluxo fictício de cancelamento, operador e sistema usam a palavra “cancelado” para estados diferentes. A mudança passa por UI e API em dois incrementos. Um teste passou antes da alteração do contrato e um checkpoint mais novo veio de uma branch irmã.

| Candidata e revisão | Resultado da simulação | Decisão no hub |
|---|---|---|
| [Superpowers](https://github.com/obra/superpowers/blob/22f0b463e7a5/skills/verification-before-completion/SKILL.md) | A skill original exige evidência atual antes de afirmar conclusão. O Método Fundido já exige rodar testes e registrar evidências. A aprovação anterior do teste perde validade quando muda o contrato que ele exercita. | Repetir a verificação que ficou inválida e registrar falhas e casos ignorados. |
| [Matt Pocock Skills](https://github.com/mattpocock/skills/blob/6f7f7831a625/skills/engineering/domain-modeling/SKILL.md) | O roteiro de domínio expõe o conflito entre palavra usada na interface, glossário e código. A especificação local pede premissas e critérios, mas não orienta como resolver o termo ambíguo. | Expor a divergência com um caso de fronteira, confirmar o significado e reutilizá-lo no aceite. Exemplo de pergunta: um cancelamento solicitado já libera a reserva ou só depois da confirmação? |
| [gstack](https://github.com/garrytan/gstack/blob/e6dd567349e8/context-restore/SKILL.md) | O fluxo original prefere o checkpoint da branch atual. No caso, abrir só o mais recente por data recuperaria a branch errada. A revisão de escopo do gstack já tem equivalente na disciplina de incrementos do hub. | Preferir o registro do projeto e da revisão ou branch atual, verificando contexto antes de aproveitar outra branch. |
| [BMAD Method](https://github.com/bmad-code-org/BMAD-METHOD/blob/e435a22574fe/skills/method/bmad-architecture/SKILL.md) | O roteiro de arquitetura explicita o que uma decisão vincula e que divergência evita. O Método Fundido já registra contratos, e a skill de ADRs já registra motivos. O ganho é ligar a decisão transversal ao contrato antes de integrar. | Em `spec-driven-development`, dizer qual contrato a decisão estabelece e qual divergência evita. No caso, UI e API usam o mesmo estado para liberar a reserva. |
| [GSD Core](https://github.com/open-gsd/gsd-core/blob/935b48ba8d34/pi/package-skills/gsd-audit-milestone/SKILL.md) | O roteiro cobra evidência de cobertura e integração entre fases. A validação por incremento poderia passar nos dois componentes e deixar a ligação entre eles sem evidência. | Relacionar critérios a verificações executadas e conferir a integração pelo ponto de entrada do usuário. |
| [Claude-Mem](https://github.com/thedotmack/claude-mem/blob/3dda0f278291/plugin/skills/mem-search/SKILL.md) | O processo de pesquisa abre índice, cronologia e observações selecionadas. A memória local já tem essas camadas. A distinção útil é abrir os registros próximos pelo ID e carregar o detalhe da decisão que precisa ser tomada agora. | A regra de recuperação em `progressive-agent-memory` explicita essa seleção. O serviço de captura automática exige avaliação própria. |

## Texto

| Candidata e revisão | Caso e resultado da simulação | Decisão no hub |
|---|---|---|
| [Humanizer](https://github.com/blader/humanizer/blob/a32f24407364/SKILL.md) | Enxugar “De modo geral, até 3 exportações por dia são gratuitas, exceto no plano anual”. Cortar o início preserva o sentido. Cortar “até” ou “exceto” cria outro compromisso. A versão original também permite enriquecer com detalhe ausente da base. | Em `shuorenhua`, conferir quantificadores, prazos e condições depois dos cortes. Detalhes vêm da fonte. |
| [I Have ADHD](https://github.com/ayghri/i-have-adhd/blob/f3e783bae5f4/skills/i-have-adhd/SKILL.md) | Transformar um aviso longo em instruções de exportação. A conclusão primeiro já existe em `attention-span`. Um passo por ação melhora a execução, desde que permaneça o aviso de salvar as mudanças antes. | Aplicar a estrutura em `paperthin` quando o texto for de execução. Para uma pergunta informativa, abrir com a resposta. |

## Validação local

No teste de saída com o caso fictício de um slide, usei OfficeCLI 1.0.163 e o exportador original do PPT Master em modo rápido, em ambiente temporário. Ambos geraram quatro formas nativas de PowerPoint. A inspeção do XML confirmou os três textos esperados, o rodapé com fonte e zero imagens achatadas em cada slide. O verificador de SVG do PPT Master passou com cinco avisos de autoria. Essa checagem cobre objetos simples e texto. A comparação não mediu criação do roteiro completo, renderização no PowerPoint, gráficos com dados editáveis nem tempo de retrabalho.

Conferi a integridade dos dez pacotes alterados contra o catálogo. Em projetos temporários, o `-Apply` projetou nove deles nos layouts do Codex e do Claude Code pelos kits Núcleo, Interface, Código, Texto e Mapas e diagramas. A skill `officecli-pptx` foi verificada no hub e o executável foi usado no teste de PPTX. O perfil pessoal contém cópia homônima e gera bloqueio de projeção no kit Documentos. A descoberta dentro dos clientes segue pendente.

O validador de skills rejeita a chave `argument-hint` que já constava no frontmatter de `design-system`. A configuração foi preservada e o YAML foi validado separadamente.

## Candidatas para uma próxima decisão

Graphify ou Understand Anything para mapas de código. HyperFrames ou OpenMontage para vídeo. Skills da Anthropic para PDF. Headroom ou Caveman para compressão. Agent Reach ou Last 30 Days para pesquisa em plataformas específicas. Marketing Skills para páginas públicas e analytics.
