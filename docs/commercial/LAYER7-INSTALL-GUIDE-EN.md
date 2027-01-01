# Layer7 for pfSense CE — Installation Guide

**Systemup Solução em Tecnologia** · [www.systemup.inf.br](https://www.systemup.inf.br)

> Customer-facing install guide. For licensing and activation, contact Systemup
> directly — not covered in this public document.

**After installation:** see the [illustrated first-block tutorial (Portuguese)](LAYER7-TUTORIAL-BLOQUEIO-PT.md), with screenshots for setup, licensing, a policy for one computer, testing and undoing the change.

---

## Requirements

- pfSense CE 2.7.x or 2.8.x
- Administrative access to **Diagnostics → Command Prompt**, or SSH as **root**
- Network interfaces you want to monitor already configured

---

## How to run on pfSense

Open **Diagnostics → Command Prompt**, paste **one complete line at a time**
into **Execute Shell Command**, then click **Execute**. Do not use
**Execute PHP Commands**. These commands also work over SSH as root.
Copy only the contents of the code block, without the backticks.

The examples use `/bin/sh -c` and `2>&1` to run the sequence and display
errors. Do not add `\` or line breaks. If a download fails, `&&` prevents
running an older script left in `/tmp`.

## Install or upgrade — `1.9.254_96`

The same command performs a first installation or upgrades an existing
package, preserving configuration on upgrade. The official installer checks
the manifest, signature and checksum before installing.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96' 2>&1
```

Then open **Services → Layer 7**. For upgrades, you can also use
**Services → Layer 7 → Settings → Check for updates**.

## Reinstall the published package — preserve configuration

Uses the existing official release artifact without deleting the package
first. Export the Layer7 configuration before maintenance.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-install-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/install.sh && /bin/sh /tmp/layer7-install-1.9.254_96.sh --version 1.9.254_96 --force' 2>&1
```

## Uninstall

**Complete removal:** deletes Layer7 configuration, license and local data,
and removes Layer7 anti-DoH overrides from Unbound. `--yes` confirms removal
without an interactive prompt in the browser.

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-uninstall-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/uninstall.sh && /bin/sh /tmp/layer7-uninstall-1.9.254_96.sh --clean-unbound --yes' 2>&1
```

To remove the package while keeping configuration and license for a later
installation, use this alternative. The keep-config marker protects files
during the installed package's `pkg delete` hook:

```sh
/bin/sh -c 'fetch -T 60 -o /tmp/layer7-uninstall-1.9.254_96.sh https://github.com/pablomichelin/Layer7/releases/download/v1.9.254_96/uninstall.sh && touch /var/run/layer7-uninstall-keep-config && /bin/sh /tmp/layer7-uninstall-1.9.254_96.sh --keep-config --clean-unbound --yes' 2>&1
```

## Check package version and service

```sh
/bin/sh -c 'pkg query "%n %v" pfSense-pkg-layer7; service layer7d onestatus' 2>&1
```

The package version should be `1.9.254_96`. If you see `FAIL-CLOSED` or another
error, retain the output and contact support; do not bypass validation.

---

## Verify package integrity

Each release publishes:

- `pfSense-pkg-layer7-VERSION.pkg`
- `pfSense-pkg-layer7-VERSION.pkg.sha256`
- Signed release manifest, signature and verification public key

Download assets from:  
[github.com/pablomichelin/Layer7/releases](https://github.com/pablomichelin/Layer7/releases)

---

## After installation

1. Go to **Services → Layer 7 → Settings**
2. Enable the service and select capture interfaces
3. Start with **Monitor** mode to observe traffic without blocking
4. Create policies or apply quick profiles
5. For **Enforce** (blocking), contact **Systemup** for a commercial license

---

## Support

- **Website:** [www.systemup.inf.br](https://www.systemup.inf.br)
- **Product evaluation:** [Evaluation Pack](LAYER7-EVALUATION-PACK-EN.md)

Layer7 is not affiliated with Netgate or the pfSense project.
