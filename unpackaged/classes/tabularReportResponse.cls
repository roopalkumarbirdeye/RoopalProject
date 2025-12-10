global class tabularReportResponse {
    public List<fieldDef> reportFields {get; set;}
    public List<List<fieldData>> fieldDataList {get; set;}
    public tabularReportResponse(){}
    public String grandTotal{get;set;}
    public String reportType{get;set;}
}