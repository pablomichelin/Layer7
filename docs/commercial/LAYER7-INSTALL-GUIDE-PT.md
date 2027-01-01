# Layer7 para pfSense CE — Guia de Instalação

**Systemup Solução em Tecnologia** · [www.systemup.inf.br](https://www.systemup.inf.br)

> Guia de instalação para clientes. Licenciamento e activação: contactar a
> Systemup directamente — não está neste documento público.

**Depois de instalar:** siga o [Tutorial visual do primeiro bloqueio](LAYER7-TUTORIAL-BLOQUEIO-PT.md), com telas, licença, interfaces, política por computador e teste do resultado.

---

## Requisitos

- pfSense CE 2.7.x ou 2.8.x
- Acesso administrativo a **Diagnostics → Command Prompt** ou SSH como **root**
- Interfaces de rede a monitorizar já configuradas

---

## Como executar no pfSense

Abra **Diagnostics → Command Prompt** e cole **uma linha inteira por vez**
no campo **Execute Shell Command**; clique em **Execute**. Não use o campo
**Execute PHP Commands**. Os comandos abaixo também funcionam no SSH como
root. Copie apenas o conteúdo do bloco, sem as crases.

Os exemplos usam `/bin/sh -c` e `2>&1` para executar a sequência e mostrar
os erros. Não acrescente `\` nem quebras de linha. Se o download falhar,
`&&` impede executar um script antigo que já esteja em `/tmp`.

## Instalar ou actualizar — `1.9.254_96`

O mesmo comando instala pela primeira vez ou actualiza o pacote existente,
preservando a configuração no upgrade. O instalador oficial valida
manifesto, assinatura e checksum antes de instalar.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96' 2>&1
```

Depois abra **Services → Layer 7**. Alternativa para actualizar:
**Services → Layer 7 → Definições → Verificar actualização**.

## Reinstalar o pacote publicado — preservar configuração

Reutiliza o artefacto oficial já publicado; não remove o pacote antes.
Exporte a configuração Layer7 antes de uma operação de manutenção.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96 --force' 2>&1
```

## Desinstalar

**Remoção completa:** apaga configuração, licença e dados locais Layer7;
remove também os overrides anti-DoH Layer7 do Unbound. `--yes` confirma a
remoção sem uma pergunta interactiva no navegador.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-uninstall-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/uninstall.sh && /bin/sh /tmp/layer7-uninstall-1.9.254_96.sh --clean-unbound --yes' 2>&1
```

Para remover preservando configuração e licença para instalar novamente,
use esta alternativa. O marcador keep-config protege os ficheiros durante
o hook de `pkg delete` do pacote instalado:

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-uninstall-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/uninstall.sh && touch /var/run/layer7-uninstall-keep-config && /bin/sh /tmp/layer7-uninstall-1.9.254_96.sh --keep-config --clean-unbound --yes' 2>&1
```

## Conferir versão e serviço

```sh
/bin/sh -c 'pkg query "%n %v" pfSense-pkg-layer7; service layer7d onestatus' 2>&1
```

A versão do pacote deve ser `1.9.254_96`. Se aparecer `FAIL-CLOSED` ou outro
erro, guarde a saída e contacte o suporte; não ignore validações.

---

## Verificar integridade do pacote

Cada release publica:

- `pfSense-pkg-layer7-VERSION.pkg`
- `pfSense-pkg-layer7-VERSION.pkg.sha256`
- Manifesto assinado, assinatura e chave pública de verificação

Downloads:  
[github.com/pablomichelin/Layer7/releases](https://github.com/pablomichelin/Layer7/releases)

---

## Após a instalação

1. Ir a **Services → Layer 7 → Definições**
2. Activar o serviço e seleccionar interfaces de captura
3. Começar em modo **Monitor** para observar tráfego sem bloquear
4. Criar políticas ou aplicar perfis rápidos
5. Para **Enforce** (bloqueio), contactar a **Systemup** para licença comercial

---

## Suporte

- **Website:** [www.systemup.inf.br](https://www.systemup.inf.br)
- **Avaliação do produto:** [Pacote de Avaliação](LAYER7-EVALUATION-PACK-PT.md)

O Layer7 não é afiliado à Netgate nem ao projecto pfSense.
