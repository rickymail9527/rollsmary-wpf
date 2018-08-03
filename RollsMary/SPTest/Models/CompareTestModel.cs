using System;

namespace SPTest.Models {
    public class CompareTestModel {
        public long? RowID { get; set; }
        public long? wTestRID { get; set; }
        public long? wParamRID { get; set; }
        public string wVersion { get; set; }
        public string wCurrentDBName { get; set; }
        public string wNewDBName { get; set; }
        public string wSPName { get; set; }
        public TimeSpan wCurrentSpentTime { get; set; }
        public TimeSpan wNewSpentTime { get; set; }
        public int? wTimeSpentDiff { get; set; }
        public double? wTimeSpentDiffPercent { get; set; }
        public string wSameResponse { get; set; }
        public char? wCurrentStatus { get; set; }
        public char? wNewStatus { get; set; }
        public string wCurrentResponse { get; set; }
        public string wNewResponse { get; set; }
        public string wCurrentParams { get; set; }
        public string wNewParams { get; set; }
        public bool wIsSelected { get; set; }
    }
}
