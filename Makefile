CXX      := g++
LD       := ld

CXXFLAGS := -std=c++20 -ffreestanding -fno-stack-protector -fno-stack-check \
            -fno-PIC -fno-PIE -fno-exceptions -fno-rtti \
            -m64 -march=x86-64 -mno-80387 -mno-mmx -mno-sse -mno-sse2 \
            -mno-red-zone -mcmodel=kernel -Wall -Wextra

LDFLAGS  := -m elf_x86_64 -nostdlib -static -z max-page-size=0x1000 -T linker.lds

BUILD    := build
ISO_ROOT := $(BUILD)/iso_root
KERNEL   := $(BUILD)/kernel.elf
ISO      := $(BUILD)/os.iso

.PHONY: all clean

all: $(ISO)

$(BUILD)/main.o: src/kernel/main.cpp src/kernel/limine.h
	mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(KERNEL): $(BUILD)/main.o linker.lds
	$(LD) $(LDFLAGS) $(BUILD)/main.o -o $@

$(ISO): $(KERNEL) limine.conf
	rm -rf $(ISO_ROOT)
	mkdir -p $(ISO_ROOT)/boot/limine $(ISO_ROOT)/EFI/BOOT
	cp $(KERNEL) $(ISO_ROOT)/boot/
	cp limine.conf \
	   limine-binary/limine-bios.sys \
	   limine-binary/limine-bios-cd.bin \
	   limine-binary/limine-uefi-cd.bin \
	   $(ISO_ROOT)/boot/limine/
	cp limine-binary/BOOTX64.EFI $(ISO_ROOT)/EFI/BOOT/
	xorriso -as mkisofs -R -r -J -b boot/limine/limine-bios-cd.bin \
	    -no-emul-boot -boot-load-size 4 -boot-info-table -hfsplus \
	    -apm-block-size 2048 --efi-boot boot/limine/limine-uefi-cd.bin \
	    -efi-boot-part --efi-boot-image --protective-msdos-label \
	    $(ISO_ROOT) -o $(ISO)
	./limine-binary/limine bios-install $(ISO)

clean:
	rm -rf $(BUILD)