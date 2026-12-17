# 筛选规则库（模板）
# 用法：复制为 `rules.md`（可提交到仓库，或本地保存），按你的情况改。
# agent 应优先按本文件的「排除词 / 必须词 / 薪资 / 限速」来筛，把主观判断变成半客观规则。

```yaml
city: 西安
city_code: 101110100
platform: boss

title:
  # 标题必须命中其一（否则不投）
  must_have: [产品经理, 产品负责人, 产品主管, 产品总监, 产品策划, 产品专家]
  # 别名岗位：勾选才纳入（需求分析/BA/类FDE/客户成功等）
  alias_include: [需求分析师, 业务分析师, BA, FDE, 客户成功, 数据产品]
  # 标题含这些词的排除（不投）
  exclude: [销售, 运营, 主播, 实习, 审核, 客服, 助理, 邀约, 引流, 开单,
            项目经理, 交付, 测试, 开发, 工程师, 顾问,
            药食, 宠物, 杂粮, 农产品, 硬件, 结构, 光电, 芯片, 平板, 手机,
            财务, 风电, 光伏, 量产, 省区, 课程, 旅游, 户外, 建筑, 施工, 售前]

company:
  # 行业排除（公司所属行业含这些则不投）
  exclude_industry: [新能源整车, 光伏, 化妆品, 食品, 医药销售, 建筑工程]

salary:
  min: 10          # 薪资下限 >= 10k 才投
  # max_floor: 12  # 或：只看上限 >= 12k（二选一，按需启用）

conditions:
  activity_within_days: 2     # 招聘者 2 天内活跃
  commute_max_minutes: 60     # 通勤从住处 <= 60 分钟（需结合地图，估不准时提示用户）

limits:                # 限速硬约束（防封底线，不可调快）
  daily_limit: 50      # 每日最多投递数
  min_interval_sec: 15 # 每岗最小间隔
  max_interval_sec: 25 # 每岗最大间隔（随机）
  batch_size: 6        # 每投几个休息
  batch_rest_sec: 60   # 每次休息秒数
  stop_on_captcha: true

dedup:
  same_company_once: true       # 同公司只投一次
  skip_if_button: 继续沟通      # 命中即跳过

custom: |
  # 自定义要求：用自然语言直接写，agent 会自行分析如何落实到筛选/排序。
  # 示例（可删）：只要双休；优先近 7 天发布；排除外包、驻场、短期；优先已上市或 B 轮以上。

mode:
  dry_run_first: true  # 先出候选清单给用户确认，再投
```
