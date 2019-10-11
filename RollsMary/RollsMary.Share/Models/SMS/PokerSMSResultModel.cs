using System;

namespace RollsMary.Share.Models.SMS {

    public class PokerSMSResultModel {
        public long RowID { get; set; }

        public string AgentCName { get; set; }

        public string AgentCode { get; set; }

        public string AgentCodeIn { get; set; }

        public string AgentEName { get; set; }

        public string TelNo { get; set; }

        public string ExtraTelNo { get; set; }

        public string Message { get; set; }

        public DateTime CurDateTime { get; set; }

        public string Lang { get; set; }

        public string AgentCode_Display { get; set; }

    }
}
