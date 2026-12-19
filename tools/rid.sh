#!/bin/sh
# Prints the .NET runtime identifier of this machine: linux-x64, win-x64, osx-arm64 or osx-x64.
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) echo linux-x64 ;;
  Darwin-arm64) echo osx-arm64 ;;
  Darwin-x86_64) echo osx-x64 ;;
  MINGW*-x86_64 | MSYS*-x86_64 | CYGWIN*-x86_64) echo win-x64 ;;
  *) echo "unsupported platform: $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac
