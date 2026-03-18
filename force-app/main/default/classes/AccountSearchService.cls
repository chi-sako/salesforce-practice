/**
 * @description Account検索用サービスクラス（LWC向け）
 * @author System
 * @date 2026-01-21
 */
public with sharing class AccountSearchService {

    /**
     * @description 検索条件に基づいてAccountを検索する
     * @param searchName 取引先名（部分一致）
     * @param searchPhone 電話番号（部分一致）
     * @return List<AccountWrapper> 検索結果
     * @throws AuraHandledException バリデーションエラー時
     */
    @AuraEnabled(cacheable=false)
    public static List<AccountWrapper> searchAccounts(String searchName, String searchPhone) {
        // 入力バリデーション
        if (String.isBlank(searchName) && String.isBlank(searchPhone)) {
            throw new AuraHandledException('取引先名または電話番号のいずれかを入力してください。');
        }

        List<Account> accounts = executeSearch(searchName, searchPhone);
        return convertToWrappers(accounts);
    }

    /**
     * @description 検索クエリを実行する
     * @param searchName 取引先名
     * @param searchPhone 電話番号
     * @return List<Account> 検索結果
     */
    private static List<Account> executeSearch(String searchName, String searchPhone) {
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
     * @description AccountリストをWrapperリストに変換する
     * @param accounts Accountリスト
     * @return List<AccountWrapper> Wrapperリスト
     */
    private static List<AccountWrapper> convertToWrappers(List<Account> accounts) {
        List<AccountWrapper> wrappers = new List<AccountWrapper>();
        for (Account acc : accounts) {
            wrappers.add(new AccountWrapper(acc));
        }
        return wrappers;
    }

    /**
     * @description Account情報を格納するラッパークラス
     */
    public class AccountWrapper {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String phone { get; set; }
        @AuraEnabled public String billingAddress { get; set; }
        @AuraEnabled public String recordUrl { get; set; }

        /**
         * @description コンストラクタ
         * @param acc Accountレコード
         */
        public AccountWrapper(Account acc) {
            this.id = acc.Id;
            this.name = acc.Name;
            this.phone = acc.Phone;
            this.billingAddress = formatBillingAddress(acc);
            this.recordUrl = '/' + acc.Id;
        }

        /**
         * @description BillingAddressを整形する
         * @param acc Accountレコード
         * @return String 整形された住所
         */
        private String formatBillingAddress(Account acc) {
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
}