# Day 5: Antigravity環境構築と基本操作

## 📋 概要

本日は、QAエンジニアの強力なパートナーとなるAIエージェント「Antigravity」を導入し、基本的な操作方法を習得します。
環境構築から始まり、Antigravityの特徴を理解し、簡単な対話を通じてAIとの協働の基礎を体験します。

**所要時間**: 1日（約8時間）  
**AI使用時間目標**: 3時間以上  
**成果物**: Antigravityセットアップ完了、演習プロジェクト構築、AIとの対話ログ

---

## 🎯 学習目標

本日の学習を通じて、以下のことができるようになります：

- ✅ **環境構築**: Antigravityを自分の環境にインストールし、セットアップできる
- ✅ **基本操作**: Antigravityの基本的な使い方を理解し、簡単な指示を出せる
- ✅ **プロジェクト認識**: Antigravityにプロジェクト全体を認識させ、ファイルを参照できる
- ✅ **対話体験**: AIとの対話を通じて、問題解決の体験ができる

---

## 📚 本日の流れ

| フェーズ | 内容 |
| :--- | :--- |
| **1. 導入 & 環境構築** | エージェント型AIの理解、インストール、演習環境の準備 |
| **2. 基本操作の習得** | Antigravityの基本的な使い方、プロジェクト認識の方法 |
| **3. 実践：プロジェクト作成** | Antigravityにダミープロジェクトを作成させる |
| **4. 実践：対話による問題解決** | AIとの対話を通じた問題解決の体験 |
| **5. まとめ & 振り返り** | 本日の振り返りと、次回への準備 |

---

## 📝 1. 導入 & 環境構築

### 1.1 なぜ「AIエージェント」なのか？

これからの開発現場では、「自分で全部書く」のではなく「AIという部下に書いてもらい、自分はレビューする」スタイルが主流になります。

従来のチャットAI（ChatGPTなど）と違い、Antigravityは**「プロジェクトの中身（ファイル構成、コード依存関係）」を全て知っている**ため、「この機能を直して」と一言いうだけで作業してくれます。

#### 従来のチャットAIとの違い

| 項目 | 従来のチャットAI | Antigravity（エージェント型AI） |
|------|-----------------|--------------------------------|
| **プロジェクト認識** | ファイル内容を手動でコピペする必要がある | プロジェクト全体を自動認識 |
| **作業範囲** | 1つのファイル単位 | プロジェクト全体を横断的に作業 |
| **自律性** | 指示されたことだけを実行 | 関連ファイルを自動で参照・修正 |
| **実務での活用** | コードスニペットの生成 | 機能追加・修正・テスト作成まで完遂 |

### 1.2 Antigravityとは？

Antigravityは、Googleが開発したAgent-First型のAI主導開発ツール（IDE）です。2025年11月18日にPublic Previewとしてリリースされました。プロジェクト全体を理解し、自律的にコードを生成・修正・テストまで行うことができます。Cursorなどの他のAI支援開発ツールと競合関係にある、独立した製品です。

#### 主な特徴

- **プロジェクト全体の認識**: ファイル構成、依存関係、コード構造を自動理解
- **自律的な作業**: 単一の指示で、複数ファイルにまたがる作業を完遂
- **コード生成からテストまで**: 機能実装だけでなく、テストコードの生成も可能
- **コンテキスト理解**: プロジェクトの文脈を理解した上で、適切なコードを生成
- **マルチサーフェス対応**: エディタ、ターミナル、ブラウザをまたいでエージェントが動作
- **Artifacts機能**: タスクリスト、実装計画、スクリーンショット、ブラウザ録画など、エージェントの作業進捗を可視化
- **複数モデル対応**: Gemini 3 Proを中心に、Claude Sonnet 4.5、GPT-OSSなど複数のモデルを選択可能

### 1.3 セットアップ

#### 前提条件

- インターネット接続があること
- Googleアカウント（Antigravityの利用に必要）
- **Python 3.8以上がインストールされていること**（セクション1.4でPythonプロジェクトを作成するため）
  - インストール確認方法：
    - Windows: `python --version` または `py --version` をコマンドプロンプトまたはPowerShellで実行
    - macOS/Linux: `python3 --version` をターミナルで実行
  - インストールされていない場合は、[Python公式サイト](https://www.python.org/downloads/)からインストールしてください
- （オプション）GitHubアカウント（プロジェクト管理用）

#### インストール手順

1. **Antigravityのインストール**
   - Antigravityの[公式サイト](https://antigravity.google/)からインストール
   - 対応プラットフォーム: Windows 10以降、macOS Monterey 12以降、Linux（glibc 2.28以上）
   - 最新版であることを確認

2. **初期設定**
   - Antigravityを起動し、Googleアカウントでログイン
   - 初回起動時に初期設定ウィザードが表示されるので、指示に従って設定
   - 現在はPublic Preview版で、個人利用者は無料で利用可能（レート制限あり）

3. **言語設定（日本語化）**
   - **UIの日本語化（拡張機能のインストール）**:
     - `Cmd + Shift + X`（Mac）または `Ctrl + Shift + X`（Windows/Linux）で拡張機能パネルを開く
     - 「Japanese Language Pack for Visual Studio Code Preview」を検索
     - インストールを実行
     - ⚠️ **インストールエラーが発生する場合**: Antigravityのデフォルト設定では、VS Codeとは異なる拡張機能マーケットプレイス（OpenVSXなど）が設定されている場合があります。その場合は、以下の手順でマーケットプレイスのURLをVS Code公式に変更してください：
       1. `File` → `Preferences` → `Antigravity Settings` → `Editor` を開く
       2. 以下のURLを設定：
          - Marketplace Item URL: `https://marketplace.visualstudio.com/items`
          - Marketplace Gallery URL: `https://marketplace.visualstudio.com/_apis/public/gallery`
       3. Antigravityを再起動
       4. 再度「Japanese Language Pack for Visual Studio Code Preview」をインストール
     - インストール後、`Cmd + Shift + P`（Mac）または `Ctrl + Shift + P`（Windows/Linux）を開き、「Configure Display Language」を選択
     - 「日本語」または「Japanese」を選択
     - Antigravityを再起動して設定を反映
   
   - **Agentモードの応答言語設定（日本語化）**:
     - AntigravityのAgent Manager（エージェント管理画面）を開く
     - 右上の三点メニュー（•••）をクリック
     - 「Additional options」を選択
     - 「Customizations」を選択
     - 「+ Global」を選択（すべてのプロジェクトに適用）または「+ Workspace」を選択（現在のプロジェクトのみに適用）
     - 以下のルールを追加：
       ```
       全ての応答を日本語で行ってください。チャットの返信、生成されるタスクプラン、ドキュメント、コードコメントなど、すべて日本語で出力してください。
       ```
     - ルールを保存
     - この設定により、エージェントのチャット応答、生成されるタスクプラン、ドキュメント、コードコメントなどが全て日本語になります
     - ⚠️ **注意**: Global Rulesはすべてのプロジェクトに適用されます。特定のプロジェクトのみに適用したい場合は、Workspace Rulesを使用してください

4. **権限設定**
   - Antigravityがプロジェクトファイルにアクセスできるよう、権限を設定
   - 初回使用時に権限確認ダイアログが表示されるので、「許可」を選択
   - ⚠️ **セキュリティ注意**: デフォルト設定でターミナルコマンドが自動実行される可能性があるため、本番環境や重要なプロジェクトでは慎重に設定してください

5. **動作確認**
   - 簡単なプロンプトを入力して、Antigravityが応答することを確認
   - 例: 「このプロジェクトの概要を説明してください」
   - **重要**: 応答が日本語で返ってくることを確認してください。英語で返ってくる場合は、上記の「Agentモードの応答言語設定」を再度確認してください

### 1.4 演習環境の準備

セクション2「基本操作の習得」で演習を行うため、まずは簡単なプロジェクトを作成します。セクション3では、より詳細なECサイトプロジェクトを作成します。

#### ステップ1: 作業ディレクトリの作成

まず、作業用のディレクトリを作成します。

**Windowsの場合**:
```powershell
# 作業用ディレクトリを作成
New-Item -ItemType Directory -Force -Path "C:\workspace\qa-training\day05"
cd C:\workspace\qa-training\day05
```

**macOS/Linuxの場合**:
```bash
# 作業用ディレクトリを作成
mkdir -p ~/qa-training/day05
cd ~/qa-training/day05
```

#### ステップ2: Antigravityでプロジェクトフォルダを開く

1. Antigravityを起動します
2. `File` → `Open Folder` をクリック（または `Ctrl+K` → `Ctrl+O`）
3. 上記で作成したディレクトリ（`C:\workspace\qa-training\day05` または `~/qa-training/day05`）を選択
4. 権限確認ダイアログが表示されたら「許可」をクリック

#### ステップ2.5: Pythonのインストール確認（重要）

⚠️ **重要**: AntigravityがPythonプロジェクトを作成する際、内部的にPythonコマンドを実行しようとします。Pythonがインストールされていない場合、処理が待機状態になってしまいます。

**確認手順**:
1. Antigravityの統合ターミナルを開く（`Ctrl + Shift + `` または `View` → `Terminal`）
2. 以下のコマンドを実行してPythonがインストールされているか確認：

   **Windowsの場合**:
   ```powershell
   python --version
   # または
   py --version
   ```

   **macOS/Linuxの場合**:
   ```bash
   python3 --version
   ```

3. **Pythonがインストールされていない場合**:
   - [Python公式サイト](https://www.python.org/downloads/)からPython 3.8以上をインストール
   - インストール後、Antigravityを再起動
   - 再度上記のコマンドでバージョンを確認

**注意**: Pythonがインストールされていない状態で次のステップを実行すると、AntigravityがPythonコマンドの実行を試みて処理が待機状態になる可能性があります。

#### ステップ3: 簡単なプロジェクトの作成（基本操作の演習用）

Antigravityのエージェントチャットを開き、以下の指示を入力して、セクション2の基本操作演習で使う簡単なプロジェクトを作成します：

```
現在のディレクトリに simple_app というフォルダを作成し、
その中に以下の構成で簡単なPythonプロジェクトを作成してください。

構成:
- README.md: プロジェクトの概要（「簡単な計算アプリ」など）
- main.py: メインアプリケーション（簡単な計算関数を含む）
- utils.py: ユーティリティ関数（数値の検証など）
- tests/test_main.py: メインアプリケーションのテスト

要件:
- シンプルで理解しやすいコード
- 各ファイルに適切なコメントを入れる
- テストファイルは pytest を使用
- **重要**: Pythonコマンドを実行せずに、ファイルのみを作成してください（コードの実行やテストの実行は不要です）
```

**注意**: 
- このプロジェクトは、セクション2の基本操作演習で使用します
- セクション3では、より詳細なECサイトプロジェクトを作成します
- 作業中に「実行していいか？」の確認が表示される場合がありますが、「OK」を選択して進めてください
- ⚠️ **Pythonがインストールされていない場合**: 処理が待機状態になる可能性があります。その場合は、ステップ2.5に戻ってPythonをインストールしてください

---

## 🗣️ 2. 基本操作の習得

### 2.1 Antigravityの起動方法

Antigravityは、独立したIDEとして起動します。

1. **Antigravityの起動**
   - デスクトップのショートカットから起動
   - または、アプリケーションメニューから起動
   - 起動後、プロジェクトを開くか、新規プロジェクトを作成

2. **2つのビューモード**

   Antigravityには、用途に応じて2つのビューモードがあります：

   - **Editor View（エディタビュー）**
     - 従来のIDEに近い操作感
     - エディタ内でコードを書く手作業やブラウジングが行える
     - サイドバーでエージェントが動作する形式
     - シンクロナスな操作（リアルタイムでの対話）向け

   - **Manager View（マネージャービュー）**
     - 複数のエージェントを同時に管理・監視できる
     - 長時間タスクや並行タスクを調整できるミッションコントロール的なインターフェース
     - エージェントの作業進捗をArtifacts（タスクリスト、実装計画、スクリーンショットなど）で確認可能

3. **エージェントとの対話**
   - エージェントとの対話は、チャットパネルまたはエージェントビューから行う
   - 自然な日本語で指示を出すことができる

### 2.2 基本的な指示の出し方

Antigravityへの指示は、自然な日本語で記述できます。

#### 基本的な指示例（プロジェクト作成前）

現在は空のディレクトリですが、Antigravityにプロジェクトを作成させることもできます：

```
現在のディレクトリに、簡単なPythonプロジェクトを作成してください。
README.mdとmain.pyを含めてください。
```

```
Hello Worldを表示するPythonスクリプトを作成してください。
ファイル名はhello.pyにしてください。
```

```
このディレクトリの内容を確認してください
```

#### プロジェクト作成後の指示例（simple_appを使用）

1.4で作成した `simple_app` プロジェクトを使って、以下のような指示が可能になります：

```
このプロジェクトの構成を説明してください
```

```
simple_app/main.py の内容を確認して、バグがないかチェックしてください
```

```
simple_app/README.md を更新してください。プロジェクトの概要、セットアップ方法、使い方を含めてください
```

### 2.3 プロジェクト全体の認識（プロジェクト作成後）

Antigravityは、開いているプロジェクト全体を自動的に認識します。

#### プロジェクト認識の確認

1.4で作成した `simple_app` プロジェクトを使って、以下のような指示で、Antigravityがプロジェクトを理解しているか確認できます：

```
このプロジェクトのファイル構成を教えてください
```

```
このプロジェクトで使用されている主要な技術スタックを教えてください
```

```
このプロジェクトの依存関係（import文など）を分析してください
```

### 2.4 ファイル参照の方法（プロジェクト作成後）

特定のファイルを参照したい場合は、ファイルパスを明示的に指定できます。

**注意**: このセクションの内容は、1.4で作成した `simple_app` プロジェクトを使って実践します。

#### ファイル参照の例

```
simple_app/main.py を確認して、コードの品質をレビューしてください
```

```
simple_app/tests/test_main.py を見て、テストカバレッジが十分かどうか評価してください
```

### 2.5 コード生成の依頼

Antigravityにコードを生成させる基本的な方法を学びます。

#### コード生成の例（simple_appに機能を追加）

1.4で作成した `simple_app` プロジェクトに、新しい機能を追加する例です：

```
simple_app プロジェクトに、以下の機能を追加してください：

- utils.py に、文字列を操作する関数（大文字・小文字変換、文字列の反転など）を追加
- tests/test_utils.py を作成し、追加した関数のテストを書いてください
- README.md に、新しく追加した機能の説明を追記してください
```

または、新しいファイルを作成する例：

```
simple_app プロジェクトに、config.py という設定ファイルを追加してください。
環境変数から設定を読み込む機能を含めてください。
```

---

## 🔍 3. 実践：プロジェクト作成

### 3.1 演習プロジェクトの作成

Antigravityに、練習用のECサイトプロジェクトを作成させます。

#### ステップ1: プロジェクトの作成依頼

Antigravityに以下の指示を出します：

```
現在のディレクトリに sample_ec_app というフォルダを作成し、
その中に以下の構成でPythonのダミーコードを作成してください。

構成:
- README.md: プロジェクトの概要、セットアップ方法、使い方
- src/
  - main.py: メインアプリケーション（Flaskベースの簡単なWebアプリ）
  - auth.py: 認証機能（ユーザー登録、ログイン）
  - product.py: 商品管理機能（商品一覧、商品詳細）
  - cart.py: カート機能（商品追加、削除）
- tests/
  - test_auth.py: 認証機能のテスト
  - test_product.py: 商品管理機能のテスト
  - test_cart.py: カート機能のテスト

要件:
- auth.py には学習用として「パスワードを平文で保存する」脆弱性をあえて入れてください
- 各ファイルには適切なコメントを入れてください
- テストファイルは pytest を使用してください
- requirements.txt ファイルも作成し、必要なライブラリ（Flask、pytestなど）を記載してください
```

#### ステップ2: 生成結果の確認

Antigravityが生成したコードを確認します。

- ファイル構成が正しいか
- コードが実行可能か
- 要件を満たしているか

#### ステップ3: プロジェクトの実行確認

生成されたプロジェクトが実際に動作するか確認します。

**macOS/Linuxの場合**:
```bash
cd sample_ec_app
python3 -m venv venv
source venv/bin/activate

# requirements.txtが存在するか確認してからインストール
if [ -f requirements.txt ]; then
    pip install -r requirements.txt
fi

# モジュールとして実行（相対インポートに対応）
python -m src.main
```

**Windowsの場合**:
```powershell
cd sample_ec_app
python -m venv venv
venv\Scripts\Activate.ps1  # PowerShellの場合
# または
venv\Scripts\activate.bat  # コマンドプロンプトの場合

# requirements.txtが存在するか確認してからインストール
if (Test-Path requirements.txt) {
    pip install -r requirements.txt
}

# モジュールとして実行（相対インポートに対応）
python -m src.main
```

**実行方法の説明**:
- `python -m src.main`は、`src`をパッケージとして認識し、`src/main.py`をモジュールとして実行します
- これにより、`from .auth import ...`のような相対インポートが正しく動作します
- `python src/main.py`のように直接実行すると、相対インポートでエラーが発生する場合があります

**判断方法（初心者向け）**:
- **`requirements.txt`ファイルが存在する場合**: 上記のコマンドを実行してください。このファイルには、プロジェクトで必要な外部ライブラリ（Flask、pytestなど）のリストが記載されています
- **`requirements.txt`ファイルが存在しない場合**: 以下の手順で必要なライブラリを手動でインストールしてください（後述）
- **確認方法**: ファイルエクスプローラーで`sample_ec_app`フォルダを開き、`requirements.txt`というファイルがあるか確認してください。または、ターミナルで`ls requirements.txt`（macOS/Linux）または`dir requirements.txt`（Windows）を実行して、ファイルが存在するか確認できます

**`requirements.txt`が存在しない場合の対処法**:

Antigravityが`requirements.txt`を生成しなかった場合、必要なライブラリを手動でインストールする必要があります。

**macOS/Linuxの場合**:
```bash
# Flaskとpytestをインストール
pip install flask pytest
```

**Windowsの場合**:
```powershell
# Flaskとpytestをインストール
pip install flask pytest
```

**`ModuleNotFoundError`エラーが出た場合**:

`python -m src.main`を実行した際に、以下のようなエラーが出た場合：
```
ModuleNotFoundError: No module named 'flask'
```

これは、必要なライブラリがインストールされていないことを意味します。上記の手順で`pip install flask pytest`を実行してから、再度`python -m src.main`を実行してください。

**`ImportError: attempted relative import with no known parent package`エラーが出た場合**:

以下のようなエラーが出た場合：
```
ImportError: attempted relative import with no known parent package
```

これは、`python src/main.py`のように直接ファイルを実行した際に発生するエラーです。`python -m src.main`のようにモジュールとして実行することで解決します。

**注意**: Windows PowerShellで実行ポリシーのエラーが出る場合は、以下のコマンドで実行ポリシーを変更してください：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 3.2 プロジェクト構造の理解

Antigravityに、作成したプロジェクトの構造を説明させます。

#### 指示例

```
sample_ec_app プロジェクトの構造を説明してください。
各ファイルの役割と、ファイル間の依存関係をMermaid記法の図で描いてください
```

```
src/auth.py のロジックを、IT未経験者の経営層にもわかるように3行で要約してください
```

---

## 🧪 4. 実践：対話による問題解決

### 4.1 問題発見の依頼

Antigravityに、作成したコードの問題点を見つけさせます。

#### 指示例

```
あなたはセキュリティの専門家です。
src/auth.py をレビューし、セキュリティリスクを指摘してください。
また、修正案（セキュアな実装コード）も提示してください
```

### 4.2 対話による問題解決

Antigravityとの対話を通じて、問題を解決していきます。

#### 対話の流れ

1. **問題の指摘**: Antigravityが問題を指摘
2. **質問**: 不明点があれば質問
3. **修正依頼**: 修正を依頼
4. **確認**: 修正結果を確認
5. **改善**: さらに改善点があれば追加で依頼

#### 対話例

**あなた**: 「src/auth.py のセキュリティ問題を指摘してください」

**Antigravity**: 「パスワードが平文で保存されています。これは重大なセキュリティリスクです。bcryptなどのハッシュ化ライブラリを使用することを推奨します。」

**あなた**: 「bcryptを使った実装に修正してください。既存のテストも動作するようにしてください。**重要**: パッケージのインストール（pip install）は実行せず、コードとrequirements.txtの更新のみを行ってください」

**Antigravity**: 「了解しました。bcryptを使用した実装に修正し、テストも更新します。requirements.txtにもbcryptを追加します。」

**注意**: Antigravityが「Installing bcrypt...」や「checking pip installation error...」で固まった場合：
1. Antigravityの処理をキャンセル（停止）してください
2. 手動で仮想環境を有効化してから、`pip install bcrypt`を実行してください
3. その後、Antigravityに再度指示を出してください

#### トラブルシューティング：Antigravityがパッケージインストールで固まる場合

**問題**: Antigravityが「Installing [パッケージ名]...」や「checking pip installation error and retrying with venv if necessary.」で固まってしまう

**原因**:
- 仮想環境が有効化されていない
- Pythonのパスが正しく設定されていない
- ネットワーク接続の問題
- Antigravityが自動的にパッケージをインストールしようとしているが、環境が適切に設定されていない

**対処法**:

1. **Antigravityの処理を停止**
   - チャット画面で処理をキャンセル（停止ボタンをクリック）
   - または、新しいチャットを開始

2. **手動でパッケージをインストール**
   
   **Windowsの場合**:
   ```powershell
   cd sample_ec_app
   venv\Scripts\Activate.ps1  # 仮想環境を有効化
   pip install bcrypt  # 必要なパッケージをインストール
   ```
   
   **macOS/Linuxの場合**:
   ```bash
   cd sample_ec_app
   source venv/bin/activate  # 仮想環境を有効化
   pip install bcrypt  # 必要なパッケージをインストール
   ```

3. **requirements.txtを手動で更新**（Antigravityが更新しなかった場合）
   - `requirements.txt`を開き、`bcrypt`を追加
   - 例: `bcrypt==4.0.1`（バージョンは最新のものを使用）

4. **Antigravityに再度指示を出す**
   - コードの修正のみを依頼（パッケージインストールは既に完了しているため）
   - 例: 「bcryptを使った実装に修正してください。既存のテストも動作するようにしてください。パッケージのインストールは不要です（既にインストール済みです）」

**予防策**:
- 新しいパッケージが必要な場合は、指示の最後に「**重要**: パッケージのインストール（pip install）は実行せず、コードとrequirements.txtの更新のみを行ってください」と明記する
- または、事前に手動でパッケージをインストールしてから、Antigravityにコード修正を依頼する

### 4.3 ドキュメント作成の依頼

Antigravityに、プロジェクトのドキュメントを作成させます。

#### 指示例

```
このプロジェクトの開発者向けドキュメント（CONTRIBUTING.md）を作成してください。
以下の内容を含めてください：
- 開発環境のセットアップ方法
- コーディング規約
- テストの実行方法
- プルリクエストの手順
```

### 4.4 機能追加の依頼

Antigravityに、新機能の追加を依頼します。

#### 指示例

```
カート機能に「合計金額計算」機能を追加してください。
- src/cart.py に合計金額を計算するメソッドを追加
- tests/test_cart.py にテストケースを追加
- README.md に機能説明を追加
```

---

## 🏃 5. まとめ & 振り返り

### 5.1 本日のまとめ

- **AIエージェントの特徴**: プロジェクト全体を認識し、自律的に作業できる
- **基本操作**: 自然な日本語で指示を出せる
- **対話の重要性**: 対話を通じて、問題を段階的に解決できる
- **実務での活用**: コード生成からテスト、ドキュメント作成まで一貫して支援

### 5.2 振り返り

以下の観点で振り返りを行います：

1. **環境構築**: Antigravityのセットアップはスムーズにできたか？
2. **基本操作**: 基本的な指示の出し方は理解できたか？
3. **プロジェクト認識**: Antigravityがプロジェクトを正しく理解しているか確認できたか？
4. **対話体験**: AIとの対話を通じて、問題解決の体験ができたか？

### 5.3 GitHubへのプッシュ（オプション）

本日作成した `sample_ec_app` プロジェクトをGitHubにプッシュして、バージョン管理と共有を行います。

#### 5.3.1 GitHub CLI（ghコマンド）のインストール

GitHubの操作を簡単に行うため、GitHub CLIをインストールします。

**Windowsの場合**:
1. [GitHub CLI公式サイト](https://cli.github.com/)からインストーラーをダウンロード
2. インストーラーを実行してインストール
3. インストール確認：
   ```powershell
   gh --version
   ```

**macOSの場合**:
```bash
brew install gh
```

**Linuxの場合**:
```bash
# Debian/Ubuntu
sudo apt install gh

# Fedora
sudo dnf install gh

# または公式リポジトリからインストール
```
インストール確認：
```bash
gh --version
```

#### 5.3.2 GitHub CLIの認証

GitHub CLIを使用するには、GitHubアカウントで認証する必要があります。

```bash
gh auth login
```

認証手順：
1. 認証方法を選択（Webブラウザまたはトークン）
2. プロトコルを選択（HTTPS推奨）
3. Git認証情報の認証を選択（Yes推奨）
4. Webブラウザで認証を完了

認証確認：
```bash
gh auth status
```

#### 5.3.3 リポジトリの作成とプッシュ

`sample_ec_app` プロジェクトをGitHubにプッシュします。

**ステップ1: Gitの基本設定（初回のみ）**

⚠️ **重要**: `gh`コマンドを使う場合でも、実際にコミットやプッシュを行う際には`git`コマンドが使用されます。そのため、Gitの基本設定が必要です。

```bash
# ユーザー名とメールアドレスを設定（初回のみ）
git config --global user.name "あなたの名前"
git config --global user.email "your.email@example.com"
```

**設定確認**:
```bash
git config --global user.name
git config --global user.email
```

**説明**:
- `--global`オプション: すべてのGitリポジトリでこの設定を使用します
- 設定は一度だけ行えば、今後のすべてのGit操作で使用されます
- GitHubアカウントのメールアドレスを使用することを推奨します（GitHubの設定で非公開にすることも可能）

**ステップ2: Gitリポジトリの初期化**

```bash
cd sample_ec_app
git init
```

**ステップ3: .gitignoreファイルの作成**

Pythonプロジェクト用の `.gitignore` ファイルを作成します。

```bash
# .gitignoreファイルを作成
cat > .gitignore << EOF
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/
ENV/
.venv

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# 環境変数
.env
.env.local
EOF
```

または、Antigravityに以下のプロンプトで作成してもらうこともできます：
```
sample_ec_app プロジェクトに、Pythonプロジェクト用の .gitignore ファイルを作成してください。
venv、__pycache__、.env などを除外するように設定してください。
```

**ステップ4: ファイルをステージング**

```bash
git add .
```

**ステップ5: 初回コミット**

```bash
git commit -m "Initial commit: sample EC app created with Antigravity"
```

**ステップ6: GitHubリポジトリの作成とプッシュ**

GitHub CLIを使ってリポジトリを作成し、プッシュします。

```bash
# リポジトリを作成（プライベートリポジトリとして作成）
gh repo create sample-ec-app --private --source=. --remote=origin --push

# または、パブリックリポジトリとして作成する場合
# gh repo create sample-ec-app --public --source=. --remote=origin --push
```

**説明**:
- `--private`: プライベートリポジトリとして作成（デフォルトはパブリック）
- `--source=.`: 現在のディレクトリをソースとして指定
- `--remote=origin`: リモートリポジトリ名を `origin` に設定
- `--push`: 作成後、自動的にプッシュ

**ステップ7: プッシュの確認**

GitHubのWebサイトで、リポジトリが正しく作成されているか確認します。

```bash
# リポジトリのURLを開く
gh repo view --web
```

#### 5.3.4 トラブルシューティング

| トラブル | 原因 | 対処法 |
|---------|------|--------|
| `gh: command not found` | GitHub CLIがインストールされていない | 上記のインストール手順を実行 |
| `gh auth login` が失敗する | インターネット接続の問題、または認証の問題 | インターネット接続を確認、または `gh auth refresh` を実行 |
| `gh repo create` が失敗する | リポジトリ名が既に存在する、または権限の問題 | 別のリポジトリ名を指定するか、GitHubの権限設定を確認 |
| `git push` が失敗する | 認証情報の問題 | `gh auth refresh` を実行して再認証 |

#### 5.3.5 今後の作業フロー

GitHubにプッシュした後は、以下のような作業フローで進めます：

1. **変更を加える**: コードを修正・追加
2. **変更をステージング**: `git add .`
3. **コミット**: `git commit -m "変更内容の説明"`
4. **プッシュ**: `git push`

または、GitHub CLIを使って：
```bash
gh repo sync
```

### 5.4 次回（Day 6）への準備

次回は、より効果的な指示の出し方（プロンプトエンジニアリング）を学習します。

**予習課題**:
- 本日作成したプロジェクトを保存しておく（GitHubにプッシュ済みの場合は、リポジトリのURLを記録しておく）
- Antigravityとの対話ログを記録しておく（可能であれば）

---

## 📋 成果物チェックリスト

本日の終了時点で、以下が完了していることを確認してください：

- [ ] Antigravityのセットアップが完了している
- [ ] `sample_ec_app` プロジェクトが作成されている
- [ ] プロジェクトが正常に動作することを確認した
- [ ] Antigravityとの対話を通じて、少なくとも1つの問題を解決した
- [ ] 対話ログを記録した（可能であれば）
- [ ] （オプション）GitHub CLIをインストールし、`sample_ec_app` プロジェクトをGitHubにプッシュした

---

## 📚 参考資料

### Antigravity関連
- [Antigravity公式サイト](https://antigravity.google/)（公式サイト・ダウンロード）
- [Google Developers Blog - Antigravity](https://developers.googleblog.com/en/build-with-google-antigravity-our-new-agentic-development-platform/)（公式ブログ・詳細情報）
- [Google AI開発者向けリソース](https://ai.google.dev/)（Google AI開発ツール全般）
- [【Antigravity】日本語化しようとしてハマった件 [解決済]](https://zenn.dev/nanya3737/articles/antigravity_lang_japanese)（Zenn記事・日本語化のトラブルシューティング）

### AIエージェントの理解
- [AIエージェントとは何か](https://ja.wikipedia.org/wiki/エージェント_(人工知能))（Wikipedia）
- [エージェント型AIの実務活用](https://www.google.com/search?q=エージェント型AI+実務活用)（検索結果）

### プロンプトエンジニアリング（次回予習）
- [プロンプトエンジニアリング入門](https://www.google.com/search?q=プロンプトエンジニアリング+入門)（検索結果）

### GitHub CLI
- [GitHub CLI公式サイト](https://cli.github.com/)（公式サイト・ダウンロード・ドキュメント）
- [GitHub CLIドキュメント](https://cli.github.com/manual/)（公式マニュアル）
- [GitHub CLI入門](https://docs.github.com/ja/github-cli/github-cli/getting-started-with-github-cli)（GitHub公式ドキュメント）

---

## ❓ FAQ

### Q1: Antigravityが応答しない場合はどうすればいいですか？

A: 以下の点を確認してください：
- インターネット接続が正常か
- Antigravityが最新版か
- Googleアカウントでログインしているか
- プロジェクトが正しく開かれているか

### Q2: 生成されたコードに問題がある場合はどうすればいいですか？

A: Antigravityとの対話を通じて、問題点を指摘し、修正を依頼してください。対話を重ねることで、より良いコードが生成されます。

### Q3: プロジェクトが大きすぎて、Antigravityが正しく認識しない場合は？

A: プロジェクトの一部だけを指定して作業するか、より具体的な指示を出すことで解決できる場合があります。

### Q4: Antigravityのセキュリティ設定について注意すべき点は？

A: 以下の点に注意してください：
- デフォルト設定でターミナルコマンドが自動実行される可能性があるため、本番環境や重要なプロジェクトでは慎重に設定する
- `.env`や`.gitignore`内のファイル内容がエージェントに読み取られる可能性があるため、機密情報を含むファイルには注意する
- エージェントが実行するコマンドを確認してから承認する設定を推奨する

---

**最終更新**: 2026年1月
