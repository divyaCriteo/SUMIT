@isTest
public with sharing class Crt_Helper_CommonUtilsTest {
    @isTest
    static void testIsEmptyMap() {
        // Test when map is null
        Map<Object, Object> nullMap = null;
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptyMap(nullMap));

        // Test when map is empty
        Map<Object, Object> emptyMap = new Map<Object, Object>();
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptyMap(emptyMap));

        // Test when map is not empty
        Map<Object, Object> nonEmptyMap = new Map<Object, Object>{'key' => 'value'};
        System.assertEquals(false, Crt_Helper_CommonUtils.isEmptyMap(nonEmptyMap));
    }
    
    @isTest
    static void testIsEmptyList() {
        // Test when list is null
        List<Object> nullList = null;
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptyList(nullList));

        // Test when list is empty
        List<Object> emptyList = new List<Object>();
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptyList(emptyList));

        // Test when list is not empty
        List<Object> nonEmptyList = new List<Object>{'item'};
        System.assertEquals(false, Crt_Helper_CommonUtils.isEmptyList(nonEmptyList));
    }
    
    @isTest
    static void testIsEmptySet() {
        // Test when set is null
        Set<Object> nullSet = null;
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptySet(nullSet));

        // Test when set is empty
        Set<Object> emptySet = new Set<Object>();
        System.assertEquals(true, Crt_Helper_CommonUtils.isEmptySet(emptySet));

        // Test when set is not empty
        Set<Object> nonEmptySet = new Set<Object>{'element'};
        System.assertEquals(false, Crt_Helper_CommonUtils.isEmptySet(nonEmptySet));
    }

    @isTest static void testIsProdTrue() {
        Boolean isProd = Crt_Helper_CommonUtils.isPROD();
        Organization org = [SELECT IsSandbox FROM Organization LIMIT 1];
        Assert.areEqual(! org.IsSandbox, isProd, 'Error to determine if it is sandbox or not');
    }
}