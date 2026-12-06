# PanVK on the Mali-G77 (Valhall v9, job manager) needs Mesa main plus the v9
# work: github.com/skiretic/rp4pro-mesa rp4pro-panvk-v9 (2a97b578f4e) checked
# out at local/mesa-panvk-v9. The host build follows (pkg-generic.mk).
MESA3D_OVERRIDE_SRCDIR = $(BR2_EXTERNAL_BATOCERA_PATH)/local/mesa-panvk-v9
