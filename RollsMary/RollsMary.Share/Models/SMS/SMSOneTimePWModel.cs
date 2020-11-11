using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSOneTimePWModel {
        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }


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

        public DateTime wCurDateTime { get; set; }

        public string wOneTimePassword { get; set; }

        public string wRequestID { get; set; }
    }
}