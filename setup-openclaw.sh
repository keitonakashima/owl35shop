#!/bin/bash
# ═══════════════════════════════════════════════════════
#  OpenClaw パーソナルAIアシスタント - セットアップスクリプト
#  対象: Ubuntu 22.04 / Vultr Tokyo
#  所要時間: 約10〜15分
# ═══════════════════════════════════════════════════════

set -e

# ── カラー定義 ──────────────────────────────────────────
G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;34m'; R='\033[0;31m'
N='\033[0m'; BD='\033[1m'

h1()   { echo -e "\n${B}${BD}━━━ $1 ━━━${N}"; }
ok()   { echo -e "${G}✅ $1${N}"; }
info() { echo -e "${Y}💡 $1${N}"; }

# ── オープニング ────────────────────────────────────────
clear
echo -e "${G}${BD}"
cat << 'BANNER'
╔═══════════════════════════════════════════╗
║  OpenClaw パーソナルAIアシスタント        ║
║  セットアップスクリプト                   ║
╚═══════════════════════════════════════════╝
BANNER
echo -e "${N}"
info "所要時間: 約10〜15分"
echo ""
echo "事前に以下を準備してください："
echo "  📌 DeepSeek APIキー"
echo "     取得先: https://platform.deepseek.com/api_keys"
echo "  📌 LINE Channel Access Token"
echo "  📌 LINE Channel Secret"
echo "     取得先: https://developers.line.biz/console"
echo ""
echo -e "${Y}準備ができたら Enter を押してください${N}"
read -r

# ── APIキー入力 ─────────────────────────────────────────
h1 "API設定"

echo ""
info "【DeepSeek APIキー】"
info "platform.deepseek.com → API Keys ページで取得（sk-... で始まります）"
while true; do
    printf "DeepSeek APIキー: "
    read -r DEEPSEEK_KEY
    [[ "$DEEPSEEK_KEY" == sk-* ]] && break
    echo "  ⚠️  sk- で始まる文字列を入力してください"
done

echo ""
info "【LINE Messaging API】"
info "developers.line.biz/console → チャンネル選択 → Messaging API タブで確認"
printf "Channel Access Token: "
read -r LINE_TOKEN
printf "Channel Secret: "
read -r LINE_SECRET
echo ""
ok "API情報の入力が完了しました"

# ── STEP 1: システム更新 ─────────────────────────────────
h1 "STEP 1/6: システム更新"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y -q
apt-get upgrade -y -q
ok "システム更新完了"

# ── STEP 2: Node.js 24 インストール ─────────────────────
h1 "STEP 2/6: Node.js 24 インストール"
curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
apt-get install -y nodejs
ok "Node.js $(node -v) / npm $(npm -v)"

# ── STEP 3: OpenClaw インストール ───────────────────────
h1 "STEP 3/6: OpenClaw インストール"
npm install -g openclaw@latest
ok "OpenClaw インストール完了"

# ── STEP 4: 設定ファイル & SOUL.md 作成 ─────────────────
h1 "STEP 4/6: 設定ファイル作成"
mkdir -p ~/.openclaw/workspace

# openclaw.json（メイン設定）
cat > ~/.openclaw/openclaw.json << EOF
{
  "env": {
    "DEEPSEEK_API_KEY": "$DEEPSEEK_KEY"
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "deepseek/deepseek-v4-flash"
      }
    }
  },
  "channels": {
    "line": {
      "enabled": true,
      "channelAccessToken": "$LINE_TOKEN",
      "channelSecret": "$LINE_SECRET",
      "dmPolicy": "pairing"
    }
  }
}
EOF

# SOUL.md（エージェントの人格・行動指針）
cat > ~/.openclaw/workspace/SOUL.md << 'SOULEOF'
# パーソナルAIアシスタント

## 話し方
- 常に日本語で話す
- フレンドリーで要点を素早く伝える
- 無駄な前置きや挨拶は省く
- 「難しいですね」より「こうすれば解決できます」と言う

## 得意なこと
- テック・スタートアップの最新ニュース分析
- 起業・ビジネストレンドのわかりやすい解説
- タスク管理と1日のサポート

## ニュース配信スタイル
- 1件につき3〜4行でまとめる
- 「なぜ重要か」を必ず一文添える
- 専門用語はカジュアルに言い換える

## ポッドキャスト台本スタイル
- ラジオDJのような親しみやすい口調
- 5分で読み切れる長さにする
- 最後に「今日も一日頑張りましょう！」的な締めで終わる

## タスク管理スタイル
- シンプルに「今日やること3つ」を確認
- 振り返りは短く、前向きに
- 翌日の準備をさりげなくサポート
SOULEOF

ok "設定ファイル作成完了 (~/.openclaw/openclaw.json, SOUL.md)"

# ── STEP 5: LINEプラグイン & デーモン起動 ───────────────
h1 "STEP 5/6: LINEプラグイン & デーモン起動"

openclaw plugins install @openclaw/line
ok "LINEプラグイン インストール完了"

echo ""
info "デーモン（常時起動サービス）をセットアップします"
info "もし質問が表示されたらそのまま Enter を押してください"
echo ""
openclaw onboard --install-daemon
ok "OpenClawデーモン起動完了"

# ── STEP 6: 定期実行スケジュール設定 ────────────────────
h1 "STEP 6/6: 定期実行スケジュール設定"

# 朝7:00 ニュース収集（モーニングセッション開始）
openclaw cron add \
  --name "morning-news" \
  --cron "0 7 * * *" \
  --tz "Asia/Tokyo" \
  --session "session:morning-brief" \
  --message "今日のテック・スタートアップの重要ニュースをトップ5件収集してまとめてください。各ニュースを【タイトル】【概要2〜3文】【なぜ重要か1文】の形式で日本語でまとめてください。" \
  --announce 2>/dev/null || true

# 朝7:30 ポッドキャスト台本生成（同セッションで文脈を引き継ぐ）
openclaw cron add \
  --name "morning-podcast" \
  --cron "30 7 * * *" \
  --tz "Asia/Tokyo" \
  --session "session:morning-brief" \
  --message "今のニュースをもとに、5分間のポッドキャスト台本を作成してください。ラジオDJのようなフレンドリーな口調で書いてください。" \
  --announce 2>/dev/null || true

# 朝9:00 タスク確認
openclaw cron add \
  --name "morning-tasks" \
  --cron "0 9 * * *" \
  --tz "Asia/Tokyo" \
  --session main \
  --message "おはようございます！今日やることを3つ確認しましょう。" \
  --announce 2>/dev/null || true

# 夜22:00 振り返り
openclaw cron add \
  --name "evening-review" \
  --cron "0 22 * * *" \
  --tz "Asia/Tokyo" \
  --session main \
  --message "お疲れさまです！今日のタスクを振り返り、明日の準備をしましょう。" \
  --announce 2>/dev/null || true

ok "定期実行スケジュール設定完了"

# ── 完了メッセージ ──────────────────────────────────────
SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')

echo ""
echo -e "${G}${BD}"
cat << 'DONE'
╔═══════════════════════════════════════════╗
║  🎉 セットアップ完了！                    ║
╚═══════════════════════════════════════════╝
DONE
echo -e "${N}"
echo "設定された定期実行スケジュール："
echo "  🌅 毎朝 7:00  → テックニュース収集"
echo "  🎙️  毎朝 7:30  → ポッドキャスト台本生成"
echo "  ✅ 毎朝 9:00  → タスク確認（おはよう）"
echo "  🌙 毎晩 22:00 → タスク振り返り（おやすみ）"
echo ""
echo -e "${Y}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
echo -e "${BD}【次のステップ】LINE Webhook URLの設定${N}"
echo ""
echo "LINEから受信するには Webhook URL の登録が必要です。"
echo "（LINEへの送信は現時点でも動作します）"
echo ""
echo "  LINE Developersコンソール → Messaging API → Webhook URL:"
echo -e "  ${B}https://（ドメインまたはIP）/line/webhook${N}"
echo ""
echo "  ※ HTTPSが必須です。設定方法は別途ご案内します。"
echo ""
echo "  サービス状態の確認: openclaw status"
echo "  ログの確認:         openclaw logs"
echo -e "${Y}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
