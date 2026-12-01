# STATE: estado atual do port (gerado)

Gerado por `state.ps1` em 01/12/2026 03:52:26. **Nao editar a mao**: rode `state.ps1`.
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
|  | play | de06b00e3 |  | **2622** | 2 | 9 |  |  |  |  |  |
| 20261201-022112 | nvidiafork20 | play | 558872b4a | **TEMPO_ESGOTADO_VIVO** | 259 | 23.5 | 3145.5 | 0 | 9 | 0 | H100: PRIMEIRA RUN DA C22 (nvidiafork20 = a C19; base oficial; + tres consertos nossos da queda 'a host command list did... |
| 20261201-022750 | play | play |  | **TEMPO_ESGOTADO_VIVO** | 263 | 13.4 |  |  |  | 0 | H99: SALA NA PLACA PARA AS TEXTURAS - a linha dos buffers com lado na placa (C22 + VICTORY_CARD_BUFFERS_MIN_KB=1024). Fu... |
|  | play | 558872b4a |  | **2716** | 23 | 7 |  |  |  |  |  |
| 20261201-023407 | nvidiafork20 | play | 558872b4a | **TEMPO_ESGOTADO_VIVO** | 255 | 23.4 | 2863 | 0 | 10 | 0 | H101: SEGUNDA RUN LIMPA da C22 (nvidiafork20 = a C19 + os tres consertos da queda 'a host command list did not close'); ... |
| 20261201-024331 | play | play |  | **PROCESSO_SAIU** | 112 | 24.4 |  |  |  | 0 | H96: A C21 no MODO 4K (o de melhor imagem: cena de 1440p escalada pelo jogo para 4K; sem DLSS nem FG) com 12 fios; KEEP_... |
|  | play | de06b00e3 |  | **1534** | 5 | 6 |  |  |  |  |  |
| 20261201-025855 | play | play |  | **TEMPO_ESGOTADO_VIVO** | 267 | 19.1 |  |  |  | 0 | H97: PAR da H96 - a C22 (base oficial = C19 + os tres consertos da queda; nvidiafork20) no modo 4K (sem DLSS nem FG); 12... |
| Acrescimo (depois da H96; run 20261201-024331; que caiu aos 112 s no modo 4K com os tres consertos no exe: a queda NAO e' o emprestimo de referencia nem o indice fora da faixa): a C22 traz agora a conferencia `alike` (commit 5b4f93e6b) - nenhuma copia inteira de textura e' gravada entre subrecursos de extensao diferente; independentemente de o formato ser conhecido (o fit_copy so' via o tamanho pelo bloco do formato; formato desconhecido = copia como pedida; sem aviso). CRITERIO: se a run cair igual; a causa nao esta' nas copias (proximo passo: debug layer em build diag); se o aviso "the two subresources differ" aparecer; ele diz o que diferia. | play |  |  | **** |  |  |  |  |  |  |  |
|  | play | 5b4f93e6b |  | **3036** | 9 | 8 |  |  |  |  |  |
| 20261201-031403 | nvidiafork20 | play | 8ce93692c | **TEMPO_ESGOTADO_VIVO** | 267 | 19.8 | 3177 | 0 | 9 | 0 | H102: A GUARDA NO ENVIO (C22 + commit 8ce93692c) no MODO 4K (o que mais derrubou: H96 caiu aos 112 s). Fundamento: a H97... |
| 20261201-032117 | nvidiafork20 | play | 8ce93692c | **TEMPO_ESGOTADO_VIVO** | 262 | 25.0 | 2735 | 0 | 9 | 0 | H103: O EXE FINAL DA C22 (nvidiafork20 = C19 + cinco commits nossos: os tres da copia de textura a216d59a2 2387c491b 558... |
| 20261201-032942 | nvidiafork20 | play | 8ce93692c | **TEMPO_ESGOTADO_VIVO** | 260 | 19.9 | 3197 | 0 | 9 | 0 | H104: A QUEDA 'a host command list did not close' - A COPIA NOSSA DO ENVIO E' O COMANDO? C22 (nvidiafork20 @ 8ce93692c) ... |
| 20261201-034606 | nvidiafork19 | play | de06b00e3 | **TEMPO_ESGOTADO_VIVO** | 258 | 15.4 | 3002 | 0 | 13 | 0 | H105: O DEBUG LAYER NOMEIA O COMANDO DA QUEDA 'a host command list did not close'? A C21 (nvidiafork19) em build de DIAG... |

- Total de runs: 418 | sobreviveram ate o limite de tempo: 247 | maior tempo no mundo: 19814 s (run 20261126-232626, arvore coolfox, PROCESSO_SAIU)

## Ultima run: 20261201-034606

```
run:            20261201-034606  arvore=nvidiafork19  modo=play  exe=c88b976e65a6  commit=de06b00e3  tdr=10s  afinidade=todos
hipotese:       H105: O DEBUG LAYER NOMEIA O COMANDO DA QUEDA 'a host command list did not close'? A C21 (nvidiafork19) em build de DIAGNOSTICO (cargo build --profile diag -p victory --features diagnostics; o exe de release da C21 fica guardado em runs/state/exe-c21-release), no modo 4K, com VICTORY_D3D12_DEBUG=1 (12 fios, KEEP_SHOWN=2, tela cheia, LIST_TAIL=512). Fundamento: o rastro mostra a lista do bake (niveis 0-8 <- 3-11) e nenhuma conferencia nossa nem do fork acha o invalido (indice na faixa, Arc seguro, fit do fork, alike); sobra nomear pela validacao do runtime. O fork registrou que com o debug layer a queda nao veio em 4 runs (H36: 'roda lento demais para a recusa vir'); hoje ela veio em 1 de 3 runs do modo 4K (H96) e em 2 de 16 do dia. CRITERIO: se a lista recusar de novo, a mensagem do debug layer no run.err nomeia o comando e o motivo; se nao recusar em duas runs (H105, H106), fica registrado que o debug layer a esconde (a hipotese de corrida ganha forca) e o caminho passa a ser COPY_OVER_TITLE=0 repetido (H104: uma limpa). O fps desta run nao conta: debug layer custa.
switches:       VICTORY_SWEEP_AHEAD=0 VICTORY_REAPER=0 VICTORY_ASYNC_SWEEP=0 VICTORY_KEEP_SHOWN=2 VICTORY_FULLSCREEN=1 VICTORY_LIST_TAIL=512 VICTORY_D3D12_DEBUG=1
pre-compilacao: all hashes asked, 25985 found: 0 translated now, 25985 in the cache already, 0 do not translate; 10.4 s on 12 threads
perfil console: auto
janela:         limite de 300s
veredito:       TEMPO_ESGOTADO_VIVO
mundo:          entrou=True  frame_entrada=919  ultimo_frame_observado=5026  segundos_no_mundo=258
present 1440p:  False
falhas no log:  0 ocorrencias de 'shader does not translate' durante o jogo (cobertura offline na pre-compilacao)
skips usados:   
gpu presa:      0s  pipelines=[]
processo:       encerrado e conferido
capturas:       148 em D:\VIctoryWorkspace\runs\20261201-034606\capture
shaders em cena: 2591/2594 shaders ligados identificados pelo nome em shaders.rpf (scene-shaders.csv)
fps no mundo:   mediana=15.4  amostras=51  min=7.7  max=25
cache em jogo:  3962 servidos, 2 traduzidos (apos entrar no mundo)
cache em jogo:  amostra com compilacao de shaders; repetir antes de comparar FPS
PSOs em fila:   pico=1 ultima_amostra=0
```

```
ANALISE da run 20261201-034606

entrada: dispositivos [4=true] (0-3 = controle real, 4 = pad substituto do teclado, 5 = teclado)
1) PARA ONDE VAI O TEMPO DO FRAME no mundo (51 amostras de ~5 s)
   hora      fps   ms/frame | copias(CPU)  texturas  GPU   copia-de-volta | draws feitos  descartados(draws+dispatches)  pipelines compilando
   06:46:58   13,5        74 |     34 ms       3 ms     0 ms      23 ms     |        3573             0                     0
   06:47:04    8,7       115 |     26 ms       3 ms    14 ms      18 ms     |        3071             0                     0
   06:47:09    8,7       115 |     20 ms       3 ms     5 ms      25 ms     |        5225             0                     0
   06:47:14   10,5        95 |     19 ms       3 ms     4 ms      24 ms     |        4326             0                     0
   06:47:20   15,5        65 |     16 ms       2 ms     0 ms      20 ms     |        3240             0                     0
   06:47:25   15,4        65 |     12 ms       1 ms     3 ms      17 ms     |        2302             0                     0
   06:47:30   17,8        56 |     10 ms       2 ms     2 ms      19 ms     |        1347             0                     0
   06:47:35   19,7        51 |      8 ms       4 ms     5 ms      12 ms     |        1124             0                     0
   ...
   06:50:01   14,5        69 |     11 ms       0 ms     3 ms      18 ms     |        3977             0                     0
   06:50:06   15,4        65 |     11 ms       1 ms     4 ms      18 ms     |        3547             0                     0
   06:50:11   16,8        59 |     13 ms       1 ms     0 ms      18 ms     |        3693             0                     1
   06:50:17   17,0        59 |     15 ms       3 ms     0 ms      18 ms     |        3261             0                     0
   06:50:22   14,9        67 |     13 ms       0 ms     0 ms      24 ms     |        5653             0                     0
   06:50:27   14,6        69 |     12 ms       1 ms     2 ms      21 ms     |        5602             0                     0
   06:50:32   15,6        64 |     16 ms       2 ms     2 ms      18 ms     |        2981             0                     0
   06:50:37   12,9        77 |     15 ms       1 ms     3 ms      21 ms     |        5614             0                     0
   06:50:42   14,0        72 |     15 ms       2 ms     0 ms      22 ms     |        5740             0                     0
   06:50:48   13,9        72 |     13 ms       2 ms     2 ms      18 ms     |        4903             0                     0
   06:50:53   12,8        78 |     14 ms       2 ms     5 ms      21 ms     |        4569             0                     0
   06:50:58   11,8        85 |     13 ms       1 ms     4 ms      23 ms     |        5899             0                     0
   06:51:03   16,1        62 |     12 ms       1 ms     2 ms      18 ms     |        3205             0                     0
   06:51:08   16,2        62 |     11 ms       2 ms     3 ms      16 ms     |        2095             0                     0
   06:51:13   16,6        60 |     11 ms       1 ms     4 ms      16 ms     |        1631             0                     0
   06:51:19   15,3        65 |      9 ms       1 ms     9 ms      13 ms     |        2023             0                     0
   mediana: 15,4 fps, 65 ms/frame | copias 13 ms, volta 18 ms, GPU 2 ms, texturas 1 ms (contadores podem se sobrepor)
   meta de 25 fps: 2/51 amostras do mundo com media de ate 40 ms por quadro
   0-1.999 draws/frame: 17 amostras | 21,6 fps mediana, 64 ms/frame p90 das amostras | 0/17 no orcamento de 33,3 ms
   2.000-3.999 draws/frame: 19 amostras | 15,3 fps mediana, 85 ms/frame p90 das amostras | 0/19 no orcamento de 33,3 ms
   4.000-5.999 draws/frame: 15 amostras | 12,8 fps mediana, 115 ms/frame p90 das amostras | 0/15 no orcamento de 33,3 ms
   sem PSOs na fila (50/51 amostras): 15,4 fps | copias 13 ms | texturas 1 ms | GPU 2 ms | volta 18 ms
   primeira amostra sem PSOs pendentes: 0,0 s apos a primeira amostra do mundo
   espera por PSOs na gravacao (51 amostras, soma das threads): mediana 0,0 ms/frame, pico 0,0 ms/frame
   espera pelo remapeamento de texturas (203 amostras do contador): mediana 0,0 ms/frame, pico 1,7 ms/frame
   refreshes de textura adiados por pagina ausente (237 amostras): mediana de 0,0 por quadro, pico 0,0
   passe no heap de descritores (51 amostras): mediana 5,8 ms/frame, pico 25,3 ms/frame
   relay (250 amostras do contador): mediana de 10,5 lotes finalizados por frame. 10,6 ms esperando dados da GPU e 29,1 ms esperando conclusao de submissao
   copias na VRAM (250 amostras): medianas de 55 passes de hash sobre 275 pedacos e 358 passes de comparacao por quadro
   espera por conclusao (medianas em ms/frame): lists in the air 0,5
   clamps de argumentos indiretos (51 amostras): mediana de 170 por frame
   descritores dinamicos (51 amostras): mediana de 7.597 tabelas pedidas, pico de 0,0 recusadas por frame

   copias por frame (ultima amostra): 21.2 submissions; 6805 title copies 5.0 MB; 11073 refreshes 15959.5 MB, 0 skipped 0.0 MB; 123 runs 0.0 ms; 0 queries 0.00 ms, moves 4.09 ms, 0.89 MB unmapped; 1700 page faults; 338 watches 10.67 ms, 5030.8 MB checked, 4999.4 MB unchanged; 4.2 fallbacks; 251 guard faults; textures 0.1 MB watched and changed, 5.4 MB hashed, 3.2 MB of them changed, 0.0 changes the guard did not see

2) DRAWS DESCARTADOS POR MOTIVO (media por frame, 51 amostras) - e' isto que deixa a imagem preta ou em pedacos

3) EVENTOS
   06:46:20Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=18 started_early=18 boosted=0
   06:46:27Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3968 started_early=6113 boosted=0
   06:46:56Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=4019 started_early=7484 boosted=0
   06:51:19Z victory_hle::modules::lifecycle: window closed (WM_CLOSE): suspending the title constrained=1 routines=2
   cache de shaders (apos entrar no mundo): 3962 vieram prontos do cache, 2 traduzidos ate o contador
   PSOs recusados pelo host na run: 0 distintos | com descartes reportados no mundo: 0 (51 amostras)
   shaders distintos com primeiro bind no log: 2594 (quadros em shader-evidence.json)
   validacao D3D12: 509112x ID 538 | 2026-12-01T06:46:53.603180Z  WARN victory_gpu::host: D3D12: ID3D12CommandQueue1::ExecuteCommandLists: Using SetComputeRootShaderResourceView on Command List (0x000002655A294920:'Unnamed ID3D12GraphicsCommandList Object'): Resource state (0x400: D3D12_RESOURCE_STATE_COPY_DEST) (promoted from COMMON state) of resource (0x0000026AD7117500:'Unnamed ID3D12Resource Object') (subresource: 0) is invalid for use as a root shader resource.  Expected State Bits (all): 0x40: D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE, Assumed Actual State: 0x400: D3D12_RESOURCE_STATE_COPY_DEST, Missing State: 0x40: D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE. id=538 severity=1
   validacao D3D12: 19299x ID 527 | 2026-12-01T06:46:53.213405Z  WARN victory_gpu::host: D3D12: ID3D12CommandList::ResourceBarrier: Before state (0x800: D3D12_RESOURCE_STATE_COPY_SOURCE) of resource (0x000002657A61E510:'Unnamed ID3D12Resource Object') (subresource: 0) specified by transition barrier does not match with the current resource state (0x801: D3D12_RESOURCE_STATE_VERTEX_AND_CONSTANT_BUFFER|D3D12_RESOURCE_STATE_COPY_SOURCE) (assumed at first use) id=527 severity=1
   validacao D3D12: 16103x ID 1380 | 2026-12-01T06:46:21.692265Z  WARN victory_gpu::host: D3D12: ID3D12Device::GetResourceAllocationInfo: D3D12_RESOURCE_DESC::Alignment cannot be 4KB, since D3D12_RESOURCE_DESC::Width, D3D12_RESOURCE_DESC::Height, and/ or D3D12_RESOURCE_DESC::DepthOrArraySize are too large. 4KB alignment requires the most detailed mip level be theoretically 64KB or smaller. A 4KB tile shape for D3D12_RESOURCE_DIMENSION_TEXTURE2D and A8_UNORM is 64 texels wide, 64 texels high, and 1 texels deep. When Width = 1024, Height = 1024, and Depth = 1, the number of tiles needed is 256, while 16 tiles is the maximum. D3D12_RESOURCE_DESC::Alignment must be 0 or 4MB (aka D3D12_DEFAULT_MSAA_RESOURCE_PLACEMENT_ALIGNMENT). id=1380 severity=2
   validacao D3D12: 410x ID 1328 | 2026-12-01T06:46:21.678839Z  WARN victory_gpu::host: D3D12: ID3D12Device::CreateCommittedResource: Ignoring InitialState D3D12_RESOURCE_STATE_UNORDERED_ACCESS. Buffers are effectively created in state D3D12_RESOURCE_STATE_COMMON. id=1328 severity=2
   validacao D3D12: 25x ID 613 | 2026-12-01T06:48:56.833841Z  WARN victory_gpu::host: D3D12: ID3D12CommandList::DrawInstanced: The render target format in slot 0 does not match that specified by the current pipeline state. (pipeline state = R10G10B10A2_UNORM, render target format = R11G11B10_FLOAT, RTV ID3D12Resource* = 0x00000268C11DEDF0:'Unnamed ID3D12Resource Object') id=613 severity=1
   validacao D3D12: 6x ID 971 | 2026-12-01T06:49:41.659039Z  WARN victory_gpu::host: D3D12: ID3D12PipelineLibrary::Load*Pipeline: This library does not have a pipeline stored with name "fd9af8a567c473e3907e76ca639fd259". id=971 severity=2
   validacao D3D12: 5x ID 1425 | 2026-12-01T06:48:34.729045Z  WARN victory_gpu::host: D3D12: ID3D12CommandQueue1::ExecuteCommandLists: Using CopyTextureRegion on Command List (0x000002657613BA40:'Unnamed ID3D12GraphicsCommandList Object'): Resource state (0xC0: D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE|D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE) (assumed at first use) of resource (0x0000026C6C6D8F30:'Unnamed ID3D12Resource Object') (subresource: 0) must be in COMMON state when transitioning from Command List type : D3D12_COMMAND_LIST_TYPE_DIRECT to Command List type : D3D12_COMMAND_LIST_TYPE_COPY. id=1425 severity=1
   validacao D3D12: 3x ID 820 | 2026-12-01T06:47:11.483467Z  WARN victory_gpu::host: D3D12: ID3D12CommandList::ClearRenderTargetView: The clear values do not match those passed to resource creation. The clear operation is typically slower as a result; but will still clear to the desired value. id=820 severity=2
   brilho maximo dos ultimos frames apresentados (0=preto, 255=branco): frame=70 levels=[0, 0, 0, 0, 0, 0, 0]

4) SISTEMA durante a run (137 amostras de 2 s) - o que faz o PC inteiro engasgar
   cpu_total      mediana      98,0   min      13,0   max     100,0
   cpu_victory    mediana      67,0   min       0,0   max      80,6
   ram_livre_gb   mediana      15,8   min      12,9   max      44,0
   victory_gb     mediana      27,1   min       0,0   max      30,0
   gpu_util       mediana      75,0   min       3,0   max      98,0
   vram_mib       mediana  14.351,0   min     920,0   max  15.000,0
   faltas_pag_s   mediana 143.419,0   min   8.275,0   max 676.041,0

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

