# Avaliação de vídeo, PDF, compressão, pesquisa e marketing

## Vídeo

| Ferramenta | Integração com Codex | Decisão |
|---|---|---|
| [HyperFrames 0.9.98](https://github.com/heygen-com/hyperframes/blob/7dfe2c2d508ca461f5047057bb01775223370b8c/docs/guides/with-codex.mdx) | Há plugin oficial e fluxo pelo CLI. No Windows, o piloto rodou com Node.js 24.19.0, Chrome, FFmpeg e FFprobe. | O kit opt-in `video` leva um roteiro curto do hub para compor, checar e renderizar localmente. A instalação da skill e a dependência do renderizador são passos distintos. |
| [OpenMontage](https://github.com/OpenMontageInc/OpenMontage/blob/2e003e65fa99a0f329478a2c1cdcf26bc481933a/README.md) | O repositório tem instruções para Codex e Windows, skills por etapa, ferramentas Python e interface Backlot. O setup inclui um compositor Remotion em Node. O próprio OpenMontage usa HyperFrames como opção de render. TTS offline é opcional e outros fluxos podem depender de provedores. | Candidato para produção com storyboard, mídia, locução e aprovações de várias etapas. Fica fora do primeiro kit. A investigação foi de código e documentação. O pipeline completo em Windows não foi executado. |

O `-Apply` projetou a skill de vídeo para projetos temporários nos dois layouts. O Codex CLI listou a skill no prompt renderizado com um perfil temporário. A descoberta no Claude Code e no seletor do Desktop não foi testada. O piloto do renderizador, separado da descoberta, passou no `check` e produziu um MP4 H.264 de 2 segundos, 640 × 360, 24 fps. Conferi metadados e um quadro. Era um cartão estático sem áudio, portanto animações, cortes, sincronia e legendas continuam sem ensaio. O render foi local e o compilador buscou fontes do Google e gravou a cópia em cache durante o teste.

## PDF

A [skill de PDF da Anthropic](https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/pdf) inclui receitas de extração, operações de páginas e um caminho explícito para formulários sem campos. Ela inspeciona primeiro se há campos interativos. Em formulários estáticos, procura as coordenadas de rótulos e linhas na estrutura do PDF antes de recorrer à imagem. Depois propõe validar as caixas na página renderizada.

A skill nativa do Codex cobre extração, renderização e geração. Para AcroForms, verifica árvore de campos, widgets, valores e aparência separadamente. Em dois PDFs fictícios, gerei e renderizei um formulário estático e outro com AcroForm. O formulário interativo preenchido manteve o valor no campo e no widget, com aparência disponível. O estático confirmou ausência de campos e widgets. Os dois arquivos de origem permaneceram intactos. A aplicação das anotações da Anthropic e a validação das caixas não foram executadas.

**Decisão:** manter a skill nativa no Codex. Para formulários estáticos, incorporar ao roteiro de trabalho a triagem por estrutura, as coordenadas ancoradas nos rótulos e a conferência visual final, preservando o PDF de origem. Isso fica como referência sob demanda. Para um projeto que precise desse mesmo fluxo no Claude Code, as receitas e scripts da Anthropic podem ser avaliados como skill de projeto. A licença do diretório PDF analisado é Apache-2.0.

## Compressão e memória

| Ferramenta | Comparação | Decisão |
|---|---|---|
| [Headroom 0.45.0](https://github.com/headroomlabs-ai/headroom/blob/c9d7eae7e6254ff9864f1c1bd505ae1e37adca31/skills/headroom/SKILL.md) | Biblioteca de compressão de entradas com modos de integração por proxy e MCP. O modo local da biblioteca foi executado com `HEADROOM_OFFLINE=1` sobre logs fictícios. Seu estimador marcou 6.078 → 217 tokens. Timeout, erro, rollback e código de saída continuaram no texto compactado, mas o primeiro status 503 desapareceu dele. O teste não verificou a recuperação dessa linha pelo cache. | Adequado para novos pilotos com saídas volumosas, medindo retenção e recuperação. A compressão de entradas cumpre função diferente da memória entre sessões. |
| [Caveman](https://github.com/JuliusBrussee/caveman/tree/e74a11ccdb38b98d15c9f9545787c907dd15f0ab) | A skill de voz encurta respostas, com sobreposição a `paperthin` e `attention-span`. O motor separado trata entradas e oferece recuperação. A integração por hooks e o modo que envolve a execução do agente ampliam a superfície que precisa ser validada. | Preservar a edição de texto atual. O proxy e a alegação de economia em Codex ficaram sem execução. |

No mesmo caso, um resumo por contagem e exceções preservou quatro linhas decisivas, reduzindo de 20.140 para 170 caracteres. Caracteres e tokens são medidas distintas. Adicionei a `progressive-agent-memory` a regra de preservar o original, conferir a primeira ocorrência relevante e voltar à fonte quando a ordem ou uma exceção importar. A mudança independe dos dois motores.

## Pesquisa pública

- [Agent Reach](https://github.com/Panniantong/Agent-Reach/blob/8d9ecc1f5521fe7d223cde782aaa4005695e2671/docs/README_en.md) acrescenta acesso por plataforma via CLI ou MCP. A documentação lista caminhos para GitHub, vídeo e web, além de canais opcionais com requisitos próprios. Faz sentido quando há um link conhecido ou uma plataforma indispensável que a ferramenta atual não cobre. Primeiro piloto sugerido: extrair e citar a transcrição pública de um vídeo com URL conhecida.
- [Last 30 Days](https://github.com/mvanhorn/last30days-skill/tree/ed7ec6752b766ea3eb62239b374900764e9b5453/skills/last30days) acrescenta síntese de tendências recentes com datas, agrupamento, fontes e indicação de evidência fraca. O repositório tem manifesto para Codex, e o CLI exige Python 3.12+. Algumas fontes dependem de configuração ou acesso adicional. Primeiro piloto sugerido: produzir um panorama curto sobre adoção de um recurso, usando fontes públicas e sem sessão de navegador. Deduplicar republicações, distinguir discussão recente de documentação oficial e registrar fontes indisponíveis.

**Decisão:** Last 30 Days para descobrir sinais recentes. Agent Reach para recuperar uma fonte específica. `docs-researcher` continua responsável pela confirmação em fontes primárias. A avaliação foi documental. Os conectores não foram instalados nem acionados nesta rodada.

## Marketing

O [conjunto Marketing Skills](https://github.com/coreyhaines31/marketingskills/tree/8fd2fcade2fd6629026e9dfe6d133b55b36968b9/skills) traz uma skill de CRO para objetivo de conversão, origem do público e pontos de atrito. A skill de Analytics liga cada evento a uma pergunta, trata duplicatas e pede verificação da coleta. Copywriting ajuda com mensagem por público e checagem de alegações. SEO técnico e revisão de texto já têm cobertura parcial no hub.

O [handoff de Analytics do MrStock](C:/xampp/htdocs/MrStock/docs/handoffs/2026-11-25-02-analytics/entrega-r1.md) dá um caso concreto. A necessidade futura seria formular uma pergunta de conversão antes de instrumentar qualquer evento novo. Um bom ensaio usaria uma cópia da página pública, um objetivo primário, eventos associados à decisão e uma validação simulada com consentimento, revogação e deduplicação. O código do MrStock e a coleta real ficaram fora da rodada. **Decisão:** começar por CRO e Analytics quando houver um projeto público com esse objetivo. Copywriting entra como referência para uma peça específica.

## Decisões após os pilotos

- **Vídeo:** manter HyperFrames no kit opcional `video`. O piloto posterior gerou um MP4 de 18 segundos em 720p e 24 fps, com duas cenas, transição e legendas visuais. O verificador passou com avisos de ritmo e ausência de áudio. O Codex CLI encontrou a skill no projeto de teste. Áudio e descoberta nos outros clientes seguem como verificações opcionais conforme o uso.
- **Pesquisa:** manter `search-first`, o `docs-researcher` e a busca atual. Duas execuções de Last 30 Days com fontes públicas e sem credenciais retornaram zero itens para o tema HyperFrames. A busca direta encontrou a release, o guia para Codex e exemplos do mantenedor. Agent Reach continua como opção para uma fonte específica que a busca atual não alcance.
- **Marketing:** incorporar [o roteiro de conversão e medição](../skills/web-quality-skills/references/conversao-e-medicao.md) à skill de qualidade web. Na cópia da página pública, dois cliques consentidos produziram um evento simulado. Recusa e revogação mantiveram a medição desativada. A conversão real ficou sem medição.
- **PDF e contexto:** manter a skill nativa de PDF do Codex e a prática de preservar o log original em `progressive-agent-memory`. O fluxo de formulário PDF estático continua como referência para uso sob demanda. Headroom e Caveman ficam em avaliação se saídas grandes voltarem a ser um problema recorrente.

## Verificações locais adicionais

- **HyperFrames:** MP4 H.264 com faixa AAC, 18 segundos, 1280 × 720 e 432 quadros. Os pulsos sintéticos apareceram em 1,000 e 9,000 segundos, nos intervalos das respectivas legendas. Conferi visualmente os quadros em 1 e 9,2 segundos. O check passou com dois avisos de ritmo. Locução real e sincronia com fala ficaram fora do teste.
- **PDF estático:** a anotação FreeText gerada pelo script original da Anthropic ficou registrada nas coordenadas esperadas, mas não apareceu no renderizador usado. Uma sobreposição no conteúdo da página foi visível e extraível. A diferença de pixels ficou dentro do campo e o hash do original permaneceu igual. Se a anotação sumir no leitor de destino e a entrega puder ser estática, use uma sobreposição e renderize novamente.
- **Codex:** em instância isolada do app-server, a chamada `skills/list` retornou `video-hyperframes` habilitada no projeto de teste. O seletor visual do Desktop segue sem conferência.
- **Claude Code:** o executável 2.1.332, rodado com configuração temporária, retornou `search-first` e `video-hyperframes` na lista de comandos do projeto via SDK. O teste verificou a descoberta, sem enviar uma solicitação ao modelo.
