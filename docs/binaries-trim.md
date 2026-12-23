# Binaries 裁剪清单（ruyi）

Binaries 是子模块 Project-Silicium/Device-Binaries（sheng 基线
a1501e0c），内含各设备专有固件。ruyi 阶段 1（RUYI_VENDOR_HW=0，
Mu 驱动 + ABL splash GOP）原则：**不加载任何 vendor 硬件驱动**，
Binaries 只需满足构建期引用，运行时不依赖。

## 阶段 1：裁到能编
- 保留子模块指针不动（board.toml submodules 已列 Binaries），
  不删除、不改 .gitmodules，避免 resolver 校验失败。
- ruyi.dsc/fdf 不引用 Binaries 下任何 sheng 专有 INF/FFS
  （DisplayDxe 面板 XML、ClockDxe、UFS、USB、charger 等全不进 FV）。
- 若 Include/DXE.inc、RAW.inc、APRIORI.inc 或 QcomPkg/Extra.fdf.inc
  引用 Binaries 路径导致构建报错：逐项记录报错路径，能注释的在
  ruyi 侧 include 副本里注释，不能的列入阶段 1b 待办，
  不要把 sheng 二进制塞进 ruyi FV 冒充。
- ShengDisplayDepexDxe 等 sheng 专有驱动已从 ruyi.dsc 移除，
  其对 vendor 协议标记的依赖阶段 1 不需要。

## 阶段 3（VENDOR_HW=1）才需要
- ruyi 自备 vendor 固件：从官方 OS4.0.3.0.XNICNXM 包提取
  （已有 OTA range 抽取经验，见 ~/workspace/ruyi-ota/），
  按 Device-Binaries 的设备目录结构自建 ruyi 条目，
  GUID/PE/DEPEX 保留原值（参考 sheng PORTING.md 的 import 工具说明）。
- 面板 XML 换 n8_42_02_0b（内屏）/ n8_42_02_0a（外屏），
  触摸 Goodix marseille 与 sheng Novatek 不同，不可复用。

## 待真机/构建确认
- Include/*.inc 与 Extra.fdf.inc 的 Binaries 引用清单（首次 CI 日志）。
- fastboot max-download-size 决定 FD/镜像上限（采集脚本）。

## 构建 #9 实证（2026-12-23）
- 报错：error 000E `Binaries/sheng/MdeModulePkg/Universal/DevicePathDxe/DevicePathDxe.inf` not found。
- 核查：Device-Binaries @ a1501e0c（Binaries 子模块指针）根目录无
  sheng 条目，Binaries/sheng/* 全部不存在；sheng 上游同样如此，
  其 vendor 文件应由 UniXNU fetch 另行注入，ruyi 无此注入。
- 全部 Binaries 引用盘点（APRIORI.inc/DXE.inc/RAW.inc/
  SiliciumPkg.dsc.inc/Extra.fdf.inc/Common.fdf.inc/QcomPkg.*）：
  仅 2 处无守卫——APRIORI.inc DevicePathDxe、RAW.inc SecParti.cfg；
  其余均在 `!if $(SHENG_VENDOR_HW) == 1` 或
  `!if $(USE_CUSTOM_DISPLAY_DRIVER) == 1` 内，阶段 1 不进 FV。
- 修复：APRIORI 改源码版 `MdeModulePkg/Universal/DevicePathDxe/DevicePathDxe.inf`
  （与 DXE.inc、SiliciumPkg.dsc.inc [Components] 一致，mu_basecore
  实存已核）；RAW SecParti.cfg 加 SHENG_VENDOR_HW 守卫（阶段 3
  须自备 ruyi 版）；ruyi.dsc 显式定义 SHENG_VENDOR_HW=0、
  SHENG_BOOT_GUARD=0（此前未定义，靠未定义宏语义）。
