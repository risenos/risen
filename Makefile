.PHONY: build clean prepare iso boot

LIMINE_DIR := boot/limine
ISO_ROOT := iso_root

build: clean
	zig build

clean:
	rm -rf .zig-cache zig-out $(ISO_ROOT) risen.iso

# Prepare the directory structure and copy bootloader files.
prepare:
	mkdir -p $(ISO_ROOT)/boot/limine
	mkdir -p $(ISO_ROOT)/EFI/BOOT

	cp $(LIMINE_DIR)/limine-bios.sys $(ISO_ROOT)/boot/limine/
	cp $(LIMINE_DIR)/limine-bios-cd.bin $(ISO_ROOT)/boot/
	cp $(LIMINE_DIR)/limine-uefi-cd.bin $(ISO_ROOT)/boot/
	cp $(LIMINE_DIR)/BOOTX64.EFI $(ISO_ROOT)/EFI/BOOT/
	cp limine.conf $(ISO_ROOT)/boot/limine/limine.conf

iso: build prepare
	cp zig-out/bin/risen $(ISO_ROOT)/boot/risen
	xorriso -as mkisofs \
		-R -r -J \
		-b boot/limine-bios-cd.bin \
		-no-emul-boot \
		-boot-load-size 4 \
		-boot-info-table \
		-hfsplus \
		-apm-block-size 2048 \
		--efi-boot boot/limine-uefi-cd.bin \
		-efi-boot-part \
		--efi-boot-image \
		--protective-msdos-label \
		-volid RISEN \
		$(ISO_ROOT) \
		-o risen.iso
	./tools/limine bios-install risen.iso

boot:
	qemu-system-x86_64 \
		-M q35 \
		-m 2G \
		-cdrom risen.iso \
		-boot d \
		-no-reboot \
		-no-shutdown \
		-serial stdio \
		-monitor none