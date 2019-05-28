using System;

namespace RollsMary.Share.Models {
    public class SC_ComplaintFollowModel {
        public long RowID { get; set; }
        public DateTime wTranDt { get; set; }
        public long wFollowBy { get; set; }
        public string wFollowDeptCd { get; set; }
        public string wContent { get; set; }
        public DateTime wSolveDt { get; set; }
        public string wSolveContent { get; set; }
        public string wPreventContent { get; set; }
        public string wStatus { get; set; }
        public long wUpdBy { get; set; }
    }
}