# Postman と CI/CD 連携ガイド

---

## 使用プロンプト（作成依頼文）

```
PostmanとCI/CDを連携する方法を説明してください。

説明観点：
1. Newmanのインストール方法
2. コレクションのエクスポート方法
3. Newmanでの実行方法
4. CI/CDパイプラインでの設定方法（GitHub Actions、Jenkinsなど）

出力形式：Markdown形式で、各観点ごとに見出しと説明を含めてください
専門用語は最後に表形式で解説してください

上記のプロンプトを冒頭に記載してください

Day26フォルダに保存してください
```

**想定環境:** Day 26 で作成した JSONPlaceholder コレクション、Node.js 18 以上、Git リポジトリ

---

## はじめに

Postman で作成した API テスト（コレクション）は、GUI の Collection Runner だけでなく **Newman** を使ってコマンドラインから実行できます。CI/CD パイプラインに組み込むことで、プッシュやプルリクエストのたびに API テストを自動実行し、品質を継続的に確認できます。

```
[開発者] git push
    ↓
[CI/CD] Newman が Postman コレクションを実行
    ↓
[結果] Pass → マージ可 / Fail → パイプライン失敗・通知
```

---

## 1. Newman のインストール方法

**Newman** は Postman コレクションを CLI で実行する公式ツールです。

### 1.1 前提条件

| 項目 | 推奨 |
| :--- | :--- |
| Node.js | 18.x 以上（LTS） |
| npm | Node.js に同梱 |
| Postman | コレクション作成済み（Day 26） |

バージョン確認:

```bash
node -v
npm -v
```

### 1.2 グローバルインストール（手元で試す場合）

```bash
npm install -g newman
```

確認:

```bash
newman --version
```

### 1.3 プロジェクトローカルインストール（CI 向け・推奨）

リポジトリ直下で実行し、`package.json` に記録します。

```bash
npm init -y
npm install --save-dev newman
```

`package.json` の `scripts` に追加する例:

```json
{
  "scripts": {
    "test:api": "newman run postman/JSONPlaceholder.postman_collection.json -e postman/environment.json"
  }
}
```

ローカル実行:

```bash
npm run test:api
```

### 1.4 レポート出力用（任意）

HTML レポートが必要な場合は **newman-reporter-htmlextra** を追加します。

```bash
npm install --save-dev newman-reporter-htmlextra
```

実行例:

```bash
npx newman run collection.json -r cli,htmlextra --reporter-htmlextra-export ./newman-report.html
```

### 1.5 よくあるエラー

| 症状 | 対処 |
| :--- | :--- |
| `newman: command not found` | グローバル PATH を確認するか `npx newman` を使う |
| Node が古い | Node 18 以上に更新 |
| 企業プロキシで npm 失敗 | `.npmrc` で proxy 設定、または社内レジストリを利用 |

---

## 2. コレクションのエクスポート方法

Newman は **JSON 形式** のコレクション・環境ファイルを読み込みます。Postman アプリからエクスポートします。

### 2.1 コレクションのエクスポート

1. Postman 左サイドバーで対象 **コレクション**（例: JSONPlaceholder）を選択
2. **⋯**（三点メニュー）→ **Export**
3. 形式: **Collection v2.1**（推奨）を選択
4. **Export** → ファイルを保存  
   例: `Day25-30/Day26/Postman/JSONPlaceholder.postman_collection.json`

### 2.2 環境（Environment）のエクスポート

`{{base_url}}` など環境変数を使っている場合は、環境も一緒にエクスポートします。

1. 左上 **Environments** → 対象環境（例: JSONPlaceholder Dev）
2. **⋯** → **Export**
3. 保存  
   例: `Day25-30/Day26/Postman/JSONPlaceholder.postman_environment.json`

環境 JSON の例:

```json
{
  "name": "JSONPlaceholder Dev",
  "values": [
    {
      "key": "base_url",
      "value": "https://jsonplaceholder.typicode.com",
      "enabled": true
    },
    {
      "key": "max_response_time_ms",
      "value": "3000",
      "enabled": true
    }
  ]
}
```

### 2.3 リポジトリへの配置例

```
Day25-30/Day26/Postman/
├── JSONPlaceholder.postman_collection.json
├── JSONPlaceholder.postman_environment.json
├── users_data_driven.csv          # データ駆動時
└── ...
```

### 2.4 エクスポート時の注意

| 注意点 | 説明 |
| :--- | :--- |
| **シークレット** | API キー・パスワードは環境に直書きせず、CI の Secrets に登録して注入する |
| **相対パス** | CSV はコレクション JSON と同じフォルダか、実行時の `-d` でパスを明示 |
| **再エクスポート** | Postman で Tests を更新したら、CI 用 JSON を再エクスポートしてコミット |
| **v2.1** | Newman との互換性が高い |

### 2.5 Postman CLI（参考）

Postman 公式の **Postman CLI**（`postman` コマンド）でもコレクション実行が可能です。研修では **Newman** を第一選択とし、既存資料・事例が多いためです。

---

## 3. Newman での実行方法

### 3.1 基本コマンド

```bash
newman run <コレクション.json> -e <環境.json>
```

Day 26 の JSONPlaceholder の例（パスはリポジトリ構成に合わせて調整）:

```bash
newman run Day25-30/Day26/Postman/JSONPlaceholder.postman_collection.json \
  -e Day25-30/Day26/Postman/JSONPlaceholder.postman_environment.json
```

### 3.2 主なオプション

| オプション | 説明 | 例 |
| :--- | :--- | :--- |
| `-e` | 環境ファイル | `-e environment.json` |
| `-d` | データファイル（CSV/JSON） | `-d users_data_driven.csv` |
| `-n` | イテレーション回数 | `-n 3` |
| `--delay-request` | リクエスト間隔（ms） | `--delay-request 500` |
| `--timeout-request` | タイムアウト（ms） | `--timeout-request 10000` |
| `-r` | レポーター | `-r cli,json` |
| `--reporter-json-export` | JSON レポート出力 | `--reporter-json-export results.json` |
| `--bail` | 失敗時に即終了 | パイプライン向け |

### 3.3 データ駆動テスト（CSV）

```bash
newman run JSONPlaceholder.postman_collection.json \
  -e JSONPlaceholder.postman_environment.json \
  -d users_data_driven.csv
```

CSV の列名（`user_id`, `expected_status`）は、Postman の `pm.iterationData.get(...)` と対応させます。

### 3.4 環境変数をコマンドで上書き

CI 上でモック URL に切り替える例:

```bash
newman run collection.json \
  -e environment.json \
  --env-var "base_url=https://xxxxx.mock.pstmn.io"
```

### 3.5 終了コード（CI で重要）

| 終了コード | 意味 |
| :---: | :--- |
| `0` | すべて成功 |
| `非0` | 1 件以上 Fail、または実行エラー |

CI では **終了コードでパイプラインの成否** が決まります。Tests が 1 つでも Fail すると非 0 になります。

### 3.6 実行結果の確認

- ターミナルに **Pass / Fail** が表示される
- `--reporter-json-export` で Day 26 と同様の JSON を残し、レポート作成に利用できる

---

## 4. CI/CD パイプラインでの設定方法

### 4.1 連携の全体像

1. リポジトリにコレクション JSON・環境 JSON（・CSV）をコミット
2. CI ジョブで `npm ci` → `newman run ...`
3. 失敗時はジョブを赤くし、必要なら Slack / メール通知

### 4.2 GitHub Actions

リポジトリ直下に `.github/workflows/api-test.yml` を作成します。

```yaml
name: API Tests (Newman)

on:
  push:
    branches: [main, Day26-2]
  pull_request:
    branches: [main]

jobs:
  newman:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"

      - name: Install dependencies
        run: npm ci
        # package.json がリポジトリルートにない場合は:
        # working-directory: ./path/to/project

      - name: Run Newman
        run: |
          npx newman run Day25-30/Day26/Postman/JSONPlaceholder.postman_collection.json \
            -e Day25-30/Day26/Postman/JSONPlaceholder.postman_environment.json \
            --reporter-cli-no-summary false \
            --reporter-json-export newman-results.json \
            -r cli,json

      - name: Upload Newman report
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: newman-report
          path: newman-results.json
```

**Secrets の利用例**（本番 API キーがある場合）:

```yaml
      - name: Run Newman with secrets
        env:
          API_KEY: ${{ secrets.API_KEY }}
        run: |
          npx newman run collection.json -e environment.json \
            --env-var "api_key=${{ secrets.API_KEY }}"
```

GitHub リポジトリ → **Settings** → **Secrets and variables** → **Actions** で `API_KEY` を登録します。

### 4.3 Jenkins

#### パイプライン（Declarative）の例

```groovy
pipeline {
    agent any

    tools {
        nodejs 'NodeJS-20'   // Jenkins に NodeJS ツールを登録済みであること
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install') {
            steps {
                sh 'npm ci'
            }
        }

        stage('API Test (Newman)') {
            steps {
                sh '''
                    npx newman run Day25-30/Day26/Postman/JSONPlaceholder.postman_collection.json \
                      -e Day25-30/Day26/Postman/JSONPlaceholder.postman_environment.json \
                      -r cli,junit \
                      --reporter-junit-export newman-junit.xml
                '''
            }
        }
    }

    post {
        always {
            junit 'newman-junit.xml'   // Jenkins のテスト結果に表示
        }
    }
}
```

#### Jenkins での準備

| 項目 | 内容 |
| :--- | :--- |
| Node.js | **Manage Jenkins** → **Tools** で NodeJS 20 等をインストール |
| 認証情報 | API キーは **Credentials** に保存し、環境変数で注入 |
| レポート | `newman-reporter-junit` で JUnit XML を生成するとテストタブに表示しやすい |

```bash
npm install --save-dev newman-reporter-junit
```

### 4.4 その他の CI（要点のみ）

| ツール | 要点 |
| :--- | :--- |
| **GitLab CI** | `image: node:20` の job で `newman run` |
| **Azure Pipelines** | NodeTool@0 + script ステップ |
| **CircleCI** | `docker` イメージ `cimg/node:20.0` 等 |

いずれも **Node インストール → npm ci → newman run → 終了コード判定** の流れは同じです。

### 4.5 CI 設計のベストプラクティス

| 観点 | 推奨 |
| :--- | :--- |
| **実行タイミング** | PR 時 + main マージ時 |
| **外部 API** | JSONPlaceholder は公開だが、レート制限・障害に備えモック URL を `--env-var` で切替可能に |
| **フレーク対策** | レスポンス時間の閾値は CI 用に緩め、またはモックで安定化 |
| **成果物** | JSON / HTML レポートを Artifact 保存（Day 27 レポートと連携） |
| **失敗時** | `--bail` で早期終了、ログにリクエスト名を残す |

---

## 5. Day 26 / Day 27 との対応

| Day | 内容 | CI での扱い |
| :--- | :--- | :--- |
| Day 26 | コレクション・Tests・CSV | エクスポート JSON をリポジトリに配置 |
| Day 27 | Runner 実行・レポート | Newman の JSON 出力をレポート素材に |
| Day 27 | モックサーバー | `--env-var base_url=<mock URL>` で CI からモック向け実行 |

---

## 6. 最小セットアップチェックリスト

- [ ] Newman を `npm install --save-dev newman` で導入した
- [ ] コレクション v2.1・環境 JSON をエクスポートして Git にコミットした
- [ ] ローカルで `npx newman run ...` が Pass する
- [ ] GitHub Actions または Jenkins で同コマンドが動く
- [ ] Secrets に API キーを置き、平文コミットしていない
- [ ] 失敗時にパイプラインが赤になることを確認した

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
| :--- | :--- | :--- |
| **CI/CD** | シーアイ・シーディー | 継続的インテグレーション／継続的デリバリー。コード変更のたびにビルド・テスト・デプロイを自動化する仕組み |
| **Newman** | ニューマン | Postman コレクションをコマンドラインで実行する Node.js 製 CLI |
| **Postman コレクション** | — | 複数 API リクエストと Tests をまとめた JSON。エクスポートして Newman が読む |
| **Environment** | エンバイロメント | `base_url` など環境ごとの変数セット。JSON エクスポート可能 |
| **Collection Runner** | — | Postman GUI 上でコレクションを一括実行する機能。Newman はその CLI 版に近い |
| **アサーション** | — | Tests タブの `pm.test()` による Pass/Fail 判定 |
| **パイプライン** | — | CI/CD における一連の自動処理（取得→インストール→テスト→通知） |
| **GitHub Actions** | — | GitHub リポジトリに組み込むワークフロー自動化 |
| **Jenkins** | ジェンキンス | 自前サーバー等で動かすことが多い OSS の CI サーバー |
| **Artifact** | アーティファクト | CI が保存する成果物（レポート JSON、HTML 等） |
| **Secrets** | シークレット | API キー等をリポジトリに含めず CI にだけ渡す仕組み |
| **終了コード** | — | コマンドの成否を示す数値。0=成功。Newman は Fail 時に非0 |
| **データ駆動テスト** | — | CSV 等でパラメータを変えながら同じテストを繰り返す手法（Newman の `-d`） |
| **モックサーバー** | — | 本番 API の代わりに固定レスポンスを返す仮サーバー。CI で安定化に有効 |
| **npm** | エヌピーエム | Node.js のパッケージ管理ツール。Newman のインストールに使用 |
| **npx** | エヌピーエックス | ローカルインストールした CLI を実行するコマンド（`npx newman`） |

---

**作成日:** 2026-05-19  
**関連資料:** [Postman基本操作_QAエンジニア向け.md](./Postman基本操作_QAエンジニア向け.md)、[Day27_クール2_Postman_APIテスト実行・評価.md](../../テキスト/Day27_クール2_Postman_APIテスト実行・評価.md)
