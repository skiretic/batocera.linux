################################################################################
#
# python-mkbootimg
#
################################################################################

PYTHON_MKBOOTIMG_VERSION = d2bb0af5ba6d3198a3e99529c97eda1be0b5a093
PYTHON_MKBOOTIMG_SITE = https://android.googlesource.com/platform/system/tools/mkbootimg
PYTHON_MKBOOTIMG_SITE_METHOD = git
PYTHON_MKBOOTIMG_LICENSE = Apache-2.0

HOST_PYTHON_MKBOOTIMG_DEPENDENCIES = host-python3

# mkbootimg.py imports gki.generate_gki_certificate from its own directory
define HOST_PYTHON_MKBOOTIMG_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/mkbootimg.py $(HOST_DIR)/usr/bin/mkbootimg.py
	$(INSTALL) -D -m 0644 $(@D)/gki/generate_gki_certificate.py \
		$(HOST_DIR)/usr/bin/gki/generate_gki_certificate.py
endef

$(eval $(host-generic-package))
