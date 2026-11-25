---
name: creative-motion-engineering
description: Orienta microinterações, animação e movimento reduzido.
---

# Movimento de interface

- Defina o estado que precisa comunicar, como progresso, confirmação, expansão ou entrada de conteúdo. Preserve a ação principal, o foco e o estado final sem movimento.
- Prefira transições CSS para estados simples. Use uma biblioteca já presente no projeto para sequências, molas, rolagem coordenada ou SVG. Confirme a versão antes de escolher a API.
- Em microinterações, teste resposta ao teclado e toque. Em transições de página, teste resize, interrupção e desmontagem. Cancele timelines e observers quando o componente for removido.
- Respeite prefers-reduced-motion. Prefira opacity e transform quando servirem ao efeito. Confira comportamento sob carga, layout, responsividade e scroll em dispositivo representativo.
- Se adicionar contadores, confirme o valor final e evite anúncios repetidos a leitores de tela. Use o mesmo estado semântico para a apresentação animada e estática.
