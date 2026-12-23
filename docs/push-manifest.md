# uefi-ruyi 待推送文件清单

目标仓库 https://github.com/shengeng03-hub/uefi-ruyi（默认分支 sheng，
fork 自 UniXNU/uefi-sheng @ f8cd5789）。本地源在
~/workspace/unixnu-ruyi/uefi-ruyi/，路径即仓库内路径。
2026-12-23 填实，未推送、未触发构建。

| 仓库路径 | 状态 | 说明 |
|---|---|---|
| Platforms/Xiaomi/shengPkg/ruyi.dsc | 就绪（草案） | 由 sheng.dsc 改：PLATFORM_NAME/GUID、OUTPUT Build/ruyiPkg、FLASH_DEFINITION ruyi.fdf、RUYI_VENDOR_HW=0、SMBIOS ruyi、帧缓冲 1224x2912（Display Reserved 0xFC400000）、UniXNU 四件套组件；RUYI_RAM_GB=12/DDR基址已采集填实，栈/MemoryMapLib待写ruyi内存表 |
| Platforms/Xiaomi/shengPkg/ruyi.fdf | 就绪（草案） | 由 sheng.fdf 改：FD 名保持 SILICIUM_UEFI、RUYI_VENDOR_HW 条件、补 UniXNURamDiskDxe/DarwinBoot INF、去掉 sheng DTB 注释块 |
| Silicon/Qualcomm/PineapplePkg/PineapplePkg.dsc.inc | 就绪（草案） | 上游无 SM8650 pkg，由 KailuaPkg.dsc.inc 改：SM8650 SMBIOS、8 核/4 簇、ACPI OEM；GIC基址已真机核实（0x17100000/0x17180000），errata/SEC库待核 |
| docs/binaries-trim.md | 就绪 | Binaries 阶段1裁剪原则与阶段3自备路径 |
| docs/push-manifest.md | 就绪 | 本清单 |
| README.md（本地 uefi-ruyi/README.md） | 待定 | 改动清单，推到仓库根会覆盖上游 README，推送前决定是否改名 docs/ruyi-porting.md |

## 真机采集后状态（2026-12-23）
- 已填实：RUYI_RAM_GB=12（MemTotal 11442704 kB）、
  PcdSystemMemoryBase=0x80000000（RAM首段0x816e1000）、
  GICD/GICR基址（0x17100000/0x17180000-0x1737ffff）、
  Wi-Fi cnss PCIe BAR、UFS/EPSS地址（board.toml硬件事实）。
- 仍占位（禁止直接真机引导）：PcdCPUCoresStackBase与
  MemoryMapLib/ConfigurationMapLib/PlatformSecLib的ruyi内存表
  （RAM/reserved段已采集，须据此写表）；board.toml
  dram_size/owned_memory_size待stage2定语义。
- 帧缓冲方向/stride：1224x2912 竖屏假设，首次 GOP 拍照验证。
- errata标志：待对照SM8650资料核。
- Wi-Fi/触摸IC精确型号：阶段3驱动用，阶段1不阻塞，采集法见
  unixnu-ruyi/docs/collect.md。
- fastboot max-download-size：镜像大小上限，待fastboot采集。

## 本轮待推送（2026-12-23采集填实，未推送）
- unixnu-ruyi仓库：board.toml、docs/collect.md
- uefi-ruyi仓库：Platforms/Xiaomi/shengPkg/ruyi.dsc、
  Silicon/Qualcomm/PineapplePkg/PineapplePkg.dsc.inc、
  docs/push-manifest.md

## 构建期待确认（首次 CI）
- Include/APRIORI.inc、DXE.inc、RAW.inc、QcomPkg/Extra.fdf.inc 是否
  含 DiskIoDxe/FAT 与 Binaries 引用；缺失则在 ruyi.fdf 补 INF。
- PineapplePkg include 路径解析（PACKAGES_PATH 含 Silicon/Qualcomm，
  board.toml packages 已列）。
- Kailua SEC 库与 SM8650 的兼容性报错。
