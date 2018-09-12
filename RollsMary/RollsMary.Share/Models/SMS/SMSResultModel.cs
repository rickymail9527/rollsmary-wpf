using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSResultModel {
        public long rowID { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentEName { get; set; }

        public string wTelNo { get; set; }

        public string wExtraTelNo { get; set; }

        public string wMessage { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wLang { get; set; }

        public string wAgentCode_Display { get; set; }

    }
}