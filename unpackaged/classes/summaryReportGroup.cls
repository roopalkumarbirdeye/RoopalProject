public class summaryReportGroup {
    public String fieldName {get; set;}
    public String fieldValue {get; set;}
    public String fieldLabel {get; set;}
    public String groupKey {get; set;}
    public Boolean isHyperLink {get; set;}  
    public Integer fieldsInGroup {get; set;}                    
    public List<List<fieldData>> fieldDataList {get; set;}
    public summaryReportGroup(){}
}