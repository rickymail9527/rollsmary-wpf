using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentUpdateModel {
        public string wAgentCode { get; set; }
        public string wAgentCName { get; set; }
        public string wAgentEName { get; set; }
        public string wType { get; set; }
        public string wChangedContent { get; set; }
        public string wCageCName { get; set; }
        public string wCageEName { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wUsrID { get; set; }
        public string wUpdByCName { get; set; }
        public string wAuthByUsrId { get; set; }
        public string wAuthByCName { get; set; }
        public string wAgentLine { get; set; }
        public decimal wPrevStoreNegativeAmt { get; set; }
        public decimal wNewStoreNegativeAmt { get; set; }
    }
}