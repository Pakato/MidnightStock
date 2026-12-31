# MidnightStock

Addon para WoW Retail 12.1.7 e Auctionator 361. Mantém uma Shopping List com o que falta comprar. Não faz compras, não envia correio e não movimenta itens.

## Instalação

Baixe o arquivo `MidnightStock-v1.8.4.zip` em [Releases](https://github.com/Pakato/MidnightStock/releases/latest) e extraia em `World of Warcraft/_retail_/Interface/AddOns/`. Confira se o arquivo `MidnightStock/MidnightStock.toc` está diretamente nessa pasta do addon. Instale o Auctionator separadamente para usar a lista de compras.

## Primeira utilização

Em Settings, escolha a cor de destaque, ajuste a escala entre 70% e 130% e controle o botão do minimapa. Clique no valor da escala para voltar a 100%. Essas opções valem para o MidnightStock em toda a conta e não alteram o tema global do EllesmereUI.

Em `/mstock settings`, escolha Automático (WoW), English, Português (Brasil) ou Español. A opção automática segue o idioma do cliente e usa inglês para outros idiomas. A escolha é imediata e compartilhada por toda a conta. Nomes de itens, sets e comandos não são traduzidos.

O tema acompanha o EllesmereUI quando a integração está habilitada em Blizzard Skins+ → Window Skins → Third-Party Addons → MidnightStock. Sem a integração, a janela usa o estilo do WoW.

1. Com o Auctionator habilitado, entre no jogo e confirme que MidnightStock está ativo em AddOns. Se o WoW já estava aberto durante a instalação e o addon não aparecer, reinicie o cliente.
2. Use `/mstock` para escolher um set e ajustar as quantidades. O set Default começa com os dez consumíveis originais.
3. Abra o banco e aguarde a atualização das bolsas e das abas da Warband. Confira com `/mstock status`.
4. Abra Auction House → Auctionator → Shopping e selecione MidnightStock. Se já existia uma lista com esse nome na primeira utilização, procure MidnightStock 2 ou o próximo nome disponível.
5. Depois da compra, retire os itens do correio. As quantidades são atualizadas quando os itens chegam às bolsas. O addon não conta compras em trânsito.

## Sets

Para excluir um set da conta, selecione-o em **Sets**, clique em **Excluir set** no rodapé e confirme. Isso remove as atribuições de todos os personagens. O Default pode ser desmarcado em **Assignments**, mas não pode ser excluído.

Abra **Assignments** ou use `/mstock assignments`. Cada personagem começa com Default marcado. Use o menu Sets na linha do personagem para marcar ou desmarcar qualquer combinação, inclusive Default. A escolha é salva imediatamente. Sem sets, a lista gerenciada fica vazia quando esse personagem está conectado. Alterar um alt deixa a lista do personagem atual intacta. Personagens aparecem após o primeiro login com o addon.

Na aba **Sets**, Ativar e Desativar afetam o personagem conectado. O texto verde no topo e o ícone do minimapa mostram os sets ativos. O seletor indica qual set está em edição. Criar, duplicar ou selecionar um set para edição não o ativa. Use `/mstock status` para conferir a lista combinada.

Adicione por Item ID, link ou arrastando da bolsa. **Remover** retira a linha do set em edição. **Lista padrão** repõe os dez itens e quantidades originais no editor. **Salvar** confirma as alterações para todos os personagens que usam esse set. **Desfazer** descarta edições pendentes.

Cada Item ID entra uma vez. Se o Default pede 10 e reserva 40, e o extra pede 15 e reserva 20, valem 15 e 40. A coluna Comprar considera apenas os sets ativos. Passe o mouse sobre o ícone do item para ver a meta e reserva combinadas.

## Cálculo

Comprar = máximo entre zero e (meta pessoal + maior reserva ativa − bolsas − banco pessoal − Warband Bank).

Por exemplo, para 10 Flasks no personagem e 40 de reserva, com 3 nas bolsas, 5 no banco pessoal e 20 no Warband Bank, a lista pede 22. Mover 3 do banco pessoal para as bolsas não muda a compra. Quando o estoque cobre a meta, o item sai da lista.

A lista acompanha o personagem conectado. Não soma as metas de todos os alts. O excedente nas bolsas também conta para cobrir a reserva. Para manter os itens fisicamente no Warband Bank, use o Lucky's Warband Stockist. Abra o banco de novo se outro personagem tiver alterado o estoque.

## Comandos

- `/mstock` abre o painel.
- `/mstock minimap` alterna a visibilidade do baú no minimapa. Clique esquerdo abre ou fecha o painel, clique direito recalcula o estoque e arrastar muda a posição.
- `/mstock status` mostra a contagem.
- `/mstock set 241326 10 40` define 10 unidades pessoais e 40 de reserva para Flask of the Shattered Sun quando estiver em apenas um set ativo. Para itens em vários sets ativos, use o editor.
- `/mstock sync` recalcula manualmente. Com a Auction House aberta, uma alteração pode iniciar uma busca do Auctionator.

Para evitar interromper buscas e compras, a sincronização automática aguarda o fechamento da Auction House. Não inclua outros itens manualmente na lista gerenciada. O próximo recálculo restaura os itens do MidnightStock. Guarde as compras avulsas numa lista separada.

## Estoque inicial

| Consumível | Item ID | Pessoal | Reserva |
|---|---:|---:|---:|
| Flask of the Shattered Sun | 241326 | 10 | 40 |
| Flask of the Blood Knights | 241324 | 10 | 40 |
| Flask of the Magisters | 241322 | 10 | 40 |
| Potion of Recklessness | 241288 | 40 | 200 |
| Light's Potential | 241308 | 20 | 100 |
| Liquid Luster | 271887 | 20 | 100 |
| Concentrated Silvermoon Health Potion | 271884 | 40 | 200 |
| Royal Roast | 242275 | 20 | 100 |
| Thalassian Phoenix Oil | 243734 | 10 | 50 |
| Void-Touched Augment Rune | 259085 | 20 | 100 |

Royal Roast e Void-Touched Augment Rune são procurados sem filtro de qualidade. Os demais usam Rank 2. A contagem usa Item ID e não mistura versões Fleeting, Hearty ou de outra qualidade.
