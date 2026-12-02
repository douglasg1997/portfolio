# Mapa de Vulneráveis em Alagamento

Mapa interativo para apoiar a ação em eventos de alagamento: mostra onde moram pessoas que dependem de cuidado em casa (acamadas, com oxigênio, CPAP, diálise, traqueostomia, idosos com dificuldade de locomoção) e quais delas estão dentro de uma área suscetível a inundação.

> **Todos os dados desta demonstração são fictícios.** A "cidade", as áreas, as vias, a mancha de inundação, as pessoas, os nomes e os endereços são sorteados por um script (`fonte/gerar_demo.R`). Nenhuma pessoa, lugar ou base de dados real é usado, e o mapa não faz nenhum pedido à internet.

**Ver a demonstração online:** https://douglasg1997.github.io/portfolio/mapa-vulneraveis-alagamento/

Ou baixe o repositório e abra [`index.html`](index.html) no navegador (arquivo único, funciona sem internet).

![Visão geral](docs/visao-geral.jpg)

## O que o mapa faz

- **Gravidade por cor.** Vermelho escuro para os casos graves (oxigênio, CPAP/BiPAP, diálise), laranja para médios (traqueostomia, acamado persistente) e amarelo para leves (acamado recente, idoso com mobilidade reduzida, idoso domiciliado). O desenho dentro do pino mostra o grupo.
- **Pino com a ponta no endereço.** O anel azul marca quem está dentro da mancha de inundação; o anel areia marca o ponto selecionado.
- **Vários moradores no mesmo endereço.** Um selo mostra quantos são; ao tocar, eles se abrem em círculo ou espiral (com animação), sem se sobrepor.
- **Filtros.** Grupos de risco (com "Marcar todos"), classe de acamado, precisão da localização, distrito e área, e "só quem está na área de inundação". Visão separada para óbitos.
- **Busca de endereço** entre as pessoas que estão no mapa, com teclado (setas, Enter, Esc). A busca roda toda no navegador.
- **Popup em blocos**, com o código copiável, selos dos grupos, endereço e atendimento.
- **Lista de áreas** com contagem; tocar numa área filtra, tocar de novo remove o filtro.
- **Celular.** Mapa em tela cheia, controles recolhíveis e áreas de toque grandes.

![Laço de moradores e popup](docs/laco-e-popup.jpg)

## Como foi feito

- **HTML, CSS e JavaScript puros**, com [Leaflet](https://leafletjs.com) 1.9.4 (licença BSD-2, em `fonte/leaflet/`). Sem framework e sem dependências externas em tempo de execução.
- **Desempenho com milhares de pontos:** os ícones são desenhados em canvas e cada combinação de forma, cor e símbolo vira uma "figurinha" em cache, colada com `drawImage` (um redesenho completo caiu de ~300 ms para ~9 ms). Quadros por cima do mapa não usam desfoque, que pesa na placa de vídeo.
- **Acessibilidade:** foco visível, rótulos e papéis ARIA na busca (combobox) e nos balões, cor nunca sozinha (cada grupo tem um desenho), `prefers-reduced-motion` desliga as animações.
- **Dados em R:** `fonte/gerar_demo.R` (base R + `jsonlite`) sorteia uma grade de áreas, um "rio" para a mancha de inundação, prédios com vários moradores e pessoas com grupos de risco, e monta o `index.html` a partir do modelo.

![Celular](docs/celular.jpg)

## Estrutura

```
index.html              demonstração pronta (arquivo único)
fonte/
  modelo_mapa.html      modelo da página (layout, filtros, mapa, ícones)
  gerar_demo.R          gera os dados fictícios e monta o index.html
  leaflet/              Leaflet 1.9.4 e sua licença
docs/                   imagens deste README
```

## Gerar de novo

Precisa de R com o pacote `jsonlite`. Na pasta do projeto:

```
Rscript fonte/gerar_demo.R
```

A semente fixa (`set.seed(2026)`) faz o resultado sair igual a cada execução. Mude `N_VIVOS`, `N_OBITOS` e o tamanho da grade no topo do script para outros cenários.

## Créditos

Mapa interativo: [Leaflet](https://leafletjs.com) (© Volodymyr Agafonkin, © CloudMade, BSD-2-Clause; texto da licença em `fonte/leaflet/LICENSE`).
