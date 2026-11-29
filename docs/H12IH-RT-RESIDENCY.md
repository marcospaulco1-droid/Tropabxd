# H12ih — RT: residência antes de otimização de shader

## Evidência de partida

Run `20261128-161747` executou a CoolFox `67e921a1` em 1920×1080, Wave32,
com `VICTORY_BVH_BUILDER=1` e `VICTORY_ACTIVATE_RAYS=1`. O aquecimento já
estava completo: 25.985 hashes no cache, zero traduções no mundo e PSO zerado
5,8 s após a entrada.

O experimento único `VICTORY_WIDE_MERGE=1` foi refutado. Mesmo sem PSO na
fila, a mediana foi 2,1 FPS, GPU 185 ms, cópia de volta 95 ms e leitura da
memória do título 138,7 ms. A fila de texturas chegou a 19.108 slots, 18.250
aguardando memória. O log também mede 19.800 esperas para deixar memória da
placa residente, totalizando 7.184,5 ms desde o início.

## Hipótese

Com RT, o limitante já não é tradução de shader nem a biblioteca de PSOs. É a
residência dos heaps/materials que o caminho RT passa a exigir, junto de
cópias de volta que esperam esses heaps. A placa fica ociosa em parte do
quadro porque o host está aguardando memória e sincronização.

## Resultado de H12ih — `VICTORY_FILL_TITLE=1`

Run `20261128-162150`, também com RT/BVH ligados, foi encerrada manualmente
depois de 151 s no mundo. Ela já estava termicamente válida: 25.985 hashes
pré-compilados, zero traduções no mundo, PSO no máximo 2 e zerado em 5,6 s.

O preenchimento do título melhorou a passagem RT sem reduzir qualidade:

| Medida sem PSO pendente | H12ig (`WIDE_MERGE`) | H12ih (`FILL_TITLE`) |
| --- | ---: | ---: |
| FPS mediano | 2,1 | 4,0 |
| GPU | 185 ms | 58 ms |
| Cópia de volta | 95 ms | 79 ms |
| Leitura da memória do título | 138,7 ms | 70,5 ms |
| Slots de textura aguardando memória | 18.250 | 9.136 |

Portanto, `WIDE_MERGE=1` permanece rejeitado e `FILL_TITLE=1` é uma pista
promissora para repetir isoladamente. Ainda não é promoção: a imagem reportada
mantém sol preto e falhas de iluminação; a fila continua alta e a janela
encerrou antes da duração máxima.

## Próxima alteração permitida

Adicionar somente instrumentação por classe de heap ao caminho
`wait_resident`/criação de memória. Ela deve separar:

1. tempo para tornar heaps residentes;
2. memória solicitada por textura, buffer e estruturas RT;
3. espera causada por refresh/cópia, distinta da residência;
4. contagem de recursos já residentes reutilizados.

Não mudar resolução, mips, `STAGE=96`, `NO_WAIT`, `FILL`, água XOR, materiais,
Wave32 ou RT nesta etapa. `VICTORY_WAIT_RESIDENT=0` não é promoção visual: só
pode ser avaliado depois, numa candidata isolada e com essa telemetria.

## Próximo recorte

Com os descartes RT praticamente zerados em H12ih, investigar o sol preto como
um defeito de dados/iluminação, não como shader faltando. Correlacionar os
frames escuros com os alvos e com os avisos de recurso, descriptor ou shadow
do mesmo intervalo; só então criar uma candidata mínima. Em paralelo, repetir
`FILL_TITLE=1` numa mesma câmera de barco para confirmar que a queda de fila e
de cópia se mantém antes de torná-lo padrão da CoolFox.

## Critério

O gate offline exige build e testes sem regressão. Uma execução posterior só
vale se diminuir `waiting for their memory`, `title memory read` ou cópia de
volta, sem tela preta, texel corrompido, TDR, desligamento de RT ou perda de
qualidade.

## Resultado de H12ij — medição por família de alocação

Run `20261128-164023`, árvore de instrumentação `coolfoxresidency`, RT/BVH e
`FILL_TITLE=1`, 1920×1080, encerrada manualmente aos 157 s. Esta árvore ainda
traduziu 55 shaders durante a execução; portanto, os 4,7 fps medianos não são
uma comparação final de desempenho com H12ih.

A separação por família corrigiu a hipótese principal: textura não é a espera de
residência dominante. `texture resident` ficou entre 0,1 e 2,5 ms por frame,
enquanto buffers UAV chegaram a 132,7 ms em `MakeResident` e 178,6 ms no
mapeamento. A leitura da memória do título continuou em 72,3 ms e a cópia de
volta em 75 ms. A fila de textura ainda terminou com 6.074 slots esperando,
mas ela sozinha não explica os picos de vários segundos.

As capturas ainda mostram blocos pretos no exterior/água e um padrão de buffer
na pele em close de cutscene. O próximo passo é classificar os UAVs por origem
(shadow, cópia do título, indirect, transcode e depth twin) e atacar somente o
grupo caro. `VICTORY_WAIT_RESIDENT=0` continua proibido como promoção: o
histórico de device-loss exige uma candidata isolada depois dessa classificação.

## Resultado de H12ik — o produtor caro é `uav-indirect`

Run `20261128-171205`, árvore `coolfoxresidency@51566468`, RT/BVH e
`FILL_TITLE=1`, em 1920×1080. O aquecimento foi completo: 25.985/25.985
shaders, zero recusas, zero tradução durante a cena e nenhuma espera de PSO.
O fechamento manual aos 63 s deixa a mediana de 8,9 FPS apenas como amostra de
cena, não como promoção contra H12il.

A nova separação fecha a origem do custo: na última amostra, `uav-indirect`
fez 27,7 chamadas de residência/22,6 ms e 27,6 de mapeamento/9,8 ms por
quadro; upload e shared ficaram abaixo de 2,1 ms cada. Portanto, reduzir a
fila de shaders ou trocar mips não reduz este gargalo.

O código confirma o mecanismo: cada `HostList` mantém oito slots de batch
indireto, mas cria um novo buffer UAV ao excedê-los; a run criou muitas listas.
A próxima hipótese única deve reutilizar com segurança esses buffers/listas
somente depois da fence concluída, ou medir explicitamente a taxa de criação e
reuso antes de alterar o ciclo de vida. Não desligar `VICTORY_INDIRECT_BATCH`,
não desativar RT e não liberar recursos antes da fence.

Há uma segunda frente visual, ainda separada: os slots 110313–110315 foram
reenviados repetidamente porque mudaram logo após upload. Isso explica parte
dos texels/manchas que aparecem e somem, mas não deve ser misturado ao teste de
residência indireta. A fila continua alta (mediana de 15.107 slots aguardando
memória), mesmo sem qualquer shader ou PSO pendente.

## Auditoria Frame Generation do Victory-NVIDIA

O fork `trustno1-coder/VIctory-NVIDIA` não usa um simples present repetido:
ele integra NVIDIA Streamline em tempo de execução, entrega device/fila/swap
chain pelos proxies do Streamline e marca cor, profundidade e vetores de
movimento por frame. O menu F1 apenas controla essa pilha; os binários
`sl.interposer.dll`, plugins NGX/DLSS e a inicialização Streamline são
pré-requisitos reais.

O seletor F8 anterior não atende essa definição: ele não liga NGX nem altera
o render. Foi mantido fora do caminho medido e não será chamado de DLSS/FG.
A integração completa fica em candidata isolada, após a linha nativa ficar
estável: baixar/validar as DLLs em `D:\victory-data`, integrar o proxy e
executar primeiro o teste isolado de Streamline. O padrão do jogo continua
nativo, sem Frame Generation.

## Preparação H12im — integridade de alias atualizada

A primeira candidata de alias estava atrasada em relação à CoolFox atual e foi
refutada em imagem. A nova `wt-coolfox-aliaspin-current@f1ef4652` parte de
`67e921a1` e porta somente o reparo de vida útil: a textura fonte de uma view
alias recebe uma referência enquanto a cópia é gravada. Consultas que não
copiam agora usam `is_aliased`, para não criar e soltar uma referência extra.
O teste de regressão passa e a candidata tem cache/target próprios em `D:`.

Isso visa os avisos de slots cuja textura muda depois do upload e os blocos
pretos transitórios. Não é um ajuste de FPS, RT, resolução, mip ou Frame
Generation; o diagnóstico de residência indireta continua a trilha separada
para desempenho nativo.

## H12ip — ampliar com segurança os lotes indiretos

A telemetria quente de `20261128-180354` fecha a próxima hipótese sem misturar
qualidade: `uav-indirect-batch` foi a única família que apareceu por dezenas de
alocações residentes por quadro (tipicamente 40–44, com 14–23 ms de residência
e 5–10 ms de mapeamento). Texturas, upload e shared ficaram pequenos nessa
separação. Cada scratch atual comporta oito lotes de 256 registros de 32 bytes.

O caminho já implementa `VICTORY_INDIRECT_BATCH=2`: ele mantém juntos os
indiretos separados apenas por dispatches ainda não sincronizados, sem desligar
clamp, RT, mips, renderização nativa ou qualquer draw. A hipótese única é que
essa coalescência reduz a quantidade de scratch UAVs/listas novas e, com ela,
as chamadas de residência que atrasam cópia e apresentação.

Comparar contra o controle quente `20261128-174842`, em 1920×1080, RT/BVH/FILL
e cache íntegro, numa janela automática de 180 s. Aceite: zero traduções de
shader e PSOs sustentados depois da entrada; reduzir GPU/cópia de volta ou a
pressão `uav-indirect`, sem tela preta, TDR, perda de geometria, mudança de
resolução ou regressão evidente de água/pele. Se o agrupamento piorar a imagem
ou os tempos, removê-lo e voltar ao padrão `1`.

### Primeira passagem — ganho, mas ainda sem promoção

A run `20261128-181839` cumpriu a parte térmica: 25.985/25.985 shaders
pré-compilados, zero traduções no mundo, PSOs em zero desde a primeira amostra
e nenhuma recusa. Com apenas `VICTORY_INDIRECT_BATCH=2`, a mediana foi de
6,0 FPS contra 4,8 no controle `20261128-174842`; sem PSOs, 6,2 FPS. GPU caiu
de 76 para 57 ms, cópias de 37 para 32 ms e cópia-de-volta de 88 para 64 ms.
Também caíram fila indexada (10.714/10.459 para 9.205/8.999 slots/esperando),
clamps indiretos (930 para 138) e descritores dinâmicos (5.456 para 3.828).

Não é ainda uma vitória visual: houve oito avisos de quadro preto, inclusive
na transição de entrada, e a captura do mundo ainda mostra materiais em blocos.
As 31 mensagens de textura refeita, contra 80 no controle, são favoráveis mas
não bastam porque a câmera e o percurso não são idênticos. A próxima ação é
uma repetição quente idêntica, sem código ou switch novo; só ela decide se
`2` torna-se o padrão.

### Repetição quente — refutada para promoção

A repetição válida `20261128-182649` teve os mesmos 25.985/25.985 shaders
quentes e zero traduções, mas não repetiu o ganho: 4,9 FPS medianos, praticamente
o controle de 4,8, e 5,5 FPS sem PSOs contra 5,0. A fila mediana melhorou
moderadamente (9.469/8.651 slots/esperando contra 10.714/10.459), porém GPU
foi 62 ms, cópias 36 ms, volta 62 ms e `title memory read` 62,5 ms. A entrada
ainda teve PSOs por 17,5 s e uma amostra chegou a 4.164 ms de GPU.

A captura `frame-1600.png` evidencia que a integridade visual não é aceitável:
há blocos claros/corrompidos na boca e no pescoço. Logo, a queda de clamps e de
descritores não se converteu numa passagem estável nem corrige materiais. O
switch não vira padrão. A próxima hipótese volta à frente separada de alias de
textura, que é especificamente destinada a fontes que mudam após upload.

## H12im — pin de alias: reduz sinal, não repara a imagem

Com a candidata `f1ef4652`, teste unitário 1/1, cobertura 25.985/25.985 e
prebuild de PSOs sem trabalho pendente, a run interativa `20261128-184238` foi
limpa de compilação: cache 2.901/0, PSOs zero desde a primeira amostra e sem
TDR. Ela reduziu o aviso de textura escolhida que muda depois do upload de 80
para 21, logo protege uma classe real de alias.

Mesmo assim, o critério de promoção falhou. A fila aumentou para
12.772/12.436 slots/esperando memória (controle: 10.714/10.459), a mediana foi
4,2 FPS e `frame-1500.png` mantém uma faixa clara/corrompida no queixo e no
pescoço. A candidata não é a causa única dos blocos nem do atraso; fica fora da
base. A próxima frente mede o retorno/cópia e a residência restantes na
CoolFox base, mantendo 1920×1080, mips, Stage96 e o caminho `NO_WAIT/FILL`.
