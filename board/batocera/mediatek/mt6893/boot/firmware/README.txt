Retroid Pocket 4 Pro: vendor firmware for Wi-Fi, Bluetooth and the speaker amplifiers.

Batocera does not ship these files. Copy them here from your own device
(its Android vendor and nvdata partitions), keeping this layout:

  WIFI_RAM_CODE_soc3_0_1a_1.bin
  soc3_0_patch_wmmcu_1a_1_hdr.bin  soc3_0_ram_wmmcu_1a_1_hdr.bin
  soc3_0_ram_wifi_1a_1_hdr.bin     soc3_0_ram_mcu_1a_1_hdr.bin
  soc3_0_ram_bt_1a_1_hdr.bin       soc3_0_ram_bt_1_1_hdr.bin
  BT_FW.cfg  bt.cfg
  aw87390_acf.bin
  mediatek/mt6893/WIFI     (Wi-Fi NVRAM, holds the device MAC address)
  mediatek/mt6893/BT_Addr  (Bluetooth address)

The kernel looks here first (firmware_class.path=/boot/firmware).
