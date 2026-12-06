public with sharing class ProductConfigurationService {

    @AuraEnabled(cacheable=true)
    public static List<Configurable_Product__c> getActiveProducts() {
        return [
            SELECT Id, Name, Product_Category__c,
                   Product_Price__c, Product_Description__c, SKU__c
            FROM Configurable_Product__c
            WHERE Active__c = true
            ORDER BY Name
        ];
    }

    @AuraEnabled
    public static Decimal calculateTotalPrice(
        List<Id> productIds,
        List<Integer> quantities
    ) {
        if (productIds == null || quantities == null ||
            productIds.size() != quantities.size()) {
            throw new AuraHandledException('Invalid product selection.');
        }

        Decimal total = 0;

        List<Configurable_Product__c> products = [
            SELECT Id, Product_Price__c
            FROM Configurable_Product__c
            WHERE Id IN :productIds
        ];

        Map<Id, Decimal> priceMap = new Map<Id, Decimal>();

        for (Configurable_Product__c product : products) {
            priceMap.put(product.Id, product.Product_Price__c);
        }

        for (Integer i = 0; i < productIds.size(); i++) {
            if (!priceMap.containsKey(productIds[i]) ||
                quantities[i] == null || quantities[i] <= 0) {
                throw new AuraHandledException('Invalid product or quantity.');
            }

            total += priceMap.get(productIds[i]) * quantities[i];
        }

        return total;
    }

    @AuraEnabled
    public static List<String> validateCompatibility(List<Id> productIds) {
        List<String> errors = new List<String>();

        if (productIds == null || productIds.isEmpty()) {
            return errors;
        }

        Set<Id> selectedProducts = new Set<Id>(productIds);

        List<Compatibility_Rule__c> rules = [
            SELECT Primary_Product__c, Related_Product__c,
                   Rule_Type__c, Rule_Message__c
            FROM Compatibility_Rule__c
            WHERE Active__c = true
        ];

        for (Compatibility_Rule__c rule : rules) {
            Boolean primarySelected =
                selectedProducts.contains(rule.Primary_Product__c);
            Boolean relatedSelected =
                selectedProducts.contains(rule.Related_Product__c);

            if (rule.Rule_Type__c == 'Requires' &&
                primarySelected && !relatedSelected) {
                errors.add(rule.Rule_Message__c);
            } else if (rule.Rule_Type__c == 'Incompatible' &&
                       primarySelected && relatedSelected) {
                errors.add(rule.Rule_Message__c);
            }
        }

        return errors;
    }

    @AuraEnabled
    public static Id saveConfiguration(
        String configurationName,
        List<Id> productIds,
        List<Integer> quantities
    ) {
        if (String.isBlank(configurationName) ||
            productIds == null || productIds.isEmpty() ||
            quantities == null ||
            productIds.size() != quantities.size()) {
            throw new AuraHandledException('Invalid configuration details.');
        }

        Decimal total = calculateTotalPrice(productIds, quantities);

        List<String> errors = validateCompatibility(productIds);

        if (!errors.isEmpty()) {
            throw new AuraHandledException(String.join(errors, ' '));
        }

        Product_Configuration__c config =
            new Product_Configuration__c();

        config.Configuration_Name__c = configurationName;
        config.Configuration_Date__c = Date.today();
        config.Total_Price__c = total;

        insert config;

        List<Configuration_Line_Item__c> lineItems =
            new List<Configuration_Line_Item__c>();

        for (Integer i = 0; i < productIds.size(); i++) {
            lineItems.add(new Configuration_Line_Item__c(
                Configuration__c = config.Id,
                Configurable_Product__c = productIds[i],
                Quantity__c = quantities[i]
            ));
        }

        insert lineItems;

        return config.Id;
    }
}