# ruyi 内存表与 fastboot boot 试亮屏说明（2026-12-23）

构建 #14 已出 boot 镜像，但那版内存表还是 sheng 的、且宏名对不上
（ruyi.dsc 定义 `RUYI_12GB_MEMORY_MAP`，库认 `SHENG_12GB_MEMORY_MAP`，
实际走了 8GiB 回退表）。本轮把占位填实，目标是可安全
`fastboot boot` 临时引导试 GOP 亮屏：不刷分区、不写 userdata，
重启即回原系统。

## 数据来源（全部实测，非猜测）

- 原厂合并 FDT `dtb/ruyi.dtb`：`/memory/reg` 18 段合计
  0x2CC13C800（11.19GiB，12GB 版），`/reserved-memory` 40 条带 reg
  的保留区，`splash_region`（label `cont_splash_region`）
  0xFC400000/0x2B00000，内屏 n8_42_02_0b timing
  width 0x4C8=1224、height 0xB60=2912（竖屏坐实），
  IMEM 0x14680000、apps-smmu 0x15000000、SPMI arbiter 0xC400000、
  SDE iommus SID 0x1C00/0x1C01。
- 真机 `/proc/iomem`（2026-12-23 root 采集）：System RAM 段与 FDT
  一致；高段 0x880000000 起、顶 0xAFFFEFFF；ramoops
  0xA7000000-0xA73FFFFF reserved；0xAEF010000 起至顶 reserved
  （FDT reserved-memory 里没有，单列 Top Reserved 并在动态路径 cut）。

## 改动

1. `Platforms/Xiaomi/shengPkg/Library/MemoryMapLib/MemoryMapLib.c`
   （新增上游副本改 ruyi 版，406 行）：动态 FDT 准备逻辑与 Sheng*
   函数名保留（PlatformSecLib 调用 `ShengPrepareMemoryMap`），
   静态表逐项换 ruyi 值：
   - gunyah 0x80000000/0xE00000、cpusys_vm 0x80E00000/0x400000、
     pvmfw、qdss、qlink、xbl_ramdump、mpss 三段
     （0x86B00000/0x4900000、0x8B400000/0x800000、
     0x8BC00000/0xF400000）、q6_mpss_dtb、lost_reg 等按 FDT 填；
   - video/cvp/cdsp/adspslpi 地址尺寸按 ruyi 修正；
   - sheng 独有项删除：spss、spu 两段、rmtfs、tz 子区/ta/tz-tags、
     HyperOS VM、PIL/RSRV/NOMAP/DBI/Demura gap；
   - tz-merged 0xD8000000/0x800000、hwfence 0xFF100000/0x2DD000、
     trust_ui 0xF3800000/0x4400000、oem_vm 0xF7C00000/0x3800000、
     shm 0xFB400000/0x400000；
   - Display Reserved 0xB8000000（sheng）→ 0xFC400000/0x2B00000；
   - 高段静态回退改为 DTB 精确四段
     （0x880000000/0x2F900000、0x8B0000000/0x7F00000、
     0x8B8100000/0x1E00000、0x8C0000000/0x22F010000），
     Top Reserved 0xAEF010000/0x10FF0000 单列；
   - 动态 cut 删 sheng 独有（ADSP DMA、SEA gap、HyperOS VM），
     加高段洞 0x8B9F00000-0x8C0000000 与顶部保留 cut；
   - Reclaim 只剩 Kernel 窗口，mpss-disabled 逻辑删除；
   - 非 12GB 直接 `#error`，防错表静默编译。
2. `ruyi.dsc`：BuildOptions 补 `-DSHENG_12GB_MEMORY_MAP=1`
   （关键修复，见上）；16GB 改 `!error`；栈/帧缓冲/库注释更新为
   已核实结论。`PcdCPUCoresStackBase=0xA760D000` 不变，理由：
   FD 窗口 0xA7000000-0xA8000000 与 sheng 共用，ruyi 上低 4MiB 是
   ramoops、0xA7400000-0xA8000000 是 FDT/iomem 双证的空闲 RAM，
   窗口内 FD/InfoBlk/页表/Log/Stack/SEC Heap/Sched/FV/RESV
   连续排布正好填满到 0xA8000000。
3. `Resources/Configs/ruyi.toml`：uefi_fd base/size 注释与内存表
   对齐（0xA7100000/0x300000）。

ConfigurationMapLib、PlatformSecLib 不改、继续用上游 sheng 版：
前者是 Qcom 通用配置（IMEM 基址已核实，stage 1 vendor 驱动关，
消费者基本不在场）；后者只做 `ShengPrepareMemoryMap(FDT)` +
SMMU detach MDP 流（SID 0x1C00/0x1C01、SMMU 基址 0x15000000
已核实；多余 skip SID 0x1C03/0x1C04/0x2801/0x2C01 是 sheng 的，
SM8650 上未证实，最坏是多保留几个流不 detach）。

## 本地验证

用 Python 复刻动态算法 + 真实 DTB 跑通：prepared 90 条描述符、
零重叠、Conv 合计 10.73GiB；FD/Stack 为 BsData、帧缓冲
0xFC400000 为 Reserv、SMEM/mpss/Top Reserved 不进 Conv、
高段洞无映射。静态表 71 条全部页对齐（非对齐会让动态路径
整体回退，已逐条查）。C 语法只做了括号平衡与残留符号检查，
真编译靠 CI 下一轮。

## 仍是猜测 / 未证实

- 帧缓冲 stride 假设 = width×4=4896B（无 stride PCD 可填）；
  方向已由 panel timing 坐实竖屏。首次拍照若文字斜切/重影，
  就是 stride 有填充，下一轮改 SimpleFbDxe 或 PCD。
- boot shim 是否把 FDT 指针与 initrd mailbox（0xA70FF000 魔数）
  按 sheng 方式交给 SEC：动态路径要求两者至少其一成立
  （mailbox 或 /chosen initrd），都不成立则回退静态表——静态表
  已是 ruyi 精确值，仍可试，但 Conv 只剩 DXE Heap+高段四段。
- FD 落点 0xA7100000 覆盖 ramoops：pstore/ramoops 日志会被冲掉，
  这是 sheng 同款窗口的既定代价，不影响原系统数据。
- SMMU detach 的额外 skip SID、ConfigurationMapLib 里
  DloadCookieAddr 0x1FD9000 等 vendor 配置值未在 SM8650 上核实，
  stage 1 无 vendor 驱动消费，风险低。
- ABL 在 fastboot boot 下是否保持内屏 splash scan-out（外屏
  stage 1 不亮）、SimpleFbDxe 能否按 "Display Reserved" 标签
  找到帧缓冲，须真机拍照确认。
- fastboot max-download-size 仍未采集，镜像大小上限未知。

## fastboot boot 试的风险

- 不刷任何分区、不清数据：`fastboot boot` 只把镜像载入 RAM
  执行，重启（长按电源）即回原系统，这是可逆试法。
- 最坏情况：黑屏/卡 logo/自动重启，长按电源强制重启恢复；
  FD 覆盖 ramoops 只丢崩溃日志，不丢用户数据。
- 理论风险：内存表若仍有错，SEC/DXE 可能写坏某段保留区导致
  当次启动异常；已用 FDT+iomem 双源核对并模拟零重叠，
  且不涉及存储写入，重启后固件重新初始化。
- 试前：电量充足、备份已在 /sdcard/ruyi-backup（另拷一份到
  第二台手机仍建议）、记下原系统可正常重启。
