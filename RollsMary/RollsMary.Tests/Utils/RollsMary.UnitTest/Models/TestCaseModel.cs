namespace RollsMary.UnitTest.Models {

    public class TestCaseModel {
        public long RowID { get; set; }
        public string Version { get; set; }
        public string FunctionName { get; set; }
        public string InputJson { get; set; }
        public string ResultJson { get; set; }
        public string ResultCode { get; set; }
        public int MaxSec { get; set; }
        public string IsCoreCase { get; set; }
        public string Type { get; set; }
        public int Seq { get; set; }
        public string Desc { get; set; }
        public string Remark { get; set; }
        public string ExpectTestResult { get; set; }
        public int? RtnErrCode { get; set; }
        public string RtnMsg { get; set; }
        public string ActionType { get; set; }
        public string KeyName { get; set; }
        public string KeyValueType { get; set; }
        public string KeyValue { get; set; }
        public string DBName { get; set; }
        public string TableName { get; set; }
        public string SqlBody { get; set; }
        public string MappingID { get; set; }
        public string Status { get; set; }
    }
}