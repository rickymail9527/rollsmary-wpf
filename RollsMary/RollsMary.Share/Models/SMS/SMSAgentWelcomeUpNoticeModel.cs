using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentWelcomeUpNoticeModel {
        public string wUpAgentCode_Display { get; set; }


        private string __wUpAgentCName;
        public string wUpAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wUpAgentCName);
            }
            set {
                __wUpAgentCName = value;
            }
        }
        private string __wUpAgentEName;
        public string wUpAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wUpAgentEName);
            }
            set {
                __wUpAgentEName = value;
            }
        }
        public string wAgentCode_Display { get; set; }


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }
        public string wCompCName { get; set; }
        public string wCompEName { get; set; }
        public string wCreateAccUser { get; set; }
        public string wFollowByUser { get; set; }
        public char wSex { get; set; }
        public DateTime wCreateDate { get; set; }
    }
}