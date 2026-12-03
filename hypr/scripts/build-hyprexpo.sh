#!/usr/bin/env bash
# Build the hyprexpo workspace-overview plugin for the *running* Hyprland and
# install it to ~/.local/lib/hyprland-plugins/hyprexpo.so (loaded by the
# hl.plugin.load line in hyprland.lua).
#
# Re-run after every Hyprland rebuild or upgrade, after logging back in.
#
# Why not `hyprpm add`: Hyprland here is built from source into /usr/local, and
# the dependency headers installed there can be newer than the libraries the
# running Hyprland was built with and has loaded (e.g. aquamarine 0.15.1 headers
# while Hyprland 0.56.2 runs aquamarine 0.14.0, whose IOutput vtable differs).
# A plugin compiled against such headers can crash the compositor. This script
# reads the exact library versions from the running process and, for any
# mismatch, compiles against that version's headers, taken read-only from the
# local source checkout with `git archive`. Nothing in /usr/local is touched.
set -euo pipefail

SRC_ROOT=${SRC_ROOT:-$HOME/source/all-hyprland}
PLUGIN_REPO=https://github.com/sandwichfarm/hyprexpo.git
PLUGIN_SRC=$SRC_ROOT/hyprexpo
SDK_DIR=${XDG_DATA_HOME:-$HOME/.local/share}/hypr-plugin-sdk
OUT=$HOME/.local/lib/hyprland-plugins/hyprexpo.so
# Libraries whose headers Hyprland's own headers expose to plugins
LIBS=(aquamarine hyprutils hyprlang hyprgraphics hyprcursor)

die() { echo "error: $*" >&2; exit 1; }
log() { echo ">> $*"; }

# --- 1. The running Hyprland, and headers from the same commit ---------------
pid=$(pgrep -xo Hyprland) || die "Hyprland is not running"
commit=$(hyprctl version -j | jq -r .commit)
inc=$(pkg-config --variable=prefix hyprland)
hdr_commit=$(sed -n 's/^#define GIT_COMMIT_HASH *"\([0-9a-f]*\)".*/\1/p' "$inc/hyprland/src/version.h")
[[ $hdr_commit == "$commit" ]] ||
	die "Hyprland headers in $inc are for ${hdr_commit:0:7}, but the running Hyprland is ${commit:0:7}.
       If you just installed a new Hyprland, log out and back in, then re-run."
log "running Hyprland ${commit:0:7}; installed Hyprland headers match"

# --- 2. Match dependency headers to the libraries actually loaded -----------
needed=$(readelf -d "/proc/$pid/exe" | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p')
extra_includes=()
for lib in "${LIBS[@]}"; do
	soname=$(grep -m1 "^lib$lib\.so\." <<<"$needed") || continue # not linked directly
	# The file mapped into the process whose SONAME is the one Hyprland asked for
	# (a process can map two versions, e.g. hyprutils pulled in by a dependency).
	loaded=""
	while read -r f; do
		dyn=$(readelf -d "$f")
		if grep -q "SONAME.*\[$soname\]" <<<"$dyn"; then loaded=$f; break; fi
	done < <(grep -oE "/[^ ]*/lib$lib\.so[^ ]*" "/proc/$pid/maps" | sort -u)
	[[ -n $loaded ]] || die "can't find the loaded $soname in the Hyprland process"
	running_ver=${loaded##*.so.}
	header_ver=$(pkg-config --modversion "$lib")
	if [[ $running_ver == "$header_ver" ]]; then
		log "$lib $running_ver: installed headers match"
		continue
	fi
	sdk=$SDK_DIR/$lib-$running_ver
	if [[ ! -d $sdk/include ]]; then
		git -C "$SRC_ROOT/$lib" rev-parse -q --verify "v$running_ver^{commit}" >/dev/null ||
			die "$lib: Hyprland runs $running_ver but the headers are $header_ver, and $SRC_ROOT/$lib has no tag v$running_ver"
		rm -rf "$sdk.tmp" && mkdir -p "$sdk.tmp"
		git -C "$SRC_ROOT/$lib" archive "v$running_ver" include | tar -x -C "$sdk.tmp"
		mv "$sdk.tmp" "$sdk"
	fi
	log "$lib: Hyprland runs $running_ver, installed headers are $header_ver -> using $sdk/include"
	extra_includes+=("-I$sdk/include")
done

# --- 3. Plugin source at the commit pinned for this Hyprland -----------------
[[ -d $PLUGIN_SRC/.git ]] || git clone -q "$PLUGIN_REPO" "$PLUGIN_SRC"
git -C "$PLUGIN_SRC" fetch -q origin
# Pin lines look like: ["<hyprland commit>", "<plugin commit>"], # 0.56.2
toml=$(git -C "$PLUGIN_SRC" show origin/HEAD:hyprpm.toml)
pin_line=$(grep -m1 "\"$commit\"" <<<"$toml") ||
	die "hyprexpo has no pin for Hyprland ${commit:0:7} yet (see its hyprpm.toml)"
pin=$(grep -oE '"[0-9a-f]{40}"' <<<"$pin_line" | tail -1 | tr -d '"')
git -C "$PLUGIN_SRC" checkout -q --detach "$pin"
log "hyprexpo at pinned commit ${pin:0:7}"

# --- 4. Build ----------------------------------------------------------------
# The Makefile puts EXTRA_FLAGS before the pkg-config includes, so the matched
# headers win. It normally sets EXTRA_FLAGS to --no-gnu-unique (lets the plugin
# be unloaded); keep that.
extra="--no-gnu-unique ${extra_includes[*]}"
make -s -C "$PLUGIN_SRC" clean
make -s -C "$PLUGIN_SRC" all CXX=g++ EXTRA_FLAGS="$extra"
so=$PLUGIN_SRC/hyprexpo.so

# --- 5. Verify before installing ---------------------------------------------
# a) No header of an overridden library came from the mismatched install.
includes=$(make -s -C "$PLUGIN_SRC" --eval 'print-includes: ; @echo $(INCLUDES)' print-includes)
# shellcheck disable=SC2086 # word splitting of compiler flags is intended
deps=$(cd "$PLUGIN_SRC" && g++ -std=c++2b ${extra_includes[*]} $includes -M src/*.cpp)
for flag in "${extra_includes[@]}"; do
	lib=$(basename "$(dirname "${flag#-I}")") # .../aquamarine-0.14.0/include -> aquamarine-0.14.0
	lib=${lib%-*}
	bad="$(pkg-config --variable=includedir "$lib")/$lib"
	grep -q "$bad" <<<"$deps" && die "$lib headers leaked in from $bad; not installing"
	log "$lib: all $(grep -o "${flag#-I}/[^ ]*" <<<"$deps" | sort -u | wc -l) headers came from the matched copy"
done
# b) The plugin doesn't pull in a different copy of any shared library.
while read -r dep; do
	grep -qxF "$dep" <<<"$needed" || die "hyprexpo.so links $dep, which the running Hyprland doesn't use"
done < <(readelf -d "$so" | sed -n 's/.*Shared library: \[\(lib\(aquamarine\|hypr\|lua\)[^]]*\)\]/\1/p')
log "linked libraries are consistent with the running Hyprland"

# --- 6. Install (atomic rename: a loaded copy is never overwritten in place) --
mkdir -p "$(dirname "$OUT")"
cp "$so" "$OUT.new"
mv -f "$OUT.new" "$OUT"
log "installed $OUT"
echo "If hyprexpo was already loaded, log out and back in to use the new build."
