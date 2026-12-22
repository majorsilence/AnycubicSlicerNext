#!/usr/bin/env bash
set -euo pipefail

# Ensure a colors.css to satisfy GTK theme imports
cfg_dir="${SNAP_USER_DATA}/.config/gtk-3.0"
mkdir -p "$cfg_dir"
# These files may be links to the host's own GTK config, so never overwrite them
if [ ! -e "${cfg_dir}/colors.css" ] && [ ! -L "${cfg_dir}/colors.css" ]; then
  : > "${cfg_dir}/colors.css"
fi

# Create GTK settings.ini if it doesn't exist
if [ ! -e "${cfg_dir}/settings.ini" ] && [ ! -L "${cfg_dir}/settings.ini" ]; then
  cat > "${cfg_dir}/settings.ini" <<EOF
[Settings]
gtk-theme-name=Adwaita
gtk-icon-theme-name=Adwaita
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=1
gtk-menu-images=1
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
gtk-application-prefer-dark-theme=0
EOF
fi

# Point GLib to staged GIO modules and avoid stale user cache
# Build a colon-separated list of existing gio/modules dirs under $SNAP
gio_dirs=""
for d in "$SNAP"/usr/lib/*/gio/modules; do
  [ -d "$d" ] || continue
  gio_dirs="${gio_dirs:+$gio_dirs:}$d"
done
export GIO_MODULE_DIR="$gio_dirs"
rm -rf "${SNAP_USER_COMMON}/.cache/gio-modules" || true

# Disable problematic GTK modules that aren't available in snap
export GTK_MODULES=""

# Ensure proper library path for snap libraries
# Add all architecture-specific lib dirs that exist
for libdir in "$SNAP"/usr/lib/*-linux-gnu* "$SNAP/usr/lib"; do
  [ -d "$libdir" ] || continue
  LD_LIBRARY_PATH="${libdir}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
done
export LD_LIBRARY_PATH

# Ensure GTK can find its modules and immodules
for arch_dir in "$SNAP"/usr/lib/*-linux-gnu*; do
  if [ -d "$arch_dir/gtk-3.0" ]; then
    export GTK_PATH="$arch_dir/gtk-3.0"
    export GTK_IM_MODULE_FILE="$SNAP_USER_COMMON/.cache/immodules/immodules.cache"
    
    # Generate immodules cache if it doesn't exist
    if [ ! -f "$GTK_IM_MODULE_FILE" ]; then
      mkdir -p "$(dirname "$GTK_IM_MODULE_FILE")"
      if [ -x "$arch_dir/libgtk-3-0/gtk-query-immodules-3.0" ]; then
        "$arch_dir/libgtk-3-0/gtk-query-immodules-3.0" > "$GTK_IM_MODULE_FILE" 2>/dev/null || true
      fi
    fi
    break
  fi
done

exec "$@"