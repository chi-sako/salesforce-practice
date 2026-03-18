import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import searchAccounts from '@salesforce/apex/AccountSearchService.searchAccounts';

const COLUMNS = [
    {
        label: '取引先名',
        fieldName: 'recordUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'name' },
            target: '_blank'
        }
    },
    { label: '電話番号', fieldName: 'phone', type: 'phone' },
    { label: '請求先住所', fieldName: 'billingAddress', type: 'text' }
];

export default class AccountSearch extends LightningElement {
    searchName = '';
    searchPhone = '';
    searchResults = [];
    columns = COLUMNS;
    isLoading = false;
    hasSearched = false;

    get resultCount() {
        return this.searchResults.length;
    }

    get hasResults() {
        return this.searchResults.length > 0;
    }

    get noResults() {
        return this.hasSearched && this.searchResults.length === 0;
    }

    handleNameChange(event) {
        this.searchName = event.detail.value;
    }

    handlePhoneChange(event) {
        this.searchPhone = event.detail.value;
    }

    async handleSearch() {
        this.isLoading = true;
        this.hasSearched = false;

        try {
            const results = await searchAccounts({
                searchName: this.searchName,
                searchPhone: this.searchPhone
            });
            this.searchResults = results;
            this.hasSearched = true;
        } catch (error) {
            this.showErrorToast(this.reduceErrors(error));
            this.searchResults = [];
        } finally {
            this.isLoading = false;
        }
    }

    handleClear() {
        this.searchName = '';
        this.searchPhone = '';
        this.searchResults = [];
        this.hasSearched = false;
    }

    showErrorToast(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'エラー',
                message: message,
                variant: 'error'
            })
        );
    }

    reduceErrors(error) {
        if (error?.body?.message) {
            return error.body.message;
        }
        if (error?.message) {
            return error.message;
        }
        if (typeof error === 'string') {
            return error;
        }
        return '予期しないエラーが発生しました。';
    }
}