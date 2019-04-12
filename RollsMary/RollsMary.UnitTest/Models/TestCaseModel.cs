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
    }
}