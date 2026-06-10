from pathlib import Path

from psd_tools import PSDImage


ROOT = Path(__file__).resolve().parents[2]
PSD_DIR = ROOT / "doc" / "设计稿"
OUT_DIR = ROOT / "frontend" / "public" / "design-screens"

PSD_TO_SCREEN = {
    "加载页.psd": "loading.png",
    "登录页.psd": "login.png",
    "线上首页.psd": "home.png",
    "规则（加载完弹出）.psd": "entry-rules.png",
    "联系项目组弹窗.psd": "contact-organizer.png",
    "材料上传页.psd": "registration-upload.png",
    "材料审核通过弹窗.psd": "registration-approved.png",
    "材料审核中弹窗.psd": "registration-reviewing.png",
    "材料提交成功弹窗.psd": "registration-submitted.png",
    "才艺大赛首页.psd": "works-home.png",
    "上传作品（传统）页.psd": "work-submit-traditional.png",
    "上传作品（AI）页.psd": "work-submit-ai.png",
    "作品详情（传统）.psd": "work-detail-traditional.png",
    "作品详情（AI）.psd": "work-detail-ai.png",
    "我的作品（多作品）.psd": "my-works-multiple.png",
    "我的作品（单作品-传统）.psd": "my-works-single-traditional.png",
    "我的作品（单作品-AI）.psd": "my-works-single-ai.png",
    "确认投票弹窗.psd": "vote-confirm.png",
    "提交作品成功.psd": "work-submit-success.png",
    "编辑作品信息弹窗.psd": "work-edit.png",
    "抽奖中心.psd": "lottery-home.png",
    "我的奖品.psd": "my-prizes.png",
    "可抽奖弹窗.psd": "lottery-eligible.png",
    "不可抽奖弹窗.psd": "lottery-ineligible.png",
    "中奖弹窗.psd": "lottery-win.png",
    "未中奖弹窗.psd": "lottery-lose.png",
    "个人中心首页.psd": "profile-shipping.png",
    "个人中心首页（现场领取）.psd": "profile-pickup.png",
}


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    exported = 0

    for psd_name, output_name in PSD_TO_SCREEN.items():
        source = PSD_DIR / psd_name
        if not source.exists():
            raise FileNotFoundError(f"Missing PSD source: {source}")

        psd = PSDImage.open(source)
        image = psd.composite()
        if image is None:
            raise RuntimeError(f"PSD has no composited image: {source}")

        image.save(OUT_DIR / output_name)
        exported += 1
        print(f"exported {psd_name} -> {output_name} {image.size}")

    print(f"done: {exported} PSD files exported")


if __name__ == "__main__":
    main()
