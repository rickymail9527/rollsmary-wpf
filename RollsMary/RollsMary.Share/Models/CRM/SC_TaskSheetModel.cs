using System;

namespace RollsMary.Share.Models {
    public class SC_TaskSheetModel {
        public long RowID { get; set; }
        public long wCounterRid { get; set; }
        public string wDeptCd { get; set; }
        public DateTime wDate { get; set; }
        public string wTaskType { get; set; }
        public string wSubTaskType { get; set; }
        public string wRelateAgentCodeIn { get; set; }
        public string wIsInhouse { get; set; }
        public string wContent { get; set; }
        public string wRemark { get; set; }
        public long wFollowUpBy { get; set; }
        public long wUpdBy { get; set; }
        public string wTaskSheetStatus { get; set; }

    }
}