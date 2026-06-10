/**
 * @schema 2.11
 */
const labels = [
  ["规则（加载完弹出）", "加载页", "登录页", "联系组委会弹窗"],
  ["材料审核通过弹窗", "材料审核中弹窗", "材料提交成功弹窗", "资料上传页"],
  ["才艺大赛首页", "作品列表页", "上传作品（传统）", "上传作品（AI）"],
  ["确认投票弹窗", "作品详情（传统）", "作品详情（AI）", "提交作品成功"],
  ["我的作品（多作品）", "奖品领取方式（邮寄）", "奖品领取方式（现场领取）", "我的作品页"],
  ["抽奖中心", "我的奖品（展示已获得的奖）", "编辑作品信息弹窗", "不可抽奖弹窗"],
  ["可抽奖弹窗", "未中奖弹窗", "中奖弹窗", "规则"],
  ["游戏首页", "游戏中", "游戏结束", "排行榜", "游戏规则"],
];

const tileW = 310;
const tileH = 570;
const gapX = 34;
const gapY = 58;
const shotW = 282;
const shotH = 502;
let index = 0;
const nodes = [];

for (let row = 0; row < labels.length; row++) {
  for (let col = 0; col < labels[row].length; col++) {
    index += 1;
    const label = labels[row][col];
    const seq = `P${row + 1}-${col + 1}`;
    const image = `./pencil-assets/screen-${String(index).padStart(2, "0")}-p${row + 1}-${col + 1}.jpg`;

    nodes.push({
      type: "frame",
      name: `${seq} ${label}`,
      x: col * (tileW + gapX),
      y: row * (tileH + gapY),
      width: tileW,
      height: tileH,
      layout: "vertical",
      gap: 10,
      padding: [12, 14, 14, 14],
      fill: "#F5F8FC",
      stroke: "#D9E2EC",
      strokeWidth: 1,
      cornerRadius: 14,
      clip: true,
      children: [
        {
          type: "frame",
          name: "标题栏",
          width: "fill_container",
          height: 34,
          layout: "horizontal",
          gap: 8,
          alignItems: "center",
          children: [
            {
              type: "text",
              name: "序号",
              content: seq,
              fontFamily: "Geist",
              fontWeight: "700",
              fontSize: 13,
              lineHeight: 1,
              fill: "#1677FF",
            },
            {
              type: "text",
              name: "页面名称",
              content: label,
              fontFamily: "Geist",
              fontWeight: "600",
              fontSize: 14,
              lineHeight: 1,
              fill: "#0F172A",
            },
          ],
        },
        {
          type: "frame",
          name: "手机界面截图",
          width: shotW,
          height: shotH,
          layout: "none",
          fill: "#FFFFFF",
          stroke: "#111827",
          strokeWidth: 2,
          cornerRadius: 20,
          clip: true,
          effect: {
            type: "shadow",
            shadowType: "outer",
            offset: { x: 0, y: 10 },
            blur: 24,
            spread: 0,
            color: "#0F172A26",
          },
          children: [
            {
              type: "rectangle",
              name: "原始PDF截图",
              x: 0,
              y: 0,
              width: shotW,
              height: shotH,
              fill: {
                type: "image",
                url: image,
                mode: "stretch",
              },
            },
          ],
        },
      ],
    });
  }
}

return nodes;
