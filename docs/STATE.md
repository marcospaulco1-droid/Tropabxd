# STATE: estado atual do port (gerado)

Gerado por `state.ps1` em 30/11/2026 09:39:33. **Nao editar a mao**: rode `state.ps1`.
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
| 20261130-070815 | nvidiafork6 | play | 28ac19e81 | **TEMPO_ESGOTADO_VIVO** | 269 | 8.1 | 3052 | 0 | 15 | 0 | H23: C8 com o AMBIENTE COMPLETO do conjunto de CPU (PAGE_STAMPS; LAZY_READS; FRONT_SIFT; FLUSH_SIFT; GUARDS_SHARD; SWEEP... |
| 20261130-073348 | nvidiafork6 | play | 28ac19e81 | **PROCESSO_SAIU** | 115 | 18.8 | 1566 | 0 | 11 | 0 | H24: C8 (ambiente completo H23) + OS TRES DA SEGUNDA ETAPA que ja existem no nosso exe e nunca testamos: VICTORY_SUBMIT_... |
| 20261130-074941 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 255 | 15.2 | 3618 | 0 | 20 | 0 | C10 (nvidiafork9 = C8 + 4 commits do PR #1944 escolhidos: conserto da quebra da linha da VRAM [sem primeira subida acima... |
| 20261130-075628 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 257 | 12.3 | 2804 | 0 | 15 | 0 | C10 + DLSS QUALITY (o perfil de jogo do jogador; SDK em D:\sdk\nvidia\Streamline\bin\x64; ja funcionou em 012538). C10 =... |
| 20261130-080257 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 261 | 13.8 | 2893.5 | 0 | 18 | 0 | C10; 2a de 3 repeticoes nativas (decisao de adocao formal contra o ruido de sessao de +/-10 por cento que o proprio fork... |
| 20261130-080908 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 261 | 12.5 | 2693 | 0 | 17 | 0 | C10; 3a de 3 repeticoes nativas (decisao de adocao: mediana das tres vs C6 16;4; ZERO quebras exigido). CONTROLES: C10-1... |
| 20261130-081803 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 263 | 12.5 | 3138 | 0 | 17 | 0 | H25: C10 SEM eviccao de slots (VICTORY_SLOT_EVICT=0; o ambiente tem =1 pelo perfil do launcher). EVIDENCIA DO JOGADOR: a... |
| 20261130-082924 | nvidiafork9 | play | df85cc9eb | **TEMPO_ESGOTADO_VIVO** | 266 | 17.0 | 3042 | 0 | 15 | 0 | H26: C10 com SLOT_EVICT=0 adotado (H25: piscadas do escritorio 90 -> 41) + faixa da luz tracada mais apertada AMBIENT_RT... |
| 20261130-083831 | nvidiafork9 | play | df85cc9eb | **TITULO_ENCERROU 0xc0000005@+0x2ab96f** | 249 | 14.6 | 3241 | 0 | 22 | 0 | H26b: C10 + SLOT_EVICT=0 (adotado) + banda AMBIENT_RT=1;2-2;0 (H26 082924 provou: teto 1;5 estabiliza as luzes da parede... |
| 20261130-085505 | nvidiafork9 | play | c557954a4 | **PROCESSO_SAIU** | 112 | 22.6 | 1551 | 0 | 14 | 0 | H28: C10 + SLOT_EVICT=0 (adotado) + AMBIENT_RT=1;2-2;0 (adotado) + os 4 programas extras do conserto do #2900 (fechado: ... |
| 20261130-090348 | nvidiafork9 | diag | c557954a4 | **TEMPO_ESGOTADO_VIVO** | 300 | 4.0 | 2924 | 0 | 24 | 0 | H28b: cacar o COMANDO INVALIDO (0x80070057) que quebra as runs da C10 DENTRO do orcamento (H28 085505: quebrou aos 112 s... |
| 20261130-091119 | nvidiafork9 | play | c557954a4 | **TEMPO_ESGOTADO_VIVO** | 261 | 8.4 | 2631.5 | 0 | 25 | 0 | H28c: MITIGACAO DA CAUSA RAIZ achada no H28b (debug layer: 4.740 avisos "SRV em recurso em COPY_DEST; promovido de COMMO... |
| 20261130-092230 | nvidiafork9 | diag | f9e33f470 | **PROCESSO_SAIU** | 115 | 8.5 | 1593 | 0 | 19 | 0 | H29 (prova do conserto da barra): a mesma medicao do H28b com o conserto f9e33f470 (a copia na placa devolve o buffer a ... |
| 20261130-093046 | nvidiafork9 | diag | f9e33f470 | **TEMPO_ESGOTADO_VIVO** | 301 | 4.8 | 2657 | 0 | 21 | 0 | H29b: caçar a 2a classe do comando invalido COM o conserto da barra (f9e33f470) no exe diag (a run 092230 usou o exe rel... |

- Total de runs: 302 | sobreviveram ate o limite de tempo: 182 | maior tempo no mundo: 19814 s (run 20261126-232626, arvore coolfox, PROCESSO_SAIU)

## Ultima run: 20261130-093046

```
run:            20261130-093046  arvore=nvidiafork9  modo=diag  exe=56eebad4a6a2  commit=f9e33f470  tdr=10s  afinidade=10 de 12 threads
hipotese:       H29b: caçar a 2a classe do comando invalido COM o conserto da barra (f9e33f470) no exe diag (a run 092230 usou o exe release por cima do diag e o debug layer nao ficou ativo - 0 linhas D3D12). A 1a classe (COPY_DEST) esta zerada pelo conserto. Se a quebra vier, o debug layer nomeia. 340 s. Sem FPS.
switches:       VICTORY_D3D12_DEBUG=1
pre-compilacao: all hashes asked, 25985 found: 0 translated now, 25790 in the cache already, 195 do not translate; 1.8 s on 10 threads
perfil console: auto
janela:         limite de 340s
veredito:       TEMPO_ESGOTADO_VIVO
mundo:          entrou=True  frame_entrada=951  ultimo_frame_observado=2351  segundos_no_mundo=301
present 1440p:  False
falhas no log:  0 ocorrencias de 'shader does not translate' durante o jogo (cobertura offline na pre-compilacao)
skips usados:   
gpu presa:      0s  pipelines=[]
processo:       encerrado e conferido
capturas:       53 em D:\VIctoryWorkspace\runs\20261130-093046\capture
shaders em cena: 2626/2665 shaders ligados identificados pelo nome em shaders.rpf (scene-shaders.csv)
fps no mundo:   mediana=4.8  amostras=55  min=0.2  max=7.9
cache em jogo:  3139 servidos, 0 traduzidos (apos entrar no mundo)
PSOs em fila:   pico=0 ultima_amostra=0
```

```
ANALISE da run 20261130-093046

entrada: dispositivos [4=true] (0-3 = controle real, 4 = pad substituto do teclado, 5 = teclado)
1) PARA ONDE VAI O TEMPO DO FRAME no mundo (55 amostras de ~5 s)
   hora      fps   ms/frame | copias(CPU)  texturas  GPU   copia-de-volta | draws feitos  descartados(draws+dispatches)  pipelines compilando
   12:31:28    1,4       695 |     88 ms       1 ms    60 ms      53 ms     |        1302             0                     0
   12:31:33    4,5       221 |     33 ms       1 ms   111 ms      10 ms     |        3599             0                     0
   12:31:39    4,5       222 |     46 ms       4 ms    94 ms      11 ms     |        2687             0                     0
   12:31:44    3,8       260 |     37 ms       1 ms   127 ms      11 ms     |        5515             0                     0
   12:31:50    3,9       259 |     29 ms       0 ms   142 ms      11 ms     |        4112             0                     0
   12:31:55    4,4       226 |     27 ms       1 ms   114 ms       9 ms     |        3558             0                     0
   12:32:01    5,3       190 |     26 ms       3 ms    92 ms       8 ms     |        2087             0                     0
   12:32:06    7,3       137 |     17 ms       2 ms    70 ms       8 ms     |        1541             0                     0
   ...
   12:35:04    4,5       222 |     23 ms       0 ms   116 ms      15 ms     |        5083             0                     0
   12:35:09    4,8       208 |     21 ms       0 ms   112 ms      15 ms     |        5559             0                     0
   12:35:15    5,6       179 |     19 ms       1 ms    88 ms      13 ms     |        2718             0                     0
   12:35:20    5,2       191 |     24 ms       1 ms    95 ms      14 ms     |        2685             0                     0
   12:35:26    4,8       208 |     22 ms       0 ms   110 ms      13 ms     |        5786             0                     0
   12:35:31    4,8       209 |     20 ms       1 ms   109 ms      14 ms     |        3540             0                     0
   12:35:37    4,8       207 |     20 ms       0 ms   109 ms      13 ms     |        4857             0                     0
   12:35:42    4,8       210 |     24 ms       1 ms    95 ms      13 ms     |        2847             0                     0
   12:35:49    1,5       672 |     28 ms       0 ms   560 ms      11 ms     |        1747             0                     0
   12:35:54    2,0       506 |     20 ms       1 ms   407 ms      12 ms     |        1829             0                     0
   12:36:00    4,3       231 |     19 ms       0 ms   148 ms      11 ms     |        2003             0                     0
   12:36:05    2,9       341 |     37 ms       1 ms   208 ms      17 ms     |        4892             0                     0
   12:36:10    6,5       154 |     17 ms       0 ms    80 ms       9 ms     |        1550             0                     0
   12:36:16    4,0       249 |     24 ms       2 ms   144 ms      15 ms     |        3868             0                     0
   12:36:22    4,2       238 |     19 ms       1 ms   136 ms      15 ms     |        4126             0                     0
   12:36:27    4,4       227 |     19 ms       0 ms   132 ms      14 ms     |        4011             0                     0
   mediana: 4,8 fps, 208 ms/frame | copias 21 ms, volta 12 ms, GPU 109 ms, texturas 1 ms (contadores podem se sobrepor)
   meta de 25 fps: 0/55 amostras do mundo com media de ate 40 ms por quadro
   0-1.999 draws/frame: 20 amostras | 6,6 fps mediana, 506 ms/frame p90 das amostras | 0/20 no orcamento de 33,3 ms
   2.000-3.999 draws/frame: 23 amostras | 4,8 fps mediana, 376 ms/frame p90 das amostras | 0/23 no orcamento de 33,3 ms
   4.000-5.999 draws/frame: 12 amostras | 4,5 fps mediana, 341 ms/frame p90 das amostras | 0/12 no orcamento de 33,3 ms
   sem PSOs na fila (55/55 amostras): 4,8 fps | copias 21 ms | texturas 1 ms | GPU 109 ms | volta 12 ms
   primeira amostra sem PSOs pendentes: 0,0 s apos a primeira amostra do mundo
   espera por PSOs na gravacao (55 amostras, soma das threads): mediana 0,0 ms/frame, pico 0,0 ms/frame
   espera pelo remapeamento de texturas (265 amostras do contador): mediana 0,0 ms/frame, pico 0,0 ms/frame
   refreshes de textura adiados por pagina ausente (243 amostras): mediana de 0,0 por quadro, pico 0,0
   passe no heap de descritores (55 amostras): mediana 9,9 ms/frame, pico 20,0 ms/frame
   copias na VRAM (265 amostras): medianas de 685 passes de hash sobre 1.171 pedacos e 384 passes de comparacao por quadro
   clamps de argumentos indiretos (55 amostras): mediana de 170 por frame
   descritores dinamicos (55 amostras): mediana de 7.405 tabelas pedidas, pico de 0,0 recusadas por frame

   copias por frame (ultima amostra): 44.0 submissions; 11867 title copies 6.5 MB; 23602 refreshes 41092.0 MB, 0 skipped 0.0 MB; 227 runs 0.1 ms; 0 queries 0.00 ms, moves 11.75 ms, 2.11 MB unmapped; 1318 page faults; 759 watches 37.85 ms, 20934.6 MB checked, 20875.9 MB unchanged; 311.9 fallbacks; 369 guard faults; textures 0.1 MB watched and changed, 33.1 MB hashed, 1.9 MB of them changed, 0.0 changes the guard did not see

2) DRAWS DESCARTADOS POR MOTIVO (media por frame, 55 amostras) - e' isto que deixa a imagem preta ou em pedacos
        2,0  left out on purpose: named in VICTORY_LEAVE_OUT, left out

3) EVENTOS
   12:30:51Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=47 started_early=48 boosted=0
   12:30:56Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3138 started_early=4960 boosted=0
   12:31:30Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3151 started_early=5997 boosted=0
   12:31:30Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3174 started_early=5997 boosted=0
   12:31:31Z victory_gpu::pipeline::make: host pipelines all made made=0 loaded=3187 started_early=5997 boosted=0
   12:36:30Z victory_hle::modules::lifecycle: window closed (WM_CLOSE): suspending the title constrained=1 routines=2
   cache de shaders (apos entrar no mundo): 3139 vieram prontos do cache, 0 traduzidos ate o contador
   PSOs recusados pelo host na run: 0 distintos | com descartes reportados no mundo: 0 (55 amostras)
   shaders distintos com primeiro bind no log: 2665 (quadros em shader-evidence.json)
   validacao D3D12: 93082x ID 538 | 2026-11-30T12:31:28.317803Z  WARN victory_gpu::host: D3D12: ID3D12CommandQueue1::ExecuteCommandLists: Using SetComputeRootShaderResourceView on Command List (0x00000213F14868D0:'Unnamed ID3D12GraphicsCommandList Object'): Resource state (0x400: D3D12_RESOURCE_STATE_COPY_DEST) (promoted from COMMON state) of resource (0x000002168F1A28E0:'title buffer 0xd1f335310+0x800 on the card') (subresource: 0) is invalid for use as a root shader resource.  Expected State Bits (all): 0x40: D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE, Assumed Actual State: 0x400: D3D12_RESOURCE_STATE_COPY_DEST, Missing State: 0x40: D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE. id=538 severity=1
   validacao D3D12: 128x ID 1380 | 2026-11-30T12:30:53.353343Z  WARN victory_gpu::host: D3D12: ID3D12Device::GetResourceAllocationInfo: D3D12_RESOURCE_DESC::Alignment cannot be 4KB, since D3D12_RESOURCE_DESC::Width, D3D12_RESOURCE_DESC::Height, and/ or D3D12_RESOURCE_DESC::DepthOrArraySize are too large. 4KB alignment requires the most detailed mip level be theoretically 64KB or smaller. A 4KB tile shape for D3D12_RESOURCE_DIMENSION_TEXTURE3D and R16G16B16A16_FLOAT is 8 texels wide, 8 texels high, and 8 texels deep. When Width = 17, Height = 17, and Depth = 17, the number of tiles needed is 27, while 16 tiles is the maximum. D3D12_RESOURCE_DESC::Alignment must be 0 or 4MB (aka D3D12_DEFAULT_MSAA_RESOURCE_PLACEMENT_ALIGNMENT). id=1380 severity=2
   validacao D3D12: 7x ID 613 | 2026-11-30T12:33:37.304539Z  WARN victory_gpu::host: D3D12: ID3D12CommandList::DrawInstanced: The render target format in slot 0 does not match that specified by the current pipeline state. (pipeline state = R10G10B10A2_UNORM, render target format = R11G11B10_FLOAT, RTV ID3D12Resource* = 0x00000216D215CD80:'texture 2560x1440 f26 flags 0x1') id=613 severity=1
   validacao D3D12: 4x ID 820 | 2026-11-30T12:31:48.006163Z  WARN victory_gpu::host: D3D12: ID3D12CommandList::ClearRenderTargetView: The clear values do not match those passed to resource creation. The clear operation is typically slower as a result; but will still clear to the desired value. id=820 severity=2
   pico por comando na GPU: 2.654,02 ms | indirect [compute b58eb3ca6ee46427]
   pico por comando na GPU: 2.003,48 ms | indirect [compute 3592426e3e9142d8]
   pico por comando na GPU: 942,13 ms | indirect [compute f22a76fcb967ee59]
   pico por comando na GPU: 263,16 ms | indirect [compute 6d7fe7745ab9c6d8]
   pico por comando na GPU: 152,57 ms | indirect [compute 36f04a4ed0ad1d9b]
   brilho maximo dos ultimos frames apresentados (0=preto, 255=branco): frame=946 levels=[255, 255, 255, 255, 255, 0, 0, 0, 0, 0, 0, 0]

4) SISTEMA durante a run (163 amostras de 2 s) - o que faz o PC inteiro engasgar
   cpu_total      mediana      42,0   min       7,0   max     100,0
   cpu_victory    mediana      29,9   min       0,0   max      81,5
   ram_livre_gb   mediana      13,5   min      11,9   max      42,1
   victory_gb     mediana      27,6   min       0,0   max      29,6
   gpu_util       mediana      34,0   min       1,0   max     100,0
   vram_mib       mediana  15.478,0   min   1.426,0   max  15.800,0
   faltas_pag_s   mediana  27.916,0   min   1.405,0   max 901.723,0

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

