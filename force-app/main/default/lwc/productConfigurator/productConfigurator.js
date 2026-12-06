import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getActiveProducts
    from '@salesforce/apex/ProductConfigurationService.getActiveProducts';

import calculateTotalPrice
    from '@salesforce/apex/ProductConfigurationService.calculateTotalPrice';

import validateCompatibility
    from '@salesforce/apex/ProductConfigurationService.validateCompatibility';

import saveConfiguration
    from '@salesforce/apex/ProductConfigurationService.saveConfiguration';

export default class ProductConfigurator extends LightningElement {

    products = [];
    compatibilityErrors = [];
    totalPrice = 0;
    isLoading = false;
    isSaving = false;
    errorMessage = '';
    successMessage = '';
    configurationName = '';

    connectedCallback() {
        this.loadProducts();
    }

    async loadProducts() {
        this.isLoading = true;
        this.errorMessage = '';

        try {
            const result = await getActiveProducts();

            this.products = result.map(product => ({
                ...product,
                selected: false,
                quantity: 1,
                quantityDisabled: true
            }));

            this.compatibilityErrors = [];
            this.totalPrice = 0;

        } catch (error) {
            this.errorMessage = this.getErrorMessage(error);
        } finally {
            this.isLoading = false;
        }
    }

    handleProductSelection(event) {
        const productId = event.target.dataset.id;
        const selected = event.target.checked;

        this.successMessage = '';

        this.products = this.products.map(product => {
            if (product.Id === productId) {
                return {
                    ...product,
                    selected,
                    quantityDisabled: !selected
                };
            }
            return product;
        });

        this.updateConfiguration();
    }

    handleQuantityChange(event) {
        const productId = event.target.dataset.id;
        const quantity = Number(event.target.value);

        this.successMessage = '';

        this.products = this.products.map(product => {
            if (product.Id === productId) {
                return { ...product, quantity };
            }
            return product;
        });

        this.updateConfiguration();
    }

    handleConfigurationNameChange(event) {
        this.configurationName = event.target.value;
        this.successMessage = '';
    }

    get selectedProducts() {
        return this.products.filter(product => product.selected);
    }

    get selectedCount() {
        return this.selectedProducts.length;
    }

    get hasSelectedProducts() {
        return this.selectedCount > 0;
    }

    get hasCompatibilityErrors() {
        return this.compatibilityErrors.length > 0;
    }

    async updateConfiguration() {
        const selected = this.selectedProducts;

        if (selected.length === 0) {
            this.totalPrice = 0;
            this.compatibilityErrors = [];
            this.errorMessage = '';
            return;
        }

        const productIds = selected.map(product => product.Id);
        const quantities = selected.map(product => product.quantity);

        try {
            const errors = await validateCompatibility({
                productIds
            });

            this.compatibilityErrors = errors;

            if (quantities.some(quantity =>
                !Number.isInteger(quantity) || quantity <= 0
            )) {
                this.errorMessage =
                    'Please enter a valid quantity for every selected product.';
                this.totalPrice = 0;
                return;
            }

            this.errorMessage = '';

            this.totalPrice = await calculateTotalPrice({
                productIds,
                quantities
            });

        } catch (error) {
            this.errorMessage = this.getErrorMessage(error);
            this.totalPrice = 0;
        }
    }

    async handleSaveConfiguration() {
        if (!this.configurationName.trim()) {
            this.errorMessage = 'Please enter a configuration name.';
            return;
        }

        const selected = this.selectedProducts;

        if (selected.length === 0) {
            this.errorMessage = 'Please select at least one product.';
            return;
        }

        if (this.hasCompatibilityErrors) {
            this.errorMessage =
                'Please resolve compatibility warnings before saving.';
            return;
        }

        const productIds = selected.map(product => product.Id);
        const quantities = selected.map(product => product.quantity);

        if (quantities.some(quantity =>
            !Number.isInteger(quantity) || quantity <= 0
        )) {
            this.errorMessage = 'Please enter valid quantities.';
            return;
        }

        this.isSaving = true;
        this.errorMessage = '';
        this.successMessage = '';

        try {
            const result = await saveConfiguration({
                configurationName: this.configurationName.trim(),
                productIds,
                quantities
            });

            this.successMessage =
                'Configuration saved successfully! Record ID: ' + result;

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Configuration saved successfully.',
                    variant: 'success'
                })
            );

        } catch (error) {
            this.errorMessage = this.getErrorMessage(error);

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Save Failed',
                    message: this.errorMessage,
                    variant: 'error'
                })
            );
        } finally {
            this.isSaving = false;
        }
    }

    getErrorMessage(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        }

        return 'Something went wrong. Please try again.';
    }
}