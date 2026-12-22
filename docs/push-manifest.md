# uefi-ruyi 待推送文件清单

目标仓库 https://github.com/shengeng03-hub/uefi-ruyi（默认分支 sheng，
fork 自 UniXNU/uefi-sheng @ f8cd5789）。本地源在
~/workspace/unixnu-ruyi/uefi-ruyi/，路径即仓库内路径。
2026-12-23 填实，未推送、未触发构建。

| 仓库路径 | 状态 | 说明 |
|---|---|---|
| Platforms/Xiaomi/shengPkg/ruyi.dsc | 就绪（草案） | 由 sheng.dsc 改：PLATFORM_NAME/GUID、OUTPUT Build/ruyiPkg、FLASH_DEFINITION ruyi.fdf、RUYI_VENDOR_HW=0、SMBIOS ruyi、帧缓冲 1224x2912（Display Reserved 0xFC400000）、UniXNU 四件套组件；内存/栈/RAM 占位待采集 |
| Platforms/Xiaomi/shengPkg/ruyi.fdf | 就绪（草案） | 由 sheng.fdf 改：FD 名保持 SILICIUM_UEFI、RUYI_VENDOR_HW 条件、补 UniXNURamDiskDxe/DarwinBoot INF、去掉 sheng DTB 注释块 |
| Silicon/Qualcomm/PineapplePkg/PineapplePkg.dsc.inc | 就绪（草案） | 上游无 SM8650 pkg，由 KailuaPkg.dsc.inc 改：SM8650 SMBIOS、8 核/4 簇、ACPI OEM；GIC 基址/errata/SEC 库为 Kailua 复制待核 |
| docs/binaries-trim.md | 就绪 | Binaries 阶段1裁剪原则与阶段3自备路径 |
| docs/push-manifest.md | 就绪 | 本清单 |
| README.md（本地 uefi-ruyi/README.md） | 待定 | 改动清单，推到仓库根会覆盖上游 README，推送前决定是否改名 docs/ruyi-porting.md |

## 必须等真机采集后才能填实（现为占位，禁止直接真机引导）
- RAM 映射：PcdSystemMemoryBase、PcdCPUCoresStackBase、RUYI_RAM_GB
  （12/16）、MemoryMapLib/ConfigurationMapLib/PlatformSecLib 的 ruyi
  内存表（现复用 sheng，仅供编译）；board.toml dram_size/
  owned_memory_size 同步。
- 帧缓冲方向/stride：1224x2912 竖屏假设，首次 GOP 拍照验证。
- GIC 基址与 errata 标志：对照 sm8650.dtsi 或 /proc/iomem。
- Wi-Fi/触摸 IC 型号：阶段 3 驱动用，阶段 1 不阻塞。
- fastboot max-download-size：镜像大小上限。

## 构建期待确认（首次 CI）
- Include/APRIORI.inc、DXE.inc、RAW.inc、QcomPkg/Extra.fdf.inc 是否
  含 DiskIoDxe/FAT 与 Binaries 引用；缺失则在 ruyi.fdf 补 INF。
- PineapplePkg include 路径解析（PACKAGES_PATH 含 Silicon/Qualcomm，
  board.toml packages 已列）。
- Kailua SEC 库与 SM8650 的兼容性报错。
