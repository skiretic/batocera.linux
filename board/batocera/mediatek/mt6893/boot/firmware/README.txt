Retroid Pocket 4 Pro: firmware for Wi-Fi, Bluetooth and the speaker amplifiers.

Batocera does not ship these files. At the first boot it copies them from the
handheld's own Android partitions, which it only reads (the internal storage
is never written):

  from vendor_a (/vendor/firmware):
    WIFI_RAM_CODE_soc3_0_1a_1.bin
    soc3_0_patch_wmmcu_1a_1_hdr.bin  soc3_0_ram_wmmcu_1a_1_hdr.bin
    soc3_0_ram_wifi_1a_1_hdr.bin     soc3_0_ram_mcu_1a_1_hdr.bin
    soc3_0_ram_bt_1a_1_hdr.bin       soc3_0_ram_bt_1_1_hdr.bin
    BT_FW.cfg  bt.cfg (a copy of BT_FW.cfg)
    aw87390_acf.bin (aw87xxx_acf.bin, unchanged)
  from nvdata (this handheld only, do not copy to another one):
    mediatek/mt6893/WIFI     (Wi-Fi NVRAM: MAC address and radio calibration)
    mediatek/mt6893/BT_Addr  (Bluetooth address)

Only the vendor files of Android firmware 1.0.0.167 are accepted. Files that
are already here are kept. If Android's partitions are gone, Wi-Fi, Bluetooth
and the speakers stay off until the files are copied here by hand.

The kernel looks here first (firmware_class.path=/boot/firmware).
