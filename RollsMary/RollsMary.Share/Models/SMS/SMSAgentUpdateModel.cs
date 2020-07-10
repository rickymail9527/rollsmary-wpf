using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentUpdateModel {
        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(wAgentCName);
            }
            set {
                wAgentCName = value;
            }
        }
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(wAgentEName);
            }
            set {
                wAgentEName = value;
            }
        }
        public string wAgentAuthCName {
            get {
                return Utils.GetSMSMaskClientName(wAgentAuthCName);
            }
            set {
                wAgentAuthCName = value;
            }
        }
        public string wAgentAuthEName {
            get {
                return Utils.GetSMSMaskClientName(wAgentAuthEName);
            }
            set {
                wAgentAuthEName = value;
            }
        }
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

        private string _wNickName="";
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(_wNickName);
            }
            set {
                _wNickName = value;
            }
        }
        public string wAgentPhoto { get; set; }
        public string wMDBossPhoto { get; set; }
        public string wEmail { get; set; }
        public string wQQ { get; set; }
        public string wWeChat { get; set; }
        public string wWhatsApp { get; set; }
        public string wLINE { get; set; }
    }
}