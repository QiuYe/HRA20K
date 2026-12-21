# HRA20K

[VERA20K](https://github.com/YuriPlanet/vera20k) 的 HarmonyOS 移植（2in1 电脑与平板），用于运行《命令与征服：红色警戒2 尤里的复仇》。

![HRA20K 应用图标](store/icon/hra20k_icon_216.png)

> **平板版**：当前 `harmonyos-tablet-0.5.1` 分支基于 VERA20K 0.5.1，增加了 HarmonyOS 平板支持（已测试：MatePad Pro 13.2 / PCE-W40，HarmonyOS 7.0，API 26）。上游 [IChuJianI/HRA20K](https://github.com/IChuJianI/HRA20K) 只支持 2in1（电脑）。

## 功能

- 原版主菜单、音乐与中文界面
- 战役、遭遇战与联机大厅
- 2in1 全屏键鼠操作；平板触控操作（点击为左键、长按为右键、拖拽为按住左键、双指平移并捏合缩放）
- 导入界面：选择包含 `ra2md.mix` 与 `ra2.mix` 的游戏文件夹，复制到应用私有目录；电影包 `movies01.mix`、`movies02.mix`、`movmd03.mix` 可在之后单独导入补充
- 「导入存档」也接受 mod ZIP：包根有 `mod.ini` 的压缩包会解压到 `files/Mods/<名称>/`；启动时保留 `config.toml` 中已选的 mod

> 本程序不包含任何游戏文件，需要自备正版《红色警戒2：尤里的复仇》。

| 主菜单 | 联机大厅 | 游戏对战 |
| --- | --- | --- |
| ![主菜单](store/promo/pc_01_mainmenu.png) | ![联机大厅](store/promo/pc_02_lobby.png) | ![游戏对战](store/promo/pc_03_battle.png) |

## 平板版改动（相对上游）

- `entry/src/main/module.json5`：`deviceTypes` 增加 `tablet`
- 启动时进入全屏并隐藏系统栏
- 触摸手势：点击 = 左键；长按 400 ms = 右键（取消/上下文）；拖拽 = 按住左键（选框、滑条）；双指平移、捏合缩放镜头
- 不再跳过电影包；可只选一个存放三部电影的文件夹单独导入
- 导入选择器不再设置后缀过滤（设置后文件夹会被系统隐藏）
- 启动时只改写 `config.toml` 的 `ra2_dir` 一行，不再重写整个文件，保住已选的 mod

## 环境

- HarmonyOS 7.0 及以上，API 26，2in1（电脑）与 tablet（平板）
- DevEco Studio 6.0 及以上（或 DevEco 命令行工具）
- Rust 工具链，目标 `aarch64-unknown-linux-ohos`

## 构建

1. 编译引擎（在 `vera20k-main/` 中）：

   ```sh
   cargo build -p vera20k-ohos --target aarch64-unknown-linux-ohos --release
   <SDK>/default/openharmony/native/llvm/bin/llvm-strip --strip-debug \
     -o ../entry/libs/arm64-v8a/libvera20k_ohos.so \
     target/aarch64-unknown-linux-ohos/release/libvera20k_ohos.so
   ```

2. 签名配置：复制 `build-profile.sample.json5` 为 `build-profile.json5`，在 DevEco Studio 中配置本地签名。`build-profile.json5`、`local.properties` 与 `entry/libs/` 已被 `.gitignore` 排除，避免提交签名口令、证书路径与本机产物。

3. 使用 DevEco Studio 打开工程构建，或执行：

   ```sh
   hvigorw assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug
   ```

4. 本地安装包（Developer ID 签名、非应用市场分发，工程已配置 `installerMode`）：

   ```sh
   hvigorw assembleApp --mode project -p product=default -p buildMode=release
   ```

   产物为 `build/outputs/default/HRA20K-default-signed.app`。

### 命令行构建（Linux，不使用 DevEco Studio）

编译 OHOS 目标前，把链接器与 C/C++ 工具链指向 OHOS NDK。否则 `ring` 会编出宿主目标，链接时报 `incompatible with aarch64linux`：

```sh
NDK=<SDK>/default/openharmony/native
BIN=$NDK/llvm/bin
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_LINKER=$BIN/aarch64-unknown-linux-ohos-clang
export CC_aarch64_unknown_linux_ohos=$BIN/aarch64-unknown-linux-ohos-clang
export CXX_aarch64_unknown_linux_ohos=$BIN/aarch64-unknown-linux-ohos-clang++
export AR_aarch64_unknown_linux_ohos=$BIN/llvm-ar
export RANLIB_aarch64_unknown_linux_ohos=$BIN/llvm-ranlib
export CFLAGS_aarch64_unknown_linux_ohos="--sysroot=$NDK/sysroot"
export CXXFLAGS_aarch64_unknown_linux_ohos="--sysroot=$NDK/sysroot"
```

之后运行上面的 `cargo build`，用 `hvigorw assembleHap ... --no-daemon` 打包，`hdc install -r <signed.hap>` 安装。

## 目录

- `AppScope/` — 应用级配置与分层图标
- `entry/` — HarmonyOS 应用（ArkTS 界面、游戏文件导入、打包后的引擎库）
- `vera20k-main/` — VERA20K 引擎源码（含 OHOS 入口与 GPLv3 许可文件）
- `tools/promo/` — 宣传图渲染脚本与素材
- `store/` — 图标与宣传图
- `build-profile.sample.json5` — 签名配置样例

## 开源许可

HRA20K 以 GNU GPL v3 发布，全文见 [LICENSE](LICENSE)。本仓库即其对应源代码。引擎来自 VERA20K，附加条款见 [vera20k-main/LEGAL.md](vera20k-main/LEGAL.md)；应用启动画面与「许可」页显示同样的版权、分享许可、无担保声明以及上游与本移植版的源码地址。第三方组件与完整声明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

| 项目 | 角色 | 许可证 | 地址 |
| --- | --- | --- | --- |
| HRA20K | 本项目（HarmonyOS 移植） | GPLv3 | https://github.com/IChuJianI/HRA20K |
| VERA20K | 游戏引擎 | GPLv3 及附加条款 | https://github.com/YuriPlanet/vera20k |
| Ares | 可选 Ares 支持的代码来源 | Ares Contributors 许可 | https://github.com/Ares-Developers/Ares |
| Phobos | 可选 Phobos 支持的代码来源 | GPLv3 | https://github.com/Phobos-developers/Phobos |
| Kratos PP | 可选 Kratos 支持的代码来源 | LGPLv3 | https://github.com/ChrisLv-CN/KratosPP |
| OpenCC | 繁简转换词典数据 | Apache-2.0 | https://github.com/BYVoid/OpenCC |
| FFmpeg | Bink 视频解码器与 xBR 缩放器 | GPLv3 | https://ffmpeg.org |
| Noto / GNU Unifont | 界面字体 | SIL OFL 1.1 | https://github.com/notofonts · https://unifoundry.com/unifont/ |
| Rust（含 LLVM libunwind） | 引擎运行时（静态链入 .so，不含独立二进制） | MIT / Apache-2.0 WITH LLVM-exception | https://www.rust-lang.org · https://llvm.org/LICENSE.txt |

VERA20K™ 是 Halvor Nikolai Rusten 的商标。HRA20K 是社区修改版，不是 VERA20K 官方版本，与其权利人无隶属关系。《命令与征服》与《红色警戒》是 Electronic Arts Inc. 的商标；《红色警戒2：尤里的复仇》及其游戏文件版权归 Electronic Arts 所有。程序图标与截图使用《红色警戒2》的红星等游戏美术，归 Electronic Arts 所有；HRA20K 与 Electronic Arts 无隶属关系，也未获其认可或授权。

## 作者

李晨 · 3093376617@qq.com

平板分支改动维护：[yinguobing](https://github.com/yinguobing)
