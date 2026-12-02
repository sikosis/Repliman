## Haiku Generic Makefile v2.6 ##

NAME = Repliman
TYPE = APP
APP_MIME_SIG = application/x-vnd.rxc-repliman

SRCS = \
	src/xHeaderListItem.cpp \
	src/xListItem.cpp \
	src/replimanWindow.cpp \
	src/replimanApp.cpp \
	src/main.cpp

RDEFS =
RSRCS = resources/repliman.rsrc resources/data.rsrc

LIBS = be $(STDCPPLIBS)
LIBPATHS =
SYSTEM_INCLUDE_PATHS = /boot/system/develop/headers/private/app
LOCAL_INCLUDE_PATHS = src

OPTIMIZE := FULL
LOCALES =
DEFINES =
WARNINGS = ALL
SYMBOLS := FALSE
DEBUGGER =
COMPILER_FLAGS = -std=c++17
LINKER_FLAGS = -Xlinker -s -Xlinker -x
APP_VERSION =
DRIVER_PATH =

HPKG_VERSION = 0.1
HPKG_REVISION = 2
HPKG_ARCH = $(shell getarch -p 2>/dev/null)
HPKG_STAGING = objects.hpkg
HPKG_FILE = repliman-$(HPKG_VERSION)-$(HPKG_REVISION)_$(HPKG_ARCH).hpkg

DEVEL_DIRECTORY := \
	$(shell findpaths -r "makefile_engine" B_FIND_PATH_DEVELOP_DIRECTORY)
include $(DEVEL_DIRECTORY)/etc/makefile-engine

.PHONY: hpkg
hpkg: $(TARGET)
	@if [ -z "$(HPKG_ARCH)" ]; then \
		echo "Unable to determine the Haiku package architecture." >&2; \
		exit 1; \
	fi
	@command -v package >/dev/null 2>&1 || { \
		echo "The Haiku package command is required to build an HPKG." >&2; \
		exit 1; \
	}
	@if [ -e "$(HPKG_FILE)" ]; then \
		echo "$(HPKG_FILE) already exists; increase HPKG_REVISION." >&2; \
		exit 1; \
	fi
	rm -rf "$(HPKG_STAGING)"
	mkdir -p "$(HPKG_STAGING)/apps"
	mkdir -p "$(HPKG_STAGING)/data/deskbar/menu/Applications"
	cp "$(TARGET)" "$(HPKG_STAGING)/apps/$(NAME)"
	ln -s "../../../../apps/$(NAME)" \
		"$(HPKG_STAGING)/data/deskbar/menu/Applications/$(NAME)"
	sed -e 's|@VERSION@|$(HPKG_VERSION)|g' \
		-e 's|@REVISION@|$(HPKG_REVISION)|g' \
		-e 's|@ARCHITECTURE@|$(HPKG_ARCH)|g' \
		packaging/Repliman.PackageInfo.in > "$(HPKG_STAGING)/.PackageInfo"
	package create -C "$(HPKG_STAGING)" "$(abspath $(HPKG_FILE))"
	rm -rf "$(HPKG_STAGING)"
	if [ -f "/boot/home/config/non-packaged/bin/umami" ]; then
		/boot/home/config/non-packaged/bin/umami publish $(HPKG_FILE)
	fi
