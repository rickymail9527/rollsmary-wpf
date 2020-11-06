using System;

namespace RollsMary.UnitTest.Models {

    public class TestFlowResultDtlModel {
        public string wTestBatchID { get; set; }
        public long? wTestFlowRID { get; set; }
        public DateTime wTestStartDt { get; set; }
        public DateTime wTestEndDt { get; set; }
        public string wProjectName { get; set; }
        public int wDuration { get; set; }
        public string wInputJson { get; set; }
        public string wResultJson { get; set; }
        public string wTestResult { get; set; }
        public string wTestResultMessage { get; set; }
    }
}