# 安装 ego-browser（ego lite）

本 skill 依赖 `ego-browser` 命令行，它由 **ego lite** 应用提供。
官网：**https://lite.ego.app/**

## 1. 先检测
```bash
command -v ego-browser || { export PATH="$HOME/.local/bin:$PATH"; command -v ego-browser; }
```
- 有输出 → 已安装，跳到第 3 步验证。
- 无输出 → 需要安装（第 2 步）。

## 2. 安装
### macOS
- 打开 https://lite.ego.app/ 下载并安装 **ego lite**（app 装到 `/Applications` 或 `~/Applications`）。
- 首次打开完成 onboarding（导入数据那步可按需跳过）。
- onboarding 会把 `ego-browser` 命令加到 PATH（通常 `~/.local/bin`）。

### Windows
- 从 https://lite.ego.app/ 下载安装应用，完成 onboarding。

### 其他平台
- 无官方安装包，见官网；若没有对应构建，则此机无法使用 ego-browser。

## 3. 验证
```bash
command -v ego-browser
ego-browser nodejs <<'EOF'
console.log('ego-browser ready')
EOF
ego-browser skill
```
打印 `ego-browser ready` 即就绪；`ego-browser skill` 会输出当前版本的用法指引。

## 4. 常见问题
- **装完仍找不到命令**：`export PATH="$HOME/.local/bin:$PATH"` 后重试；或重开 ego lite 完成 onboarding。
- **macOS 被 Gatekeeper 拦**：系统设置 → 隐私与安全性 里允许 ego lite。
- **下载失败**：多为网络问题，重试即可。

> 完成后回到 SKILL.md 的「第 -1 步 → 第 0 步」继续。
