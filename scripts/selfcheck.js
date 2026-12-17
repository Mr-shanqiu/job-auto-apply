// selfcheck.js —— BOSS 关键选择器自检
// 用途：BOSS 页面改版后，第一时间发现哪些选择器失效，避免投到一半才崩。
// 运行： ego-browser nodejs < scripts/selfcheck.js
// 前置： 已在 ego-browser 登录 BOSS直聘。

const CITY_CODE = "101110100"; // 西安，可改
const QUERY = "产品经理";

const task = await taskSpace("BOSS直聘投递");
const page = task.page("p1");
const results = [];
const log = (name, ok, detail) => results.push({ name, ok, detail });

// 1) 搜索页 & 登录态
await page
  .goto(
    `https://www.zhipin.com/web/geek/jobs?query=${encodeURIComponent(QUERY)}&city=${CITY_CODE}`,
    { timeout: 30000 }
  )
  .catch(() => {});
await page.waitForTimeout(2500);

const loggedIn = await page.evaluate(() => !location.href.includes("/web/user/"));
log("登录状态", loggedIn, loggedIn ? "已登录" : "未登录/需重新登录");

const listCount = await page.evaluate(
  () => document.querySelectorAll('a[href*="/job_detail/"]').length
);
log("列表页岗位链接 a[href*=/job_detail/]", listCount > 0, `抽到 ${listCount} 个`);

// 2) 详情页选择器
const first = await page.evaluate(() => {
  const a = document.querySelector('a[href*="/job_detail/"]');
  return a ? a.getAttribute("href").split("?")[0] : null;
});
if (first) {
  await page.goto("https://www.zhipin.com" + first, { timeout: 30000 }).catch(() => {});
  await page.waitForTimeout(2000);

  const salary = await page.evaluate(
    () => document.querySelector(".salary")?.textContent?.trim() || ""
  );
  log("详情页薪资 .salary", !!salary, salary || "未读到（可能改版）");

  const btn = await page.evaluate(() => {
    const b = [...document.querySelectorAll("a,button")].find((x) =>
      /立即沟通|继续沟通/.test(x.textContent)
    );
    return b?.textContent?.trim() || "";
  });
  log("沟通按钮 立即沟通/继续沟通", !!btn, btn || "未读到（可能改版）");

  const comp = await page.evaluate(() => /公司基本信息/.test(document.body.innerText));
  log("公司信息区块", comp, comp ? "存在" : "未找到（可能改版）");

  const active = await page.evaluate(() =>
    /(刚刚活跃|今日活跃|\d+小时前活跃|\d+天前活跃|本周活跃|本月活跃|在线)/.test(
      document.body.innerText
    )
  );
  log("活跃度文案", active, active ? "存在" : "未找到（可选）");
} else {
  log("详情页", false, "列表未抽到 href，无法检测详情页");
}

// 汇总
console.log("\n===== BOSS 选择器自检 =====");
let fail = 0;
for (const r of results) {
  console.log(`${r.ok ? "✅" : "❌"} ${r.name}: ${r.detail}`);
  if (!r.ok) fail++;
}
console.log(
  `\n结果：${results.length - fail}/${results.length} 通过` +
    (fail
      ? "（有失效项，页面可能改版，请更新 references/boss.md 的选择器）"
      : "（全部正常）")
);
