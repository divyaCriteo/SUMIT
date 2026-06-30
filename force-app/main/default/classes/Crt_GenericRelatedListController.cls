/**
 * @author s.yenoussa@criteo.com
 *
 * This is the GENERIC LWC controller for related lists.
 * This controller MUST remain GENERIC and reusable.
 * NO object-specific logic should be introduced here.
 * 
 * The documentation is here in the wiki : https://criteo.atlassian.net/wiki/x/zQF_-Q
 * 
 */
public with sharing class Crt_GenericRelatedListController {
    
    // Constants for transforming columns and SOQL placeholders
    public static final String RECORD_URL_COLUMN_SUFFIX = '_URL';

    public static final String ORDER_BY_COLUMN_PLACEHOLDER = 'ORDER_BY_COLUMN';
    public static final String ORDER_BY_DIRECTION_PLACEHOLDER = 'ORDER_BY_DIRECTION';

    private static final String SELECT_CLAUSE_BEGIN = 'SELECT';
    private static final String SELECT_CLAUSE_END = 'FROM';

    public static final String SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES = '#';

    /**
     * Queries related list records for a given record Id using a generic SOQL query.
     *
     * @param recordId the Id of the parent record for which the related list is fetched
     * @param SOQLquery the generic SOQL query string (can include placeholders ORDER_BY_COLUMN & ORDER_BY_DIRECTION)
     * @param makeNameColumnClickable whether the Name column should be rendered as a clickable URL
     * @param sortColumn the column used for sorting (if the query is sortable)
     * @param sortDirection 'ASC' or 'DESC'
     * @return GenericRelatedListResult containing list of row maps and datagrid column definitions
     */
    @AuraEnabled(cacheable=true)
    public static GenericRelatedListResult query(Id recordId , String SOQLquery , Boolean makeNameColumnClickable, String sortColumn , String sortDirection, Boolean matchUsing15DigitId){
        
        // Determine if the query should support sorting
        Boolean isASortableGrid = String.isNotBlank(SOQLquery) && SOQLquery.contains(ORDER_BY_COLUMN_PLACEHOLDER);

        
        String recordIdAsAString = String.valueOf(recordId);
        // Shorten the ID if the checkbox is ticked
        if(String.isNotBlank(recordIdAsAString) && matchUsing15DigitId){
            recordIdAsAString = recordId.to15();
        }
        // Bind variables for secure dynamic SOQL
        Map<String, Object> bindVariablesMap = new Map<String, Object>{'recordId' => recordIdAsAString};

        String sortFieldName = null;

        if(isASortableGrid){
            // Transform column name back to field API name
            sortFieldName = reverseComputeColumnNameToFieldName(sortColumn);

            if(String.isBlank(sortFieldName)){
                sortFieldName = 'Name';
                sortDirection = 'ASC';
            }
            sortFieldName = String.escapeSingleQuotes(sortFieldName);
            sortDirection = String.escapeSingleQuotes(sortDirection);
            // Replace placeholders with actual sort column and direction
            SOQLquery = SOQLquery.replaceAll(ORDER_BY_COLUMN_PLACEHOLDER,sortFieldName);
            SOQLquery = SOQLquery.replaceAll(ORDER_BY_DIRECTION_PLACEHOLDER,sortDirection);
        }

        // Execute query safely
        List<SObject> listOfRows;
        try{
            listOfRows = Database.queryWithBinds(SOQLquery, bindVariablesMap, AccessLevel.USER_MODE);
        }catch(Exception e){
            // Provide detailed error context for debugging
            String error = 'Error occured while querying ';
            error += ' SOQL query is [' + SOQLquery + ']';
            error += ' record Id is [' + recordIdAsAString + ']';
            error += ' sort column is [' + sortColumn + ']';
            error += ' sort direction is [' + sortDirection + ']';
            error += ' ORDER_BY_COLUMN_PLACEHOLDER is replaced by[' + sortFieldName + ']';
            error += ' ORDER_BY_DIRECTION_PLACEHOLDER is replaced by[' + sortDirection + ']';
            error += ' Technical Exception is' + e.getMessage();
            
            throw new AuraHandledException(error);
        }
        
        if(Crt_Helper_CommonUtils.isEmptyList(listOfRows)){
            return new GenericRelatedListResult();
        }
        
        // Transform queried SObjects into maps for datagrid consumption
        List<Map<String , Object>> listOfRowsAsAMap = new List<Map<String , Object>>();
        for(SOBject loopSObjectToTransform : listOfRows){
            Map<String , Object> sObjectAsAMap = transformSOBjectToAMap(null , loopSObjectToTransform);
            listOfRowsAsAMap.add(sObjectAsAMap);
        }

        // Prepare result object
        GenericRelatedListResult queryResult = new GenericRelatedListResult();
        queryResult.listOfRows = listOfRowsAsAMap;

        // Build column definitions for the datagrid
        queryResult.columns = computeListOfColumnsFromQueryResults(SOQLquery, listOfRows, makeNameColumnClickable, isASortableGrid);

        return queryResult;
    }


    /**
     * Computes column definitions from query results.
     *
     * @param SOQLquery the original query string
     * @param listOfRows the list of queried SObjects
     * @param makeNameColumnClickable flag for clickable Name column
     * @param isASortableGrid flag for sortable datagrid
     * @return list of Column objects for the datagrid
     */
    private static List<Column> computeListOfColumnsFromQueryResults(String SOQLquery , List<SObject> listOfRows, Boolean makeNameColumnClickable, Boolean isASortableGrid){
        Map<String , Column> fieldAndType = new Map<String , Column>();
        for(SObject loopSOBject : listOfRows){
            enrichMapOfColumnsForLookupObject(null , fieldAndType, loopSOBject, makeNameColumnClickable, isASortableGrid);
        }
        List<Column> sortedColumnsBasedOnOrderInSelectClause = sortColumnsBasedOnOrderInSelectClause(SOQLquery , fieldAndType);
        return sortedColumnsBasedOnOrderInSelectClause;
    }

    /**
     * Orders columns according to their order in the SELECT clause of the SOQL query.
     *
     * @param SOQLquery the SOQL query
     * @param fieldAndType map of column names to Column objects
     * @return sorted list of Column objects
     */
    private static List<Column> sortColumnsBasedOnOrderInSelectClause(String SOQLquery , Map<String , Column> fieldAndType){
        String soqlQueryInUpperCase = SOQLquery.toUpperCase();
        Integer beginOfCommaSeparatedCFields = soqlQueryInUpperCase.indexof(SELECT_CLAUSE_BEGIN) + SELECT_CLAUSE_BEGIN.length();
        Integer endOfCommaSeparatedCFields = soqlQueryInUpperCase.indexof(SELECT_CLAUSE_END);

        String selectClauseWithoutSpace = soqlQueryInUpperCase.subString(beginOfCommaSeparatedCFields , endOfCommaSeparatedCFields);
        selectClauseWithoutSpace = selectClauseWithoutSpace.replaceAll('\\s+', '');

        String commaSeperatedColumns = transformFieldNamesToColumns(selectClauseWithoutSpace);

        List<String> listOfFieldsTransformedInColumnsInSelectClause = commaSeperatedColumns.split(',');

        ColumnsComparator columnsComparator = new ColumnsComparator(listOfFieldsTransformedInColumnsInSelectClause);
        
        List<Column> listOfColumnsToReturn = fieldAndType.values();
        listOfColumnsToReturn.sort(columnsComparator);
        return listOfColumnsToReturn;
    }

    @testVisible
    private static String transformFieldNamesToColumns(String fieldNames){
        String fieldNamesAsColumns = fieldNames.replace('.NAME' , SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES + RECORD_URL_COLUMN_SUFFIX);
        fieldNamesAsColumns = fieldNamesAsColumns.replaceAll('\\bNAME\\b' ,RECORD_URL_COLUMN_SUFFIX);
        fieldNamesAsColumns = fieldNamesAsColumns.replace('.',SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES);
        return fieldNamesAsColumns;
    }

    /**
     * Builds column metadata recursively for SObjects and lookup fields.
     */
    private static void enrichMapOfColumnsForLookupObject(String prefix ,Map<String , Column> fieldAndType, SOBject objectToGenerateColumnsFrom, Boolean makeNameColumnClickable, Boolean isASortableGrid){
        Schema.SObjectType sobjectType = objectToGenerateColumnsFrom.getSObjectType();
        for (String fieldName : objectToGenerateColumnsFrom.getPopulatedFieldsAsMap().keySet()) {
            Object loopValue = objectToGenerateColumnsFrom.getPopulatedFieldsAsMap().get(fieldName);
            String columnName = computeColumnName(prefix , fieldName);
            
            // Recursively handle nested SObjects (lookups)
            if(loopValue instanceof SObject){
                SOBJect fieldValueAsAnSObject = (SObject)loopValue;
                enrichMapOfColumnsForLookupObject(columnName , fieldAndType , fieldValueAsAnSObject, makeNameColumnClickable, isASortableGrid);
                continue;
            }
            
            Schema.SObjectField field = sobjectType.getDescribe().fields.getMap().get(fieldName);
            String columnType = field.getDescribe().getType().name().toLowerCase();
            if(skipColumn(fieldAndType,columnName,columnType)){
                continue;
            }
            Column columnToAdd = computeColumn(field , columnName, makeNameColumnClickable, isASortableGrid);
            fieldAndType.put(columnName , columnToAdd);
        }
    }

    /**
     * Computes metadata for a single column
     */
    private static Column computeColumn(Schema.SObjectField field , String columnName, Boolean makeNameColumnClickable, Boolean isASortableGrid){
        Column columnToReturn = new Column();
        columnToReturn.label = field.getDescribe().getLabel();
        columnToReturn.sortable = isASortableGrid;

        Boolean fieldIsNameFieldAndMustBeClickable = field.getDescribe().getName() == 'Name' && makeNameColumnClickable;

        if(fieldIsNameFieldAndMustBeClickable){
            String newColumnName = transformNameColumnNameToURLColumn(columnName);
            columnToReturn.fieldName = newColumnName;
            columnToReturn.type = 'url';
            columnToReturn.typeAttributes = generateTypeAttributes(columnName , 'Name');
        }
        else{
            String fieldType = field.getDescribe().getType().name().toLowerCase();
            String columnType = getColumnTypeFromFieldType(fieldType);
            columnToReturn.fieldName = columnName;
            columnToReturn.type = columnType;
            columnToReturn.typeAttributes = generateTypeAttributes(columnName , columnType);
        }
        return columnToReturn;
    }

    /**
     * Returns metadata for column type attributes (used by LWC datagrid)
     */
    private static Map<String , Object> generateTypeAttributes(String columnName , String ColumnType){
        switch on ColumnType {
            when 'date' {
                return new Map<String , Object>{
                    'month' => 'numeric',
                    'day'=> 'numeric',
                    'year'=>'numeric',
                    'hour'=> 'numeric',
                    'minute'=> '2-digit',
                    'hour12' => false
                };
            }
            when 'Name' {
                return new Map<String , Object>{
                    'label' => new Map<String,String>{'fieldName' => columnName},
                    'target' => '_blank'
                };
            }
            when else {
                return null;
            }
        }
    }

    /**
     * Converts Name column to corresponding URL column for datagrid
     */
    private static String transformNameColumnNameToURLColumn(String nameColumnName){
        Integer replaceNameIndex = nameColumnName.lastIndexOf('Name');
        String newColumnName = replaceNameIndex == 0 ? RECORD_URL_COLUMN_SUFFIX : nameColumnName.substring(0, replaceNameIndex) + RECORD_URL_COLUMN_SUFFIX;
        return newColumnName;
    }

    /**
     * Determines if a column should be skipped (e.g., Id, reference, or duplicate)
     */
    private static Boolean skipColumn(Map<String , Column> alreadyAddedColumns , String columnName , String columnType){
        Boolean columnShouldBeSkiped = columnType == 'id' || columnType == 'reference' || alreadyAddedColumns.containsKey(columnName);
        return columnShouldBeSkiped;
    }

    /**
     * Computes column name, optionally with prefix for nested objects
     */
    private static String computeColumnName(String prefix , String fieldName){
        return String.isNotBlank(prefix) ? prefix + SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES + fieldName : fieldName;
    }

    /**
     * Converts SObject into a Map for datagrid consumption, including URL columns
     */
    private static Map<String , Object>  transformSOBjectToAMap(String prefix, SOBject sObjectToTransform){
        Map<String , Object> mapToReturn = new Map<String , Object>();
        for (String fieldName : sObjectToTransform.getPopulatedFieldsAsMap().keySet()) {
            Object loopValue = sObjectToTransform.getPopulatedFieldsAsMap().get(fieldName);
            if(loopValue instanceof SObject){
                Map<String , Object> subObjectValues = transformSOBjectToAMap(fieldName , (SObject)loopValue);
                mapToReturn.putAll(subObjectValues);
                continue;
            }
            String columnName = computeColumnName(prefix , fieldName);
            if(fieldName == 'Name'){
                String computedRecordURLColumn = transformNameColumnNameToURLColumn(columnName);
                mapToReturn.put(computedRecordURLColumn , '/' + sObjectToTransform.Id);
            }
            mapToReturn.put(columnName , loopValue);
        }
        return mapToReturn;
    }

    /**
     * Converts column names back to SObject field API names
     */
    @testVisible
    private static String reverseComputeColumnNameToFieldName(String columnName){
        String fieldName = columnName.replace(RECORD_URL_COLUMN_SUFFIX , 'Name');
        fieldName = fieldName.replace(SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES , '.');
        return fieldName;
    }

    /**
     * Maps Salesforce field types to LWC datagrid column types
     */
    @TestVisible
    public static String getColumnTypeFromFieldType(String fieldType) {
        if (String.isBlank(fieldType)) return 'text';

        switch on fieldType.toLowerCase() {
            when 'string', 'textarea', 'id' { return 'text'; }
            when 'boolean' { return 'boolean'; }
            when 'currency' { return 'currency'; }
            when 'double', 'integer', 'long' { return 'number'; }
            when 'percent' { return 'percent'; }
            when 'date' { return 'date-local'; }
            when 'datetime' { return 'date'; }
            when 'email' { return 'email'; }
            when 'phone' { return 'phone'; }
            when 'url' { return 'url'; }
            when 'location' { return 'location'; }
            when else { return 'text'; }
        }
    }

    // Inner class representing a column in the datagrid
    public class Column{
        public @AuraEnabled String label;
        public @AuraEnabled Boolean sortable;
        public @AuraEnabled String fieldName;
        public @AuraEnabled String type;
        public @AuraEnabled Map<String , Object> typeAttributes;
    }

    // Inner class representing the query result for LWC
    public class GenericRelatedListResult {
        public @AuraEnabled List<Map<String , Object>> listOfRows;
        public @AuraEnabled List<Column> columns;
    }

    /**
     * Comparator to order columns based on their appearance in the SELECT clause
     */
    public class ColumnsComparator implements Comparator<Column>{
        private List<String> orderedExpectedColumns;
        
        public ColumnsComparator(List<String> orderedExpectedColumns){
            this.orderedExpectedColumns = orderedExpectedColumns;
        }

        public Integer compare(Column column1, Column column2) {
            Integer column1Index = orderedExpectedColumns.indexOf(column1.fieldName.toUpperCase());
            Integer column2Index = orderedExpectedColumns.indexOf(column2.fieldName.toUpperCase());
            return column1Index - column2Index;
        }
    }
}