# Armazenamento da sessão

## 2026-11-28 — auditoria C: / D:

O workspace, os caches de tradução e as bibliotecas de PSO ficam em `D:\VIctoryWorkspace` e `D:\victory-data`; não há cache de run do projeto direcionado a `C:`.

O consumo inesperado do disco do sistema é cache do driver, produzido por compilações D3D12 dos muitos executáveis candidatos:

| Caminho atual | Arquivos | Tamanho |
| --- | ---: | ---: |
| `C:\Users\<usuario>\AppData\Local\NVIDIA\DXCache` | 499 | 44,34 GiB |
| `C:\Users\<usuario>\AppData\Local\D3DSCache` | 254 | 44,23 GiB |

No instante da auditoria, `C:` tinha 17,70 GiB livres e `D:` 500,45 GiB livres. A movimentação integral para `D:\victory-data\driver-cache` com junctions nos dois caminhos de origem foi tentada com o jogo/build encerrados, mas o Windows/NVIDIA ainda mantinha arquivos abertos. A operação foi interrompida sem apagar a origem; os 38 arquivos pequenos que chegaram a ser movidos foram restaurados antes de continuar.

Próximo passo: fazer a troca logo após reiniciar a sessão do Windows, antes de abrir jogo/overlay/compilador. Os junctions preservam os caminhos esperados pelo driver e fazem todos os próximos arquivos ocuparem D:, sem tocar em dumps do jogo nem nos caches de tradução/PSO.

### Alívio imediato aplicado

Como o ambiente não concedeu o privilégio administrativo necessário para criar junctions, foram movidos sem apagar quatro blobs inativos e não bloqueados do cache NVIDIA para `D:\victory-data\driver-cache\archive-20261128`: 8 GiB + 4 GiB + 2 GiB + 1 GiB. A verificação posterior confirmou `C:` com 32,69 GiB livres e os 15 GiB preservados no arquivo em `D:`. O diretório de cache ativo em C: permanece normal; nenhum arquivo de jogo, fonte, shader traduzido ou biblioteca PSO foi removido.
