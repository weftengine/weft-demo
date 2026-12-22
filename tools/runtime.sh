# Sourced by the scripts that run the engine's runtime (with $root set to the repository): sets $exe to the runtime tools/build-engine.sh built in engine/Bin/publish/runtime.
# Stops when there is none, or when it was built from another commit than the one engine/ is at: the game's scripts and scene are written for the submodule's engine, and an older
# runtime fails on what it does not know yet (a component, a setting).
exe="$root/engine/Bin/publish/runtime/Weft.Runtime"
[ -x "$exe" ] || exe="$exe.exe"
[ -x "$exe" ] || { echo "Build the engine first: tools/build-engine.sh" >&2; exit 1; }

# `Weft.Runtime --version` says `Weft <version> (<commit>) <platform> <mode>`; a runtime built outside a git checkout has no commit, and is not checked.
built=$("$exe" --version 2>/dev/null | sed -n 's/^Weft [^ ]* (\([0-9a-f]\{7,40\}\)).*/\1/p')
engine=$(git -C "$root/engine" rev-parse HEAD 2>/dev/null || true)
if [ -n "$built" ] && [ -n "$engine" ]; then
  case "$engine" in
    "$built"*) ;;
    *) echo "The runtime was built from engine $built, but engine/ is at $(git -C "$root/engine" rev-parse --short=7 HEAD): rebuild it with tools/build-engine.sh" >&2; exit 1 ;;
  esac
fi
