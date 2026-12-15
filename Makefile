.SILENT:

PACKAGE = GSM
EE_BIN = $(PACKAGE).ELF
EE_OBJS := gsm_engine.o gsm_api.o elf.o loader.o
EE_OBJS += iomanx.o filexio.o ps2fs.o fakehost.o
EE_OBJS += timer.o pad.o
# PS3 (DualShock 3) pad over USB - ds34usb module taken from Open PS2 Loader
EE_OBJS += usbd.o ds34usb.o libds34usb.o
EE_INCS += -Imodules/ds34usb/ee
# Current PS2SDK (newlib port): allow direct use of fio/fileXio headers
EE_CFLAGS += -DNEWLIB_PORT_AWARE $(EXTRA_DEFS)
	
EE_INCS +=  -I$(PS2SDK)/ee/include -I$(PS2SDK)/ports/include -I$(GSKIT)/include -I$(GSKIT)/ee/dma/include -I$(GSKIT)/ee/gs/include -I$(GSKIT)/ee/toolkit/include

EE_LIBS = -lmc -lpad -lfileXio -lpatches -ldebug -lc -lkernel -L$(GSKIT)/lib -lgskit -ldmakit

EE_LINKFILE = linkfile
EE_LDFLAGS =  -L$(PS2SDK)/ee/lib -L$(PS2SDK)/sbv/lib -s

#EE_LDFLAGS += -Xlinker -Map -Xlinker 'uncompressed $(PACKAGE).map'

all: $(EE_BIN)
	 rm -f 'uncompressed $(PACKAGE).ELF'
	 mv $(PACKAGE).ELF 'uncompressed $(PACKAGE).ELF'
	 $(EE_STRIP) 'uncompressed $(PACKAGE).ELF'
	 ps2-packer 'uncompressed $(PACKAGE).ELF' $(PACKAGE).ELF > /dev/null

dump:
	ee-objdump -D 'uncompressed $(PACKAGE).ELF' > $(PACKAGE).dump
	ps2client netdump

test:
	ps2client -h $(PS2_IP) reset
	ps2client -h $(PS2_IP) execee host:'uncompressed $(PACKAGE).ELF'

run:
	ps2client -h $(PS2_IP) reset
	ps2client -h $(PS2_IP) execee host:$(PACKAGE).ELF

line:
	ee-addr2line -e 'uncompressed $(PACKAGE).ELF' $(ADDR)

reset:
	ps2client -h $(PS2_IP) reset

clean:
	rm -f *.ELF *.o *.a *.s *.i *.map
	rm -f iomanx.c filexio.c ps2fs.c fakehost.c loader.c usbd.c ds34usb.c
	$(MAKE) -C loader clean
	$(MAKE) -C modules/ds34usb clean
	rm -f modules/ds34usb/iop/*.notiopmod*.elf

rebuild:clean all

release:rebuild
	rm -f 'uncompressed $(PACKAGE).ELF' *.o *.a *.s *.i *.map
	rm -f iomanx.c filexio.c ps2fs.c fakehost.c loader.c usbd.c ds34usb.c
	$(MAKE) -C loader clean
	$(MAKE) -C modules/ds34usb clean
	rm -f modules/ds34usb/iop/*.notiopmod*.elf

iomanx.c:
	bin2c $(PS2SDK)/iop/irx/iomanX.irx iomanx.c iomanx_irx
        
filexio.c:
	bin2c $(PS2SDK)/iop/irx/fileXio.irx filexio.c filexio_irx
            
ps2fs.c:
	bin2c $(PS2SDK)/iop/irx/ps2fs.irx ps2fs.c ps2fs_irx

fakehost.c:
	bin2c $(PS2SDK)/iop/irx/fakehost.irx fakehost.c fakehost_irx
	
usbd.c:
	bin2c $(PS2SDK)/iop/irx/usbd_mini.irx usbd.c usbd_irx

modules/ds34usb/iop/ds34usb.irx:
	$(MAKE) -C modules/ds34usb/iop

ds34usb.c: modules/ds34usb/iop/ds34usb.irx
	bin2c modules/ds34usb/iop/ds34usb.irx ds34usb.c ds34usb_irx

libds34usb.o: modules/ds34usb/ee/libds34usb.c
	$(EE_CC) $(EE_CFLAGS) $(EE_INCS) -c $< -o $@

loader.c:
	$(MAKE) -C loader
	bin2c loader/loader.elf loader.c loader_elf

include $(PS2SDK)/samples/Makefile.pref
include $(PS2SDK)/samples/Makefile.eeglobal
