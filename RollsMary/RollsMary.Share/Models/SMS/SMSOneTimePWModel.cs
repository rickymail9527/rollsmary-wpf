using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSOneTimePWModel {
        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentEName { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wOneTimePassword { get; set; }

        public string wRequestID { get; set; }
    }
}