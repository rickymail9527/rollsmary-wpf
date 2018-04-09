

using System;

namespace RollsMary.Share.Models {
    public class eAgentMDModel {
        public long RowID { get; set; }
        public string wRefNo { get; set; }
        public string wAgentCodeIn { get; set; }
        public long wDeptRid { get; set; }
        public long wTeamRid { get; set; }
        public long wFollowBy { get; set; }
        public DateTime wCurDateTime { get; set; }
        public char wStatus { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public long wAuthBy { get; set; }
        public DateTime wAuthDt { get; set; }
        public int wEditCount { get; set; }
        public DateTime wFollowDt { get; set; }
        public string wIDNo { get; set; }
        public string RecordState { get; set; }
    }
}
