using System;

namespace RollsMary.Share.Models {
    public class SC_AdviceAndReqModel {
        public long RowID { get; set; }
        public string wAim { get; set; }
        public string wIsHighPriority { get; set; }
        public DateTime wDate { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wReceivedDeptCd { get; set; }
        public long wReceivedBy { get; set; }
        public string wType { get; set; }
        public string wSubType { get; set; }
        public string wContent { get; set; }
        public string wAdviceStatus { get; set; }
    }
}