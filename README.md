# Laravel Rust Docker Demo

[![CI and Docker](https://github.com/kkk30/laravel-rust-docker-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/kkk30/laravel-rust-docker-demo/actions/workflows/ci.yml)

[Laravel Rust の公式雛形](https://github.com/laravel/rust/tree/4b1b44a5a5912b26feeeeb3a190e9ad5b4896537) を使った、Docker Desktop 向けの動作確認用アプリです。React のビルド済みアセットを含めています。ホストに Rust、Node.js、外部 DB をインストールする必要はありません。

## Docker Desktop で試す

Docker Desktop を Linux コンテナモードで起動して、以下を実行します。公開リポジトリの CI はイメージを配布しないため、ソースからローカルでビルドします。

```sh
git clone https://github.com/kkk30/laravel-rust-docker-demo.git
cd laravel-rust-docker-demo
docker compose build
docker compose up -d --pull never --wait
```

[トップページ](http://localhost:8080/) に Laravel Rust のバージョンが表示されます。[バージョン API](http://localhost:8080/api/version) と [ヘルスチェック](http://localhost:8080/up) でも確認できます。コンテナのポートは 8000、ホスト側は 8080 です。アプリは本番設定でホスト名を検査するため、ブラウザーでは `localhost` を使用してください。

Docker Desktop の **Containers** から停止・再開できます。コマンドの場合は `docker compose stop` と `docker compose start` を使用します。起動できない場合は `docker compose logs web` を確認してください。

## データと設定

- 初回起動時に暗号鍵を生成し、SQLite のマイグレーションを実行します。DB と鍵は `/app/storage` に保存されます。ボリュームを削除すると両方とも失われます。
- 外部から `APP_KEY` を指定した場合はその値を優先します。秘密情報やローカルの DB はイメージに含めません。
- 本デモはローカルでの単一コンテナ実行用です。Laravel Rust はベータ版です。

## CI

[GitHub Actions](.github/workflows/ci.yml) が Rust とフロントエンドを検証し、Linux/amd64 用の Docker イメージをビルドして、トップページ、バージョン API、ヘルスチェックをテストします。イメージは公開の Actions 成果物には保存しません。

[MIT License](LICENSE.md) · [Laravel Rust 公式ドキュメント](https://laravel.com/rust/docs)
