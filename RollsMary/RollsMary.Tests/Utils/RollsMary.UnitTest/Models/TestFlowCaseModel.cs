namespace RollsMary.UnitTest.Models {

    public class TestFlowCaseModel {
        public long RowID { get; set; }
        public string wFeature { get; set; }
        public string wProcessGrp { get; set; }
        public string wEnvironment { get; set; }
        public string wAction { get; set; }
        public string wModule { get; set; }
        public string wMethod { get; set; }
        public string wParams { get; set; }
        public int wStep { get; set; }
        public string wRemark { get; set; }
        public int? wRtnErrCode { get; set; }
        public string wRtnMsg { get; set; }
        public string wParamExt { get; set; }
    }
}