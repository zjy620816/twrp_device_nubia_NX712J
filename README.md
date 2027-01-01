# TWRP device tree — Nubia Z50 Ultra (NX712J)

为 **努比亚 Z50 Ultra（NX712J / PQ82A11，骁龙 8 Gen 2 / SM8550 / kalama，MyOS 14.5.33 Android 14，内核 5.15.167）** 准备的 TWRP 14.1 设备树，配合 **GitHub Actions 云端编译**。

> 状态：**首次 bring-up（porting）版本**。设备树基于官方 LineageOS 24 的 NX712J 设备树、同平台（SM8550）可用的 TWRP 设备树和你的原厂 `boot.img` / `recovery.img` 编写，尚未在真机上验证。请把第一次编译当作「验证启动」的构建，而不是稳定版 TWRP。

## 关键事实

| 项目 | 值 |
| :--- | :--- |
| 机型 / 代号 | Nubia Z50 Ultra / `NX712J`（`PQ82A11`） |
| 平台 | Qualcomm SM8550 (`kalama`)，Adreno 740 |
| 系统基线 | MyOS 14.5.33，Android 14 |
| 内核 | 原厂 `boot.img` 内 `5.15.167-android13-8-00017-gb1f32b310a30-ab12826353`（GKI） |
| 分区架构 | A/B + 动态分区（`super` 10 GiB），带独立 `recovery` 分区 |
| 原厂 `recovery.img` | **纯 ramdisk**（boot header v4，`kernel_size=0`，`ramdisk_size=19532103`，LZ4 压缩） |
| 原厂 `boot.img` | 仅内核（`kernel_size=47372800`，`ramdisk_size=0`） |
| 目标 TWRP | 14.1（minimal manifest `twrp-14.1`，AOSP 14.1） |

因为 `recovery` 分区只放 ramdisk，TWRP 镜像也按同样方式构建：

- 设置 `BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true`；
- `TARGET_PREBUILT_KERNEL` 指向空文件 `prebuilt/kernel_empty`；
- **不修改** `boot`、`vendor_boot`、`dtbo`、`vbmeta`；
- 开机进入 Recovery 时由 bootloader 加载 `boot` 分区的 GKI 内核和 `vendor_boot` 里的触屏/显示/电源内核模块（原厂 `recovery` 自己也是如此，所以不需要把 vendor_boot 打进镜像）。

## 当前版本的已知限制

- **未开启 `/data` 解密**：原厂 `vendor` 分区里的 keymint / gatekeeper / qseecom 等解密所需闭源二进制和库没有提供，所以没有写进 TWRP。进入 TWRP 后原厂加密的 `/data` 可能显示无法挂载/需要密码，这是预期现象。
  - 仍然可以用 **Factory Reset / Format Data** 清空数据后使用；
  - 可以备份 / 刷写 boot、vendor_boot、recovery、system、vendor 等镜像分区；
  - 如需解密，请再提供原厂 `vendor.img`（或至少 `vendor/lib64` 下的 keymint/gatekeeper 相关文件），我再补 `TW_INCLUDE_CRYPTO`、FBE 配置和对应 blobs。
- 没有在 TWRP 中启用 FastbootD（原厂 BL 的 `fastboot flash` 受限，刷 TWRP 请使用 `adb reboot fastboot` 进入 FastbootD，或从 LineageOS Recovery / EDL 刷写）。
- 亮度上限、电量节点、屏幕偏移等 UI 参数是按同平台 SM8550 机型与原厂 recovery 的 `init.recovery.qcom.rc` 推测的，首次启动后可能需要微调。

## 如何在 GitHub 上编译

1. 新建一个 **Public** GitHub 仓库（例如 `twrp_device_nubia_NX712J`），把本目录所有文件推到 `main` 分支（`.github/workflows/build-twrp.yml` 必须在仓库根目录下）。
2. 打开仓库的 **Actions** 页面，选择 **Build TWRP for Nubia Z50 Ultra (NX712J)**，点击 **Run workflow**。
3. 等待约 1–2 小时（同步 TWRP 14.1 minimal manifest + 编译 `recoveryimage`）。
4. 下载 Actions 运行记录底部的 Artifact：`twrp-14.1-NX712J-<run number>`，解压得到 `twrp-14.1-NX712J-<run number>.img` 和 `SHA256SUMS.txt`。
5. 在 Actions 日志的 **Package artifact** 步骤里可以核对镜像大小与 SHA256。

> 如果 `ubuntu-22.04` runner 已下线，把 `.github/workflows/build-twrp.yml` 里的 `runs-on` 改为 `ubuntu-24.04` 并重试即可。

在本地 Linux 环境复现时，TWRP 14.1 的 lunch 目标必须写成三段式（`product-release-variant`）。本设备树配合 `android-14.0.0_r67` 使用的命令是：

```bash
source build/envsetup.sh
lunch twrp_NX712J-ap2a-eng
mka recoveryimage -j"$(nproc --all)"
```

## 刷入前准备

1. 手机电量 ≥ 50%，数据已备份。**解锁 Bootloader 会清空数据**；根据社区文档，Z50 Ultra 需要先升级到官方 Android 15 基线再用 9008 写入工程 `abl`/`frp` 解锁（见 [geekdex/rom-docs 解锁教程](https://github.com/geekdex/rom-docs/blob/main/devices/nx712j/unlock-bootloader.md)）。这里只讨论已解锁设备。
2. 安装最新 Android SDK Platform-Tools（`adb`、`fastboot`）。
3. 该机提示「已有 LineageOS Recovery / FastbootD」或原厂系统可 `adb reboot fastboot` 时可用 FastbootD 刷写。

### ① 进入 FastbootD（不是 Bootloader）

```bash
adb reboot fastboot
fastboot devices
fastboot getvar is-userspace      # 必须返回 is-userspace: yes
fastboot getvar current-slot      # 例如 a 或 b
```

如果当前在 Bootloader（`is-userspace: no`），可尝试 `fastboot reboot fastboot`。原厂零售版 ABL 在 Bootloader 下执行 `fastboot flash` 会报 `unknown command`。

### ② 刷入 TWRP

```bash
fastboot flash recovery twrp-14.1-NX712J-<run number>.img
fastboot reboot recovery
```

写入的是当前活动槽位的 `recovery_a` 或 `recovery_b`。若希望两个槽位都装上 TWRP，可在 FastbootD 中执行：

```bash
fastboot --slot=all flash recovery twrp-14.1-NX712J-<run number>.img
```

> 如果 FastbootD 也拒绝写入：可从已有 LineageOS Recovery 的 FastbootD 刷入；或按 rom-docs 的 9008/EDL 方法把镜像写入 `recovery_a` / `recovery_b`。**不要**刷 `abl`、`frp`、`super`。

### ③ 首次启动检查

- 能进入 TWRP 主界面：说明内核、显示、触屏、USB 基本正常。
- 打开 **Mount** 看一下 `/metadata`、`/vendor`、`/system`、`/data`；`/data` 报错是未做解密导致，属预期。
- `adb devices`、`adb shell`、`adb logcat` 可用时，把 `dmesg` 或 TWRP 日志留存，便于继续修 `fstab`、电量、亮度等。

## 如何回退原厂 Recovery

如果仍保留原厂 `recovery.img`（你提供的那个），进入 FastbootD 后刷回即可：

```bash
fastboot flash recovery stock-recovery.img
fastboot reboot
```

没有原厂镜像时，可从官方完整固件包中提取 `recovery.img`，或在开机/解锁状态下用 EDL 读取当前槽位的 `recovery` 分区备份。

## 排错与二次迭代

- **编译失败**：把 Actions 日志里第一条 `FAILED:` / `error:` 附近的 50 行发给我，一般需要补一个 makefile 变量、Soong 模块或 prebuilt。
- **能编译但不开机**：确认刷入的是当前活动槽位的 `recovery`，且 `boot` / `vendor_boot` 未被改动；用 `adb reboot recovery` 后抓 `/proc/last_kmsg` 或 `dmesg`（若 adbd 已启动）。
- **能开机但触摸不动**：需要原厂 `vendor_boot.img` 确认触屏模块（`zte_tpd.ko`）及模块加载顺序；当前 TWRP 依赖原厂 `vendor_boot` 的 ramdisk 已被 bootloader 加载。
- **能开机但显示异常**：微调 `TW_BRIGHTNESS_PATH`、`TW_MAX_BRIGHTNESS`、`TW_Y_OFFSET` / `TW_H_OFFSET`。
- **要做解密**：请提供原厂 `vendor.img`（或 `vendor/lib64` 中 keymint、gatekeeper、qseecom 相关文件与 `vendor/etc` 配置）。之后可参考 `YuKongA/device_xiaomi_fuxi_TWRP` 补 `recovery/root/vendor` 下的 prebuilt 和 crypto flags。

## 参考与致谢

- 设备基础数据与 recovery init / fstab：`geekdex/android_device_nubia_NX712J`（LineageOS 24 设备树）与 `geekdex/rom-docs`。
- SM8550 TWRP 配置参考：`YuKongA/device_xiaomi_fuxi_TWRP`、`bychay/device_meizu_kalama_TWRP-v2`、`nebrassy/device_oneplus_salami-TWRP`。
- TWRP minimal manifest：`minimal-manifest-twrp/platform_manifest_twrp_aosp` 分支 `twrp-14.1`。
