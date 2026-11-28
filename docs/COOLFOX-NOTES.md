# Estado e métricas da CoolFox

## Alvo e ambiente

CoolFox é a linha NVIDIA Wave32: RTX 5070 Ti 16 GB, Ryzen 7 9800X3D, 64 GB RAM,
Windows 11 e saída 1920x1080. Mantemos o caminho Series X e evitamos reduzir
internamente qualidade para melhorar números.

## Meta atual

Corrigir residência e sincronização de memória que deixam materiais tardios ou
corrompidos. Só depois da imagem estável atacamos a meta de 30 FPS nativos.

## Limites conhecidos

- Textura/material ainda pode chegar tarde devido a refreshes e memória do
  título.
- Água, espuma e reflexos requerem evidência por passe.
- Ray tracing sem BVH válido deixa luz/reflexo incompletos; não ativar builder
  Wave32 sem experimento isolado.

## Último resultado fechado

O MinLOD residente foi refutado em run quente: zero tradução dentro da cena e
fila de PSO zerada, mas 6,2 FPS contra 8,5 da base e backlog de textura maior.
Base mantida: `d21fb693`.

## Framegen e DLSS (opcionais, desligados na medição)

`F7` alterna: nativo, framegen, pedido de DLSS, os dois, e volta ao nativo.
`VICTORY_FRAMEGEN=1` e `VICTORY_DLSS=1` fazem o mesmo na abertura. Sem esses
valores, e sem apertar F7, nada muda.

Framegen mostra de novo a imagem que o título já apresentou. Não é Multi
Frame Generation da NVIDIA e não entra na mediana de FPS. O log nativo
continua um present do título; frames extras saem numa linha separada.

O pedido de DLSS não troca pixel. O runtime NGX não está ligado nesta árvore
(o SDK proprietário não entra no repositório). Não existe aqui um “DLSS 5”
que altere a imagem. Ligar o modo serve para quem acompanha o progresso e
quer o interruptor pronto; a meta de 30 FPS continua sendo present nativo.

Os testes do pipeline apagam as duas variáveis, salvo um `-Env` explícito
num teste manual.

## Protocolo

1. Uma hipótese por árvore commitada.
2. Aquecer todos os shaders e PSOs disponíveis.
3. Repetir cena já percorrida após variantes dinâmicas persistirem.
4. Comparar frame time, GPU, copy-back, fila de textura, leitura da memória do
   título, descartes e imagem.
5. Registrar: confirmada, refutada ou inconclusiva.

Nunca publique dump, asset, bytecode, captura, build, cache, log bruto ou
caminho local do jogo.

