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
| Resources/Configs/ruyi.toml | 就绪 | 构建#4报错 missing file 后补：格式同上游 sheng.toml（boot_shim/uefi_fd/boot_image_kernel/boot_image，无 dsc/帧缓冲字段）；uefi_fd 0xA7100000/0x300000 同 sheng/giulia/peridot，待与 fork 内 FD_BASE/FD_SIZE 核对；header_version=4（原厂 boot 实测，os_version 字段为 0 故省略） |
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

## 本轮待推送（构建#4 missing ruyi.toml 修复，未推送）
- uefi-ruyi仓库：Resources/Configs/ruyi.toml（新增）、
  docs/push-manifest.md（本清单更新）

## 构建期待确认（首次 CI）
- Include/APRIORI.inc、DXE.inc、RAW.inc、QcomPkg/Extra.fdf.inc 是否
  含 DiskIoDxe/FAT 与 Binaries 引用；缺失则在 ruyi.fdf 补 INF。
- PineapplePkg include 路径解析（PACKAGES_PATH 含 Silicon/Qualcomm，
  board.toml packages 已列）。
- Kailua SEC 库与 SM8650 的兼容性报错。

## 本轮待推送（构建#9 Binaries 修复，未推送）
- uefi-ruyi仓库（sheng分支）：
  - Platforms/Xiaomi/shengPkg/Include/APRIORI.inc（上游副本+1行改源码版DevicePathDxe）
  - Platforms/Xiaomi/shengPkg/Include/RAW.inc（上游副本+SecParti.cfg加守卫）
  - Platforms/Xiaomi/shengPkg/ruyi.dsc（显式SHENG_VENDOR_HW=0/SHENG_BOOT_GUARD=0）
  - docs/binaries-trim.md、docs/push-manifest.md（本清单更新）

## 本轮待推送（构建#10 F001 修复，未推送）
- 根因：上游 Include/DXE.inc 无守卫引用 ShengBootMemoryDxe（:49）、
  ShengKeyInputDxe（:82），ruyi.dsc 此前把两者一并 dropped，
  FDF 有、DSC 无 → error F001。sheng.dsc 原版在 [Components]
  无条件声明两者。
- 修复：ruyi.dsc [Components] 加回两者。BootMemory 为通用实现
  （读 ABL FDT memory/reserved-memory 节点加 GCD 内存，无 sheng
  硬编码地址，上限 1GB/4GB 以下），阶段1需要；KeyInput 走 SPMI
  arbiter 0x0C400000 提供 SimpleTextIn，SM8650 地址待真机核，
  编译期无碍。ShengDisplayDepexDxe/ShengGopLogDxe 仅在
  USE_CUSTOM_DISPLAY_DRIVER=1 守卫内，阶段1不进 FV，未加。
- 盘点：脚本比对 FDF 侧（ruyi.fdf+APRIORI.inc+DXE.inc+RAW.inc+
  Extra.fdf.inc+Common.fdf.inc，宏 SHENG_VENDOR_HW=0/
  USE_CUSTOM_DISPLAY_DRIVER=0/SHENG_BOOT_GUARD=0/RUYI_VENDOR_HW=0）
  77 个模块 vs DSC 侧（ruyi.dsc+PineapplePkg+QcomPkg+SiliciumPkg
  dsc.inc）组件，修复后缺失为零。
- uefi-ruyi仓库（sheng分支）：
  - Platforms/Xiaomi/shengPkg/ruyi.dsc（[Components] 加两驱动）
  - docs/push-manifest.md（本清单更新）

## 本轮待推送（构建#11 GenFv重复GUID修复，未推送）
- 报错：GenFv ERROR 2000，FVMAIN第21/42文件GUID相同
  75ca63ad-fbae-4a06-92a0-f937c671251d = UniXNURamDiskDxe
  （UniXNU/package/UniXNUPkg/Driver/UniXNURamDiskDxe INF FILE_GUID）。
  组件已全部编译通过，卡FV打包。
- 根因：上游Include/DXE.inc:50已含UniXNURamDiskDxe、:53已含
  DarwinBoot（sheng.fdf原版只在FDF加UniXNU/UniXNUDxe），
  ruyi.fdf草案又把两者加了一遍。DarwinBoot是下一个同类报错。
- 修复：ruyi.fdf删掉多加的UniXNURamDiskDxe/DarwinBoot两行，
  保留DXE.inc原版位置，与sheng.fdf一致；文件头注释同步。
- 盘点：脚本解析FVMAIN全部条目（DXE.inc+RAW.inc+ruyi.fdf+
  QcomPkg/Extra.fdf.inc+SiliciumPkg/Extra.fdf.inc，宏
  SHENG_VENDOR_HW=0/USE_CUSTOM_DISPLAY_DRIVER=0/
  SHENG_BOOT_GUARD=0/RUYI_VENDOR_HW=0/ENABLE_SECUREBOOT=0，
  APRIORI为排序引用不计文件）共53条，修复前重复恰为上述两处，
  修复后重复为零（含同名不同路径检查）；FVMAIN_COMPACT
  （Sec+FV_IMAGE+Common规则）无重复。
- uefi-ruyi仓库（sheng分支）：
  - Platforms/Xiaomi/shengPkg/ruyi.fdf（删两行重复INF+注释）
  - docs/push-manifest.md（本清单更新）

## 本轮待推送（构建#14后内存表填实，未推送）
- 背景：#14已出boot镜像，但内存表仍是sheng版且宏名对不上
  （ruyi.dsc定义RUYI_12GB_MEMORY_MAP，库认SHENG_12GB_MEMORY_MAP，
  实际走8GiB回退表），禁止直接fastboot boot。
- 修复：新增ruyi版MemoryMapLib.c（上游副本改数据：FDT
  /memory+/reserved-memory+iomem双源，Display Reserved改
  0xFC400000，高段精确四段+Top Reserved 0xAEF010000，删sheng
  独有carveout与动态cut）；ruyi.dsc补-DSHENG_12GB_MEMORY_MAP=1、
  栈基址0xA760D000保留并注明FD窗口依据（ramoops低4MiB被FD
  覆盖、0xA7400000-0xA8000000为空闲RAM）、帧缓冲1224x2912由
  panel timing坐实（stride仍假设width*4）；ruyi.toml注释对齐。
  ConfigurationMapLib/PlatformSecLib继续上游（IMEM/SMMU/MDP SID
  已核实，额外skip SID未证实）。详见docs/memory-map.md。
- 本地验证：Python复刻动态算法+真实DTB，prepared 90条、零重叠、
  Conv 10.73GiB，静态71条全页对齐。
- uefi-ruyi仓库（sheng分支）：
  - Platforms/Xiaomi/shengPkg/Library/MemoryMapLib/MemoryMapLib.c（新增）
  - Platforms/Xiaomi/shengPkg/ruyi.dsc
  - Resources/Configs/ruyi.toml
  - docs/memory-map.md（新增）、docs/push-manifest.md（本清单更新）
