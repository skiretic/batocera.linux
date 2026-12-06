################################################################################
#
# panvk-v9: Mesa main (board package-override.mk) with buildroot's mesa3d.mk
#
################################################################################

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_MT6893),y)
# Mesa main dropped the vc4 NEON option that mesa3d.mk still passes
MESA3D_CONF_OPTS := $(filter-out -Dgallium-vc4-neon=%,$(MESA3D_CONF_OPTS))
endif
