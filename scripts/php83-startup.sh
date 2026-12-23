#!/usr/bin/env bash
# Mounted into php_8_3_server as /etc/container/startup.sh (thecodingmachine/php
# images run this on every container start, as the non-root docker user with
# passwordless sudo). Installs the ionCube Loader, which WizardNikzo's WHMCS core
# (billing.wizardnikzo.localhost) cannot run without — every WHMCS core file is
# ionCube-encoded, and without the loader the site serves nothing but
# "Script error: the ionCube Loader for PHP needs to be installed."
#
# The step fast-exits once provisioned, so it doesn't slow down normal
# restarts, and it logs and continues on error rather than failing the
# container's startup — php_8_3_server also serves wizardpos.localhost and the
# WizardNikzo Laravel frontier, neither of which needs ionCube, so a failure here
# must not take them down with it.
#
# WHMCS is encoded for PHP 8.2 and 8.3 only (the `ICB0 82:0 83:...` header on
# whmcs/init.php and friends), which is why WizardNikzo lives on this container and
# not on php_8_5_server with the rest.

provision_ioncube() {
    if php -m 2>/dev/null | grep -qi '^ionCube'; then
        return 0
    fi

    echo "[php83-startup] provisioning the ionCube Loader for WHMCS..."

    local php_version extension_dir arch tarball workdir loader
    php_version="$(php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;')"
    extension_dir="$(php -r 'echo ini_get("extension_dir");')"

    case "$(uname -m)" in
        aarch64|arm64) arch=aarch64 ;;
        x86_64|amd64)  arch=x86-64 ;;
        *) echo "[php83-startup] no ionCube loader is published for $(uname -m)." >&2; return 1 ;;
    esac

    tarball="ioncube_loaders_lin_${arch}.tar.gz"
    workdir="$(mktemp -d)"

    curl -fsSL -o "$workdir/$tarball" "https://downloads.ioncube.com/loader_downloads/$tarball"
    tar xzf "$workdir/$tarball" -C "$workdir"

    loader="$workdir/ioncube/ioncube_loader_lin_${php_version}.so"
    if [ ! -f "$loader" ]; then
        echo "[php83-startup] the ionCube release has no loader for PHP ${php_version}." >&2
        rm -rf "$workdir"
        return 1
    fi

    sudo cp "$loader" "$extension_dir/ioncube_loader.so"

    # ionCube is a zend_extension and must load before every other extension,
    # so it goes in a 00-prefixed file that sorts ahead of the rest. Both SAPIs
    # need it: Apache serves WHMCS, the CLI runs its crons.
    for sapi_conf_dir in /etc/php/${php_version}/*/conf.d; do
        [ -d "$sapi_conf_dir" ] || continue
        echo "zend_extension = $extension_dir/ioncube_loader.so" \
            | sudo tee "$sapi_conf_dir/00-ioncube.ini" >/dev/null
    done

    rm -rf "$workdir"

    echo "[php83-startup] ionCube Loader ready."
}

if ! ( set -euo pipefail; provision_ioncube ); then
    echo "[php83-startup] provision_ioncube failed, WHMCS on billing.wizardnikzo.localhost will stay down until this is fixed (see: WizardServer/scripts/php83-startup.sh)." >&2
fi

exit 0
