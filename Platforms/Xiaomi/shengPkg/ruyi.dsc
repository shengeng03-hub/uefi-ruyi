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
!ifndef RUYI_RAM_GB
  # TODO(真机采集): MIX Flip ships 12/16 GiB; set from /proc/meminfo.
  DEFINE RUYI_RAM_GB             = 12
!endif

  # 0 = SM8650
  SOC_TYPE                       = 0

!include PineapplePkg/PineapplePkg.dsc.inc

[PcdsFixedAtBuild]
  # TODO(真机采集): DDR base copied from sheng; verify via /proc/iomem.
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  # TODO: stack base is sheng FD-window specific (FD @0xa7100000);
  # recompute once ruyi memory map is collected. Compile-only placeholder.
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
  # reservations; reused for compile only. Replace with ruyi map after
  # 真机采集 (RAM映射) before any boot attempt.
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
  # TODO: sheng-specific ShengDisplayDepexDxe/ShengGopLogDxe/
  # ShengBootMemoryDxe/ShengKeyInputDxe dropped; ruyi equivalents
  # (GOP log, boot memory, key input) to be ported in stage 1b.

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
