# Mapeamento de Vulneráveis

Mapa interativo para apoiar a ação em eventos de alagamento: mostra onde moram pessoas que dependem de cuidado em casa (acamadas, com oxigênio, CPAP, diálise, traqueostomia, idosos com dificuldade de locomoção) e quais delas estão dentro de uma área suscetível a inundação.

> **Os dados desta demonstração são todos fictícios.** As áreas (uma grade inventada sobre a cidade), a mancha de inundação, as pessoas, os nomes e os endereços são sorteados por um script (`fonte/gerar_demo.R`) e não correspondem a pessoas, endereços, serviços ou estudos reais. **Só o mapa de fundo é real**: as ruas de Curitiba, do [OpenStreetMap](https://www.openstreetmap.org/copyright) (© colaboradores do OpenStreetMap). O único pedido à internet é o das imagens desse mapa de fundo; os dados das pessoas ficam na própria página.

**Ver a demonstração online:** https://douglasg1997.github.io/portfolio/mapa-vulneraveis-alagamento/

Para rodar no seu computador, abra [`index.html`](index.html) por um servidor local (por exemplo `python -m http.server` na pasta do projeto). Aberto direto do arquivo, o OpenStreetMap recusa os pedidos e só aparece a opção "sem mapa de fundo".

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

- **HTML, CSS e JavaScript puros**, com [Leaflet](https://leafletjs.com) 1.9.4 (licença BSD-2, em `fonte/leaflet/`). Sem framework. A única dependência externa em tempo de execução é o mapa de fundo.
- **Desempenho com milhares de pontos:** os ícones são desenhados em canvas e cada combinação de forma, cor e símbolo vira uma "figurinha" em cache, colada com `drawImage` (um redesenho completo caiu de ~300 ms para ~9 ms). Quadros por cima do mapa não usam desfoque, que pesa na placa de vídeo.
- **Acessibilidade:** foco visível, rótulos e papéis ARIA na busca (combobox) e nos balões, cor nunca sozinha (cada grupo tem um desenho), `prefers-reduced-motion` desliga as animações.
- **Dados em R:** `fonte/gerar_demo.R` (base R + `jsonlite`) sorteia uma grade de áreas recortada num oval sobre a cidade, uma faixa sinuosa para a mancha de inundação (que não segue nenhum rio real), prédios com vários moradores e pessoas com grupos de risco, e monta o `index.html` a partir do modelo.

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

Mapa de fundo: © colaboradores do [OpenStreetMap](https://www.openstreetmap.org/copyright) (dados sob licença ODbL; as imagens seguem a [política de uso de tiles](https://operations.osmfoundation.org/policies/tiles/) do projeto, e esta demonstração é de baixo tráfego).

Mapa interativo: [Leaflet](https://leafletjs.com) (© Volodymyr Agafonkin, © CloudMade, BSD-2-Clause; texto da licença em `fonte/leaflet/LICENSE`).
