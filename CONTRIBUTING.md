# Como contribuir

Obrigado por contribuir. PRs pequenos, explicados e medidos são muito mais
úteis que importações grandes de forks sem rastreabilidade.

## Antes de abrir um PR

- Mantenha um subsistema e uma hipótese testável por PR.
- Rebaseie na `main` e não misture formatação com alteração funcional.
- Adicione teste focado sempre que possível e rode `cargo check` nas crates
  modificadas.
- Aqueça shader cache e biblioteca de PSOs antes de comparar FPS.
- Informe hardware, driver, cena, commit, frame time, estado de PSO e imagem.

## Evidência e respeito ao repositório

Use uma tabela curta de antes/depois em Markdown e compartilhe apenas números
derivados. Não anexe dump, assets, bytecode, captura, cache, binário, log bruto
ou memória do jogo. A revisão reconhece autoria e explica cada decisão com
testes, métricas e impacto visual.

## Trabalho assistido por IA

Ferramentas de IA fazem parte do fluxo deste projeto e são bem-vindas. Quem
abre o PR continua responsável por entender, compilar, testar e explicar a
mudança proposta.

- Declare no PR quais partes tiveram ajuda de IA: investigação, hipótese,
  código, testes, documentação ou análise de métricas.
- Inclua prompt ou resumo do raciocínio apenas quando ajudar a reproduzir a
  análise; retire caminhos locais, dados do jogo, credenciais e material
  proprietário.
- Não envie uma importação extensa gerada por IA sem dividir por subsistema e
  verificar dependências.
- Sugestão de IA é hipótese, não evidência. O aceite depende de build, testes,
  cache/PSO quente, métricas e inspeção visual.
- Preserve os créditos humanos e os commits upstream, mesmo quando a
  reconciliação tiver ajuda de IA.

IA também pode revisar. Todo comentário precisa apontar arquivo, condição
observada e teste ou métrica que sustenta a conclusão.

