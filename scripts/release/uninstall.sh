#!/bin/sh
# uninstall.sh — Remoção completa do Layer7 para pfSense CE (v1.4.13+)
#
# Uso (executar no pfSense como root):
#
#   fetch -o /tmp/uninstall.sh https://github.com/pablomichelin/Layer7/releases/download/vX.Y.Z/uninstall.sh && sh /tmp/uninstall.sh
#
# Opcoes:
#   --keep-config   Preserva layer7.json, layer7.lic, CA MITM, secrets Identity
#                   e estado de check-in (/var/db)
#   --keep-license  Preserva layer7.lic e estado de check-in (/var/db)
#   --clean-unbound Verifica a retirada do bloqueio DNS no Unbound antes de remover o pacote
#   --yes           Nao pedir confirmacao
#
# O script faz:
#   1. Para o servico layer7d
#   2. Remove o pacote .pkg
#   3. Limpa ficheiros residuais
#   4. Limpa tabelas PF
#   5. Confirma os resultados da limpeza

set -eu

REPO_OWNER="pablomichelin"
REPO_NAME="Layer7"
RELEASE_VERSION_HINT=""

KEEP_CONFIG=0
KEEP_LICENSE=0
CLEAN_UNBOUND=0
AUTO_YES=0

while [ $# -gt 0 ]; do
    case "$1" in
        --keep-config)  KEEP_CONFIG=1; shift ;;
        --keep-license) KEEP_LICENSE=1; shift ;;
        --clean-unbound) CLEAN_UNBOUND=1; shift ;;
        --yes|-y)       AUTO_YES=1; shift ;;
        --help|-h)
            echo "Uso: sh uninstall.sh [--keep-config] [--keep-license] [--clean-unbound] [--yes]"
            echo ""
            echo "  --keep-config    Preserva configuração, listas, perfis, licença, CA MITM, segredos e check-in"
            echo "  --keep-license   Preserva .lic e estado de check-in"
            echo "  --clean-unbound  Verifica a retirada do bloqueio DNS no Unbound antes de remover o pacote"
            echo "  --yes            Nao pedir confirmacao"
            exit 0
            ;;
        *) echo "Opcao desconhecida: $1"; exit 1 ;;
    esac
done

# A1/A2: mesma função que pkg-deinstall.in (script standalone no release).
layer7_deinstall_init_paths() {
	_l7_etc="${LAYER7_ETC_DIR:-/usr/local/etc}"
	_l7_var_db="${LAYER7_VAR_DB_DIR:-/var/db}"
	_l7_stage="${LAYER7_PRESERVE_DIR:-${_l7_var_db}/layer7/deinstall-preserve}"
}

layer7_deinstall_secure_rm() {
	_p="$1"
	[ -n "${_p}" ] || return 0
	if [ -e "${_p}" ]; then
		chmod -R u+w "${_p}" 2>/dev/null || true
		/bin/rm -rf "${_p}"
	fi
}

layer7_deinstall_mandatory_present() {
	_etc_l7="${_l7_etc}/layer7"
	[ -d "${_etc_l7}/mitm" ] && return 0
	[ -f "${_etc_l7}/identity-ldap.secret" ] && return 0
	[ -f "${_etc_l7}/identity-radius.secret" ] && return 0
	[ -f "${_etc_l7}/identity-dc.secret" ] && return 0
	return 1
}

layer7_deinstall_stage_secrets() {
	_etc_l7="${_l7_etc}/layer7"
	_old_umask=$(umask)
	umask 077
	if [ -e "${_l7_stage}" ] || [ -L "${_l7_stage}" ]; then
		umask "${_old_umask}"
		return 1
	fi
	if ! /bin/mkdir -p "${_l7_stage}" 2>/dev/null; then
		umask "${_old_umask}"
		return 1
	fi
	if ! chmod 0700 "${_l7_stage}"; then
		umask "${_old_umask}"
		return 1
	fi
	if [ -d "${_etc_l7}/mitm" ]; then
		/bin/rm -rf "${_l7_stage}/mitm"
		if ! /bin/cp -a "${_etc_l7}/mitm" "${_l7_stage}/mitm"; then
			umask "${_old_umask}"
			return 1
		fi
		[ -d "${_l7_stage}/mitm" ] || {
			umask "${_old_umask}"
			return 1
		}
		if [ -f "${_l7_stage}/mitm/ca.key" ]; then
			if ! chmod 0600 "${_l7_stage}/mitm/ca.key"; then
				umask "${_old_umask}"
				return 1
			fi
		fi
	fi
	for _s in identity-ldap.secret identity-radius.secret identity-dc.secret; do
		if [ -f "${_etc_l7}/${_s}" ]; then
			if ! /bin/cp -p "${_etc_l7}/${_s}" "${_l7_stage}/${_s}"; then
				umask "${_old_umask}"
				return 1
			fi
			if ! chmod 0600 "${_l7_stage}/${_s}"; then
				umask "${_old_umask}"
				return 1
			fi
			[ -f "${_l7_stage}/${_s}" ] || {
				umask "${_old_umask}"
				return 1
			}
		fi
	done
	if [ -f "${_etc_l7}/profiles-custom.json" ]; then
		if ! /bin/cp -p "${_etc_l7}/profiles-custom.json" \
		    "${_l7_stage}/profiles-custom.json" ||
		    [ ! -f "${_l7_stage}/profiles-custom.json" ] ||
		    ! cmp -s "${_etc_l7}/profiles-custom.json" \
		    "${_l7_stage}/profiles-custom.json"; then
			umask "${_old_umask}"
			return 1
		fi
	fi
	umask "${_old_umask}"
	return 0
}

layer7_deinstall_restore_secrets() {
	_etc_l7="${_l7_etc}/layer7"
	/bin/mkdir -p "${_etc_l7}" || return 1
	if [ -d "${_l7_stage}/mitm" ]; then
		/bin/rm -rf "${_etc_l7}/mitm"
		/bin/mv -f "${_l7_stage}/mitm" "${_etc_l7}/mitm" || return 1
		if [ -f "${_etc_l7}/mitm/ca.key" ]; then
			chmod 0600 "${_etc_l7}/mitm/ca.key" || return 1
		fi
	fi
	for _s in identity-ldap.secret identity-radius.secret identity-dc.secret; do
		if [ -f "${_l7_stage}/${_s}" ]; then
			/bin/mv -f "${_l7_stage}/${_s}" "${_etc_l7}/${_s}" || return 1
			chmod 0600 "${_etc_l7}/${_s}" || return 1
		fi
	done
	if [ -f "${_l7_stage}/profiles-custom.json" ]; then
		/bin/mv -f "${_l7_stage}/profiles-custom.json" \
			"${_etc_l7}/profiles-custom.json" || return 1
		chown root:www "${_etc_l7}/profiles-custom.json" \
		    2>/dev/null || true
		chmod 0660 "${_etc_l7}/profiles-custom.json" 2>/dev/null || true
	fi
	return 0
}

layer7_deinstall_etc_lifecycle() {
	layer7_deinstall_init_paths
	_preserve_runtime=0
	if [ "${_keep_config}" -eq 1 ] || [ "${_is_upgrade}" -eq 1 ]; then
		_preserve_runtime=1
	fi
	if [ "${_is_upgrade}" -eq 0 ]; then
		if [ "${_keep_config}" -eq 1 ]; then
			:
		elif [ "${_keep_license}" -eq 1 ]; then
			/bin/rm -f "${_l7_etc}/layer7.json" >/dev/null 2>&1 || true
		else
			/bin/rm -f "${_l7_etc}/layer7.json" \
				"${_l7_etc}/layer7.lic" >/dev/null 2>&1 || true
		fi
	fi
	if [ "${_preserve_runtime}" -eq 1 ]; then
		[ ! -L "${_l7_etc}/layer7" ] || return 1
		[ ! -L "${_l7_etc}/layer7/blacklists" ] || return 1
		if ! layer7_deinstall_stage_secrets; then
			return 1
		fi
		# Lists contain customer rules and live feeds. Leave them in place,
		# including when uninstall.sh runs again after the package hook.
		for _entry in "${_etc_l7}"/* "${_etc_l7}"/.[!.]* "${_etc_l7}"/..?*; do
			[ -e "$_entry" ] || [ -L "$_entry" ] || continue
			case "${_entry##*/}" in
				blacklists) continue ;;
				reports) [ "${_is_upgrade}" -eq 0 ] || continue ;;
			esac
			/bin/rm -rf "$_entry" || return 1
		done
		if ! layer7_deinstall_restore_secrets; then
			return 1
		fi
		layer7_deinstall_secure_rm "${_l7_stage}"
	else
		/bin/rm -rf "${_l7_etc}/layer7"
		layer7_deinstall_secure_rm "${_l7_stage}"
	fi
	if [ "${_is_upgrade}" -eq 0 ] && [ "${_keep_config}" -eq 0 ] && \
	    [ "${_keep_license}" -eq 0 ]; then
		/bin/rm -f "${_l7_var_db}/layer7-checkin.json" \
			"${_l7_var_db}/layer7/clock-mark.json" \
			"${_l7_var_db}/layer7/content-subscription.json" \
			>/dev/null 2>&1 || true
	fi
	return 0
}

l7_uninstall_protos_cleanup() {
	[ "$KEEP_CONFIG" -eq 1 ] && return 0
	/bin/rm -f "${LAYER7_ETC_DIR:-/usr/local/etc}/layer7-protos.txt"
}

# The package helper disappears during pkg delete. Inspect the live PF after
# deletion without treating an absent table as a failed flush or a native rule
# that only references the public layer7_tagged table as a package rule.
l7_uninstall_owned_table() {
	_l7_max=0
	case "$1" in
		layer7_block|layer7_block_dst|layer7_tagged|layer7_bl_except|\
		layer7_allow_dst|layer7_localnets|layer7_localnets_fw|\
		layer7_grp_unknown|layer7_doh_resolvers|layer7_vpn_ips|\
		layer7_mitm_src|layer7_mitm_dst|layer7_mitm_dst6) return 0 ;;
		layer7_bld_*) _l7_idx=${1#layer7_bld_}; _l7_max=32 ;;
		layer7_blsrc_*) _l7_idx=${1#layer7_blsrc_}; _l7_max=32 ;;
		layer7_exc_allow_*) _l7_idx=${1#layer7_exc_allow_}; _l7_max=16 ;;
		layer7_exc_block_*) _l7_idx=${1#layer7_exc_block_}; _l7_max=16 ;;
		layer7_pdst_*) _l7_idx=${1#layer7_pdst_}; _l7_max=24 ;;
		layer7_psrc_*) _l7_idx=${1#layer7_psrc_}; _l7_max=24 ;;
		layer7_pallow_*) _l7_idx=${1#layer7_pallow_}; _l7_max=24 ;;
		layer7_pexc_*) _l7_idx=${1#layer7_pexc_}; _l7_max=24 ;;
		layer7_grp_*) _l7_idx=${1#layer7_grp_}; _l7_max=16 ;;
		layer7_uunk_*) _l7_idx=${1#layer7_uunk_}; _l7_max=16 ;;
		*) return 1 ;;
	esac
	case "$_l7_idx" in
		0) ;;
		[1-9]*)
			case "$_l7_idx" in *[!0-9]*) return 1 ;; esac ;;
		*) return 1 ;;
	esac
	[ "$_l7_idx" -lt "$_l7_max" ] 2>/dev/null
}

# Only the default layer7_tagged is covered by the known-table readback.
# Custom tag_table values may name operator-owned tables; their cleanup is
# pending. Count raw JSON keys too: json_decode alone collapses duplicates.
l7_uninstall_tag_table_uncertain() {
	_l7_config="${LAYER7_ETC_DIR:-/usr/local/etc}/layer7.json"
	if [ ! -e "$_l7_config" ] && [ ! -L "$_l7_config" ]; then
		return 0
	fi
	[ -f "$_l7_config" ] && [ ! -L "$_l7_config" ] || return 0
	_l7_tag_scan=$(L7_UNINSTALL_CONFIG="$_l7_config" php -r '
		$raw = @file_get_contents(getenv("L7_UNINSTALL_CONFIG"));
		if ($raw === false) exit(2);
		$data = json_decode($raw, true);
		if (!is_array($data)) exit(2);
		$parsedCount = 0;
		$custom = false;
		$scan = function ($value) use (&$scan, &$parsedCount, &$custom) {
			if (!is_array($value)) return false;
			foreach ($value as $key => $entry) {
				if ($key === "tag_table") {
					$parsedCount++;
					if (!is_string($entry) ||
					    ($entry !== "" && $entry !== "layer7_tagged")) {
						$custom = true;
					}
				}
				$scan($entry);
			}
		};
		$scan($data);
		$pattern = "/(?<!\\\\)\"((?:\\\\.|[^\"\\\\])*)\"\\s*:/";
		if (preg_match_all($pattern, $raw, $keys) === false) exit(2);
		$rawCount = 0;
		foreach ($keys[1] as $encodedKey) {
			$key = json_decode("\"" . $encodedKey . "\"");
			if (!is_string($key)) exit(2);
			if ($key === "tag_table") $rawCount++;
		}
		echo ($custom || $rawCount !== $parsedCount) ? "present" : "absent";
	' 2>/dev/null) || return 0
	[ "$_l7_tag_scan" = absent ] && return 1
	return 0
}

l7_uninstall_pf_readback() (
	set -f
	_l7_rules=$(pfctl -sr 2>/dev/null) || {
		echo "ERRO: leitura das regras PF falhou." >&2
		return 1
	}
	_l7_nat=$(pfctl -sn 2>/dev/null) || {
		echo "ERRO: leitura das regras NAT PF falhou." >&2
		return 1
	}
	# layer7_tagged is a public table that may appear in an operator rule.
	if printf '%s\n' "$_l7_rules" | \
	    sed -E 's/<layer7_tagged(:[^>]*)?>//g' | \
	    grep -Eq 'layer7:|<layer7_|(tag|tagged) L7ALLOW'; then
		echo "ERRO: regra Layer7 residual no PF." >&2
		return 1
	fi
	if printf '%s\n' "$_l7_nat" | \
	    grep -Eq 'layer7:|<layer7_|(tag|tagged) L7NAT'; then
		echo "ERRO: regra NAT Layer7 residual no PF." >&2
		return 1
	fi
	_l7_tables=$(pfctl -s Tables 2>/dev/null) || {
		echo "ERRO: inventario das tabelas PF indisponivel." >&2
		return 1
	}
	for _l7_table in $_l7_tables; do
		case "$_l7_table" in
			layer7_*)
				if ! l7_uninstall_owned_table "$_l7_table"; then
					echo "ERRO: tabela layer7 de propriedade incerta: $_l7_table" >&2
					return 1
				fi
				;;
		esac
	done
	for _l7_table in $_l7_tables; do
		case "$_l7_table" in
			layer7_*)
				if ! pfctl -t "$_l7_table" -T flush >/dev/null 2>&1; then
					echo "ERRO: flush PF falhou: $_l7_table" >&2
					return 1
				fi
				_l7_entries=$(pfctl -t "$_l7_table" -T show 2>/dev/null) || {
					echo "ERRO: readback PF falhou: $_l7_table" >&2
					return 1
				}
				if [ -n "$_l7_entries" ]; then
					echo "ERRO: tabela PF nao vazia: $_l7_table" >&2
					return 1
				fi
				if ! pfctl -t "$_l7_table" -T kill >/dev/null 2>&1; then
					echo "ERRO: kill PF falhou: $_l7_table" >&2
					return 1
				fi
				;;
		esac
	done
	_l7_tables=$(pfctl -s Tables 2>/dev/null) || {
		echo "ERRO: inventario das tabelas PF indisponivel apos kill." >&2
		return 1
	}
	for _l7_table in $_l7_tables; do
		case "$_l7_table" in
			layer7_*)
				if l7_uninstall_owned_table "$_l7_table"; then
					echo "ERRO: tabela Layer7 residual apos kill: $_l7_table" >&2
					return 1
				fi
				;;
		esac
	done
	_l7_rules=$(pfctl -sr 2>/dev/null) || return 1
	_l7_nat=$(pfctl -sn 2>/dev/null) || return 1
	if printf '%s\n' "$_l7_rules" | \
	    sed -E 's/<layer7_tagged(:[^>]*)?>//g' | \
	    grep -Eq 'layer7:|<layer7_|(tag|tagged) L7ALLOW'; then return 1; fi
	if printf '%s\n' "$_l7_nat" | \
	    grep -Eq 'layer7:|<layer7_|(tag|tagged) L7NAT'; then return 1; fi
	return 0
)

l7_restart_after_preflush_failure() {
	[ "$L7_WAS_RUNNING" -eq 1 ] || return 0
	if service layer7d onestart >/dev/null 2>&1 &&
	    service layer7d onestatus >/dev/null 2>&1 &&
	    pgrep -q layer7d 2>/dev/null; then
		echo "      Servico anterior reiniciado; PF requer verificacao." >&2
	else
		echo "ERRO: reinicio do servico nao confirmado; verificar servico e PF." >&2
	fi
}

# A second pkg read after preflush must agree with the initial installed
# decision. If pkg changed or the query failed, do not run pkg delete.
l7_uninstall_delete_after_preflush() {
if pkg info pfSense-pkg-layer7 >/dev/null 2>&1; then
    if [ -n "$L7_KEEP_MARKER" ] && ! l7_create_keep_marker; then
        echo "ERRO: marcador de preservacao falhou; pacote nao removido e PF pendente." >&2
        l7_restart_after_preflush_failure
        exit 1
    fi
    if ! pkg delete -y pfSense-pkg-layer7; then
        echo "ERRO: pkg delete falhou; estado do pacote e PF pendentes; limpeza residual cancelada." >&2
        l7_restart_after_preflush_failure
        exit 1
    fi
    echo "      Pacote removido."
else
    echo "ERRO: estado do pacote mudou apos preflush; pacote nao removido." >&2
    l7_restart_after_preflush_failure
    exit 1
fi
}

if [ "${LAYER7_DEINSTALL_LIB:-}" = "1" ]; then
	return 0 2>/dev/null || exit 0
fi

# Marcador de preservacao para pkg-deinstall; --keep-* deve bastar sozinho.
L7_KEEP_MARKER=""
if [ "$KEEP_CONFIG" -eq 1 ]; then
    L7_KEEP_MARKER="${LAYER7_RUN_DIR:-/var/run}/layer7-uninstall-keep-config"
elif [ "$KEEP_LICENSE" -eq 1 ]; then
    L7_KEEP_MARKER="${LAYER7_RUN_DIR:-/var/run}/layer7-uninstall-keep-license"
fi
l7_cleanup_keep_marker() {
    if [ -n "$L7_KEEP_MARKER" ]; then
        rm -f "$L7_KEEP_MARKER" 2>/dev/null || true
    fi
}
l7_create_keep_marker() {
    [ -n "$L7_KEEP_MARKER" ] || return 0
    _l7_marker_tmp=$(mktemp "${L7_KEEP_MARKER}.XXXXXX") || return 1
    if ! mv -f "$_l7_marker_tmp" "$L7_KEEP_MARKER"; then
        rm -f "$_l7_marker_tmp" 2>/dev/null || true
        return 1
    fi
    return 0
}
trap l7_cleanup_keep_marker EXIT

echo "============================================"
echo "  Layer7 para pfSense CE — Desinstalacao"
echo "  Systemup Solucao em Tecnologia"
echo "============================================"
echo ""

if [ "$(id -u)" -ne 0 ]; then
    echo "ERRO: Execute como root."
    exit 1
fi

if [ "$AUTO_YES" -eq 0 ]; then
    if [ -t 0 ]; then
        printf "Deseja remover completamente o Layer7? [s/N] "
        read -r resp
        case "$resp" in
            [sS]|[sS][iI][mM]|[yY]|[yY][eE][sS]) ;;
            *) echo "Cancelado."; exit 0 ;;
        esac
    else
        echo "Modo nao-interactivo detectado. Prosseguindo automaticamente."
        echo "(Use --yes para suprimir esta mensagem.)"
    fi
fi

# Reconcile a failed pkg info with the inventory before stopping service.
L7_PKG_INSTALLED=0
if pkg info -e pfSense-pkg-layer7 >/dev/null 2>&1; then
    L7_PKG_INSTALLED=1
else
    if ! _l7_pkg_names=$(pkg query -a '%n' 2>/dev/null); then
        echo "ERRO: inventario do pkg indisponivel; pacote nao removido." >&2
        exit 1
    fi
    if [ -z "$_l7_pkg_names" ] ||
        printf '%s\n' "$_l7_pkg_names" | grep -Fxq pfSense-pkg-layer7; then
        echo "ERRO: estado do pacote inconsistente; pacote nao removido." >&2
        exit 1
    fi
fi

echo ""
L7_PF_TAG_UNPROVEN=0
if l7_uninstall_tag_table_uncertain; then
    L7_PF_TAG_UNPROVEN=1
fi
echo "[1/5] Parando servico layer7d..."
L7_WAS_RUNNING=0
if pgrep -q layer7d 2>/dev/null; then
    L7_WAS_RUNNING=1
    if ! service layer7d onestop; then
        echo "ERRO: nao foi possivel parar layer7d; pacote nao foi removido." >&2
        exit 1
    fi
    sleep 1
    if pgrep -q layer7d 2>/dev/null; then
        echo "ERRO: layer7d continua em execucao; pacote nao foi removido." >&2
        exit 1
    else
        _l7_pgrep_rc=$?
        if [ "$_l7_pgrep_rc" -ne 1 ]; then
            echo "ERRO: consulta do processo layer7d falhou apos parada; pacote nao removido." >&2
            l7_restart_after_preflush_failure
            exit 1
        fi
    fi
    echo "      Servico parado."
else
    _l7_pgrep_rc=$?
    if [ "$_l7_pgrep_rc" -ne 1 ]; then
        echo "ERRO: consulta do processo layer7d falhou; pacote nao removido." >&2
        exit 1
    fi
    echo "      Servico nao estava em execucao."
fi

if [ "$CLEAN_UNBOUND" -eq 1 ]; then
    echo "[2/5] Verificando a limpeza do bloqueio DNS do Layer7..."
    CLEAN_RESULT=$(php -r '
        require_once("config.inc");
        require_once("functions.inc");
        require_once("services.inc");
        require_once("/usr/local/pkg/layer7.inc");
        $r = layer7_remove_unbound_anti_doh();
        if (empty($r["ok"]) || !isset($r["state"])) exit(1);
        echo $r["state"];
    ' 2>/dev/null) || CLEAN_RESULT=ERROR
    case "$CLEAN_RESULT" in
        service_restarted) echo "      Limpeza confirmada na configuracao e no Unbound em execucao." ;;
        config_only) echo "      Unbound desativado. Bloqueio removido da configuracao." ;;
        unchanged) echo "      Nenhum bloqueio DNS do Layer7 para remover." ;;
        *)
            echo "ERRO: limpeza DNS nao confirmada. Remocao interrompida." >&2
            echo "Confira Services > DNS Resolver > Custom Options e o servico Unbound antes de tentar novamente." >&2
            l7_restart_after_preflush_failure
            exit 1
            ;;
    esac
fi

echo "[2/5] Removendo pacote..."
if [ "$L7_PKG_INSTALLED" -eq 1 ]; then
    if [ ! -x /usr/local/libexec/layer7-pfctl ]; then
        echo "ERRO: helper PF ausente; pacote nao removido." >&2
        l7_restart_after_preflush_failure
        exit 1
    fi
    echo "      A limpar tabelas PF layer7 (flush-all)..."
    if ! /usr/local/libexec/layer7-pfctl flush-all; then
        echo "ERRO: flush-all PF falhou; pacote nao removido." >&2
        l7_restart_after_preflush_failure
        exit 1
    fi
fi
if [ "$L7_PKG_INSTALLED" -eq 1 ]; then
    l7_uninstall_delete_after_preflush
else
    echo "      Pacote nao estava instalado."
fi

echo "[3/5] Limpando ficheiros residuais..."

rm -f /usr/local/sbin/layer7d
rm -f /usr/local/libexec/layer7-pfctl
rm -f /usr/local/libexec/layer7-flow-pf
rm -f /usr/local/libexec/layer7-unbound-anti-doh
rm -rf /usr/local/www/packages/layer7
rm -f /usr/local/pkg/layer7.xml
rm -f /usr/local/pkg/layer7.inc
rm -f /etc/inc/priv/layer7.priv.inc
rm -f /usr/local/etc/rc.d/layer7d
rm -f /usr/local/share/pfSense-pkg-layer7/info.xml
rmdir /usr/local/share/pfSense-pkg-layer7 2>/dev/null || true
rm -f /var/run/layer7d.pid
rm -f /var/log/layer7d.log
rm -f /var/log/layer7-events.log
_l7_log_idx=1
while [ "$_l7_log_idx" -le 10 ]; do
    rm -f "/var/log/layer7d.log.${_l7_log_idx}"
    rm -f "/var/log/layer7-events.log.${_l7_log_idx}"
    _l7_log_idx=$((_l7_log_idx + 1))
done
rm -f /var/log/layer7-bl-update.log
rm -f /tmp/layer7-stats.json /var/db/layer7/layer7-stats.json \
	/var/db/layer7/layer7-stats.json.tmp
rm -f /usr/local/etc/layer7.json.sample
rm -f /usr/local/etc/layer7-protos.txt.sample
l7_uninstall_protos_cleanup || exit 1

_keep_config="$KEEP_CONFIG"
_keep_license="$KEEP_LICENSE"
_is_upgrade=0
if [ "$KEEP_CONFIG" -eq 1 ]; then
    echo "      --keep-config: preservando configuração, listas, perfis, licença, CA MITM e segredos"
elif [ "$KEEP_LICENSE" -eq 1 ]; then
    echo "      --keep-license: preservando layer7.lic e estado de check-in"
else
    echo "      Configuracao, licenca e estado local removidos."
fi
# A1: wipe de /usr/local/etc/layer7 só após staging obrigatório OK.
layer7_deinstall_etc_lifecycle || exit 1
echo "      Ficheiros residuais limpos."

echo "[4/5] Limpando tabelas PF..."
L7_PF_CLEAN=0
if l7_uninstall_pf_readback; then
    if [ "$L7_PF_TAG_UNPROVEN" -eq 0 ]; then
        L7_PF_CLEAN=1
        echo "      PF verificado: regras Layer7 ausentes e tabelas Layer7 removidas."
    else
        echo "      Readback das tabelas conhecidas OK; tag_table configurado ou inventario incerto." >&2
    fi
else
    echo "      AVISO: limpeza PF pendente; conferir regras e tabelas no pfSense." >&2
fi

if [ "$CLEAN_UNBOUND" -eq 1 ]; then
    echo "[5/5] Overrides anti-DoH ja tratados antes da remocao do pacote."
else
    echo "[5/5] Confira o DNS Resolver se usava o bloqueio DNS do Layer7."
fi

sysrc -x layer7d_enable 2>/dev/null || true

echo ""
echo "============================================"
if [ "$L7_PF_CLEAN" -eq 1 ]; then
    echo "  Layer7 removido com sucesso!"
else
    echo "  Pacote removido; limpeza PF pendente."
fi
echo "============================================"
echo ""
echo "Confirme o funcionamento normal da rede no pfSense."
echo ""
if [ "$KEEP_CONFIG" -eq 1 ] || [ "$KEEP_LICENSE" -eq 1 ]; then
    echo "Ficheiros preservados:"
    [ "$KEEP_CONFIG" -eq 1 ] && ls -la /usr/local/etc/layer7.json 2>/dev/null && ls -la /usr/local/etc/layer7.lic 2>/dev/null
    [ "$KEEP_LICENSE" -eq 1 ] && [ "$KEEP_CONFIG" -eq 0 ] && ls -la /usr/local/etc/layer7.lic 2>/dev/null
    echo ""
fi
echo "Para reinstalar a versao publica, siga as instrucoes da versao publicada em"
echo "  https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/latest"
echo "Para repor uma versao de laboratorio, use o pacote verificado do seu backup."
echo ""
[ "$L7_PF_CLEAN" -eq 1 ] || exit 2
