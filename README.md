# What is This
LLM のための関連サービスのコンテナ
ホストコンピュータの外に公開する場合、それぞれのポートへのアクセス許可(ufwなど)が必要です。
ホスト OS は Linux を想定しています。

## 注意事項
本リポジトリは公開していますが基本的に作者個人が利用する想定です。
本リポジトリは現状のままの公開となり、それの利用により発生したあらゆる損害等に作者は一切の責任等を負いません。
各自の責任と判断に基づいて利用してください。

## 初期設定
### SSL証明書の信頼
#### 本サービスとクライアントPCの SSL 接続
以下の手順で自己署名証明書を発行・信頼してください。

・コンテナのホストOS: 証明書を発行
```
chmod +x generate_certs.sh
/bin/bash generate_certs.sh
```

・サービスを利用するクライアントPC: 証明書を信頼
- ./volumes/nginx/certs/nginx.crt をルート証明書機関の証明書として信頼する

#### OpenAI Compatible API と本サービスの SSL 接続
以下のフォルダに信頼したい外部サービスの SSL 証明書(.crt)を配置してください。
```
.\volumes\nginx\external-server-certs\
```

### 各種変数の設定
・コンテナのホストOS
.env.template をコピーして .env とし、それを編集してください。
変数の設定は .env.template のファイル内説明を参照してください。
```
cp .env.template .env
vi .env
```

### ファイアウォールの設定
コンテナのホストOS以外からコンテナ内にアクセスする場合、以下のポートへの接続を許可してください。(ufwなど)
これらのポート設定は docker-compose.yml の nginx サービスで定義しています。

| port | サービス | 詳細 |
| --- | --- | -- |
| 9000 | searxng | Web検索エンジン |
| 9001 | stt | Speech To Text |
| 9002 | tts | Text To Speech |
| 9003 | open-webui | ウェブIF |
| 9004 | hermes | ゲートウェイ(OpenAI API 互換 API/デフォルトは外部に非公開) |
| 9005 | hermes | ダッシュボード |

## コンテナ構成について
### searxng: Web検索エンジン
Web 検索を利用する際に仲介する検索サービスです。  

ポート: 9000

### firecrawl : Web抽出エンジン
web の URL からそのページを閲覧するサービスです。
searxng による検索と組み合わせて使用します。
hermes からのみアクセスでき、外部にポートを開いていません。
以下のコンテナも関連サービスです
- firecrawl (本サービス)
- playwright
- redis
- rabbitmq
- nuq-postgres

### mem0 : エージェント記憶領域プロバイダ
AI エージェントの記憶領域のプロバイダサービスです。
hermes からアクセスできます。
以下のコンテナも関連サービスです
- mem0_embedding
- mem0_neo4j
- mem0_postgres
- mem0_init
- mem0_builder


### stt: STT(Speech To Text)エンジン
音声入力を使用するための文字起こしサービスです。  
OpenAI API 互換のエンドポイント(/audio/transcriptions)を持っています。  

ポート: 9001

### tts: TTS(Text To Speech)エンジン
音声読み上げするためのサービスです。
OpenAI API 互換のエンドポイント(/audio/speech)を持っています。  

ポート: 9002

### open-webui : Open WebUI コンテナ
ウェブブラウザから AI にアクセスするインタフェイスを提供するコンテナです。  
ホストOSの 9003 ポート(例: 127.0.0.1:9003 )で利用出来ます。  
また、**インターネットへの公開は想定しておりません**。

ポート: 9003

### hermes : Hermes Agent コンテナ
外部の Hermes Desktop などから接続するためのエージェントコンテナです。
ホストOSの以下のポートで利用出来ます。
また、**インターネットへの公開は想定しておりません**。

ゲートウェイ(openai api 互換 api) ポート: 9004
ダッシュボードポート: 9005

### nginx : SSL プロキシ コンテナ
全てのコンテナの SSL プロキシです。
**実際にはこのコンテナを経由して他のサービスにアクセスします**
また、hermes からの stt, tts, openai compatible api を単一の BASE_URL にまとめる役割もあります。

## Hermes Desktop の設定について
このコンテナ群で設定できない、Hermes Desktop アプリで必要な設定について説明します。

### 音声合成の設定
Hermes Desktop の設定画面(ウィンドウ右上の歯車マーク)から、以下のメニューを開いてください。
`音声 > 音声合成`
以下の項目について設定してください。
| 項目名 | 設定値 |
| -- | -- |
| 音声合成プロバイダー | Openai |
| OpenAI TTS モデル | tts-1 |
| OpenAI 音声 | jf_alpha |
