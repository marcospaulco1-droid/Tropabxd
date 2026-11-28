# VIctory CoolFox — NVIDIA Wave32

Repositório público da linha **CoolFox**, voltada a GPUs NVIDIA de 32 lanes.
O foco é corrigir streaming de texturas, água, materiais, iluminação e
estabilidade sem reduzir resolução, mip, geometria ou efeitos para maquiar FPS.

## Objetivo principal

O objetivo da CoolFox é alcançar, em hardware NVIDIA, a execução nativa do
perfil **Xbox Series X**: mesma classe de recursos visuais, materiais,
iluminação, água, geometria e comportamento de streaming, apresentada em
1920x1080 neste ambiente de teste. A meta de desempenho é aproximar 30 FPS
nativos com a imagem completa; frame generation, DLSS, redução interna de
resolução, de mip ou de efeitos não contam como conclusão desse objetivo.

## Estado atual

A referência visual é a CoolFox `d21fb693`. O inventário offline de shaders
conhecido está coberto e o cache/pipeline pode ser aquecido, mas ainda há:

- materiais que chegam tarde, mudam ou aparecem corrompidos;
- espuma, reflexos e blocos escuros na água;
- iluminação incompleta nos caminhos que dependem de BVH;
- frame time alto por residência de recursos e sincronização da memória do
  título.

Não prometemos ainda imagem equivalente ao console ou FPS final. Cada avanço
precisa ser reproduzível, visualmente inspecionado e medido com cache e PSOs
quentes.

## Ambiente de referência

| Item | Configuração atual |
| --- | --- |
| GPU | NVIDIA GeForce RTX 5070 Ti, 16 GB VRAM |
| CPU | AMD Ryzen 7 9800X3D |
| Memória | 64 GB RAM |
| Sistema | Windows 11 |
| Saída | 1920x1080, sem escala interna rebaixada |
| Caminho | NVIDIA Wave32, Series X. Framegen e DLSS existem no menu F7 e ficam desligados |
| Meta visual | materiais, iluminação e água estáveis antes de otimizar FPS |
| Meta de desempenho | aproximar 30 FPS nativos com a imagem completa |

## Meta da rodada atual

A próxima frente parte da base CoolFox e mede a sincronização de memória e a
residência que ainda atrasam texturas. O experimento recente de MinLOD foi
rejeitado: com shader/PSO quentes, ele piorou FPS e a fila de textura.

## Contribuição e revisão

- [Notas técnicas](docs/COOLFOX-NOTES.md)
- [Como contribuir](CONTRIBUTING.md)
- [Política de manutenção](docs/GOVERNANCA.md)

PRs devem conter uma hipótese por vez, testes, cache/PSO quentes, valores de
antes/depois e efeito visual. Todo PR é tratado com respeito, recebe retorno
objetivo e preserva crédito de autoria.

## Conteúdo permitido

Este repositório contém código, testes e documentos. Não envie dump, assets,
shader archives, bytecode, executáveis, caches, capturas, logs brutos,
caminhos locais, credenciais ou dados pessoais.

