Always respond in 日本語.

このリポジトリは Salesforce (Apex, LWC, メタデータ) を扱います。提案は日本語、最小差分、他機能へ影響最小を原則とします。

## 出力ルール

- コードは4つのバッククォートで囲み、言語IDを付与（例: `javascript, `markdown）
- 既存ファイルの変更はコードブロック先頭に `// filepath: <絶対パス>` の行コメントを入れる
- 既存コードは `// ...existing code...` で省略
- 位置未確定の新規コードは filepath コメントを付けない

## LWC ガイドライン

### イベント/値取得

- dataset は `event.currentTarget.dataset` を使用（`event.target` は避ける）
- Lookup は `event.detail.value` を優先、無ければ `event.currentTarget.value`
- detail には互換のため `field` と `fieldName`、`id` と `recordId` を両方含める

### 再レンダリング

- 新規フォーム（recordId なし）で強制再マウントを誘発しない（`key={...}` や setter 内リフレッシュに依存しない）

### 日付

- 入出力はユーティリティで JST 文字列⇄Datetime を正規化（例: `toJstLocalInputString`, `fromJstLocalInputString`）

### ESLint

- 未使用変数・重複メンバー禁止（`no-unused-vars`, `no-dupe-class-members`）
- `@lwc/lwc/no-async-operation` に従い `setTimeout` は避ける。必要時のみ行単位で無効化
- 文字列の不要エスケープをしない（`no-useless-escape`）

## デザインガイドライン (Salesforce Lightning Design System)

コンポーネントのUI/UXを設計・実装する際は、Salesforce Lightning Design System (SLDS) の原則に従います。これにより、Salesforceプラットフォーム全体で一貫性のあるユーザー体験を提供します。

### 基本原則

SLDSは4つの基本原則に基づいています。

- **Clarity (明瞭性)**: 曖昧さをなくし、ユーザーが理解しやすく、行動しやすいUIを目指します。
- **Efficiency (効率性)**: ユーザーが最小限の労力でタスクを達成できるよう、ワークフローを合理化します。
- **Consistency (一貫性)**: 既存のSalesforceのパターンやコンポーネントを再利用し、直感的な操作性を提供します。
- **Beauty (美しさ)**: 機能性だけでなく、洗練されたデザインでユーザーのエンゲージメントを高めます。

### レイアウトとスペーシング

- **グリッドシステム**: `lightning-layout` と `lightning-layout-item` を使用して、レスポンシブなグリッドレイアウトを構築します。`small-device-size`, `medium-device-size`, `large-device-size` 属性を活用して、異なる画面サイズに対応します。
- **スペーシング**: `slds-m-*` (margin) や `slds-p-*` (padding) といったSLDSのスペーシングユーティリティクラスを使用し、要素間の余白を統一します。ハードコーディングされた `style="margin: 10px"` のような指定は避けます。
- **コンテナ**: `lightning-card` や `slds-box` を使用して、関連する情報をグループ化し、視覚的なまとまりを作ります。

### コンポーネントの利用

- **標準コンポーネント優先**: `lightning-input`, `lightning-button`, `lightning-datatable` などの標準ベースコンポーネントを最大限に活用します。これにより、一貫性とアクセシビリティが確保されます。
- **独自コンポーネント**: 標準で提供されていないUIを実装する場合は、SLDSの設計図 (Blueprints) を参考にし、SLDSのクラス構造に準拠したHTMLを記述します。

### タイポグラフィと色彩

- **テキスト**: `slds-text-heading_*`, `slds-text-title_*` などのタイポグラフィユーティリティクラスを使用して、テキストの役割を明確にします。
- **色**: `slds-text-color_error`, `slds-theme_warning` など、意味を持つ色のユーティリティクラスを使用します。独自の色定義は避け、SLDSのカラートークンに従います。

### アクセシビリティ (A11y)

- **ラベル**: すべての入力項目には `label` を付けます。アイコンのみのボタンなど、視覚的なラベルがない場合は `variant="label-hidden"` と `label` を指定します。
- **代替テキスト**: `lightning-icon` や画像には、その内容を説明する `alternative-text` を必ず設定します。
- **キーボード操作**: すべての機能がキーボードのみで操作可能であることを確認します。

## Apex ガイドライン

### アーキテクチャパターン

#### トリガーハンドラーパターン

- すべてのトリガーは `TriggerHandler` インターフェースを実装
- トリガークラス自体はハンドラーの呼び出しのみ（ビジネスロジックを含めない）
- トリガーハンドラーは `without sharing` を使用（システムコンテキストで動作）

#### 遅延実行パターン（キューイング）

- トリガー内で複雑な処理（マージ、API呼び出し等）は即座に実行せず、キューに追加
- トリガー処理の最後にキューの内容を一括実行（例: `executeQueuedMergeOperations()`）
- 内部クラスで操作を定義（例: `MergeOperation`, `AccountUpdateOperation`）

```apex
// 良い例
public static void enqueueMergeOperation(Account master, List<Account> duplicates, String context) {
    pendingMergeOperations.add(new MergeOperation(master, duplicates, context));
}
```

#### サービス層の分離

- ビジネスロジックは専用サービスクラスに集約（例: `AccountMergeService`, `CounselingServiceManager`）
- サービスクラスは `without sharing` を基本とする
- トランザクション管理が必要な場合は `Savepoint` を使用

```apex
Savepoint sp = Database.setSavepoint();
try {
    // 処理
    return new ResponseWrapper(true, '', recordId);
} catch (Exception e) {
    Database.rollback(sp);
    ErrorLogUtility.logDetailedError('methodName', e);
    return new ResponseWrapper(false, cleanMessage, '');
}
```

### バルク化

- ループ内 SOQL/DML 禁止。SOQL は一括し Map で引き当て
- Map<Id, SObject> を活用してデータを効率的に処理
- Set<Id> でユニークなIDを管理

```apex
// 良い例
Set<Id> accountIds = new Set<Id>();
for (Record__c rec : records) {
    accountIds.add(rec.Account__c);
}
Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, Name FROM Account WHERE Id IN :accountIds]);
```

### 例外処理

- メッセージ加工やフォールバックがある場合のみ try/catch。無意味な再 throw はしない
- すべての例外は `ErrorLogUtility.logError()` または `ErrorLogUtility.logDetailedError()` でログ記録
- ユーザー向けメッセージは `ErrorLogUtility.cleanErrorMessage()` でクリーンアップ

### 状態管理

- 再帰防止・状態管理に `TriggerState` クラスを使用
- マージ処理中は `TriggerState.isMergeProcessing` で判定し、不要なトリガー実行をスキップ
- 処理回数制限: `TriggerState.canProcess(accountId)` で再帰回数を制御

### ISO8601 取扱い

- **受信:** `2025-10-27T02:04:22.662Z` / `+09:00` を Apex 形式に正規化してから `Datetime.valueOf`
- **送信:** 順序固定が必要な JSON は `JSONGenerator` を使用
- **JST⇔UTC変換**: タイムゾーンを考慮した日時変換を実施

### 削除イベントの最小ペイロード

```
{ "counseling": { "deleted_at": "<ISO8601>" } }
```

- `deleted_at` は `System.now()` 既定

### ビジネスルール集約（ServiceManager）

- `EntryHistory__c.reservation_chk__c` の ON/OFF（作成/更新/削除）
- 更新通知フィルタ（監視フィールド変更＋`Account.unique_user_id__c` 有り）
- `Account.unique_user_id__c` 変更時は当該 Account の面談を「更新」として一括通知

### 通知/N+1 回避

- 複数件の User/Account 参照は一括 SOQL
- 通知データ生成は `createCounselingDataList` で User を一括取得して渡す

### 命名規則

#### クラス・メソッド

- **クラス名**: パスカルケース（例: `AccountMergeService`, `ErrorLogUtility`）
- **メソッド名**: キャメルケース、英語の動詞+名詞（例: `enqueueMergeOperation`, `createCounseling`）
- **変数名**: キャメルケース（例: `duplicatesMap`, `masterAccount`）
- **定数**: UPPER_SNAKE_CASE（例: `MAX_PROCESSING_COUNT`, `PHASE_ENTRY`）
- **内部クラス**: パスカルケース（例: `MergeOperation`, `ResponseWrapper`）

#### private メソッド

- 複雑なロジックは小さな `private static` メソッドに分割
- メソッド名で処理内容を明確に表現（例: `mergeFieldValues`, `copyRequiredFields`）

### コメント・ドキュメント

#### クラスヘッダー

```apex
/**
 * @description クラスの説明
 * @author 作成者名
 * @date YYYY-MM-DD
 */
```

#### メソッドドキュメント

```apex
/**
 * @description メソッドの説明
 * @param paramName パラメータの説明
 * @return 戻り値の説明
 * @throws ExceptionType 例外の説明
 */
```

#### インラインコメント

- ビジネスロジックは日本語で説明
- 処理フローは `System.debug()` で記録（デバッグ時のトレース用）
- セクション区切りは `//═══...` や `// ---...` を使用

### テスト

#### テストクラス

- `@isTest` アノテーション必須
- テストデータは `TestDataFactory` を使用して作成
- テストメソッド名は `test〇〇` で統一
- TriggerHandlerクラスのテストは、AccountTriggerHandlerTest、AgentApplyCounselingTriggerHandlerを参考にテストクラスを実装する

#### テストデータ作成

```apex
// 良い例
Account testAccount = TestDataFactory.createAccount(true);
List<Account> testAccounts = TestDataFactory.createAccounts(5, true);
```

#### 前提データ

- マスタデータ（選択リスト等）は専用メソッドで作成（例: `createCounselingPrerequisites()`）
- 既存データチェックで重複作成を防止

### Database API の活用

- **部分的な成功許可**: `Database.insert(records, false)` で一部失敗を許容
- **DMLOptions**: 重複ルール回避等で `Database.DMLOptions` を活用
- **結果チェック**: `Database.SaveResult` で個別の成功/失敗を確認

```apex
Database.DMLOptions dmlOptions = new Database.DMLOptions();
dmlOptions.DuplicateRuleHeader.allowSave = true;
Database.SaveResult[] results = Database.update(accounts, dmlOptions);
```

### その他のベストプラクティス

- **マジックナンバー/文字列禁止**: 定数として定義
- **Map/Set の積極活用**: ループ内の検索を避ける
- **Schema.DescribeFieldResult 活用**: 動的フィールド処理で型や属性を判定
- **システムフィールド除外**: `CreatedDate`, `LastModifiedDate` 等は更新対象から除外

## メタデータ

- グローバル値セットは `label` を日本語、`fullName`(API値) は英小文字スネークケースを推奨
- 重複ラベル禁止（デプロイ時の Duplicate label エラー回避）

### カスタムフィールド命名規則

#### 基本原則

- **スネークケース（小文字+アンダースコア）を統一採用**
    - 可読性が高く、SQLクエリと親和性が良い
    - 例: `reservation_received_date__c`, `counselor_admin_id__c`
- **英語の動詞+名詞構造を優先**
    - 良い例: `reservation_received_date__c` （予約を受け取った日付）
    - 避ける例: `FixDate1st__c` （動詞と名詞の順序が不明確）
- **日本語ローマ字は避ける**
    - 避ける例: `toroku_memo__c`
    - 推奨例: `registration_memo__c`

#### フィールド種別ごとのサフィックス

| 種別                          | サフィックス                 | 例                                            |
| ----------------------------- | ---------------------------- | --------------------------------------------- |
| 参照項目（ルックアップ/主従） | `_id__c`                     | `counselor_admin_id__c`, `account_id__c`      |
| 日時項目                      | `_at__c`                     | `counseled_at__c`, `created_at__c`            |
| 日付項目                      | `_date__c`                   | `reservation_received_date__c`, `fix_date__c` |
| チェックボックス              | `is_*__c` または `has_*__c`  | `is_merged__c`, `has_reservation__c`          |
| URL項目                       | `_url__c`                    | `online_url__c`, `entry_url__c`               |
| テキスト項目                  | `_text__c` または `_memo__c` | `channel_additional_info__c`, `phase_memo__c` |

#### 連番フィールドの命名

- **数値サフィックス方式（推奨）**: `fix_date_1__c`, `fix_date_2__c`
- **序数方式（既存互換）**: `fix_date_1st__c`, `fix_date_2nd__c`
    - 既存システムとの互換性がある場合のみ使用

#### 具体例

```apex
// 良い命名例
reservation_received_date__c   // 予約受付日時
counselor_admin_id__c          // 面談担当者ID
is_rescheduled__c              // リスケ済みフラグ
online_meeting_url__c          // オンライン面談URL
channel_additional_info__c     // チャネル追加情報

// 改善が必要な命名例
FixDate1st__c → fix_date_1__c または first_counseling_date__c
NotFIXcount__c → is_not_fix_count__c または skip_count_flag__c
PFTorokuMemo__c → platform_registration_memo__c
Entrywebsitelist__c → entry_website_list__c
reservation_chk__c → has_reservation__c
```

## CLI 注意（sfdx/sf）

### デプロイ

- **sf:** `sf project deploy start -d force-app -o <alias> --wait 10`
- sf で誤って `force source deploy` を打った際の「delete にするか?」提案には同意しない
- デプロイ対象を明確にして一括デプロイは行わない

## セキュリティ/ログ

- 個人情報やトークンをログ/エラーメッセージに出さない
- 画面は簡潔なトースト、詳細はログユーティリティへ

## Git

- コミットは最小単位＋理由を明記（Conventional Commits 推奨: `feat`/`fix`/`chore`/`refactor`/`docs`/`test`）
- PR は Lint/Prettier 合格、SOQL/DML バルク化、層分離遵守、既存機能影響の確認を必須
