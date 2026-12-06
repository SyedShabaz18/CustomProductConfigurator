@IsTest
private class ProductConfigurationServiceTest {

    private static Configurable_Product__c createProduct(
        String productName,
        String category,
        Decimal price
    ) {
        Configurable_Product__c product =
            new Configurable_Product__c();

        Map<String, Schema.SObjectField> fields =
            Schema.SObjectType.Configurable_Product__c.fields.getMap();

        if (fields.get('Name').getDescribe().isCreateable()) {
            product.Name = productName;
        }

        product.Product_Category__c = category;
        product.Product_Price__c = price;
        product.SKU__c = productName.replace(' ', '-');
        product.Active__c = true;

        insert product;
        return product;
    }

    private static void createRule(
        Id primaryId,
        Id relatedId,
        String ruleType
    ) {
        Compatibility_Rule__c rule =
            new Compatibility_Rule__c();

        Map<String, Schema.SObjectField> fields =
            Schema.SObjectType.Compatibility_Rule__c.fields.getMap();

        if (fields.get('Name').getDescribe().isCreateable()) {
            rule.Name = 'Test ' + ruleType + ' Rule';
        }

        rule.Primary_Product__c = primaryId;
        rule.Related_Product__c = relatedId;
        rule.Rule_Type__c = ruleType;
        rule.Rule_Message__c = 'Test compatibility message';
        rule.Active__c = true;

        insert rule;
    }

    @IsTest
    static void testGetActiveProducts() {
        createProduct('Test Hardware', 'Hardware', 75000);
        createProduct('Test Software', 'Software', 5000);

        Configurable_Product__c inactiveProduct =
            new Configurable_Product__c(
                Name = 'Inactive Product',
                Product_Category__c = 'Warranty',
                Product_Price__c = 3000,
                SKU__c = 'TEST-INACTIVE',
                Active__c = false
            );
        insert inactiveProduct;

        Test.startTest();
        List<Configurable_Product__c> products =
            ProductConfigurationService.getActiveProducts();
        Test.stopTest();

        System.assertEquals(2, products.size());
    }

    @IsTest
    static void testCalculateTotalPrice() {
        Configurable_Product__c hardware =
            createProduct('Test Hardware', 'Hardware', 75000);

        Configurable_Product__c software =
            createProduct('Test Software', 'Software', 5000);

        Test.startTest();
        Decimal total =
            ProductConfigurationService.calculateTotalPrice(
                new List<Id>{hardware.Id, software.Id},
                new List<Integer>{2, 1}
            );
        Test.stopTest();

        System.assertEquals(155000, total);
    }

    @IsTest
    static void testRequiresCompatibility() {
        Configurable_Product__c hardware =
            createProduct('Test Hardware', 'Hardware', 75000);

        Configurable_Product__c software =
            createProduct('Test Software', 'Software', 5000);

        createRule(hardware.Id, software.Id, 'Requires');

        Test.startTest();
        List<String> errors =
            ProductConfigurationService.validateCompatibility(
                new List<Id>{hardware.Id}
            );
        Test.stopTest();

        System.assertEquals(1, errors.size());
    }

    @IsTest
    static void testIncompatibleProducts() {
        Configurable_Product__c software =
            createProduct('Test Software', 'Software', 5000);

        Configurable_Product__c warranty =
            createProduct('Test Warranty', 'Warranty', 3000);

        createRule(software.Id, warranty.Id, 'Incompatible');

        Test.startTest();
        List<String> errors =
            ProductConfigurationService.validateCompatibility(
                new List<Id>{software.Id, warranty.Id}
            );
        Test.stopTest();

        System.assertEquals(1, errors.size());
    }

    @IsTest
    static void testSaveConfiguration() {
        Configurable_Product__c hardware =
            createProduct('Test Hardware', 'Hardware', 75000);

        Configurable_Product__c software =
            createProduct('Test Software', 'Software', 5000);

        Test.startTest();
        Id configId =
            ProductConfigurationService.saveConfiguration(
                'Test Business Configuration',
                new List<Id>{hardware.Id, software.Id},
                new List<Integer>{1, 1}
            );
        Test.stopTest();

        Product_Configuration__c savedConfig = [
            SELECT Id, Configuration_Name__c, Total_Price__c
            FROM Product_Configuration__c
            WHERE Id = :configId
        ];

        System.assertEquals(
            'Test Business Configuration',
            savedConfig.Configuration_Name__c
        );
        System.assertEquals(80000, savedConfig.Total_Price__c);

        List<Configuration_Line_Item__c> items = [
            SELECT Id, Configuration__c, Configurable_Product__c,
                   Quantity__c
            FROM Configuration_Line_Item__c
            WHERE Configuration__c = :configId
        ];

        System.assertEquals(2, items.size());
    }
}
