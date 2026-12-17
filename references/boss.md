# BOSS直聘 操作细节（job-auto-apply）


## 环境
- 用 `ego-browser` 操作。先 `listTaskSpaces()` 看是否有 BOSS 空间；没有则 `taskSpace("BOSS直聘投递")` 新建。注意：**浏览器空间空闲约 1 小时会被系统回收**，回收后重开仍是登录态（登录信息在 profile 里）。
- 搜索页：`https://www.zhipin.com/web/geek/jobs?query=<urlencode(关键词)>&city=<cityCode>`（西安=101110100）。
- 列表页薪资**脱敏成"-K"**；只有**详情页 `.salary`** 是真实值，筛选薪资必须进详情页读。

## 读取用户简历（用于匹配）

打开 `https://www.zhipin.com/web/geek/resume`，用 `document.body.innerText` 就能拿到**在线简历原文**，可提取：
- 基本信息（姓名 / 经验 / 学历 / 到岗状态）
- **期望职位**（如"产品经理 15-22K 西安""AI产品经理 15-22K 西安"）→ 直接用作默认的岗位方向 / 城市 / 薪资，跟用户确认
- 个人优势、工作经历、项目经历、核心能力 → 作为**判断 JD 是否匹配**的依据

用途：
- 问条件时先用它预填期望（用户确认即可），减少提问；
- 体检岗位时，对照 JD 要求 vs 简历经历/技能，判断是否真匹配（比关键词准）。

> 隐私：只用简历做匹配判断，不要把简历原文外传或打印到公开处。

## 详情页可读字段
- 薪资：`.salary`（如 "15-25K"、"12-16K·13薪"）。解析：`/(\d+)-(\d+)K/` 取下限/上限；"18k" 用 `/^(\d+)K/`。
- 按钮：`[...document.querySelectorAll('a,button')]` 找文本含 `立即沟通|继续沟通` 的。
  - `继续沟通` = 已沟通过，**跳过**。
  - `立即沟通` = 未投。
- 公司信息：正则 `公司基本信息\n+([^\n]+)\n+([^\n]+)\n+([^\n]+)\n+([^\n]+)` → 名称 / 融资 / 规模 / 行业。
- 活跃度：正则 `(刚刚活跃|今日活跃|\d+小时前活跃|\d+天前活跃|本周活跃|本月活跃|在线)`。
- JD：`document.body.innerText` 中 `职位描述` 之后的一段。

## 投递（发文字招呼）
点「立即沟通」后，聊天框有**两种结构，需兼容**：

### A. 弹窗结构
```js
const ta = 'textarea[placeholder="请简短描述您的问题"]';
await page.fill(ta, GREETING);
// 点"发送"按钮（取宽度较小的那个，避免误点）
await page.evaluate(()=>{
  const c=[...document.querySelectorAll('button,div,span,a')].filter(b=>{
    const t=b.textContent.trim(); const r=b.getBoundingClientRect();
    return t==='发送' && r.width>0 && r.width<120;
  });
  c.sort((a,b)=>a.getBoundingClientRect().width-b.getBoundingClientRect().width);
  if(c.length) c[0].click();
});
// 成功标准：发送后 textarea 被清空
```

### B. 整页结构
```js
const pos = await page.evaluate(()=>{
  const el=document.querySelector('div[contenteditable="true"]');
  if(!el) return null; const r=el.getBoundingClientRect();
  return {x:r.x+r.width/2, y:r.y+r.height/2};
});
await page.mouse.click(pos.x,pos.y);
await page.keyboard.type(GREETING);
await page.keyboard.press("Enter");
```

成功判定：输入框被清空（`textarea?.value===''` 或 contenteditable 内文为空）。

## 发附件简历（可选，需一次性授权）

> ⚠️ **不可逆**：会把账号里的**附件简历直接发到对方邮箱**。仅在用户明确开启并**一次性授权**（"批量自动发"）后使用；发送范围以干跑预览确认过的岗位为准。前提：账号在「简历」页已设置好**附件简历**（没有则先让用户上传）。

对每个已发招呼的岗位：
1. 进入与 HR 的聊天（点「立即沟通」后即在聊天页；也可从「消息」列表点该会话）。
2. 点聊天**底部工具栏**的「发简历」（工具栏：表情 · 图片 ｜ 「发简历」 · 换电话 · 换微信）：
   ```js
   await page.click("text=发简历");
   ```
3. 弹出确认框「确定向 Boss 发送简历吗？Boss 确认后，该附件简历将直接发送至对方邮箱」→ 点「确定」：
   ```js
   await page.click("text=确定");
   ```
4. 成功判定：确认框消失、聊天区出现已发送简历的提示。

坑：
- 「发简历」在聊天**底部**工具栏，不是顶部。
- 点「发简历」只是弹确认框，**必须再点「确定」**才真正发送。
- 无附件简历时可能提示去上传；先在「简历」页配置好。
- 每个会话只发一次，别重复发。

## 关键坑
1. **按公司去重**：BOSS 同一家公司常有多个岗位，不同岗位 href 不同、按钮都显示"立即沟通"。只按按钮去重会重复打扰同一家。要用**公司名**去重（记录已投公司清单）。
2. **"继续沟通"才可靠**：真正投过的岗位会显示"继续沟通"；显示"立即沟通"的确实没投过。但同公司不同岗位例外（见上）。
3. **不要把 `1.33` 之类缩放系数套到 getBoundingClientRect 坐标上**，鼠标点击用 rect 原始坐标。
4. **防风控**：每岗之间 `sleep(15000~25000ms)`，每 5–8 个休息 1–2 分钟。出现滑块/验证码立即停。

## 参考：可直接改用的投递函数（ego-browser nodejs）
```js
const GREETING = "<用户话术>";
const sleep=(ms)=>new Promise(r=>setTimeout(r,ms));
async function sendJob(page, id, name){
  await page.goto("https://www.zhipin.com/job_detail/"+id+".html",{timeout:25000});
  await page.waitForTimeout(2000);
  const btn = await page.evaluate(()=>{const b=[...document.querySelectorAll('a,button')].find(x=>/立即沟通|继续沟通/.test(x.textContent));return b?.textContent?.trim();});
  if(btn!=='立即沟通') return {name, skip:btn};
  await page.evaluate(()=>{const b=[...document.querySelectorAll('a,button')].find(x=>x.textContent.trim()==='立即沟通');if(b)b.click();});
  await page.waitForTimeout(3000);
  const hasTa = await page.evaluate(()=>!!document.querySelector('textarea[placeholder="请简短描述您的问题"]'));
  let ok=false;
  if(hasTa){
    await page.fill('textarea[placeholder="请简短描述您的问题"]', GREETING); await page.waitForTimeout(600);
    ok = await page.evaluate(()=>{const c=[...document.querySelectorAll('button,div,span,a')].filter(b=>{const t=b.textContent.trim();const r=b.getBoundingClientRect();return t==='发送'&&r.width>0&&r.width<120;});c.sort((a,b)=>a.getBoundingClientRect().width-b.getBoundingClientRect().width);if(c.length){c[0].click();return true;}return false;});
  } else {
    const pos = await page.evaluate(()=>{const el=document.querySelector('div[contenteditable="true"]');if(!el)return null;const r=el.getBoundingClientRect();return {x:r.x+r.width/2, y:r.y+r.height/2};});
    if(pos){ await page.mouse.click(pos.x,pos.y); await page.waitForTimeout(400); await page.keyboard.type(GREETING); await page.waitForTimeout(600); await page.keyboard.press("Enter"); ok=true; }
  }
  await page.waitForTimeout(1200);
  return {name, sent:ok};
}
```

<!-- build: ⁠​​‌‌​​​​​​‌‌‌​​‌​​‌‌‌​​‌​‌‌​​‌​​​​‌‌‌​​​​‌‌​​​‌‌​​‌‌​‌​‌​​‌‌​​‌​​‌‌​​‌​‌​​‌‌‌​​​​‌‌​​‌​‌​​‌‌​‌‌​​​‌‌​‌‌‌​​‌‌​​​​​​‌‌​​‌‌​​‌‌​​​‌​​‌‌​​​‌​​‌‌​‌‌‌​‌‌​​​​‌​‌‌​​‌‌​​​‌‌​‌​‌​‌‌​​​‌‌​​‌‌​​​​​‌‌​​‌​‌​‌‌​​​‌​​‌‌​​​​‌​​‌‌‌​​‌​‌‌​​‌​​​‌‌​​​​‌​‌‌​​‌​​​‌‌​​​‌‌​​‌‌​‌‌‌⁠ -->
