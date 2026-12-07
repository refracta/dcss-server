#!/bin/bash

source "$DGL_CONF_HOME/dgl-manage.conf"
sed -i 's|CONFIG_MORGUE_URL|https://archive.nemelex.cards/morgue/%n/|g' "$DGL_CONF_HOME/config.py"
sed -i 's|CONFIG_SERVER_ID|crawl.nemelex.cards|g' "$DGL_CONF_HOME/config.py"
sed -i 's|CONFIG_DGL_SERVER|crawl.nemelex.cards|g' "$DGL_CONF_HOME/dgl-manage.conf"
sed -i 's|CONFIG_WEB_SAVEDUMP_URL|https://archive.nemelex.cards/saves|g' "$DGL_CONF_HOME/dgl-manage.conf"
cp -r $DGL_CONF_HOME/server/etc/webserver/* $WEBDIR
bash "$SCRIPTS/utils/apply-webserver-patches.sh" "$DGL_CONF_HOME/server/etc/webserver-patches" "$WEBDIR" || exit 1
# Replace the DWEM defaults in the Webtiles config, preserving each browser's preferences.
grep -Eq '^[[:space:]]*(var|let|const) socket_server =' "$WEBDIR/templates/client.html" || exit 1
sed -E -i '
    /^[[:space:]]*localStorage\.removeItem\("DWEM"\);[[:space:]]*$/d
    /^[[:space:]]*localStorage\.DWEM_MODULES = JSON\.stringify\([[:space:]]*$/,/^[[:space:]]*\);[[:space:]]*$/d
    /^[[:space:]]*(var|let|const) socket_server =/i\
      localStorage.DWEM_MODULES = JSON.stringify(\
        ["io-hook", "site-information", "websocket-factory", "rc-manager", "command-manager", "module-manager", "cnc-banner", "cnc-userinfo", "sound-support", "cnc-chat", "cnc-public-chat", "cnc-event", "convenience-module", "cnc-splash-screen", "wtrec", "advanced-rc-editor", "translation-module", "map-predictor"].map(m => "../modules/" + m + "/index.js")\
      );
' "$WEBDIR/templates/client.html" || exit 1
grep -qxF '# CRAWL.NEMELEX.CARDS' /dgldir/data/crawl-git-settings/init.txt || sed -i '1i# CRAWL.NEMELEX.CARDS' /dgldir/data/crawl-git-settings/init.txt
# Apply private settings to the source config before publishing.
if ! bash "$(dirname "${BASH_SOURCE[0]}")/setup-cnc-private-config.sh"; then
    exit 1
fi
dgl publish --confirm > /dev/null 2>&1
echo
