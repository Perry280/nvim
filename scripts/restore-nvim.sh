#!/usr/bin/env bash

NVIM_DIR="$XDG_CONFIG_HOME/nvim" 

rm -r --interactive=never "$HOME/."{cache,local/share,local/state}"/nvim"
rm "$NVIM_DIR/nvim-pack-lock.json"
