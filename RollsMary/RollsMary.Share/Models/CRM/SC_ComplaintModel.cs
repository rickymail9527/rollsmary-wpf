using System;

namespace RollsMary.Share.Models {
    public class SC_ComplaintModel {
        public long RowID { get; set; }
        public DateTime wTranDt { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wComplainantName { get; set; }
        public string wComplainantNickname { get; set; }
        public string wComplainantTitle { get; set; }
        public string wComplainantTel { get; set; }
        public string wType { get; set; }
        public string wChannel { get; set; }
        public long wReceivedBy { get; set; }
        public string wReceivedDeptCd { get; set; }
        public string wReceivedLocation { get; set; }
        public long wComplainBy { get; set; }
        public string wComplainDeptCd { get; set; }
        public string wComplainLocation { get; set; }
        public int wComplainCompNo { get; set; }
        public string wContent { get; set; }
        public string wComplaintStatus { get; set; }
        public string wCancelRemark { get; set; }
        public long wUpdBy { get; set; }
        public string wIntroduction { get; set; }
    }
}