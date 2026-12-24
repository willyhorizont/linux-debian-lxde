path_src_rslt="/tmp/src-rslt-to-drag"
rm -rf path_src_rslt
mkdir -p /tmp/src-rslt-to-drag
cp ~/Codes/linux-debian-lxde/{bt,net,cam,mic,vol,powr-indctr}.sh /tmp/src-rslt-to-drag
thunar path_src_rslt

NEW_TABS=(
    "/tmp/src-rslt-to-drag"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/open-dir.sh" thunar "${NEW_TABS[@]}"
