---
name: video-hyperframes
description: Crie e valide vídeos locais em MP4 com composições HTML do HyperFrames. Use para apresentações curtas de produto, demonstrações e motion graphics em vídeo.
---

# Vídeo com HyperFrames

Use o CLI do HyperFrames com Node.js 22+, Chrome/Chromium e FFmpeg com FFprobe. A versão 0.9.98 é a referência validada deste kit. Confira o ambiente com `npx --no-install hyperframes doctor` a partir da pasta do projeto. Se o CLI estiver ausente e a tarefa incluir preparar o ambiente de vídeo, instale `hyperframes@0.9.98` como dependência de desenvolvimento do projeto. Consulte [o formato oficial](https://github.com/heygen-com/hyperframes/blob/7dfe2c2d508ca461f5047057bb01775223370b8c/skills/hyperframes/references/format.md) para convenções da composição. Mantenha o pacote e o lockfile no projeto de vídeo.

1. Defina duração, proporção, mensagem e materiais disponíveis. Faça um roteiro com os momentos do vídeo. Preserve a origem de imagens, fontes, áudio e afirmações.
2. Crie `index.html` com uma composição raiz, `data-composition-id`, `data-start="0"`, `data-duration`, `data-width` e `data-height`. Use `data-no-timeline` em cenas estáticas. Em cenas animadas, registre a timeline pausada pelo ID da composição em `window.__timelines`, para que o render avance por tempo e o mesmo quadro possa ser reproduzido. Use caminhos relativos para os recursos do projeto.
3. Rode `npx --no-install hyperframes check .` e corrija erros de compilação, runtime e layout. Faça um MP4 de teste com `npx --no-install hyperframes render . -o renders/previa.mp4 --quality draft`. Para a entrega, use a taxa de quadros e qualidade acordadas.
4. Confira duração e resolução do MP4 entregue com FFprobe. Inspecione quadros no início, durante transições e no final. Se houver áudio ou legendas, verifique inteligibilidade, sincronização e cortes. Entregue o MP4 e preserve a composição editável.

Use renderização local por padrão. Para trabalho que exija isolamento de rede, confira se fontes e recursos já estão disponíveis localmente. O compilador pode buscar fontes externas. Publicação, renderização em nuvem e uso de material privado em serviços externos dependem da autorização da tarefa.
