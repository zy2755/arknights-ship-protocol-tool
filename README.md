<div align="center">

# 明日方舟 · 卫戍协议小工具

盟约图鉴 / 干员查询 / 策略图鉴 / 搭配推荐

支持 **Windows** 与 **Android**

[下载最新版本](https://github.com/zy2755/arknights-ship-protocol-tool/releases/latest)

</div>

![主界面](docs/screenshots/main.png)

## 简介

《明日方舟》「卫戍协议」模式的本地查询工具。数据直接解析自游戏客户端配置文件与
[PRTS 维基](https://prts.wiki/)，无需联网即可使用。

## 功能

### 盟约图鉴

- 核心盟约 / 附加盟约分组展示，含激活人数、所属干员数
- 盟约详情：游戏内效果 + PRTS 整理的详细数值
- **相关词条**：效果里「参见」的召唤物等词条（如谢拉格的「不眠雪山」）可直接查看形态、技能与数值
- **叠层教程**：按触发时机分组（休整期自动 / 买入即叠 / 战斗中 / 整备区 / 通用），标注普通与精锐的层数收益，给出先激活、再叠层、攒精锐的操作顺序
- **搭配推荐**：按双开可行性排序，标出重叠干员、还差几名激活、可补位的最低阶干员，并给出推荐组合

### 干员查询

- 按名字搜索，支持等阶、盟约、职业筛选
- 详情页展示所属盟约与普通 / 精锐特质

### 策略图鉴

- S.W.E.E.P. 策略效果、发起人、初始生命值、解锁条件

### 版本前瞻标注

- 受影响盟约的卡片与详情页带红色「12.2 更新」标记，资料页汇总完整改动清单

## 数据覆盖

| 赛季 | 状态 | 盟约 | 干员 | 策略 |
| --- | --- | --- | --- | --- |
| 规程 序列I | 当前常驻 | 26 | 144 | 61 |
| 盟约 | 往期 | 18 | 96 | 30 |
| 盟约 下半（含更新#2） | 往期 | 23 | 121 | 40 |

数据整理于 2026 年 12 月 2 日版本更新后，页内可随时切换赛季。

> 12 月 2 日平衡性调整已同步：炎、叙拉古、谢拉格、萨尔贡、卡西米尔 5 个盟约及对应策略、预设干员均已更新。
> 其中叙拉古、谢拉格、卡西米尔的 PRTS 详细数值仍在整理，工具内暂只展示游戏内效果文本。

## 下载与安装

前往 [Releases](https://github.com/zy2755/arknights-ship-protocol-tool/releases) 下载：

- **Windows**：解压后双击 `卫戍协议小工具.exe`（需保留同目录的 dll 与 data 文件夹）
- **Android**：安装 APK，首次安装需允许「未知来源」

Android 包按 CPU 架构拆分，请按机型选择（文件名以 `arknights-ship-protocol-tool-` 开头，后缀跟版本号）：

| 安装包 | 体积 | 安装后占用 | 适用机型 |
| --- | --- | --- | --- |
| `…-android-arm64-<版本>.apk` | 16.5 MB | 约 18 MB | 绝大多数近几年的手机（推荐） |
| `…-android-arm32-<版本>.apk` | 14.0 MB | 约 15 MB | 32 位老设备 |
| `…-android-universal-<版本>.apk`（通用包） | 47.5 MB | 约 52 MB | 不确定架构时的兜底 |

通用包把三个架构的 Flutter 引擎都打进去了，而每台手机只会用到其中一份；绝大多数设备装 arm64 版即可，体积不到通用包的三分之一。从旧版本升级可直接覆盖安装，签名一致，数据不受影响。

> APK 使用调试签名，仅供个人学习与查询使用。

## 从源码构建

```bash
flutter pub get

# Windows
flutter build windows --release

# Android（按架构拆包）
flutter build apk --release --split-per-abi
```

### Android 打包脚本

项目根目录的 `build_android.ps1` 封装了 Android 打包流程，自动处理中文路径问题：

```powershell
.\build_android.ps1                        # 拆包，产出 arm64 / arm32
.\build_android.ps1 -Mode universal        # 通用包
.\build_android.ps1 -IncludeEmulator       # 额外保留 x86_64（模拟器用）
```

Gradle 不接受含非 ASCII 字符的项目路径，脚本会在路径含中文时先把源码同步到 `%TEMP%\spt_ascii_build` 再构建，完成后自动把 APK 拷回 `dist\android` 并清理临时目录。

> Windows 桌面版构建（`flutter build windows`）走的是 MSBuild，中文路径同样可能报编码错误，建议在纯英文路径下构建。

## 数据来源

- 盟约、干员、特质、策略等基础数据：游戏客户端配置文件（`activity_table` 及各赛季归档）
- 盟约详细数值、策略说明：PRTS 维基（玩家协作内容）
- 本工具每日数据以发布时版本为准，游戏更新后数值请以游戏内【协议数据库】为准

## 免责声明

本项目为非官方查询工具，与鹰角网络 / Hypergryph 无关。游戏内文本与数值版权归原作者所有。
