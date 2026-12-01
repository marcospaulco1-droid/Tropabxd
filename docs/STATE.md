# STATE: estado atual do port (gerado)

Gerado por `state.ps1` em 01/12/2026 07:57:29. **Nao editar a mao**: rode `state.ps1`.
Decisoes e proximos passos: `docs\HIPOTESES.md`. O que falta trazer dos repositorios: `docs\UPSTREAM.md`.

## Arvores (`pipeline.ps1 -Tree <nome>`)

| arvore | o que e' | HEAD | pendencias | exe (sha256) | cache aquecido | programas emitidos offline | ultimo aquecimento (em cache / tentados) |
|---|---|---|---|---|---|---|---|
| `play` | main + wave64 EMULATE (bittertea) + nossos patches | `d8f835d2c GPU diagnostics: VICTORY_PRESENT_1440P stands in only while ...` | 0 | `277f15f633df` | sim | 22152 de 25334 | - |
| `testers` | branch fps-testers: r4tedx/integration/testers + nossos commits de FPS e pre-compilacao | `4ef684f82 Input diagnostics: VICTORY_KEYS presses its buttons on a con...` | 0 | `9233be4f796b` | chave estavel `src-e161f2cd33828812` (conferida pelo pipeline a cada run) | 25061 de 25761 | 25032 / 25985 |
| `cand` | branch fps-merged: fps-testers + r4tedx/testers/indirect-wave-dispatch (H11: o jogo encerra aos 3-9 s de mundo) | `07318f328 Input diagnostics: VICTORY_KEYS presses its buttons on a con...` | 0 | `d9bfd315c550` | chave estavel `src-d9aed24c54037e70` (conferida pelo pipeline a cada run) | 25421 de 25794 | 25391 / 25985 |
| `fx` | branch fx-main: fork fxceless/victory-fork (main + ~37 mil linhas; README dele: prologo com textura e sol, 2,5-4 fps numa RTX 4070) | `9d56b8316 gpu: port depth-shaded ambient light fallback from Belobug (...` | 0 | `0f77ff6d1ecb` | chave estavel `src-ce044c0b48b028a5` (conferida pelo pipeline a cada run) | 25660 de 25758 | 25659 / 25985 |
| `fxnew` | candidata fxceless/victory-fork atualizada em 25/11, com cache proprio | `dd414811e GPU: optionally coalesce relay landings at a fixed fence` | 0 | `d98c470ad877` | chave estavel `src-e66acc62b13b3dc9` (conferida pelo pipeline a cada run) | 25696 de 25758 | 25696 / 25985 |
| `fxnext` | fxceless f85101b6: fila de copia e submissao assincrona, com cache proprio | `e80ce2e5e Qualify the readback counter atomic type` | 0 | `9eec4bb252ae` | chave estavel `src-964a43a09866c2c7` (conferida pelo pipeline a cada run) | 25696 de 25758 | 25696 / 25985 |
| `perf` | victory-perf 97c3aa24: escala de render e ajustes nos indirects, com cache proprio | `ab7cd1d72 Translate descriptors used only for size queries` | 0 | `56d62dd98172` | sim | 25700 de 25758 | 25696 / 25956 |
| `perfquad` | referencia perf com leitura de pixels auxiliares nas bordas, com cache proprio | `e5687976e Read helper lanes in pixel shader quads` | 0 | `73567ae077d1` | sim | 25700 de 25758 | 25696 / 25956 |
| `perfwave` | perf-wave-mask-probe com restauracao de mascaras wave64 e cache proprio | `75e3fd2c4 shader: recover a wave64 mask restored from split scalar cop...` | 0 | `cf816c7a2ef7` | sim | 25701 de 25758 | 25698 / 25956 |
| `perfwater` | perf-water-wide-probe com selecao do fallback Wave32 por hash e cache proprio | `aea07035b Allow wave-wide branch lowering for selected shader hashes` | 0 | `756e59b7ff7b` | sim | 25701 de 25758 | 25699 / 25956 |
| `perfdiag` | perfwater com recusas por hash e diagnostico de upload de texturas | `f06b13e3e Identify the slowest texture upload in GPU timing logs` | 0 | `1ed61f95ec5a` | NAO (reaquece na proxima run) | - | - |
| `perfsampler` | perfdiag com escolha de sampler estatico pelo fluxo de controle | `7a3618a57 Honor immediate sampler choices in material shaders` | 0 | `0b2b43c8bfe2` | sim | 25741 de 25758 | 25739 / 25956 |
| `rtxworker` | fxceless com upload em thread propria, fontes dos materiais de pele e leitura FSSM | `c34a1505b Use rasterizer-ordered views for ordered pixel sections` | 0 | `aa769511bc78` | chave estavel `src-fafd530a16409b41` (conferida pelo pipeline a cada run) | 25753 de 25761 | 25753 / 25985 |
| `coolfox` | cool_fox f4b48ad7: perfil de residencia RTX do codec-d | `d49968289 GPU: pages a ray found empty are recycled under a budget (VI...` | 0 | `019ed582b164` | sim | 25985 de 25985 | 25985 / 25985 |
| `r4cool` | candidata isolada r4tedx/cool/play-2: traducoes wave32 e sombras; sem promocao visual | `f6469ab5e GPU: VICTORY_TEXTURE_MIP_DROP=0..3 starts host copies of pla...` | 0 | `bea817fe7c32` | sim | 25756 de 25787 | 25756 / 25985 |
| `heapshadow` | candidata aaad9ce5: enderecos de views escolhidas dinamicamente, somente sondas offline | `6562c8775 Apply host wave limit before warming the shader cache` | 0 | `9c50a6999fcd` | chave estavel `src-a996de2afc5a6a56` (conferida pelo pipeline a cada run) | 25982 de 25982 | 25982 / 25985 |
| `fx854` | fxceless PR 854: Wave64 em pares sobre Wave32 NVIDIA | `51700c6d4 Tests: the 16-bit sum with lanes gone runs on the card in th...` | 0 | `8ed365a7eb9f` | chave estavel `src-eda0c1e9ec34f394` (conferida pelo pipeline a cada run) | 25753 de 25758 | 25753 / 25985 |
| `perftext` | perfbuoy com leitura de FSSM descomprimido | `9a36d1933 Shaders: translate uncompressed native FSSM containers` | 0 | `f9ee386bc775` | sim | 25754 de 25761 | 25752 / 25956 |
| `perfbuoy` | perfmaterials com readback e layout XOR dos mapas de altura da agua | `68c525161 Textures: the pipe and bank XOR swizzle modes are addressed,...` | 0 | `1d1611b95d6a` | sim | 25751 de 25758 | 25749 / 25956 |
| `perfface` | perfmaterials com amostra do buffer de animacao facial depois do dispatch | `5f6faf22b Trace completed facial compute outputs in selected frames` | 0 | `86972c42f488` | sim | 25751 de 25758 | 25749 / 25956 |
| `perfmaterials` | perfsampler com acessos de pixel ordenados (POPS) para materiais de roupa | `6fca19259 Use rasterizer-ordered views for ordered pixel sections` | 0 | `d9bef4cb2854` | sim | 25751 de 25758 | 25749 / 25956 |
| `r4play` | candidata r4tedx/integration/play, com prebuild de PSOs e cache proprio | `08c1d3541 INTEGRATION.md: integration/play, a playable candidate for N...` | 0 | `8185e6b24f8c` | sim | 25922 de 25982 | 25857 / 25985 |

<details><summary>Cobertura offline de <code>play</code>: por estagio e por motivo de recusa</summary>

```
arvore=play commit=d8f835d exe=277f15f633df em 24/11 14:37
programs     26148 translated of 26148 (40647088 IR instructions)
DXIL         12321 emitted of 14039 vertex and pixel programs; 0 validated, 0 pipelines
             1451 emitted of 2582 compute programs; 0 validated, 0 pipelines
             8380 emitted of 8713 mesh programs; 0 validated, 0 pipelines
      653  emit: a 64-bit image atomic
      589  emit: a descriptor's address or format read as data
      389  emit: a descriptor read only as data
      288  emit: a select on an untracked mask
      275  emit: a lane mask holding lanes elsewhere read as data
      256  emit: a lane mask read as data
      247  resources: an address in an SGPR that is no root parameter
      207  I/O: an interpolation with computed barycentrics
      166  emit: a packed input half no element holds
      148  emit: a structured buffer of unknown stride
      108  emit: a biased image sample with 16-bit coordinates
       73  resources: an address not from a root parameter
       46  emit: a cross-lane operation outside compute
       41  emit: a descriptor chosen by control flow
       38  resources: a descriptor read from the first lane of computed VGPRs
       29  emit: an opaque lane mask
       29  emit: image_sample_d_cl
```
</details>

<details><summary>Cobertura offline de <code>testers</code>: por estagio e por motivo de recusa</summary>

```
arvore=testers commit=4ef684f exe=9233be4f796b em 24/11 18:15 chave=cov-4dec775c6062d6e9
programs     26151 translated of 26151 (40647329 IR instructions)
DXIL         14180 emitted of 14444 vertex, geometry and pixel programs; 0 validated, 0 pipelines
             2530 emitted of 2604 compute programs; 0 validated, 0 pipelines
             8351 emitted of 8713 mesh programs; 0 validated, 0 pipelines
      301  emit: a scalar memory read as data
      220  emit: a lane mask read as data
       92  resources: an address not from a root parameter
       41  emit: a descriptor chosen by control flow
       38  resources: a descriptor read from the first lane of computed VGPRs
       28  emit: the first half of an interpolation
       28  resources: an address from a phi
       19  emit: a cross-lane operation outside compute
       17  emit: an opaque lane mask
       15  resources: a waterfall loop whose compares do not select the access's lanes
       14  emit: a hardware SGPR input
       10  emit: an LDS write of bytes or halves
        9  resources: an address from a root parameter that is no address
        8  resources: a descriptor partly joined by control flow
        7  emit: a descriptor read only as data
        7  emit: an LDS read of bytes or halves
        6  emit: a conditional export
```
</details>

<details><summary>Cobertura offline de <code>cand</code>: por estagio e por motivo de recusa</summary>

```
arvore=cand commit=86b67ae exe=9b3bb2cb0548 em 24/11 16:53 chave=cov-27e5b2b56df486ee
programs     26151 translated of 26151 (40647329 IR instructions)
DXIL         14332 emitted of 14448 vertex, geometry and pixel programs; 0 validated, 0 pipelines
             2595 emitted of 2633 compute programs; 0 validated, 0 pipelines
             8494 emitted of 8713 mesh programs; 0 validated, 0 pipelines
      220  emit: a lane mask read as data
       83  resources: an address not from a root parameter
       46  emit: a scalar buffer descriptor with an unsupported stride
       41  emit: a descriptor chosen by control flow
       38  resources: a descriptor read from the first lane of computed VGPRs
       19  emit: a descriptor read only as data
       15  resources: a waterfall loop whose compares do not select the access's lanes
       10  emit: a hardware SGPR input
       10  resources: an address from a root parameter that is no address
        8  resources: a descriptor partly joined by control flow
        7  emit: a descriptor's address or format read as data
        6  emit: an opaque lane mask
        5  emit: a whole-wave section step the simulation does not follow
        5  emit: v_cvt_f32_f64
        4  emit: a lane mask holding lanes elsewhere read as data
        4  emit: a typed root view
        4  emit: s_getpc_b64
```
</details>

<details><summary>Cobertura offline de <code>fx</code>: por estagio e por motivo de recusa</summary>

```
arvore=fx commit=cfc588d7 exe=c76dc7c9e373 em 25/11 12:39 chave=cov-37c1c1b1f8a73718
programs     26148 translated of 26148 (40642858 IR instructions)
DXIL         14177 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2721 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
       40  emit: a descriptor chosen by control flow
       40  emit: a descriptor read only as data
       10  emit: a hardware SGPR input
        5  emit: a whole-wave section step the simulation does not follow
        2  emit: a wave sum of 16-bit floats where not every lane runs
        1  emit: a descriptor's address or format read as data
```
</details>

<details><summary>Cobertura offline de <code>fxnew</code>: por estagio e por motivo de recusa</summary>

```
arvore=fxnew commit=9376fd60 exe=d8421396d534 em 25/11 06:24 chave=cov-8751c4f31e708d95
programs     26148 translated of 26148 (40642858 IR instructions)
DXIL         14211 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2723 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        3  emit: a first-lane read where not every lane runs
        2  emit: a lane mask holding lanes elsewhere read as data
        1  emit: a lane mask exchanged where not every lane runs
        1  emit: an opaque lane mask
```
</details>

<details><summary>Cobertura offline de <code>fxnext</code>: por estagio e por motivo de recusa</summary>

```
arvore=fxnext commit=0785b96d exe=9eec4bb252ae em 25/11 08:53 chave=cov-e47f052ccbd12fa3
programs     26148 translated of 26148 (40642858 IR instructions)
DXIL         14211 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2723 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        3  emit: a first-lane read where not every lane runs
        2  emit: a lane mask holding lanes elsewhere read as data
        1  emit: a lane mask exchanged where not every lane runs
        1  emit: an opaque lane mask
```
</details>

<details><summary>Cobertura offline de <code>perf</code>: por estagio e por motivo de recusa</summary>

```
arvore=perf commit=ab7cd1d7 exe=cd1b4d493337 em 25/11 11:32 chave=cov-28dfbc710df5da95
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14211 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
        1  emit: an opaque lane mask
```
</details>

<details><summary>Cobertura offline de <code>perfquad</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfquad commit=e5687976 exe=73567ae077d1 em 25/11 14:02 chave=cov-7949fc286279a3a2
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14211 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
        1  emit: an opaque lane mask
```
</details>

<details><summary>Cobertura offline de <code>perfwave</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfwave commit=75e3fd2c exe=cf816c7a2ef7 em 25/11 14:22 chave=cov-552e1a1e7faaa78b
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14212 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>perfwater</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfwater commit=aea07035 exe=756e59b7ff7b em 25/11 15:21 chave=cov-3fca6f3cd311e8f4
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14212 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8762 emitted of 8765 mesh programs; 0 validated, 0 pipelines
       40  emit: a descriptor chosen by control flow
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>perfsampler</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfsampler commit=7a3618a5 exe=0b2b43c8bfe2 em 25/11 15:41 chave=cov-52abee2971072442
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14249 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
       10  emit: a hardware SGPR input
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>rtxworker</code>: por estagio e por motivo de recusa</summary>

```
arvore=rtxworker commit=c34a1505 exe=aa769511bc78 em 27/11 21:58 chave=cov-a7a8f83ba24ce907
programs     26151 translated of 26151 (40643065 IR instructions)
DXIL         14261 emitted of 14262 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
        1  emit: an opaque lane mask
```
</details>

<details><summary>Cobertura offline de <code>coolfox</code>: por estagio e por motivo de recusa</summary>

```
arvore=coolfoxwaterlight commit=98e89aaf exe=80a384d55000 em 27/11 22:38 chave=cov-244d395ed76492db
programs     26180 translated of 26180 (40688210 IR instructions)
DXIL         14262 emitted of 14262 vertex and pixel programs; 0 validated, 0 pipelines
             2763 emitted of 2763 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
             195 emitted of 195 geometry programs; 0 validated, 0 pipelines
```
</details>

<details><summary>Cobertura offline de <code>r4cool</code>: por estagio e por motivo de recusa</summary>

```
arvore=r4cool commit=f6469ab5 exe=bea817fe7c32 em 26/11 13:46 chave=cov-2c53f782db5d96f8
programs     26177 translated of 26177 (40688031 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2732 emitted of 2763 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
       26  emit: no wave32 lowering for this wave64 program
        5  emit: a descriptor read only as data
```
</details>

<details><summary>Cobertura offline de <code>heapshadow</code>: por estagio e por motivo de recusa</summary>

```
arvore=heapshadow commit=6562c877 exe=9c50a6999fcd em 26/11 18:42 chave=cov-fbb1b3b93f00129e
programs     26177 translated of 26177 (40688150 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2763 emitted of 2763 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines (71 of them over 32 KiB alone, checked as linked without the outputs no pixel program reads)
             195 emitted of 195 geometry programs; 0 validated, 0 pipelines
```
</details>

<details><summary>Cobertura offline de <code>fx854</code>: por estagio e por motivo de recusa</summary>

```
arvore=fx854 commit=51700c6d exe=8ed365a7eb9f em 25/11 22:05 chave=cov-b01c1d7bd76df7c8
programs     26148 translated of 26148 (40642858 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2729 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
      195  resources: an address in an SGPR that is no root parameter
        5  emit: a descriptor read only as data
```
</details>

<details><summary>Cobertura offline de <code>perftext</code>: por estagio e por motivo de recusa</summary>

```
arvore=perftext commit=9a36d193 exe=f9ee386bc775 em 25/11 21:46 chave=cov-7d20510a720f5be5
programs     26151 translated of 26151 (40642480 IR instructions)
DXIL         14262 emitted of 14262 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>perfbuoy</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfmaterials commit=6fca1925 exe=d9bef4cb2854 em 25/11 15:52 chave=cov-b75a7eeb997a2247
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>perfface</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfmaterials commit=6fca1925 exe=d9bef4cb2854 em 25/11 15:52 chave=cov-b75a7eeb997a2247
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>perfmaterials</code>: por estagio e por motivo de recusa</summary>

```
arvore=perfmaterials commit=6fca1925 exe=d9bef4cb2854 em 25/11 15:52 chave=cov-b75a7eeb997a2247
programs     26148 translated of 26148 (40642273 IR instructions)
DXIL         14259 emitted of 14259 vertex and pixel programs; 0 validated, 0 pipelines
             2727 emitted of 2734 compute programs; 0 validated, 0 pipelines
             8765 emitted of 8765 mesh programs; 0 validated, 0 pipelines
        5  emit: a descriptor read only as data
        2  emit: a lane mask holding lanes elsewhere read as data
```
</details>

<details><summary>Cobertura offline de <code>r4play</code>: por estagio e por motivo de recusa</summary>

```
arvore=r4play commit=08c1d354 exe=8185e6b24f8c em 25/11 06:54 chave=cov-68a85db5ed7391a0
programs     26180 translated of 26180 (40692197 IR instructions)
DXIL         14415 emitted of 14457 vertex, geometry and pixel programs; validation not checked, pipelines not made
             2742 emitted of 2760 compute programs; validation not checked, pipelines not made
             8765 emitted of 8765 mesh programs; validation not checked, pipelines not made
       36  emit: a descriptor read only as data
        9  emit: a lane mask read as data
        5  emit: v_cvt_f32_f64
        3  emit: an SCC the emitter did not compute
        3  emit: barycentrics read directly
        3  resources: a descriptor neither loaded nor built
        2  emit: v_permlanex16_b32
        1  emit: a descriptor chosen by control flow
        1  emit: an image store of some channels
```
</details>

## TDR (quanto o PC congela se a GPU prender)

- Registro: TdrLevel=3 TdrDelay=10 TdrDdiDelay=10
- Alterado em 24/11 14:24:53; ultimo boot 29/11 12:24:50; valendo: SIM

## Ultimas runs (`runs\history.csv`)

| run | arvore | modo | commit | veredito | seg no mundo | fps | draws feitos | descartados | copias ms | nao traduzem | hipotese |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 20261201-061908 | nvidiafork20 | play | e3e48c853 | **TEMPO_ESGOTADO_VIVO** | 127 | 23.2 | 1545 | 0 | 10 | 0 | H124: O RASTRO DOS COMANDOS NOSSOS; COM MARCAS POR PASSO (C22 @ e3e48c853 + VICTORY_HOST_TAIL=96; modo 4K; 170 s): na H1... |
| 20261201-064004 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 134 | 21.6 | 1596 | 0 | 9 | 0 | H125: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-064335 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 130 | 21.7 | 1715 | 0 | 11 | 0 | H126: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-064750 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 131 | 21.5 | 1552 | 0 | 9 | 0 | H127: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-065120 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 136 | 21.8 | 1585 | 0 | 11 | 0 | H128: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-065540 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 131 | 22.1 | 1792 | 0 | 9 | 0 | H129: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-065910 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 133 | 21.1 | 1604 | 0 | 11 | 0 | H130: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-070326 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 131 | 21.8 | 1574.5 | 0 | 9 | 0 | H131: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-070657 | nvidiafork20 | play | 17f06a2a1 | **DEVICE_REMOVED** | 63 | 21.0 | 2816 | 0 | 14 | 0 | H132: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-071304 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 131 | 21.6 | 1561 | 0 | 8 | 0 | H133: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-071634 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 133 | 21.7 | 1722 | 0 | 9 | 0 | H134: O CONSERTO DA QUEDA (C22 @ 7eaedc552 + contador: a copia para a GEMEA DE OUTRO FORMATO passa por um buffer da plac... |
| 20261201-072052 | nvidiafork20 | play | 17f06a2a1 | **TEMPO_ESGOTADO_VIVO** | 256 | 26.3 | 3805 | 0 | 10 | 0 | H135: O EXE FINAL COM O CONSERTO DA QUEDA; NA CONFIGURACAO DO JOGADOR (C22 @ 17f06a2a1 = C19 + guardas + fechamento unic... |
| 20261201-073724 | nvidiafork20 | play | 34e8827ba | **TEMPO_ESGOTADO_VIVO** | 255 | 25.8 | 3932 | 0 | 10 | 0 | H136: TEXTURA QUE SOME E VOLTA - o tempo curto de ociosidade da varredura (C22 + VICTORY_TEXTURE_SHORT_IDLE_MS=3000; pad... |
| 20261201-075211 | nvidiafork20 | play | 34e8827ba | **TEMPO_ESGOTADO_VIVO** | 255 | 23.6 | 2987 | 0 | 11 | 0 | H137: O CARREGAMENTO DAS TEXTURAS VISTO PELO LADO DO ARMAZENAMENTO (C22 @ 34e8827ba + VICTORY_DSTORAGE_STATS=1; na confi... |

- Total de runs: 450 | sobreviveram ate o limite de tempo: 275 | maior tempo no mundo: 19814 s (run 20261126-232626, arvore coolfox, PROCESSO_SAIU)

## Ultima run: 20261201-075211

```
run:            20261201-075211  arvore=nvidiafork20  modo=play  exe=9320d7e1a657  commit=34e8827ba  tdr=10s  afinidade=todos
hipotese:       H137: O CARREGAMENTO DAS TEXTURAS VISTO PELO LADO DO ARMAZENAMENTO (C22 @ 34e8827ba + VICTORY_DSTORAGE_STATS=1, na configuracao do jogador sem FG, 300 s). Fundamento: o jogador ve texturas sendo carregadas durante a cutscene longa sem terminar antes do fim; os contadores da camada mostram 125-137 mil 'passadas por nao mapeadas' por run (ranhura devida cuja memoria do titulo ainda nao chegou) e a fila de envios pequena (2-5 MB por quadro): o dado chega tarde do lado do titulo. A linha de estatistica do DirectStorage (desligada por padrao) diz, a cada 5 s: requisicoes, MB escritos, MB/s, workers ocupados, tempo em leitura de arquivo e em BCPack, quantas comecaram recusadas por falta de staging, quantas ainda esperam, a espera mais longa de uma submissao ate' o status, e os acertos do cache decodificado (dcache). Par: H135/H136 (sem a linha; fps 26,3/25,8). CRITERIO: a linha nao custa fps (mediana >= 25); com ela, dizer onde o dado trava: staging/_workers (fila de espera), leitura do disco, decompressao (BCPack), ou o cache nao acertando.
switches:       VICTORY_SWEEP_AHEAD=0 VICTORY_REAPER=0 VICTORY_ASYNC_SWEEP=0 VICTORY_RENDER_1080P=1 VICTORY_DLSS=1 VICTORY_DLSS_MODE=quality VICTORY_STREAMLINE_DIR=D:\sdk\nvidia\Streamline\bin\x64 VICTORY_KEEP_SHOWN=2 VICTORY_FULLSCREEN=1 VICTORY_LIST_TAIL=512 VICTORY_DSTORAGE_STATS=1
pre-compilacao: all hashes asked, 25985 found: 0 translated now, 25985 in the cache already, 0 do not translate; 2.8 s on 12 threads
perfil console: auto
janela:         limite de 300s
veredito:       TEMPO_ESGOTADO_VIVO
mundo:          entrou=True  frame_entrada=965  ultimo_frame_observado=6891  segundos_no_mundo=255
present 1440p:  False
falhas no log:  0 ocorrencias de 'shader does not translate' durante o jogo (cobertura offline na pre-compilacao)
skips usados:   
gpu presa:      0s  pipelines=[]
processo:       encerrado e conferido
capturas:       0 em D:\VIctoryWorkspace\runs\20261201-075211\capture
shaders em cena: 2675/2678 shaders ligados identificados pelo nome em shaders.rpf (scene-shaders.csv)
fps no mundo:   mediana=23.6  amostras=50  min=4.2  max=30.7
cache em jogo:  3942 servidos, 0 traduzidos (apos entrar no mundo)
PSOs em fila:   pico=3 ultima_amostra=0
```

```
ANALISE da run 20261201-075211

entrada: dispositivos [4=true] (0-3 = controle real, 4 = pad substituto do teclado, 5 = teclado)
1) PARA ONDE VAI O TEMPO DO FRAME no mundo (50 amostras de ~5 s)
   hora      fps   ms/frame | copias(CPU)  texturas  GPU   copia-de-volta | draws feitos  descartados(draws+dispatches)  pipelines compilando
   10:53:01   19,4        52 |     23 ms       7 ms     0 ms       9 ms     |        3108             0                     0
   10:53:06   19,9        50 |     16 ms       3 ms     3 ms      10 ms     |        2807             0                     0
   10:53:11    4,2       238 |     21 ms       7 ms     0 ms      11 ms     |        4341             0                     0
   10:53:16   21,8        46 |     17 ms       5 ms     0 ms      10 ms     |        4067             0                     0
   10:53:21   25,7        39 |     13 ms       2 ms     0 ms       9 ms     |        3346             0                     0
   10:53:27   23,3        43 |     14 ms       2 ms     0 ms       7 ms     |        2217             0                     0
   10:53:32   10,0       100 |     13 ms       1 ms     0 ms       8 ms     |        1908             0                     0
   10:53:37   30,7        33 |      8 ms       1 ms     1 ms       7 ms     |        1126             0                     0
   ...
   10:55:55   23,9        42 |      9 ms       1 ms     9 ms       8 ms     |        2736             0                     0
   10:56:00   25,7        39 |      7 ms       1 ms     2 ms       6 ms     |        2660             0                     0
   10:56:06   26,3        38 |     12 ms       3 ms     1 ms       9 ms     |        3046             0                     0
   10:56:11   27,9        36 |     12 ms       1 ms     0 ms      11 ms     |        3672             0                     0
   10:56:16   25,4        39 |     12 ms       1 ms     1 ms      11 ms     |        4007             0                     0
   10:56:21   25,3        40 |     12 ms       1 ms     1 ms      10 ms     |        4251             0                     0
   10:56:26   22,0        46 |     12 ms       1 ms     0 ms      10 ms     |        4001             0                     0
   10:56:31   24,9        40 |     10 ms       1 ms     0 ms      10 ms     |        4128             0                     0
   10:56:36   23,6        42 |     15 ms       2 ms     0 ms      11 ms     |        4636             0                     0
   10:56:41   18,0        56 |     12 ms       2 ms     0 ms      11 ms     |        3983             0                     0
   10:56:47   18,2        55 |     12 ms       1 ms     2 ms      12 ms     |        4202             0                     0
   10:56:52   15,6        64 |      9 ms       1 ms     0 ms       9 ms     |        4206             0                     0
   10:56:57   18,3        55 |     13 ms       2 ms     0 ms      12 ms     |        4641             0                     2
   10:57:02   15,9        63 |     12 ms       2 ms     0 ms      11 ms     |        4950             0                     3
   10:57:07   19,7        51 |     17 ms       3 ms     1 ms      12 ms     |        4776             0                     0
   10:57:12   20,5        49 |     15 ms       3 ms     3 ms      11 ms     |        4141             0                     0
   mediana: 23,6 fps, 42 ms/frame | copias 11 ms, volta 9 ms, GPU 1 ms, texturas 1 ms (contadores podem se sobrepor)
   meta de 25 fps: 22/50 amostras do mundo com media de ate 40 ms por quadro
   0-1.999 draws/frame: 17 amostras | 29,9 fps mediana, 60 ms/frame p90 das amostras | 7/17 no orcamento de 33,3 ms
   2.000-3.999 draws/frame: 16 amostras | 23,6 fps mediana, 52 ms/frame p90 das amostras | 0/16 no orcamento de 33,3 ms
   4.000-5.999 draws/frame: 17 amostras | 21,0 fps mediana, 64 ms/frame p90 das amostras | 0/17 no orcamento de 33,3 ms
   sem PSOs na fila (48/50 amostras): 23,8 fps | copias 11 ms | texturas 1 ms | GPU 1 ms | volta 9 ms
   primeira amostra sem PSOs pendentes: 0,0 s apos a primeira amostra do mundo
   espera pelo remapeamento de texturas (215 amostras do contador): mediana 0,0 ms/frame, pico 0,3 ms/frame
   refreshes de textura adiados por pagina ausente (238 amostras): mediana de 0,0 por quadro, pico 0,1
   passe no heap de descritores (50 amostras): mediana 2,9 ms/frame, pico 13,7 ms/frame
   relay (247 amostras do contador): mediana de 13,3 lotes finalizados por frame. 3,6 ms esperando dados da GPU e 24,8 ms esperando conclusao de submissao
   copias na VRAM (247 amostras): medianas de 58 passes de hash sobre 285 pedacos e 358 passes de comparacao por quadro
   espera por conclusao (medianas em ms/frame): lists in the air 0,4

2) DRAWS DESCARTADOS POR MOTIVO (media por frame, 50 amostras) - e' isto que deixa a imagem preta ou em pedacos

3) EVENTOS
   10:52:25Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3972 started_early=5319 boosted=0
   10:52:57Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3996 started_early=7490 boosted=0
   10:52:57Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=4009 started_early=7490 boosted=0
   10:57:16Z victory_hle::modules::lifecycle: window closed (WM_CLOSE): suspending the title constrained=1 routines=2
   cache de shaders (apos entrar no mundo): 3942 vieram prontos do cache, 0 traduzidos ate o contador
   PSOs recusados pelo host na run: 0 distintos | com descartes reportados no mundo: 0 (50 amostras)
   shaders distintos com primeiro bind no log: 2678 (quadros em shader-evidence.json)

4) SISTEMA durante a run (124 amostras de 2 s) - o que faz o PC inteiro engasgar
   cpu_total      mediana      97,0   min      18,0   max     100,0
   cpu_victory    mediana      58,0   min       0,0   max      72,0
   ram_livre_gb   mediana      19,6   min      16,2   max      43,9
   victory_gb     mediana      24,2   min       0,0   max      26,1
   gpu_util       mediana      79,0   min       3,0   max      98,0
   vram_mib       mediana  14.310,0   min   1.018,0   max  14.630,0
   faltas_pag_s   mediana 146.001,5   min   7.788,0   max 630.859,0

```

## Pipelines pulados em toda run (`skip_pipelines.txt`): cada linha e' imagem que deixa de ser desenhada

```
6b57e37fe499c6e7   # mesh: DEVICE_HUNG com DRED apontando este draw (run da manha de 24/11)
573d1857e903fab5   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
1921f28ef78e3a4b   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
80b3065a4477c8c4   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
0f73a9ae763e96e2   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
ce1481325c93bb70   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
51ff151f75cd5759   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
7fe75645c406cac6   # herdado da lista do runskip.ps1 (evidencia nao re-verificada)
```

## Suspeitos de prender a GPU (`runs\suspects.txt`, ultimos 5)

```
69b5e0963916727e  mesh  3420 B  ligado no quadro 1949 (o ultimo) da run 20261201-070657; dispositivo perdido em seguida
3c62430c3db42328  pixel 2204 B  ligado no quadro 1949 (o ultimo) da run 20261201-070657; dispositivo perdido em seguida
# Os mesmos quatro estagios aparecem em toda run por volta do minuto 1:30 (dois pares mesh+pixel de 3420/2204 B): so' nesta
# run o dispositivo se perdeu. Classe anterior a' C22 (10 remocoes em 24-25/11, 1 em 29/11), sem relacao com a passagem por
# buffer da gemea (20 s antes; os quadros seguiram normais entre ela e a perda).
```

## Auditorias offline de shaders (sem execucao do jogo)

- Run 20261128-103147, arvore coolfox, commit d21fb693, escopo full-game-inventory. Exit 0 nao prova cobertura completa.
  - containers   26599 (614 duplicates skipped)
  - programs     26180 translated of 26180 (40688210 IR instructions)
  - DXIL         14262 emitted of 14262 vertex and pixel programs; 14262 validated, 0 pipelines
  -              2763 emitted of 2763 compute programs; 2763 validated, 0 pipelines
  -              8765 emitted of 8765 mesh programs; 8765 validated, 0 pipelines
  -              195 emitted of 195 geometry programs; 195 validated, 0 pipelines
- Run 20261127-171035, arvore coolfoxpages, commit 89bfb10a, escopo selected-containers. Exit 0 nao prova cobertura completa.
  - containers   6 (0 duplicates skipped)
  - programs     6 translated of 6 (12844 IR instructions)
  - DXIL         0 emitted of 0 vertex and pixel programs; 0 validated, 0 pipelines
  -              6 emitted of 6 compute programs; 6 validated, 6 pipelines
  -              0 emitted of 0 mesh programs; 0 validated, 0 pipelines
  -              0 emitted of 0 geometry programs; 0 validated, 0 pipelines
- Run 20261127-154103, arvore coolfoxpages, commit 89bfb10a, escopo full-game-inventory. Exit 0 nao prova cobertura completa.
  - containers   26599 (614 duplicates skipped)
  - programs     26180 translated of 26180 (40688238 IR instructions)
  - DXIL         14262 emitted of 14262 vertex and pixel programs; 14262 validated, 0 pipelines
  -              2757 emitted of 2763 compute programs; 2757 validated, 0 pipelines
  -              8765 emitted of 8765 mesh programs; 8765 validated, 0 pipelines
  -              195 emitted of 195 geometry programs; 195 validated, 0 pipelines
  -         6  emit: no wave32 lowering for this wave64 program  (e.g. D:\VIctoryWorkspace\game\GTA6.Xbox.v1.0.2.1-<jogo>\shaders.rpf@0xf654ae3 vfx_proj_decal_trail:CS_BuildProjDecalTrailVertexBufferFromNodes_f859fb73_Wrapped #1d434307d981352a ~f5517c72 Cs at 0x0)
- Run 20261127-132223, arvore coolfoxpages, commit 67dc6412, escopo full-game-inventory. Exit -1073740791 nao prova cobertura completa.

