# 更新日志（CHANGELOG）

## [1.1.0] - 2026-12-17
### 新增
- **干跑预览模式（dry-run，默认开启）**：先输出候选清单交用户确认，确认后才投递，杜绝边筛边乱投。
- **金丝雀增强**：显式标记 + 零宽隐形水印（U+200B/200C/2060 编码）；新增 `scripts/detect_canary.sh` 检测工具。
- **投递统计**：`scripts/stats.py`，从 `已投记录.md` 生成按天/公司/薪资区间统计。
- **开源社区规范**：`CONTRIBUTING.md`、`CODE_OF_CONDUCT.md`、`.github/ISSUE_TEMPLATE/*`、`PULL_REQUEST_TEMPLATE.md`。
- **README 完善**：使用演示、FAQ、脚本章节。
- **示例**：`examples/config.example.md`、`examples/preview.example.md`。

## [1.0.0] - 2026-12-17
### 新增
- 首个版本：BOSS直聘 自动筛选 + 打招呼投递 skill。
- 核心能力：多关键词收集岗位池、逐个读 JD、按公司去重、已沟通跳过、人类节奏防风控。
- 仅发文字招呼；兼容弹窗 / 整页两种聊天框结构。
- 附 `references/boss.md` 平台操作细节与可复用脚本模板。
- 非商业许可 + 金丝雀标记防未授权商用。
