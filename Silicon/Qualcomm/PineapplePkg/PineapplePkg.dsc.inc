## @file
#  SM8650 (pineapple) SoC include for ruyi. Draft 2026-12-23, derived from
#  KailuaPkg.dsc.inc (SM8550) in UniXNU/uefi-sheng @ f8cd5789.
#  No PineapplePkg exists upstream; every value below marked TODO must be
#  verified against sm8650.dtsi / 真机采集 before first boot attempt.
#  SPDX-License-Identifier: BSD-2-Clause-Patent
##

[Defines]
  USE_PHYSICAL_TIMER                         = 0
  # TODO(SM8650): errata flags copied from Kailua; verify per-core (X4/A720/A520).
  HAS_ACTLR_EL1_UNIMPLEMENTED_ERRATA         = 1
  HAS_AMCNTENSET0_EL0_UNIMPLEMENTED_ERRATA   = 1
  HAS_GIC_V3_WITHOUT_IRM_FLAG_SUPPORT_ERRATA = 1
  HAS_PSCI_MEMPROTECT_FAILING_ERRATA         = 0

!include QcomPkg/QcomPkg.dsc.inc

[BuildOptions]
  *_*_AARCH64_CC_FLAGS = -march=armv9-a+crypto+rcpc

[PcdsFixedAtBuild]
  gEfiMdeModulePkgTokenSpaceGuid.PcdAcpiDefaultOemTableId|0x2020454C50504950
  gEfiMdeModulePkgTokenSpaceGuid.PcdAcpiDefaultOemRevision|0x8650

  # CPU topology (recon 2026-12-21): 2xA520 + 3xA720高 + 2xA720低 + 1xX4.
  # TODO: cluster count for MPIDR grouping (4 domains per EPSS LUT) unverified.
  gArmPlatformTokenSpaceGuid.PcdCoreCount|8
  gArmPlatformTokenSpaceGuid.PcdClusterCount|4

  # GIC bases verified 2026-12-23真机 /proc/iomem:
  # GICD 0x17100000-0x1710ffff, GICR 0x17180000-0x1737ffff
  # (8核redistributor), arch timer 0x17421000。
  gArmTokenSpaceGuid.PcdGicDistributorBase|0x17100000
  gArmTokenSpaceGuid.PcdGicRedistributorsBase|0x17180000

  gQcomPkgTokenSpaceGuid.PcdDestinationVmCount|3

  gSiliciumPkgTokenSpaceGuid.PcdSmbiosProcessorModel|"Snapdragon (TM) 8 Gen 3 @ 3.30 GHz"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosProcessorPartNumber|"SM8650"

[LibraryClasses]
  # TODO: Kailua SEC/ACPI libs reused for compile only; SEC memory init is
  # SoC-specific and must be audited before boot.
  PlatformSecLib|KailuaPkg/Library/PlatformSecLib/PlatformSecLib.inf
  AcpiTableUpdateLib|KailuaPkg/Library/AcpiTableUpdateLib/AcpiTableUpdateLib.inf

[Components]
  QcomPkg/Drivers/IortDtDxe/IortDtDxe.inf
