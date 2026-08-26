# Paste Easy

Paste Easy 是一个 macOS 剪贴板历史工具。它运行在菜单栏中，自动记录最近复制的文本和图片，并通过全局快捷键快速搜索、选择和再次粘贴。

## 界面预览

菜单栏图标：

<p align="center">
  <img src="docs/images/paste-easy-icon.png" alt="Paste Easy 菜单栏图标" width="73">
</p>

剪贴板历史面板：

<p align="center">
  <img src="docs/images/clipboard-history.png" alt="Paste Easy 剪贴板历史面板" width="520">
</p>

## 功能

- 支持文本剪贴板历史
- 支持图片剪贴板历史，并显示图片预览
- 剪贴板历史最多保留 **50 条**
- 自动去重：重复复制相同内容不会重复占用历史记录
- 支持搜索剪贴板内容
- 默认使用 `Option + V` 打开剪贴板面板
- 快捷键可以在设置中修改
- 图片以 PNG 文件保存在本机，单张图片最大支持 20 MB
- 不联网上传剪贴板内容，历史记录只保存在当前 Mac
 


## 系统要求

- macOS 13.0 或更高版本
- Apple Silicon 和 Intel Mac 均支持

## 安装方式（普通用户）

### 1. 下载安装包

打开 GitHub 的 [Releases 页面](https://github.com/parameter0/Paste-Easy/releases)，下载最新的 `.dmg` 文件。

当前版本：[PasteEasy-0.1.0.dmg](https://github.com/parameter0/Paste-Easy/releases/tag/v0.1.0)

### 2. 安装 App

1. 双击下载的 `PasteEasy-*.dmg` 文件。
2. 将 `Paste Easy.app` 拖到 `Applications` 文件夹图标上。
3. 等待复制完成后，退出并推出 DMG 磁盘映像。
4. 从“应用程序”文件夹启动 `Paste Easy`。

建议始终只保留一个正式安装位置：

```text
/Applications/Paste Easy.app
```

不要直接运行 Xcode 的 `DerivedData`、`/tmp` 或其他临时目录中的 App，否则 Launchpad 中可能出现多个同名图标，且辅助功能权限可能对应到错误的 App。

## 首次启动与权限设置

Paste Easy 需要“辅助功能”权限，才能将选中的剪贴板内容自动粘贴到当前正在使用的应用中。

### 设置辅助功能权限

1. 打开“系统设置”。
2. 进入“隐私与安全性”。
3. 打开“辅助功能”。
4. 找到并打开 `Paste Easy` 的开关。
5. 如果列表中没有 `Paste Easy`，点击列表下方的 `+`，选择：

   ```text
   /Applications/Paste Easy.app
   ```

6. 完全退出 Paste Easy 后重新启动。

如果之前安装过旧版本，建议先退出旧版本，再删除旧的 `Paste Easy.app`，然后只保留新版本。替换 App 后，macOS 可能会要求重新确认辅助功能权限，这是正常现象。

### “无法打开”或“无法验证开发者”

当前 Release 使用本机 ad-hoc 签名，没有使用 Apple Developer ID 签名和公证。因此，首次打开时 macOS 可能显示“无法验证开发者”或类似提示。

可以按照以下方式打开：

1. 在“应用程序”文件夹中找到 `Paste Easy.app`。
2. 右键点击 App，选择“打开”。
3. 在确认窗口中再次点击“打开”。

如果仍然被阻止：

1. 打开“系统设置”。
2. 进入“隐私与安全性”。
3. 向下滚动到安全性提示。
4. 点击 `仍要打开`，然后再次确认。

## 使用方法

### 记录剪贴板

正常复制文本或图片即可。Paste Easy 会自动检测剪贴板变化并保存历史记录。

支持的内容包括：

- 普通文本
- 截图
- 从图片编辑器复制的图片
- 浏览器或其他应用复制的图片

### 打开剪贴板历史

默认按下：

```text
Option + V
```

打开面板后：

- 使用 `↑`、`↓` 选择记录
- 输入文字搜索历史记录
- 按 `Return` 选择并粘贴
- 按 `Esc` 关闭面板
- 也可以直接点击记录

### 修改快捷键

1. 点击菜单栏中的剪贴板图标。
2. 选择 `Settings…`。
3. 修改 Command、Option、Control、Shift 和按键组合。
4. 设置会自动保存。

## 数据保存位置

剪贴板历史和设置保存在当前用户的本机目录：

```text
~/Library/Application Support/PastemeLite/history.json
~/Library/Application Support/PastemeLite/Images/
~/Library/Application Support/PastemeLite/settings.json
```

其中：

- `history.json` 保存历史记录和图片元数据
- `Images` 保存剪贴板图片文件
- `settings.json` 保存快捷键设置

这些文件不会自动同步到 iCloud，也不会上传到 GitHub。

剪贴板可能包含密码、验证码、个人信息或其他敏感内容。请不要在不可信的电脑上运行，也不要将上述目录中的文件分享给他人。

## 更新已安装的 App

如果你是项目开发者，修改代码后可以使用项目自带的一键更新脚本：

1. 确保项目位于本机，例如：

   ```text
   ~/workSpace/pasteme-lite
   ```

2. 在 Finder 中打开项目的 `scripts` 文件夹。
3. 双击 `update-app.command`。
4. 脚本会自动完成：
   - 构建 Release 版本
   - 创建本机 ad-hoc 签名
   - 退出旧版本
   - 覆盖 `/Applications/Paste Easy.app`
   - 删除临时构建目录
   - 启动更新后的 App

也可以在终端中执行：

```bash
cd /Users/eric/workSpace/pasteme-lite
./scripts/update-app.command
```

如果更新后自动粘贴失效，请重新检查：

```text
系统设置 > 隐私与安全性 > 辅助功能 > Paste Easy
```

## 从源代码构建

### 准备环境

- macOS 13.0 或更高版本
- Xcode
- Swift 6 工具链

### 使用 Xcode 构建

1. 打开 `PasteEasy.xcodeproj`。
2. 选择 `PasteEasy` Scheme。
3. 选择 `My Mac`。
4. 点击运行或构建。

### 使用命令行构建

```bash
xcodebuild -project PasteEasy.xcodeproj -scheme PasteEasy -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

构建产物一般位于 Xcode 的 DerivedData 目录中。开发测试完成后，建议使用 `scripts/update-app.command` 将 App 安装到 `/Applications`，不要直接长期使用 DerivedData 中的临时副本。

## 上传代码与发布新版本

首次上传代码后，日常提交代码：

```bash
git add .
git commit -m "描述本次修改"
git push
```

生成新的 DMG 后，可以使用 GitHub CLI 创建 Release：

```bash
gh release create v0.1.1 dist/PasteEasy-0.1.1.dmg --repo parameter0/Paste-Easy --title "Paste Easy 0.1.1" --notes "填写本次更新内容"
```

版本号、DMG 文件名和 Release 标签需要保持一致，例如：

```text
v0.1.1
PasteEasy-0.1.1.dmg
Paste Easy 0.1.1
```

## 常见问题

### 复制图片后历史记录中没有图片

请依次检查：

1. 确认运行的是 `/Applications/Paste Easy.app`。
2. 退出其他旧版本或同名临时 App。
3. 等待片刻后再次复制图片。
4. 尝试从截图工具或图片编辑器复制一张图片。
5. 重新启动 Paste Easy。

单张图片超过 20 MB 时不会保存到历史记录。

### 按 Option + V 没有反应

请检查：

1. Paste Easy 是否正在运行。
2. 菜单栏是否有 Paste Easy 图标。
3. 快捷键是否被其他软件占用。
4. 设置中的快捷键是否已经修改。

### 选择记录后没有自动粘贴

请重新打开：

```text
系统设置 > 隐私与安全性 > 辅助功能
```

确认 `Paste Easy` 已开启，然后完全退出并重新启动 App。

### Launchpad 中出现两个 Paste Easy

通常是因为同时存在多个 App 副本，例如：

- `/Applications/Paste Easy.app`
- `DerivedData` 中的临时 App
- `/tmp` 中的构建 App
- 下载目录中的另一个副本

建议退出 Paste Easy，只保留：

```text
/Applications/Paste Easy.app
```

然后重新打开 Launchpad。

## 隐私说明

Paste Easy 的剪贴板历史保存在本机应用支持目录中，不会主动上传剪贴板内容。由于剪贴板内容可能包含敏感信息，请在使用前确认当前 Mac 的安全性，并在共享电脑上谨慎使用。

## License

当前项目暂未声明开源许可证。如果要允许他人修改、再发布或用于商业用途，请先补充合适的 LICENSE 文件。
