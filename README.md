# owl35shop
EC site of movie goods.
 ## プレビュー

 - ローカルで簡易的に確認するにはリポジトリルートで以下を実行してください:

 ```bash
 cd /workspaces/owl35shop
 python3 -m http.server 8000
 ```

 その後、ブラウザで `http://127.0.0.1:8000/index.html` を開くとプレビューできます。

 ## GitHub Pages による公開

 このリポジトリには `main` ブランチへのプッシュをトリガーに自動で `gh-pages` ブランチへ公開する GitHub Actions ワークフローを追加しました。

 - 公開先の URL（ワークフロー実行後に有効になります）:
	 `https://keitonakashima.github.io/owl35shop/`

 - 補足: 初回デプロイ後に GitHub 側で Pages の公開設定を確認してください（通常は自動で公開されます）。

 ## 開発メモ

 - UI は `index.html` にあり、Tailwind CDN と Vue 3 を利用した静的なシンプルページです。
 - 別途ビルドステップが不要なため、ワークフローはリポジトリルートを `publish_dir` として gh-pages にコピーしています。
