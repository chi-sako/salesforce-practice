/**
 * @description Account検索ページ用コントローラ
 * @author System
 * @date 2026-01-21
 */
public with sharing class AccountSearchController {

    /** 検索条件：取引先名 */
    public String searchName { get; set; }
    /** 検索条件：電話番号 */
    public String searchPhone { get; set; }
    /** 検索結果リスト */
    public List<Account> searchResults { get; set; }
    /** 検索実行済みフラグ */
    public Boolean hasSearched { get; set; }

    /**
     * @description コンストラクタ
     */
    public AccountSearchController() {
        this.searchName = '';
        this.searchPhone = '';
        this.searchResults = new List<Account>();
        this.hasSearched = false;
    }

    /**
     * @description 検索を実行する
     * @return PageReference 同一ページに留まる場合はnull
     */
    public PageReference search() {
        // 入力バリデーション
        if (String.isBlank(searchName) && String.isBlank(searchPhone)) {
            ApexPages.addMessage(new ApexPages.Message(
                ApexPages.Severity.ERROR,
                '取引先名または電話番号のいずれかを入力してください。'
            ));
            this.searchResults = new List<Account>();
            this.hasSearched = false;
            return null;
        }

        // 検索実行
        this.hasSearched = true;
        this.searchResults = executeSearch();

        return null;
    }

    /**
     * @description 検索クエリを実行する
     * @return List<Account> 検索結果
     */
    private List<Account> executeSearch() {
        String query = 'SELECT Id, Name, Phone, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry FROM Account';
        List<String> conditions = new List<String>();

        if (String.isNotBlank(searchName)) {
            String safeName = String.escapeSingleQuotes(searchName);
            conditions.add('Name LIKE \'%' + safeName + '%\'');
        }

        if (String.isNotBlank(searchPhone)) {
            String safePhone = String.escapeSingleQuotes(searchPhone);
            conditions.add('Phone LIKE \'%' + safePhone + '%\'');
        }

        if (!conditions.isEmpty()) {
            query += ' WHERE ' + String.join(conditions, ' AND ');
        }

        query += ' ORDER BY Name ASC LIMIT 100';

        return Database.query(query);
    }

    /**
     * @description 検索条件をクリアする
     * @return PageReference 同一ページに留まる場合はnull
     */
    public PageReference clear() {
        this.searchName = '';
        this.searchPhone = '';
        this.searchResults = new List<Account>();
        this.hasSearched = false;
        return null;
    }

    /**
     * @description BillingAddressを整形して取得する
     * @param acc Account レコード
     * @return String 整形された住所
     */
    public String getFormattedBillingAddress(Account acc) {
        List<String> addressParts = new List<String>();

        if (String.isNotBlank(acc.BillingCountry)) {
            addressParts.add(acc.BillingCountry);
        }
        if (String.isNotBlank(acc.BillingPostalCode)) {
            addressParts.add(acc.BillingPostalCode);
        }
        if (String.isNotBlank(acc.BillingState)) {
            addressParts.add(acc.BillingState);
        }
        if (String.isNotBlank(acc.BillingCity)) {
            addressParts.add(acc.BillingCity);
        }
        if (String.isNotBlank(acc.BillingStreet)) {
            addressParts.add(acc.BillingStreet);
        }

        return String.join(addressParts, ' ');
    }
}