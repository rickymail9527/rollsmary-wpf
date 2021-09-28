using System;

namespace RollsMary.UnitTest.Models {

    public class TestResultDtlModel {
        public string wTestBatchID { get; set; }
        public long? wTestRID { get; set; }
        public DateTime wTestStartTime { get; set; }
        public DateTime wTestEndTime { get; set; }
        public long wDuration { get; set; }
        public string wProjectName { get; set; }
        public string wClassName { get; set; }
        public string wFunctionName { get; set; }
        public int wTestCaseSeqNo { get; set; }
        public string wInputJson { get; set; }
        public string wUrlPath { get; set; }
        public string wResultJson { get; set; }
        public int wResultLen { get; set; }
        public string wTestResult { get; set; }
        public string wTestResultMessage { get; set; }
        public int wRtnCode { get; set; }

    }
}