# Laravel Rust Docker Demo

[![CI and Docker](https://github.com/kkk30/laravel-rust-docker-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/kkk30/laravel-rust-docker-demo/actions/workflows/ci.yml)

[Laravel Rust の公式雛形](https://github.com/laravel/rust/tree/4b1b44a5a5912b26feeeeb3a190e9ad5b4896537) を使った、Docker Desktop 向けの動作確認用アプリです。Linux/amd64 用のイメージに React のビルド済みアセットを含めています。Rust、Node.js、外部 DB のインストールは不要です。

## Docker Desktop で試す

ソースは Public、GHCR イメージは **Private** です。Docker Desktop を Linux コンテナモードで起動します。GitHub でパッケージの読み取り権限があるアカウントを使い、初回は以下を実行してください。パスワード欄には `read:packages` 権限のある [Personal access token (classic)](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry#authenticating-to-the-container-registry) を入力します。トークンをコマンドやファイルに直接書かないでください。

```sh
docker login ghcr.io -u YOUR_GITHUB_USERNAME
```

ログイン後に次を実行します。Docker Compose を使う場合も同じログインが必要です。

```sh
docker pull ghcr.io/kkk30/laravel-rust-docker-demo:latest
docker run -d --name laravel-rust-demo -p 127.0.0.1:8080:8000 -v laravel-rust-data:/app/storage ghcr.io/kkk30/laravel-rust-docker-demo:latest
```

[トップページ](http://localhost:8080/) に Laravel Rust のバージョンが表示されます。[バージョン API](http://localhost:8080/api/version) と [ヘルスチェック](http://localhost:8080/up) でも確認できます。コンテナのポートは 8000、ホスト側は 8080 です。アプリは本番設定でホスト名を検査するため、ブラウザーでは `localhost` を使用してください。

Docker Desktop の **Containers** から停止・再開できます。コマンドの場合は `docker stop laravel-rust-demo` と `docker start laravel-rust-demo` を使用します。起動できない場合は `docker logs laravel-rust-demo` を確認してください。

## Docker Compose を使う場合

上の `docker run` の代わりに、リポジトリを取得して次のコマンドを実行できます。

```sh
git clone https://github.com/kkk30/laravel-rust-docker-demo.git
cd laravel-rust-docker-demo
docker compose pull
docker compose up -d --wait
```

停止するには `docker compose down` を実行します。Compose と単独の `docker run` は別のボリュームを使用します。

## データと設定

- 初回起動時に暗号鍵を生成し、SQLite のマイグレーションを実行します。DB と鍵は `/app/storage` に保存されます。ボリュームを削除すると両方とも失われます。
- 外部から `APP_KEY` を指定した場合はその値を優先します。秘密情報やローカルの DB はイメージに含めません。
- 本デモはローカルでの単一コンテナ実行用です。Laravel Rust はベータ版です。

## ビルドと配布

[GitHub Actions](.github/workflows/ci.yml) が Rust とフロントエンドを検証し、Docker イメージをビルドして HTTP 応答をテストします。main で全検証が成功した場合のみ、同じイメージを GHCR に `latest` とコミット SHA のタグで配布します。

GHCR で `denied` になる場合はパッケージの公開設定とログイン状態を確認してください。レジストリを使わずに試す場合は、リポジトリ直下で以下を実行します。

```sh
docker build -t laravel-rust-demo:local .
docker run --rm -p 127.0.0.1:8080:8000 laravel-rust-demo:local
```

[MIT License](LICENSE.md) · [Laravel Rust 公式ドキュメント](https://laravel.com/rust/docs)
