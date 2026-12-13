#!/usr/bin/env bash
set -euo pipefail

# Always rebuild before booting (stops if compilation fails)
make

QEMU_FLAGS=(
    -M q35
    -m 256M
    -cdrom build/os.iso
    -no-reboot
    -no-shutdown
    -monitor stdio
)

# Optional: pass --uefi to boot with OVMF instead of Legacy BIOS
if [[ "${1:-}" == "--uefi" ]]; then
    OVMF=""
    for candidate in \
        /usr/share/ovmf/OVMF.fd \
        /usr/share/OVMF/OVMF_CODE_4M.fd \
        /usr/share/OVMF/OVMF_CODE.fd; do
        if [[ -f "$candidate" ]]; then
            OVMF="$candidate"
            break
        fi
    done

    if [[ -z "$OVMF" ]]; then
        echo "Error: OVMF firmware not found. Install it with: sudo apt install ovmf" >&2
        exit 1
    fi

    QEMU_FLAGS+=(-drive "if=pflash,format=raw,readonly=on,file=$OVMF")
fi

exec qemu-system-x86_64 "${QEMU_FLAGS[@]}"