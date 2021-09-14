using System;

namespace RollsMary.UnitTest.Models {

    public class TestFlowResultDtlModel {
        public string wProjectName { get; set; }
        public string wTestBatchID { get; set; }
        public long? wTestFlowRID { get; set; }
        public DateTime wTestStartDt { get; set; }
        public DateTime wTestEndDt { get; set; }
        public int wDuration { get; set; }
        public string wTestResult { get; set; }
        public int wCallCnt { get; set; }
        public int wFailCnt { get; set; }
        public int wPassCnt { get; set; }
        public DateTime wTimestamp { get; set; }
        // For DtlCall Table
        public string wError { get; set; }
        public string wMsg { get; set; }
        public int wCode { get; set; }
        public string wInputJson { get; set; }
        public string wResultJson { get; set; }
        public int wResultLen { get; set; }
        public string wUrlPath { get; set; }
        public int wLatency { get; set; }
        public string wGUID { get; set; }
    }
}