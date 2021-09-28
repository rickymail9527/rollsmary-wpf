namespace RollsMary.UnitTest.Models {

    public class TestCaseModel {
        public long RowID { get; set; }
        public string wVersion { get; set; }
        public string wFunctionName { get; set; }
        public string wInputJson { get; set; }
        public string wResultJson { get; set; }
        public string wResultCode { get; set; }
        public int wMaxSec { get; set; }
        public string wIsCoreCase { get; set; }
        public string wType { get; set; }
        public int wSeq { get; set; }
        public string wDesc { get; set; }
        public string wRemark { get; set; }
        public string wExpectTestResult { get; set; }
        public int? wRtnErrCode { get; set; }
        public string wRtnMsg { get; set; }
        public string wActionType { get; set; }
        public string wKeyName { get; set; }
        public string wKeyValueType { get; set; }
        public string wKeyValue { get; set; }
        public string wDBName { get; set; }
        public string wTableName { get; set; }
        public string wSqlBody { get; set; }
        public string wMappingID { get; set; }
        public string wStatus { get; set; }
    }
}