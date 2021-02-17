using System;

namespace RollsMary.TeleBet.Model {
    public class SCMv3TelebetAdjustRollingConfirmModel : Share.Models.ModelBase {
        public string wCompCName { get; set; }

        public DateTime? wDate { get; set; }

        public string wShift { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCName { get; set; }

        public long? wAdmissionID { get; set; }

        public string wChipType { get; set; }

        public string wCurrCode { get; set; }

        public decimal? wRollingAmt { get; set; }
    }
}
