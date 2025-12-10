public class Reportcontroller1
{

    public static tabularReportResponse getMatrixReportResponse(Reports.ReportResults results) {
        tabularReportResponse trr = new tabularReportResponse();
        List<fieldDef> reportFields = new List<fieldDef>();
        List<List<fieldData>> fieldDataList = new List<List<fieldData>>();      
        
        //get the metadata
        Reports.ReportMetadata reportMetadata = results.getReportMetadata();

        //get a string array of the field names
        List<String> fieldNames = reportMetadata.getDetailColumns();        

        //get the extended metadata
        Reports.ReportExtendedMetadata reportExtendedMetadata = results.getReportExtendedMetadata();

        //get the map of the grouping column names to their name and label
        Map<String, Reports.GroupingColumn> detailColumnMap = reportExtendedMetadata.getGroupingColumnInfo();

        //create the reportFields header row from the grouping fields

        //first add the grouping down field info
        Reports.GroupingInfo groupingInfoDown = reportMetadata.getGroupingsDown()[0]; //only supports one grouping level
        Reports.GroupingColumn groupingColumnDown = detailColumnMap.get(groupingInfoDown.getName());
        fieldDef fdGroupDown = new fieldDef();
        fdGroupDown.fieldName = groupingColumnDown.getName(); 
        fdGroupDown.fieldLabel = groupingColumnDown.getLabel();
        fdGroupDown.dataType = groupingColumnDown.getDataType().name();
        reportFields.add(fdGroupDown);

        //now add all the groupings across
        for (Reports.GroupingValue groupingValue: results.getGroupingsAcross().getGroupings()) {
            fieldDef fd = new fieldDef();
            fd.fieldName = (String)groupingValue.getValue(); 
            fd.fieldLabel = groupingValue.getLabel();
            fd.dataType = 'DOUBLE_DATA';
            reportFields.add(fd);           
        }               

        //get the matrix grouping down dimension grouping values.  only going 1 level deep
        List<summaryReportGroup> groupListDown = new List<summaryReportGroup>();
        for (Reports.GroupingValue groupingValue: results.getGroupingsDown().getGroupings()) {
            summaryReportGroup srg = new summaryReportGroup();
            //srg.fieldValue = (String)groupingValue.getValue();
            srg.fieldLabel = groupingValue.getLabel();
            srg.groupKey = groupingValue.getKey();
            ////srg.isHyperLink = isHyperlink(srg.fieldValue);
            groupListDown.add(srg);
        }

        //get the matrix grouping across dimension grouping values.  only going 1 level deep
        List<summaryReportGroup> groupListAcross = new List<summaryReportGroup>();
        for (Reports.GroupingValue groupingValue: results.getGroupingsAcross().getGroupings()) {
            summaryReportGroup srg = new summaryReportGroup();
            //srg.fieldValue = (String)groupingValue.getValue();
            srg.fieldLabel = groupingValue.getLabel();
            srg.groupKey = groupingValue.getKey();
            //srg.isHyperLink = isHyperlink(srg.fieldValue);
            groupListAcross.add(srg);
        }       
        Integer rCount=0;
        //now we need to do a nested loop of the groupings down and across to get all the data from the fact map
        for (summaryReportGroup down: groupListDown) {
            List<fieldData> fieldDataRow = new List<fieldData>();

            //first cell is the grouping down
            fieldData fd = new fieldData();
            fd.fieldValue = down.fieldValue;
            fd.fieldLabel = down.fieldLabel;
            fd.dataType = 'STRING_DATA';
            fd.isHyperLink = down.isHyperLink;
            fieldDataRow.add(fd);                   

            for (summaryReportGroup across: groupListAcross) {
                //use our composite down!across key to get values from the fact map
                Reports.ReportFactWithDetails factDetails = (Reports.ReportFactWithDetails)results.getFactMap().get(down.groupKey+'!'+across.groupKey); 
                Reports.SummaryValue summaryValue = factDetails.getAggregates()[0]; //only support 1 set of aggregates
                system.debug(down.groupKey+'!'+across.groupKey);
                fd = new fieldData();
                //fd.fieldValue = (String)(summaryValue.getValue()+'');
                fd.fieldLabel = (String)(summaryValue.getLabel()+'');
                fd.dataType = 'DOUBLE_DATA';
                fieldDataRow.add(fd);                       

            }
            //getFactMap().get('T!T')
            //add the row to the list
            fd = new fieldData();            
            fd.fieldLabel = (String)(((Reports.ReportFactWithDetails)results.getFactMap().get(rCount+'!T')).getAggregates()[0]).getLabel();
            fd.dataType = 'DOUBLE_DATA';
            fieldDataRow.add(fd);        
            fieldDataList.add(fieldDataRow);
            rCount++;
        }
        
        fieldDef fd = new fieldDef();
        fd.fieldName = 'Grand Total'; 
        fd.fieldLabel = 'Grand Total';
        fd.dataType = 'String';
        reportFields.add(fd); 
        trr.reportFields = reportFields;
        Integer colCount=1;
        List<fieldData> fieldDataRow = new List<fieldData>();

        //first cell is the grouping down
        fieldData fd1 = new fieldData();
        fd1.fieldLabel = 'Grand Total';
        fd1.dataType = 'STRING_DATA';
        fieldDataRow.add(fd1); 

        for(integer i=1;i<reportFields.size();i++)
        {
            String counter;
            fd1 = new fieldData(); 
            if(colCount==reportFields.size()-1)
            {
                counter='T';
            }
            else
            {
                counter=string.valueOf(colCount-1);
            }  
            system.debug('T!'+(colCount-1));         
            fd1.fieldLabel = (String)(((Reports.ReportFactWithDetails)results.getFactMap().get('T!'+counter)).getAggregates()[0]).getLabel();
            fd1.dataType = 'DOUBLE_DATA';
            fieldDataRow.add(fd1);        
            colCount++; 
        }
        
        fieldDataList.add(fieldDataRow);

        trr.fieldDataList = fieldDataList;
        trr.reportType='Matrix';
        
        return trr;
    }

    public static tabularReportResponse getMatrixReportResponse2(Reports.ReportResults results) {
        tabularReportResponse trr = new tabularReportResponse();
        List<fieldDef> reportFields = new List<fieldDef>();
        List<List<fieldData>> fieldDataList = new List<List<fieldData>>();      
        
        //get the metadata
        Reports.ReportMetadata reportMetadata = results.getReportMetadata();

        //get a string array of the field names
        List<String> fieldNames = reportMetadata.getDetailColumns();        

        //get the extended metadata
        Reports.ReportExtendedMetadata reportExtendedMetadata = results.getReportExtendedMetadata();

        //get the map of the grouping column names to their name and label
        Map<String, Reports.GroupingColumn> detailColumnMap = reportExtendedMetadata.getGroupingColumnInfo();

        //create the reportFields header row from the grouping fields

        //first add the grouping down field info
        Reports.GroupingInfo groupingInfoDown = reportMetadata.getGroupingsDown()[0]; //only supports one grouping level
        Reports.GroupingColumn groupingColumnDown = detailColumnMap.get(groupingInfoDown.getName());
        fieldDef fdGroupDown = new fieldDef();
        fdGroupDown.fieldName = groupingColumnDown.getName(); 
        fdGroupDown.fieldLabel = groupingColumnDown.getLabel();
        fdGroupDown.dataType = groupingColumnDown.getDataType().name();
        reportFields.add(fdGroupDown);

        //now add all the groupings across
        for (Reports.GroupingValue groupingValue: results.getGroupingsAcross().getGroupings()) {
            fieldDef fd = new fieldDef();
            fd.fieldName = (String)groupingValue.getValue(); 
            fd.fieldLabel = groupingValue.getLabel();
            fd.dataType = 'DOUBLE_DATA';
            reportFields.add(fd);           
        }               

        //get the matrix grouping down dimension grouping values.  only going 1 level deep
        List<summaryReportGroup> groupListDown = new List<summaryReportGroup>();
        for (Reports.GroupingValue groupingValue: results.getGroupingsDown().getGroupings()) {
            summaryReportGroup srg = new summaryReportGroup();
            //srg.fieldValue = (String)groupingValue.getValue();
            srg.fieldLabel = groupingValue.getLabel();
            srg.groupKey = groupingValue.getKey();
            ////srg.isHyperLink = isHyperlink(srg.fieldValue);
            groupListDown.add(srg);
        }

        //get the matrix grouping across dimension grouping values.  only going 1 level deep
        List<summaryReportGroup> groupListAcross = new List<summaryReportGroup>();
        for (Reports.GroupingValue groupingValue: results.getGroupingsAcross().getGroupings()) {
            summaryReportGroup srg = new summaryReportGroup();
            //srg.fieldValue = (String)groupingValue.getValue();
            srg.fieldLabel = groupingValue.getLabel();
            srg.groupKey = groupingValue.getKey();
            //srg.isHyperLink = isHyperlink(srg.fieldValue);
            groupListAcross.add(srg);
        }       
        Integer rCount=0;
        //now we need to do a nested loop of the groupings down and across to get all the data from the fact map
        for (summaryReportGroup down: groupListDown) {
            List<fieldData> fieldDataRow = new List<fieldData>();

            //first cell is the grouping down
            fieldData fd = new fieldData();
            fd.fieldValue = down.fieldValue;
            fd.fieldLabel = down.fieldLabel;
            fd.dataType = 'STRING_DATA';
            fd.isHyperLink = down.isHyperLink;
            fieldDataRow.add(fd);                   

            for (summaryReportGroup across: groupListAcross) {
                //use our composite down!across key to get values from the fact map
                Reports.ReportFactWithSummaries factDetails = (Reports.ReportFactWithSummaries)results.getFactMap().get(down.groupKey+'!'+across.groupKey); 
                Reports.SummaryValue summaryValue = factDetails.getAggregates()[0]; //only support 1 set of aggregates
                system.debug(down.groupKey+'!'+across.groupKey);
                fd = new fieldData();
                //fd.fieldValue = (String)(summaryValue.getValue()+'');
                fd.fieldLabel = (String)(summaryValue.getLabel()+'');
                fd.dataType = 'DOUBLE_DATA';
                fieldDataRow.add(fd);                       

            }
            //getFactMap().get('T!T')
            //add the row to the list
            fd = new fieldData();            
            fd.fieldLabel = (String)(((Reports.ReportFactWithSummaries)results.getFactMap().get(rCount+'!T')).getAggregates()[0]).getLabel();
            fd.dataType = 'DOUBLE_DATA';
            fieldDataRow.add(fd);        
            fieldDataList.add(fieldDataRow);
            rCount++;
        }
        
        fieldDef fd = new fieldDef();
        fd.fieldName = 'Grand Total'; 
        fd.fieldLabel = 'Grand Total';
        fd.dataType = 'String';
        reportFields.add(fd); 
        trr.reportFields = reportFields;
        Integer colCount=1;
        List<fieldData> fieldDataRow = new List<fieldData>();

        //first cell is the grouping down
        fieldData fd1 = new fieldData();
        fd1.fieldLabel = 'Grand Total';
        fd1.dataType = 'STRING_DATA';
        fieldDataRow.add(fd1); 

        for(integer i=1;i<reportFields.size();i++)
        {
            String counter;
            fd1 = new fieldData(); 
            if(colCount==reportFields.size()-1)
            {
                counter='T';
            }
            else
            {
                counter=string.valueOf(colCount-1);
            }  
            system.debug('T!'+(colCount-1));         
            fd1.fieldLabel = (String)(((Reports.ReportFactWithSummaries)results.getFactMap().get('T!'+counter)).getAggregates()[0]).getLabel();
            fd1.dataType = 'DOUBLE_DATA';
            fieldDataRow.add(fd1);        
            colCount++; 
        }
        
        fieldDataList.add(fieldDataRow);

        trr.fieldDataList = fieldDataList;
        trr.reportType='Matrix';
        
        return trr;
    }

    public Static tabularReportResponse getTabularReportResponse(Reports.ReportResults results) {
        tabularReportResponse trr = new tabularReportResponse();
        List<fieldDef> reportFields = new List<fieldDef>();
        List<List<fieldData>> fieldDataList = new List<List<fieldData>>();      

        //get the metadata
        Reports.ReportMetadata reportMetadata = results.getReportMetadata();

        //get a string array of the field names
        List<String> fieldNames = reportMetadata.getDetailColumns();        

        //get the extended metadata
        Reports.ReportExtendedMetadata reportExtendedMetadata = results.getReportExtendedMetadata();

        //get the map of the column names to their name and label
        Map<String, Reports.DetailColumn> detailColumnMap = reportExtendedMetadata.getDetailColumnInfo();

        //loop over the detailColumnMap and get the name, label, and data type
        for (String fieldName: fieldNames) {
            Reports.DetailColumn detailColumn = detailColumnMap.get(fieldName);
            fieldDef fd = new fieldDef();
            fd.fieldName = detailColumn.getName(); 
            fd.fieldLabel = detailColumn.getLabel();
            fd.dataType = detailColumn.getDataType().name();
            reportFields.add(fd);
        }

        // Get the fact map from the report results
        Reports.ReportFactWithDetails factDetails = (Reports.ReportFactWithDetails)results.getFactMap().get('T!T');     

        LIST<Reports.ReportDetailRow> reportDetailRowList = factDetails.getRows();

        //loop over the rows
        for (Reports.ReportDetailRow reportDetailRow: reportDetailRowList) {
            Integer cellCounter = 0;
            List<fieldData> fieldDataRow = new List<fieldData>();
            //loop over the cells in the row
            for (Reports.ReportDataCell reportDataCell: reportDetailRow.getDataCells()) {
                fieldData fd = new fieldData();
                // fd.fieldValue = (String)reportDataCell.getValue();
                fd.fieldLabel = (String)reportDataCell.getLabel();
                fd.dataType = reportFields[cellCounter].dataType;
                cellCounter++;
                fieldDataRow.add(fd);
            }

            //add the row to the list
            fieldDataList.add(fieldDataRow);
        }

        trr.reportFields = reportFields;    
        trr.fieldDataList = fieldDataList;
        factDetails = (Reports.ReportFactWithDetails)results.getFactMap().get('T!T'); 
        Reports.SummaryValue summaryValue = factDetails.getAggregates()[0]; //only support 1 set of aggregates
        trr.GrandTotal=(String)summaryValue.getLabel();
        
        return trr;
    }

}