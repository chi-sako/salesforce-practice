/**
 * @description AccountSearchControllerのテストクラス
 * @author System
 * @date 2026-02-18
 */
@isTest
private class AccountSearchControllerTest {

    /**
     * @description テストデータを作成する
     */
    @TestSetup
    static void setupTestData() {
        List<Account> accounts = new List<Account>();

        accounts.add(new Account(
            Name = 'テスト株式会社',
            Phone = '03-1234-5678',
            BillingCountry = 'JP',
            BillingPostalCode = '100-0001',
            BillingState = '東京都',
            BillingCity = '千代田区',
            BillingStreet = '丸の内1-1-1'
        ));

        accounts.add(new Account(
            Name = 'サンプル商事',
            Phone = '06-9876-5432'
        ));

        accounts.add(new Account(
            Name = 'ABC Corporation',
            Phone = '03-1111-2222'
        ));

        insert accounts;
    }

    /**
     * @description コンストラクタのテスト
     */
    @isTest
    static void testConstructor() {
        Test.startTest();
        AccountSearchController controller = new AccountSearchController();
        Test.stopTest();

        System.assertEquals('', controller.searchName, '検索名が空で初期化されること');
        System.assertEquals('', controller.searchPhone, '検索電話番号が空で初期化されること');
        System.assertEquals(0, controller.searchResults.size(), '検索結果が空で初期化されること');
        System.assertEquals(false, controller.hasSearched, '検索済みフラグがfalseで初期化されること');
    }

    /**
     * @description 検索条件なしでの検索テスト（バリデーションエラー）
     */
    @isTest
    static void testSearchWithNoConditions() {
        AccountSearchController controller = new AccountSearchController();

        Test.startTest();
        PageReference result = controller.search();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals(false, controller.hasSearched, '検索済みフラグがfalseであること');
        System.assertEquals(0, controller.searchResults.size(), '検索結果が空であること');

        List<ApexPages.Message> messages = ApexPages.getMessages();
        System.assertEquals(1, messages.size(), 'エラーメッセージが1件あること');
        System.assertEquals(ApexPages.Severity.ERROR, messages[0].getSeverity(), 'エラーメッセージであること');
    }

    /**
     * @description 取引先名での検索テスト
     */
    @isTest
    static void testSearchByName() {
        AccountSearchController controller = new AccountSearchController();
        controller.searchName = 'テスト';

        Test.startTest();
        PageReference result = controller.search();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals(true, controller.hasSearched, '検索済みフラグがtrueであること');
        System.assertEquals(1, controller.searchResults.size(), '検索結果が1件であること');
        System.assertEquals('テスト株式会社', controller.searchResults[0].Name, '正しい取引先が取得されること');
    }

    /**
     * @description 電話番号での検索テスト
     */
    @isTest
    static void testSearchByPhone() {
        AccountSearchController controller = new AccountSearchController();
        controller.searchPhone = '03-1234';

        Test.startTest();
        PageReference result = controller.search();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals(true, controller.hasSearched, '検索済みフラグがtrueであること');
        System.assertEquals(1, controller.searchResults.size(), '検索結果が1件であること');
        System.assertEquals('テスト株式会社', controller.searchResults[0].Name, '正しい取引先が取得されること');
    }

    /**
     * @description 取引先名と電話番号の両方での検索テスト
     */
    @isTest
    static void testSearchByNameAndPhone() {
        AccountSearchController controller = new AccountSearchController();
        controller.searchName = 'テスト';
        controller.searchPhone = '03';

        Test.startTest();
        PageReference result = controller.search();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals(true, controller.hasSearched, '検索済みフラグがtrueであること');
        System.assertEquals(1, controller.searchResults.size(), '検索結果が1件であること');
    }

    /**
     * @description 検索結果が0件のテスト
     */
    @isTest
    static void testSearchNoResults() {
        AccountSearchController controller = new AccountSearchController();
        controller.searchName = '存在しない会社名';

        Test.startTest();
        PageReference result = controller.search();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals(true, controller.hasSearched, '検索済みフラグがtrueであること');
        System.assertEquals(0, controller.searchResults.size(), '検索結果が0件であること');
    }

    /**
     * @description clearメソッドのテスト
     */
    @isTest
    static void testClear() {
        AccountSearchController controller = new AccountSearchController();
        controller.searchName = 'テスト';
        controller.searchPhone = '03';
        controller.search();

        Test.startTest();
        PageReference result = controller.clear();
        Test.stopTest();

        System.assertEquals(null, result, 'PageReferenceがnullであること');
        System.assertEquals('', controller.searchName, '検索名がクリアされること');
        System.assertEquals('', controller.searchPhone, '検索電話番号がクリアされること');
        System.assertEquals(0, controller.searchResults.size(), '検索結果がクリアされること');
        System.assertEquals(false, controller.hasSearched, '検索済みフラグがfalseになること');
    }

    /**
     * @description 住所フォーマットのテスト（全項目あり）
     */
    @isTest
    static void testGetFormattedBillingAddressFull() {
        AccountSearchController controller = new AccountSearchController();
        Account acc = new Account(
            Name = 'Test',
            BillingCountry = 'JP',
            BillingPostalCode = '100-0001',
            BillingState = '東京都',
            BillingCity = '千代田区',
            BillingStreet = '丸の内1-1-1'
        );

        Test.startTest();
        String result = controller.getFormattedBillingAddress(acc);
        Test.stopTest();

        System.assertEquals('JP 100-0001 東京都 千代田区 丸の内1-1-1', result, '住所が正しくフォーマットされること');
    }

    /**
     * @description 住所フォーマットのテスト（一部項目のみ）
     */
    @isTest
    static void testGetFormattedBillingAddressPartial() {
        AccountSearchController controller = new AccountSearchController();
        Account acc = new Account(
            Name = 'Test',
            BillingState = '東京都',
            BillingCity = '千代田区'
        );

        Test.startTest();
        String result = controller.getFormattedBillingAddress(acc);
        Test.stopTest();

        System.assertEquals('東京都 千代田区', result, '住所が正しくフォーマットされること');
    }

    /**
     * @description 住所フォーマットのテスト（項目なし）
     */
    @isTest
    static void testGetFormattedBillingAddressEmpty() {
        AccountSearchController controller = new AccountSearchController();
        Account acc = new Account(Name = 'Test');

        Test.startTest();
        String result = controller.getFormattedBillingAddress(acc);
        Test.stopTest();

        System.assertEquals('', result, '空文字が返されること');
    }
}
