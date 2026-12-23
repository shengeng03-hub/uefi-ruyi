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

  # TODO: stack base is sheng FD-window specific (FD @0xa7100000).
  # ruyi内存映射已采集 (2026-12-23): 0xa7000000-0xa73fffff为reserved,
  # 内核code 0xa8010000起; FD落点/stack base须与MemoryMapLib的ruyi
  # 内存表一起定, 现值仅供编译, 禁止真机引导。
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0xA760D000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Xiaomi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"ruyi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"Xiaomi MIX Flip"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"ruyi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"ruyi"

  # Simple Frame Buffer: ABL splash in "Display Reserved"
  # 0xFC400000/45MiB (board.toml bootimg.dtb_node). Inner panel
  # n8_42_02_0b DSC cmd, 2912x1224; ABL scan-out assumed portrait
  # 1224x2912, stride = width. TODO(真机): verify orientation/stride
  # from first GOP photo; outer screen not lit in stage 1.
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
  # TODO: sheng MemoryMapLib/ConfigurationMapLib/PlatformSecLib carry sheng
  # reservations; reused for compile only. ruyi RAM映射已采集
  # (2026-12-23, 见board.toml硬件事实), 须据此写ruyi内存表
  # (reserved段: 0x82800000-0x847fffff, 0xa7000000-0xa73fffff,
  # 0xccc00000-0xd7ffffff, 0xe3800000-0xf7bfffff,
  # 0xfb800000-0xfeefffff, 0xaef010000-0xafcbfffff等)
  # 后才能真机引导。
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
  *_*_AARCH64_CC_FLAGS = -DRUYI_16GB_MEMORY_MAP=1
!elseif $(RUYI_RAM_GB) == 12
  *_*_AARCH64_CC_FLAGS = -DRUYI_12GB_MEMORY_MAP=1
!else
  !error RUYI_RAM_GB must be 12 or 16
!endif
