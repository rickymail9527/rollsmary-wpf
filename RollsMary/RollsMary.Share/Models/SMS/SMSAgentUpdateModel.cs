using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentUpdateModel {
        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCName { get; set; }
        public string wAgentEName { get; set; }
        public string wAgentAuthCName { get; set; }
        public string wAgentAuthEName { get; set; }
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

    public class SMSAgentUpdateChangeModel {
        public string wAgentType { get; set; }
        public string wMarketLevelType { get; set; }
        public char wIsPatron { get; set; }
        public string wNationality { get; set; }
        public string wProvince { get; set; }
        public string wCity { get; set; }
        public string wCounty { get; set; }
        public string wNickName { get; set; }
        public string wAgentPhoto { get; set; }
        public string wMDBossPhoto { get; set; }
        public string wEmail { get; set; }
        public string wQQ { get; set; }
        public string wWeChat { get; set; }
        public string wWhatsApp { get; set; }
        public string wLINE { get; set; }
    }
}