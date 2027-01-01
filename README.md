# Layer7 for pfSense CE — Public Distribution

> **Systemup Solução em Tecnologia** · [www.systemup.inf.br](https://www.systemup.inf.br)

Public repository for **the current signed package and product documentation**.
Source code and internal engineering docs are not published here.

**Current public package (`latest`):** **`1.9.254_96`**
SHA256: `879024f2f03ec7c38d92f993cfab6f629899f4e510b93d557412fe52b3431cab`
Release: [v1.9.254_96](https://github.com/pablomichelin/Layer7/releases/tag/v1.9.254_96)

This is a corrective release. Qualification: pfSense CE2.9.2/FreeBSD16 amd64
with the ABI15 package tested in the isolated lab. Other environments require
their own validation. This is not a claim of full product homologation.

This repository publishes **only the latest package**. Older package releases
are not available for download.

---

## Documentation

**Primeiro uso?** Siga o **[Tutorial visual: habilitar e fazer o primeiro bloqueio](docs/commercial/LAYER7-TUTORIAL-BLOQUEIO-PT.md)**.
Telas preenchidas, exemplo por computador, teste de navegação e como desfazer.

| Document | Description |
|----------|-------------|
| **[Tutorial de bloqueio com telas (PT)](docs/commercial/LAYER7-TUTORIAL-BLOQUEIO-PT.md)** | **Passo a passo para iniciantes** |
| **[Manual do Produto (PT)](docs/commercial/LAYER7-MANUAL-PRODUTO-PT.md)** | **Start here** — hub + guia do operador |
| [Evaluation Pack (EN)](docs/commercial/LAYER7-EVALUATION-PACK-EN.md) | Product evaluation |
| [Evaluation Pack (PT)](docs/commercial/LAYER7-EVALUATION-PACK-PT.md) | Avaliação do produto |
| [Product Overview (EN)](docs/commercial/LAYER7-PRODUCT-OVERVIEW-EN.md) | Features and use cases |
| [Product Overview (PT)](docs/commercial/LAYER7-PRODUCT-OVERVIEW-PT.md) | Funcionalidades |
| [Installation Guide (EN)](docs/commercial/LAYER7-INSTALL-GUIDE-EN.md) | Install, upgrade, uninstall |
| [Installation Guide (PT)](docs/commercial/LAYER7-INSTALL-GUIDE-PT.md) | Instalação |
| [GitHub Releases](https://github.com/pablomichelin/Layer7/releases/latest) | Current `.pkg`, installer, checksums |

**Licensing and activation** are not documented in depth publicly. Contact
Systemup for commercial licenses, trials, and enforce mode.

---

## Quick install (`1.9.254_96`)

No pfSense: **Diagnostics → Command Prompt → Execute Shell Command**.
Cole a linha inteira e clique em **Execute**. Também funciona via SSH como
root. Não cole no campo PHP; não acrescente `\` ou quebras de linha.

**Instalar / actualizar (install / upgrade):**

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96' 2>&1
```

**Reinstalar preservando configuração (reinstall):**

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96 --force' 2>&1
```

**Desinstalar completamente (uninstall):** apaga configuração, licença e
dados locais Layer7, e limpa os overrides anti-DoH Layer7 do Unbound.
Para preservar configuração/licença, veja o [guia PT](docs/commercial/LAYER7-INSTALL-GUIDE-PT.md).

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-uninstall-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/uninstall.sh && /bin/sh /tmp/layer7-uninstall-1.9.254_96.sh --clean-unbound --yes' 2>&1
```

The official installer verifies the release manifest, signature and checksum.
See the [English guide](docs/commercial/LAYER7-INSTALL-GUIDE-EN.md) for details.

Then open **Services → Layer 7** in the pfSense web UI.

---

## Modes

| Mode | Description |
|------|-------------|
| **Monitor** | Free — observe traffic, no blocking |
| **Enforce** | Commercial license from Systemup (contact sales) |

---

## Contact

- **Website:** [www.systemup.inf.br](https://www.systemup.inf.br)

For evaluation, pricing, licensing, and MSP partnerships — contact Systemup.

---

Layer7 is not affiliated with Netgate or the pfSense project.  
pfSense® is a registered trademark of Electric Sheep Fencing LLC d/b/a Netgate.
