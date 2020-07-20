using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSResultModel {
        public long rowID { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }



        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wTelNo { get; set; }

        public string wExtraTelNo { get; set; }

        public string wMessage { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wLang { get; set; }

        public string wAgentCode_Display { get; set; }

    }
}