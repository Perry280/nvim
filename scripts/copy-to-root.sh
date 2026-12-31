#!/usr/bin/env bash

if [[ "$EUID" -ne 0 ]]; then
    echo "error: run script as root"
    exit 1
fi

ROOT_NVIM_DIR="/root/.config/nvim"
NVIM_DIR="/home/alex/.config/nvim"

if [[ ! -d "$NVIM_DIR" ]]; then
    echo "error: nvim directory not found"
    exit 1
fi

rm -r "/root/."{config,cache,local/share,local/state}"/nvim"
echo "Removed nvim folders from root home."

mkdir -p "$ROOT_NVIM_DIR"
echo "Created nvim folder in root .config folder."

cp -r "$NVIM_DIR/"{init.lua,lua,lsp,plugin} "$ROOT_NVIM_DIR"
echo "Copied nvim files to root nvim."
