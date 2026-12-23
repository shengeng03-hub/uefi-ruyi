## @file
#  Xiaomi MIX Flip (ruyi, SM8650) platform DSC. Draft 2026-12-23, derived
#  from sheng.dsc in UniXNU/uefi-sheng @ f8cd5789. Lives inside shengPkg
#  because Include fragments hardcode shengPkg paths (see ../../README.md).
#  Parameters follow ~/workspace/unixnu-ruyi/board.toml.
#  SPDX-License-Identifier: BSD-2-Clause-Patent
##

[Defines]
  PLATFORM_NAME                  = ruyi
  PLATFORM_GUID                  = 5C234A44-5354-42C3-B2F0-BDAA5C9B1711
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/ruyiPkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = RELEASE|DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = shengPkg/ruyi.fdf
  USE_CUSTOM_DISPLAY_DRIVER      = 0

  # Stage 1: Mu drivers only, ABL splash scan-out kept (same rationale as
  # sheng: vendor HW init blanks the panel). Flip to 1 only in stage 3.
  RUYI_VENDOR_HW                 = 0
  # Include/APRIORI.inc, DXE.inc, RAW.inc guard every Binaries/sheng
  # vendor driver with SHENG_VENDOR_HW (sheng.dsc defines it = 0).
  # ruyi.dsc previously left it undefined; define explicitly so the
  # stage 1 trim does not depend on undefined-macro semantics.
  SHENG_VENDOR_HW                = 0
!ifndef SHENG_BOOT_GUARD
  DEFINE SHENG_BOOT_GUARD         = 0
!endif
!ifndef RUYI_RAM_GB
  # 2026-12-23真机采集: MemTotal 11442704 kB = 12GB版 (非16GB)。
  DEFINE RUYI_RAM_GB             = 12
!endif

  # 0 = SM8650
  SOC_TYPE                       = 0

!include PineapplePkg/PineapplePkg.dsc.inc

[PcdsFixedAtBuild]
  # DDR base verified 2026-12-23真机 /proc/iomem: System RAM首段
  # 0x816e1000-0x819fffff, 低段至0xffffffff, 高段
  # 0x880000000-0xaffffefff, 段合计约11.19GiB (12GB版)。
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  # FD window 0xA7000000..0xA8000000 shared with sheng (ruyi.toml
  # uefi_fd.base=0xA7100000/size=0x300000): on ruyi the low 4MiB is
  # ramoops (FD overwrites it, pstore lost) and 0xA7400000..0xA8000000
  # is free RAM (FDT /memory a2700000+35900000, iomem agrees), so the
  # sheng stack/heap layout inside the window is kept as-is.
  # MemoryMapLib carries the matching ruyi table (docs/memory-map.md).
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0xA760D000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Xiaomi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"ruyi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"Xiaomi MIX Flip"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"ruyi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"ruyi"

  # Simple Frame Buffer: ABL splash in "Display Reserved"
  # 0xFC400000/45MiB (FDT splash_region cont_splash_region, injected
  # label via board.toml bootimg.dtb_node; MemoryMapLib maps it
  # Reserv WRITE_THROUGH). Inner panel n8_42_02_0b timing in FDT is
  # width 1224 (0x4C8) x height 2912 (0xB60) portrait, so scan-out
  # orientation is settled; stride is still assumed = width*4 (no
  # stride PCD exists) - verify from first GOP photo, garbled
  # diagonal text means padded stride. Outer screen not lit stage 1.
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1224
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2912
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferFontScale|2
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferDelay|0

  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"
!if $(RUYI_VENDOR_HW) == 0
  gQcomPkgTokenSpaceGuid.PcdBuildXblHobs|FALSE
!endif

[LibraryClasses]
  # MemoryMapLib is the ruyi table (Library/MemoryMapLib/MemoryMapLib.c
  # in this fork, FDT+iomem sourced, docs/memory-map.md).
  # ConfigurationMapLib/PlatformSecLib stay upstream sheng: config
  # values are Qcom-generic (IMEM 0x14680000 verified in FDT, vendor
  # drivers off in stage 1) and PlatformSecLib only runs
  # ShengPrepareMemoryMap(FDT) + SMMU detach of MDP streams
  # (0x1C00/0x1C01 verified in FDT iommus, SMMU base 0x15000000
  # verified; extra skip SIDs 0x1C03/0x1C04/0x2801/0x2C01 are sheng's,
  # unconfirmed on SM8650).
  MemoryMapLib|shengPkg/Library/MemoryMapLib/MemoryMapLib.inf
!if $(RUYI_VENDOR_HW) == 0
  PlatformSecLib|shengPkg/Library/PlatformSecLib/PlatformSecLib.inf
!endif
  ConfigurationMapLib|shengPkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf

[Components]
  # UniXNU integration (unixnu.com firmware requirements):
  # UniXNU + UniXNUDxe + DarwinBoot + UniXNURamDiskDxe; DiskIoDxe/FAT
  # come via Include/DXE.inc (verify on first CI build).
  UniXNUPkg/Application/UniXNU/UniXNU.inf
  UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf
  UniXNUPkg/Driver/UniXNURamDiskDxe/UniXNURamDiskDxe.inf
  DarwinBootPkg/Driver/DarwinBoot.inf
  # Include/DXE.inc references these two unguarded (build #10 F001:
  # in FDF, not in DSC). Both are generic enough for stage 1 compile:
  # ShengBootMemoryDxe adds DRAM from the ABL FDT memory/reserved-memory
  # nodes to the GCD map (no hardcoded sheng addresses; limits are
  # ADD_LIMIT 1GB / ADD_BELOW 4GB), ShengKeyInputDxe polls SPMI keys
  # (arbiter 0x0C400000, TODO verify on SM8650 before relying on input).
  shengPkg/Drivers/ShengBootMemoryDxe/ShengBootMemoryDxe.inf
  shengPkg/Drivers/ShengKeyInputDxe/ShengKeyInputDxe.inf
  # TODO: ShengDisplayDepexDxe/ShengGopLogDxe only referenced under
  # USE_CUSTOM_DISPLAY_DRIVER=1 (DXE.inc), dropped for stage 1;
  # ruyi equivalents to be ported in stage 1b/3.

[LibraryClasses]
  UniXNULib|UniXNUPkg/Library/UniXNULib/UniXNULib.inf
  FdtLib|MdePkg/Library/BaseFdtLib/BaseFdtLib.inf

[BuildOptions]
!if $(RUYI_RAM_GB) == 16
  !error ruyi memory map is 12 GiB only; write the 16 GiB table first
!elseif $(RUYI_RAM_GB) == 12
  # MemoryMapLib.c keys on the sheng macro name; defining only
  # RUYI_12GB_MEMORY_MAP silently selected the 8 GiB fallback table
  # in builds up to #14.
  *_*_AARCH64_CC_FLAGS = -DSHENG_12GB_MEMORY_MAP=1 -DRUYI_12GB_MEMORY_MAP=1
!else
  !error RUYI_RAM_GB must be 12 or 16
!endif
