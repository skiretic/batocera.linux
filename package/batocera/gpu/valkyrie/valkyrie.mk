################################################################################
#
# valkyrie
#
################################################################################

VALKYRIE_VERSION = c58d5d9e7dc3ff346faa39df0014db08fda1ae86
VALKYRIE_SITE = $(call github,skiretic,valkyrie,$(VALKYRIE_VERSION))
VALKYRIE_LICENSE = MIT, SGI, Khronos
VALKYRIE_LICENSE_FILES = \
	docs/license.rst \
	licenses/MIT \
	licenses/SGI-B-2.0

# the OpenCL kernels are compiled with this tree's own compiler
HOST_VALKYRIE_DEPENDENCIES = \
	host-libclc \
	host-libdrm \
	host-llvm \
	host-python-mako \
	host-python-pyyaml \
	host-spirv-tools

HOST_VALKYRIE_CONF_ENV = \
	LLVM_CONFIG="$(HOST_DIR)/bin/llvm-config"

HOST_VALKYRIE_CONF_OPTS = \
	-Dglvnd=disabled \
	-Dgallium-drivers= \
	-Dtools=panfrost \
	-Dllvm=enabled \
	-Dmesa-clc=enabled \
	-Dinstall-mesa-clc=true \
	-Dinstall-precomp-compiler=true \
	-Dplatforms= \
	-Dprecomp-compiler=enabled \
	-Dpanfrost-rust=false \
	-Dglx=disabled \
	-Dvulkan-drivers=

# kept apart from host-mesa3d's tools of the same name
define HOST_VALKYRIE_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/compiler/clc/mesa_clc $(HOST_DIR)/libexec/valkyrie/mesa_clc
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/compiler/spirv/vtn_bindgen2 $(HOST_DIR)/libexec/valkyrie/vtn_bindgen2
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/panfrost/clc/panfrost_compile $(HOST_DIR)/libexec/valkyrie/panfrost_compile
endef

VALKYRIE_DEPENDENCIES = \
	host-bison \
	host-flex \
	host-python-mako \
	host-python-pyyaml \
	host-valkyrie \
	expat \
	libdrm \
	spirv-tools \
	zlib

VALKYRIE_CONF_ENV = PATH="$(HOST_DIR)/libexec/valkyrie:$(BR_PATH)"

# the tarball has no .git: report this commit, not the enclosing tree's
VALKYRIE_NINJA_ENV = MESA_GIT_SHA1_OVERRIDE=$(VALKYRIE_VERSION)

VALKYRIE_CONF_OPTS = \
	-Dvulkan-drivers=panfrost \
	-Dgallium-drivers= \
	-Dopengl=false \
	-Degl=disabled \
	-Dgbm=disabled \
	-Dgles1=disabled \
	-Dgles2=disabled \
	-Dglx=disabled \
	-Dglvnd=disabled \
	-Dllvm=disabled \
	-Dmesa-clc=system \
	-Dprecomp-compiler=system \
	-Dmicrosoft-clc=disabled \
	-Dpanfrost-rust=false \
	-Dgallium-va=disabled

ifeq ($(BR2_PACKAGE_MESA3D_NEEDS_X11),y)
VALKYRIE_DEPENDENCIES += \
	xlib_libX11 \
	xlib_libXext \
	xlib_libXdamage \
	xlib_libXfixes \
	xlib_libXrandr \
	xlib_libXxf86vm \
	xorgproto \
	libxcb
VALKYRIE_PLATFORMS += x11
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
VALKYRIE_DEPENDENCIES += xlib_libxshmfence
endif

ifeq ($(BR2_PACKAGE_WAYLAND),y)
VALKYRIE_DEPENDENCIES += wayland wayland-protocols
VALKYRIE_PLATFORMS += wayland
endif

VALKYRIE_CONF_OPTS += \
	-Dplatforms=$(subst $(space),$(comma),$(VALKYRIE_PLATFORMS))

ifeq ($(BR2_PACKAGE_LIBDISPLAY_INFO),y)
VALKYRIE_DEPENDENCIES += libdisplay-info
VALKYRIE_CONF_OPTS += -Ddisplay-info=enabled
else
VALKYRIE_CONF_OPTS += -Ddisplay-info=disabled
endif

ifeq ($(BR2_PACKAGE_MESA3D_NEEDS_ELFUTILS),y)
VALKYRIE_DEPENDENCIES += elfutils
endif

ifeq ($(BR2_PACKAGE_VALGRIND),y)
VALKYRIE_CONF_OPTS += -Dvalgrind=enabled
VALKYRIE_DEPENDENCIES += valgrind
else
VALKYRIE_CONF_OPTS += -Dvalgrind=disabled
endif

ifeq ($(BR2_PACKAGE_HAS_LIBUDEV),y)
VALKYRIE_DEPENDENCIES += libudev
endif

ifeq ($(BR2_PACKAGE_LIBUNWIND),y)
VALKYRIE_CONF_OPTS += -Dlibunwind=enabled
VALKYRIE_DEPENDENCIES += libunwind
else
VALKYRIE_CONF_OPTS += -Dlibunwind=disabled
endif

ifeq ($(BR2_PACKAGE_LM_SENSORS),y)
VALKYRIE_CONF_OPTS += -Dlmsensors=enabled
VALKYRIE_DEPENDENCIES += lm-sensors
else
VALKYRIE_CONF_OPTS += -Dlmsensors=disabled
endif

ifeq ($(BR2_PACKAGE_ZSTD),y)
VALKYRIE_CONF_OPTS += -Dzstd=enabled
VALKYRIE_DEPENDENCIES += zstd
else
VALKYRIE_CONF_OPTS += -Dzstd=disabled
endif

# only the driver and its manifest: the drirc files belong to mesa3d
define VALKYRIE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/panfrost/vulkan/libvulkan_valkyrie.so \
		$(TARGET_DIR)/usr/lib/libvulkan_valkyrie.so
	$(INSTALL) -D -m 0644 $(@D)/buildroot-build/src/panfrost/vulkan/valkyrie_icd.*.json \
		$(TARGET_DIR)/usr/share/vulkan/icd.d/valkyrie_icd.$(BR2_ARCH).json
endef

$(eval $(meson-package))
$(eval $(host-meson-package))
