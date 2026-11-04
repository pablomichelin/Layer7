# Layer7: do primeiro acesso ao primeiro bloqueio

**Tutorial visual para iniciantes · Interface de referência: 1.9.162 · Systemup**

Você vai aprender a habilitar o Layer7, criar uma regra para **bloquear o YouTube em um computador**, testar o resultado e desfazer a mudança. Depois, verá exemplos de perfis rápidos, horários, grupos e categorias de sites.

> **Sobre as imagens:** são telas demonstrativas renderizadas a partir da interface da versão indicada, com dados fictícios. Não são capturas de clientes nem comprovantes de bloqueio em produção. Os nomes podem aparecer sem acentos ou em inglês, conforme o idioma. Clique em qualquer imagem para ampliá-la.

**Já instalou o pacote?** Se ainda não, siga o [Guia de instalação](LAYER7-INSTALL-GUIDE-PT.md). Depois volte aqui. Este tutorial ensina a configuração pela interface web; não exige editar arquivos ou executar comandos no firewall.

## Escolha por onde começar

| Quero… | Ir para |
|---|---|
| Começar do zero | [1. Conhecer o exemplo](#passo-1) |
| Habilitar o serviço | [2. Abrir e ativar](#passo-2) |
| Ativar minha licença | [3. Registrar e conferir a licença](#passo-3) |
| Bloquear um site em um computador | [6. Criar a regra](#passo-6) |
| Usar um perfil pronto | [11. Perfis rápidos](#passo-11) |
| Bloquear apenas em certos horários | [12. Horários](#passo-12) |
| Trabalhar com vários computadores | [13. Grupos](#passo-13) |
| Bloquear categorias de sites | [15. Categorias web](#passo-15) |
| Liberar novamente | [16. Desfazer](#passo-16) |
| O bloqueio não funcionou | [17. Resolver dúvidas](#passo-17) |

<a id="passo-1"></a>
## 1. Entenda o exemplo antes de clicar

Imagine dois computadores atrás do mesmo pfSense:

![Exemplo visual: computador alvo e computador de controle, com os resultados esperados](images/tutorial-bloqueio/22-exemplo-rede.svg)

| Item | Exemplo deste tutorial | O que usar na sua rede |
|---|---|---|
| Interface dos computadores | `LAN (igb1)` | A LAN ou VLAN pela qual o computador chega ao pfSense |
| Computador que receberá o bloqueio | `192.168.10.50` | O IP atual do computador de teste |
| Computador de controle | `192.168.10.60` | Outro computador fora do escopo da regra |
| Site escolhido | YouTube | Primeiro repita o exemplo; depois adapte |
| Nome da política | `YouTube - computador de teste` | Um nome que explique a intenção |

**Origem** é quem acessa: o computador. **Destino** é o que ele acessa: o site.

Os endereços são apenas exemplos: substitua-os. Confirme o IP do computador nas configurações de rede dele ou em **Services → Layer 7 → Dispositivos**. Ele deve usar o pfSense como caminho para a Internet. Desative uma conexão alternativa de teste, como dados móveis ou outra VPN, se ela desviar desse caminho.

Prefira um computador de teste separado daquele usado para administrar o firewall. Se o endereço vier por DHCP, mantenha-o estável com uma reserva administrada ou use um grupo de dispositivos, como explicado mais adiante.

<a id="passo-2"></a>
## 2. Abra o Layer7 e comece em modo de observação

**Onde:** entre na interface web do pfSense e abra **Services → Layer 7 → Definicoes**.

![Tela de exemplo: Ativar pacote marcado e Modo global em monitorizar](images/tutorial-bloqueio/01-habilitar-monitor.jpg)

1. Em **Idioma**, escolha **Portugues**, se necessário.
2. Em **Ativar pacote**, marque **Executar o daemon Layer7**.
3. Em **Modo global**, escolha **monitorizar** (`monitor`).
4. Continue até **Interfaces de captura**, no passo 4, e depois grave.

| Modo | O que significa |
|---|---|
| **monitorizar / monitor** | O serviço observa o tráfego; não aplica os bloqueios Layer7 |
| **aplicar / enforce** | O serviço pode aplicar os bloqueios, com licença válida e configuração adequada |

**Resultado esperado:** o serviço estará habilitado após gravar. Ainda não é a hora de esperar um site bloqueado.

Neste primeiro exercício, configure os campos manualmente. O botão **Aplicar postura recomendada** faz várias mudanças juntas, incluindo proteções de DNS e VPN/Proxy; ele não é necessário para acompanhar este exemplo.

<a id="passo-3"></a>
## 3. Registre a licença e guarde uma cópia da configuração

O modo **monitorizar** pode ser usado sem uma licença comercial de bloqueio. Para aplicar bloqueios, você precisa de uma licença Systemup válida com essa funcionalidade.

**Onde:** na mesma página **Definicoes**, role até **Sistema → Licenca**.

![Tela de exemplo: campo do código e botão Registar; o código mostrado é fictício](images/tutorial-bloqueio/02-registar-licenca.jpg)

1. Se aparecer **Sem licenca**, informe o código recebido da Systemup.
2. Clique em **Registar** e aguarde o retorno da página.
3. Confira se o estado mudou para **Valida**. O código escrito na imagem é fictício: não serve para ativação.
4. Se aparecer **Reactivacao necessaria**, utilize o código válido e o botão de reativação apresentado pela própria tela.

![Tela de exemplo: licença válida e botão Exportar em Backup e restore](images/tutorial-bloqueio/03-licenca-backup.jpg)

Na seção **Backup e restore**, clique em **Exportar** e guarde o arquivo em local seguro antes de alterar regras existentes. Esse backup pode conter dados privados: não o publique no GitHub. O backup XML do pfSense não substitui completamente o backup próprio do Layer7.

**Resultado esperado:** licença válida para bloqueio e uma cópia da configuração guardada. Não use **Revogar licenca** para resolver uma simples dúvida de ativação. Se houver falha de registro, confira hora, DNS e acesso do firewall ao serviço de licenças e procure o suporte.

<a id="passo-4"></a>
## 4. Escolha a interface correta e grave

**Onde:** ainda em **Definicoes**, procure **Interfaces de captura**.

![Tela de exemplo: LAN selecionada em Interfaces de captura e botão Guardar definicoes](images/tutorial-bloqueio/04-captura-guardar.jpg)

1. Marque a interface interna pela qual chega o tráfego do computador de teste. No exemplo, **LAN (igb1)**.
2. Não copie `igb1` literalmente: seu pfSense pode usar `em1`, `igc1`, `vmx0` ou outro nome.
3. Para uma VLAN, selecione a interface correspondente àquela rede.
4. Clique em **Guardar definicoes** e aguarde a conclusão. Leia qualquer mensagem de erro.
5. Abra **Estado** e confira se o serviço está em execução e se a captura apresenta atividade quando o computador navega.

**Resultado esperado:** o Layer7 enxerga tráfego do computador. Se a captura não vê esse tráfego, criar mais regras não resolve o problema. Selecionar somente a WAN pode impedir identificar corretamente os computadores internos por causa do NAT.

<a id="passo-5"></a>
## 5. Prepare a identificação dos sites e o isolamento do bloqueio

**Onde:** volte a **Definicoes → Configuracao do servico**.

![Tela de exemplo: inspeção SNI ligada e modelo Escopado hibrido selecionado](images/tutorial-bloqueio/06-sni-modelo.jpg)

Para acompanhar o exemplo:

| Campo | Como configurar | Por quê |
|---|---|---|
| **Inspecao por SNI (TLS)** | Marcar | Ajuda a reconhecer o nome do site em conexões TLS/HTTP |
| **Modelo de aplicação PF** | **Escopado hibrido** (`scoped_hybrid`) | Permite limitar a política à origem/interface definida |
| **Pagina de bloqueio** | Deixar desligada neste exercício | Não é necessária para bloquear; HTTPS pode mostrar recusa/erro em vez de uma página personalizada |
| **MITM** | Manter desligado | Este tutorial não precisa descriptografar conexões ou instalar certificados |

A inspeção SNI não é MITM e não decifra o conteúdo. Ela tem limitações quando o nome do servidor está cifrado, como em ECH.

A tela do [passo 2](#passo-2) também mostra **Bloquear QUIC (UDP 443)**. Para validar navegação web por TCP, selecione a LAN de teste nessa opção. **Esse controle atua na interface, não apenas no IP da política**: pode alterar o transporte usado pelos demais clientes daquela LAN. Avalie aplicativos que dependam de QUIC antes de adotar isso na rede toda.

Não altere os controles **DoT/DoQ**, **DNS forcado**, **Unknown/sem SNI** ou **Quarentena** apenas por tentativa. Eles têm efeitos próprios. Deixe os demais ajustes como definidos pelo responsável pela rede e clique em **Guardar definicoes**. O modo global continua **monitorizar** por enquanto.

<a id="passo-6"></a>
## 6. Crie a política para o computador de teste

**Onde:** abra **Politicas → Adicionar politica**.

### 6.1 Identifique a regra e diga quem será bloqueado

![Formulário preenchido: nome da política, ação bloquear, LAN e IP 192.168.10.50](images/tutorial-bloqueio/07-regra-origem.jpg)

Preencha assim:

| Campo | Valor do exemplo |
|---|---|
| **id** | `p-youtube-teste` — identificador único, sem espaços |
| **Nome** | `YouTube - computador de teste` |
| **Prioridade** | `100` |
| **Acao** | **bloquear** (`block`) |
| **Interfaces** | Somente **LAN**, no exemplo |
| **IPs de origem** | `192.168.10.50`, substituído pelo IP real do teste |
| **CIDRs de origem** | Deixar vazio neste primeiro exemplo IPv4 |
| **CIDRs excluidos** | Deixar vazio |

Números de prioridade maiores são avaliados antes de números menores. Em uma instalação que já tenha regras, confira se outra política ou exceção tem precedência. Não altere prioridades em massa.

**Atenção ao preenchimento:** texto cinza claro dentro de um campo vazio é uma sugestão da interface, não um valor gravado.

### 6.2 Diga quais sites serão bloqueados

![Formulário preenchido: três domínios do YouTube e seletores Apps/Categorias sem marcação](images/tutorial-bloqueio/08-sites-aplicacoes.jpg)

Em **Sites/hosts**, coloque um domínio por linha:

```text
youtube.com
youtu.be
googlevideo.com
```

- `youtube.com`: site do YouTube e seus subdomínios.
- `youtu.be`: links curtos do YouTube.
- `googlevideo.com`: entrega de vídeos usada pelo serviço.

Escreva somente os domínios: **sem** `https://`, `/watch`, parâmetros ou o endereço completo de um vídeo.

Neste exercício, deixe **Apps nDPI** e **Categorias nDPI** sem seleção, e **tag_table** vazio. A regra já possui destinos por domínio. Misturar sites, aplicativos e categorias pode restringir a correspondência da regra; não significa automaticamente “bloquear qualquer um deles”.

Não selecione **HTTP**, **TLS**, **QUIC** ou **DNS** como se fossem nomes de sites: são protocolos amplos e podem atingir muitos serviços.

### 6.3 Revise o alcance e grave a regra

![Parte final do formulário: Ativa marcada, Escopo global e Quarentena desmarcados, botão Adicionar politica](images/tutorial-bloqueio/09-ativar-gravar-regra.jpg)

1. Deixe **Horario** vazio para este primeiro teste, sem marcar dias.
2. Mantenha **Ativa → Criar politica ja habilitada** marcado.
3. Mantenha **Escopo global** desmarcado: a origem já foi definida.
4. Mantenha **Quarentena origem** desmarcada: queremos bloquear os sites, não toda a saída do computador.
5. Clique em **Adicionar politica**. Aguarde e confira a mensagem de retorno.

![Exemplo da política na lista: Ativa marcada, ação block, destinos e IP de origem visíveis](images/tutorial-bloqueio/10-politica-aplicada.jpg)

**Resultado esperado:** a política aparece na lista, com **Ativa** marcada, ação `block`, os domínios e o IP correto. A palavra `block` nessa tabela corresponde a **bloquear** no formulário.

A criação já grava a política. **Guardar estado das politicas** serve para confirmar mudanças nas caixas **Ativa** da lista. O serviço ainda está em modo **monitorizar**; a regra cadastrada sozinha não comprova bloqueio.

<a id="passo-7"></a>
## 7. Confira a regra no simulador

**Onde:** em **Politicas**, abra **Simular teste**.

![Exemplo dos parâmetros: youtube.com e origem 192.168.10.50](images/tutorial-bloqueio/11-simular-parametros.jpg)

1. Em **Dominio ou IP destino**, digite `youtube.com`.
2. Em **IP de origem**, coloque o IP real do computador do teste.
3. Deixe **App nDPI** e **Categoria nDPI** em **— qualquer —**, pois este exemplo usa domínios.
4. Clique em **Testar**.
5. Confira a política indicada e o **Modo actual**. O simulador pode mostrar a decisão `BLOQUEADO` de uma política mesmo quando o modo global ainda é monitor; leia também a informação de modo.

A imagem abaixo ilustra a apresentação de um resultado quando o modo já é `enforce`, como será configurado no próximo passo:

![Exemplo demonstrativo de resultado do simulador: BLOQUEADO pela política do teste, com modo enforce](images/tutorial-bloqueio/12-simular-resultado.jpg)

**O simulador ajuda a conferir a lógica; ele não testa a navegação.** Ele não reproduz integralmente allowlist, interfaces/PF, identidade ou classificação nDPI real. Não deixe o IP de origem vazio para testar uma regra limitada a um computador: vazio ignora esse filtro na simulação.

<a id="passo-8"></a>
## 8. Mude de observar para aplicar o bloqueio

Faça esta etapa quando a licença estiver válida e a regra estiver revisada. Se já houver outras políticas ativas, passar para **aplicar** poderá colocá-las em funcionamento também: revise o conjunto antes.

**Onde:** **Definicoes → Modo global**.

![Tela de exemplo: serviço habilitado e Modo global em aplicar](images/tutorial-bloqueio/05-modo-aplicar.jpg)

1. Mantenha **Ativar pacote** marcado.
2. Troque **Modo global** de **monitorizar** para **aplicar** (`enforce`).
3. Mantenha a interface de captura correta.
4. Clique em **Guardar definicoes**, como no [passo 4](#passo-4), e aguarde.
5. Em **Estado**, confira o **modo efetivo**, a licença e a execução/captura do serviço. Não basta o seletor mostrar o modo solicitado.

Se a opção **Cortar sessoes ao armar** estiver ligada, a transição pode encerrar sessões de Internet já abertas. Faça a mudança em uma janela adequada.

**Resultado esperado:** modo efetivo **aplicar/enforce**. Se continuar em monitor ou houver erro de aplicação, resolva o aviso antes de considerar a política funcionando.

<a id="passo-9"></a>
## 9. Teste de verdade no computador, com um controle

![Quadro visual do teste: YouTube deve falhar no alvo, outro site deve abrir e o controle deve continuar livre](images/tutorial-bloqueio/22-exemplo-rede.svg)

No computador que recebeu o bloqueio:

1. Confirme novamente o IP e que a navegação passa pelo pfSense.
2. Feche abas/sessões anteriores do YouTube. Abra uma conexão nova; uma janela privativa ajuda a separar o teste, mas não limpa todos os caches e estados de rede.
3. Tente abrir o YouTube e reproduzir um vídeo.
4. Abra um site permitido, por exemplo o site da sua empresa.

Depois faça o mesmo teste de YouTube no computador de controle, fora da regra.

| Teste | Resultado esperado |
|---|---|
| YouTube no computador alvo | Acesso/vídeo impedido |
| Site permitido no computador alvo | Navegação funciona |
| YouTube no computador de controle | Navegação funciona |

**Os três resultados são necessários.** Se nenhum site abrir no alvo, o bloqueio está mais amplo que o planejado. Se os dois computadores forem bloqueados, reveja o escopo, o modelo de aplicação e outras regras.

HTTPS pode apresentar recusa de conexão, erro ou timeout, sem uma página personalizada do Layer7. Não instale certificados nem ative MITM para tentar corrigir a aparência da mensagem.

Domínios, DNS em cache, conexões existentes, IPv6, VPN, DoH, ECH e a classificação dos primeiros pacotes podem mudar o resultado. O Layer7 pode precisar observar tráfego para classificar/popular tabelas; **não há garantia de impedir todo primeiro fluxo**. Se o site abrir na primeira tentativa e falhar depois, registre essa diferença; não declare o bloqueio completo.

<a id="passo-10"></a>
## 10. Confira a correspondência e acompanhe os eventos

Use a linha da política como conferência visual do que deveria estar em vigor:

![Exemplo da política: origem, destinos, ação e estado habilitado para conferir após o teste](images/tutorial-bloqueio/10-politica-aplicada.jpg)

- **Politicas:** confirme **Ativa**, origem, interface, ação e horário. **Editar** altera a política; **Ver listas** permite examinar seus critérios.
- **Estado / Diagnosticos:** confira o serviço, captura, modo efetivo e eventuais falhas de aplicação.
- **Eventos:** procure o IP e o domínio do teste e a decisão relacionada à política. Os eventos ajudam a explicar o resultado; uma decisão do motor não substitui a verificação de navegação/PF.
- **Relatorios:** use o histórico, quando habilitado, para acompanhar o uso ao longo do tempo. Ele não é necessário para começar o primeiro bloqueio.

O botão **Guardar relatorios**, mostrado abaixo da configuração do serviço, grava somente os relatórios. Para mudar modo ou interface, use **Guardar definicoes**.

<a id="passo-11"></a>
## 11. Alternativa: use um perfil rápido pronto

Os perfis prontos reúnem domínios e aplicativos. **Este é um caminho alternativo ao exemplo manual**: evite manter duas regras iguais durante o primeiro teste.

**Onde:** **Politicas → Biblioteca de perfis** ou a seção **Perfis rapidos** da própria página.

![Biblioteca filtrada por YouTube: escolha o cartão YouTube, não Streaming todos](images/tutorial-bloqueio/13-perfil-youtube.jpg)

1. Pesquise **YouTube**. Se a categoria estiver fechada, abra-a ou use **Expandir tudo**.
2. Escolha o cartão **YouTube**. **Streaming (todos)** é outro perfil, mais abrangente.
3. Para definir o alcance antes de ativar, clique na **engrenagem — Opcoes** do cartão.

![Janela de opções do perfil: ação bloquear e interface LAN selecionada](images/tutorial-bloqueio/15-perfil-opcoes.jpg)

4. Em **Accao**, escolha **bloquear** e selecione a LAN correta.
5. Deixe **IPs isentos / CIDRs isentos** vazios neste exercício. Essa seção cria uma isenção VIP global; não é o lugar para escrever quem deve ser bloqueado.
6. Abra ou role até **Avancado** e, em **CIDRs de origem**, informe `192.168.10.50/32`, substituindo pelo IP real. `/32` representa um único endereço IPv4.

![Opções avançadas: origem 192.168.10.50/32 e botão Criar politica](images/tutorial-bloqueio/16-perfil-origem-gravar.jpg)

7. Clique em **Criar politica** e confira a política criada na lista.
8. Confirme modo efetivo **aplicar**, depois repita o teste com alvo e controle.

Se usar as chaves **Ligar/Desligar** da grade, observe o aviso de rascunho e clique em **Aplicar alteracoes** para persistir a mudança. Alterar a aparência da chave sem aplicar não conclui a operação. Revise as origens da política resultante antes de adotar o perfil.

O mesmo processo de pesquisa e revisão pode ser usado para outros perfis, como redes sociais ou pornografia. O conteúdo exato depende do perfil e das listas disponíveis. Evite ligar vários perfis ao mesmo tempo no primeiro teste.

<a id="passo-12"></a>
## 12. Exemplo: bloquear somente de segunda a sexta, das 08h às 18h

**Onde:** **Politicas → Editar**, na regra desejada, campo **Horario**.

![Exemplo de horário: Seg a Sex selecionados, início 08:00 e fim 18:00](images/tutorial-bloqueio/14-horario.jpg)

1. Marque **Seg, Ter, Qua, Qui e Sex**.
2. Em **De**, informe `08:00`; em **ate**, `18:00`.
3. Confira data, hora e fuso do pfSense.
4. Clique em **Guardar alteracoes** na edição. Na criação inicial, o botão continua sendo **Adicionar politica**.
5. Teste dentro e fora do intervalo. Outra regra pode continuar bloqueando fora desse horário.

**Sempre bloquear:** deixe dias e horas vazios. Não preencha apenas metade do intervalo. A imagem usa o formulário de criação para mostrar os mesmos campos de horário.

<a id="passo-13"></a>
## 13. Exemplo: aplicar a um grupo de computadores

**Onde:** **Politicas → Grupos → Adicionar grupo**.

![Grupo de exemplo: Equipe de teste com dois IPs individuais e botão Adicionar grupo](images/tutorial-bloqueio/19-grupo-computadores.jpg)

| Campo | Preenchimento do exemplo |
|---|---|
| **id** | `equipe-teste` |
| **Nome** | `Equipe de teste` |
| **IPs individuais** | `192.168.10.50` e `192.168.10.51`, um por linha |
| **CIDRs** | Vazio para esse grupo de apenas dois IPs |
| **Dispositivos (MAC)** | Vazio neste exemplo |
| **Unknown/sem SNI apos N pacotes** | Manter `0` neste exercício |

1. Clique em **Adicionar grupo**.
2. Volte à política e clique em **Editar**.
3. No campo **Grupos**, selecione **Equipe de teste**.
4. Para passar de um único IP para o grupo, retire o IP anterior do campo **IPs de origem** e mantenha **CIDRs de origem** vazio. Assim a origem fica descrita por um único mecanismo, fácil de conferir.
5. Grave e teste os dois membros e um computador fora do grupo.

Você também pode formar grupos por sub-rede ou MAC. O acompanhamento por MAC depende de o firewall conhecer o dispositivo e seus IPs por DHCP/ARP/vizinhança; confira **Dispositivos** e **Resync IPs dos dispositivos** após mudanças. Não presuma que o grupo foi atualizado sem conferir a associação real.

**IPv6:** uma regra só com o IPv4 do computador não representa automaticamente todos os seus endereços IPv6. Acrescente o IPv6/prefixo real em **CIDRs de origem** ou use o agrupamento adequado e confira os IPs associados. Teste IPv4 e IPv6 separadamente; o simulador mostrado acima não comprova esse cenário.

<a id="passo-14"></a>
## 14. Exemplo: bloquear uma rede, mas excluir um computador dessa regra

Este é um **segundo cenário**, diferente da regra inicial de um único computador.

**Onde:** **Politicas → Editar**.

![Exemplo: CIDR de origem 192.168.10.0/24 e exclusão 192.168.10.60/32](images/tutorial-bloqueio/17-excluir-computador.jpg)

- Limpe **IPs de origem** e seleções de grupos que não pertencem a esse novo escopo.
- Em **CIDRs de origem**, informe a sub-rede real; no exemplo, `192.168.10.0/24`.
- Em **CIDRs excluidos**, informe `192.168.10.60/32` para excluir apenas aquele computador desta regra.
- Mantenha os destinos explícitos e grave a edição.

**Resultado esperado:** os demais computadores daquela sub-rede recebem a regra; `.60` fica fora dela. Essa exclusão é **somente desta política**: o computador continua sujeito às outras regras.

Não confunda com **Isentos / Lista VIP** nas opções de perfil, que pode liberar a origem de vários bloqueios Layer7. Use a exclusão específica quando o objetivo é abrir uma exceção apenas para esta regra.

<a id="passo-15"></a>
## 15. Exemplo adicional: bloquear categorias web

Categorias web de **Listas de bloqueio / Blacklists** são listas de domínios, como `adult` ou `gambling`. Elas são diferentes de **Categorias nDPI** no formulário de políticas, que dependem da classificação do tráfego.

### 15.1 Baixe a lista pelo canal oficial

**Onde:** **Listas de bloqueio → Origem oficial e download**.

![Tela de download: origem oficial e botão Download snapshot assinada](images/tutorial-bloqueio/20-listas-download.jpg)

1. Confira a licença e a **Subscricao de conteudo**. O download corrente requer uma subscrição válida.
2. Mantenha as origens oficiais apresentadas pelo pacote.
3. Clique em **Download snapshot assinada** e acompanhe **Log de download / Actualizar log** até a conclusão.
4. Confira a snapshot ativa, o estado da cadeia de confiança e as categorias disponíveis. Não prossiga tratando um download com erro como sucesso.

As contagens das imagens são fictícias. Listas grandes usam memória e podem atingir limites de carga; selecione somente as categorias necessárias e confira os avisos de truncamento.

### 15.2 Crie uma regra limitada ao computador de teste

**Onde:** **Listas de bloqueio → Regras de Blacklist → Adicionar regra**.

![Regra de categoria: adult selecionada, origem 192.168.10.50/32 e botão Guardar regra](images/tutorial-bloqueio/21-listas-regra.jpg)

| Campo | Exemplo |
|---|---|
| **Nome da regra** | `Categorias - computador de teste` |
| **Regra activa** | Marcada |
| **Categorias a bloquear** | Somente `adult`, neste exemplo |
| **Origem — IPs ou CIDRs** | `192.168.10.50/32`, substituído pelo alvo real |
| **Excepcoes** | Vazio no primeiro teste |

A imagem mostra **Forcar DNS local para estes CIDRs** marcado. Use essa opção somente se o **DNS Resolver (Unbound)** do pfSense estiver funcionando para esses clientes e essa redireção fizer parte da configuração planejada. Ela redireciona DNS tradicional, na porta 53, para o resolver local; não equivale a bloquear todo DNS cifrado.

Clique em **Guardar regra**, confira o retorno e repita o teste com um domínio pertencente à categoria e com um site permitido. Em redes empresariais, use um domínio de teste apropriado e conhecido pelo administrador. **Não deixe a origem vazia por acidente:** nessa tela, vazio significa todos os clientes.

Whitelist, exceções, regras nativas, listas disponíveis e o modo efetivo também influenciam o resultado. Não habilite todas as categorias apenas porque estão disponíveis.

<a id="passo-16"></a>
## 16. Como desfazer o bloqueio

**Onde:** **Politicas → Politicas aplicadas**.

![Exemplo para desfazer: caixa Ativa desmarcada na regra de teste e botão Guardar estado das politicas](images/tutorial-bloqueio/18-desfazer-bloqueio.jpg)

Para desativar apenas a regra criada:

1. Localize a política pelo nome/id.
2. Desmarque **Ativa** na linha correta.
3. Clique em **Guardar estado das politicas** e aguarde a aplicação.
4. Reabra uma conexão nova no computador e confirme a liberação. Outras regras e estados/caches podem influenciar o teste.

No perfil rápido, use **Desligar** e confirme **Aplicar alteracoes**. Em uma regra de **Listas de bloqueio**, edite a regra, desmarque **Regra activa** e use **Guardar regra**.

Para suspender os bloqueios Layer7 de forma geral, volte a **Definicoes**, escolha **monitorizar** e use **Guardar definicoes**, como na [tela do passo 2](#passo-2). Isso não desativa as regras nativas do pfSense ou outros pacotes. Não desinstale o produto como primeira medida para desfazer uma única política.

<a id="passo-17"></a>
## 17. Dúvidas frequentes: veja a tela certa antes de mudar algo

| Sintoma | Tela de exemplo | O que conferir |
|---|---|---|
| A regra existe, mas o site abre | [Modo global](#passo-8) | Modo efetivo aplicar, licença válida e captura ativa |
| Parece que bloqueou todo mundo | [Origem da política](#passo-6) | IP/CIDR/interface, modelo escopado e regras adicionais |
| O computador perdeu acesso a muitos sites | [Revisão final](#passo-6) | Quarentena, protocolos amplos, destinos compartilhados e outras políticas |
| O simulador diz BLOQUEADO, mas navega | [Resultado do simulador](#passo-7) | Allowlist, interface real, IPv6, classificação, cache e limites da simulação |
| Não há captura de tráfego do cliente | [Interfaces](#passo-4) | LAN/VLAN correta e rota pelo pfSense |
| O bloqueio só aparece depois de uma tentativa | [Teste real](#passo-9) | Primeiro fluxo, estado de conexões e cache; registre o comportamento observado |
| A chave do perfil mudou, mas nada foi aplicado | [Perfis rápidos](#passo-11) | Rascunho pendente e botão Aplicar alteracoes |
| A regra funciona em horários inesperados | [Horário](#passo-12) | Dias, intervalo, fuso do pfSense e outras regras |
| Não aparecem categorias web | [Download das listas](#passo-15) | Subscrição, download validado e snapshot ativa |
| O site falha sem mostrar página do Layer7 | [Modo Aplicar](#passo-8) | HTTPS pode mostrar erro/recusa; página personalizada não é requisito |

Se precisar de ajuda, anote versão do pacote, horário, nome/id da política, modo efetivo e o que aconteceu no alvo e no controle. Compartilhe capturas sanitizadas com o suporte, sem códigos de licença, backups ou dados pessoais.

## Conferência final do primeiro bloqueio

Use novamente o exemplo visual e confira os três resultados:

![Conferência visual final: alvo bloqueado no YouTube, site permitido acessível e controle fora da regra](images/tutorial-bloqueio/22-exemplo-rede.svg)

- [ ] Pacote instalado e interface web acessível.
- [ ] Licença válida para aplicar bloqueios.
- [ ] Serviço em execução e captura na LAN/VLAN correta.
- [ ] Regra com origem e destinos explícitos, ativa e gravada.
- [ ] Modo efetivo aplicar/enforce confirmado.
- [ ] Site alvo impedido no computador certo, inclusive na navegação relevante por IPv4/IPv6.
- [ ] Site permitido e computador de controle continuam funcionando.
- [ ] Procedimento de desativação conhecido e backup guardado.

**Próxima mudança:** altere uma coisa por vez e repita o teste de alvo e controle. Para instalar/atualizar, use o [Guia de instalação](LAYER7-INSTALL-GUIDE-PT.md); para consultar as demais áreas, veja o [Manual do produto](LAYER7-MANUAL-PRODUTO-PT.md).

---

**Origem das telas:** interface Layer7 1.9.162 renderizada em ambiente local isolado; dados e resultado do simulador preparados apenas para fins didáticos. Tema-base e componentes de formulário do pfSense; telas recortadas para destacar os controles. Este guia não certifica compatibilidade de todos os appliances nem substitui a validação na rede em que for usado.

**Systemup Solução em Tecnologia** · [www.systemup.inf.br](https://www.systemup.inf.br)
Layer7 não é afiliado à Netgate ou ao projeto pfSense.
