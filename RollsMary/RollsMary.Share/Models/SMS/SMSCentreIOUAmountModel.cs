using RollsMary.Share.Global;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSCentreIOUAmountModel {
        public string wAgentCodeIn { get; set; }

        public string wTranType { get; set; }

        public string wType { get; set; }

        public string wReturnType { get; set; }

        public string wCurrCode { get; set; }

        public System.Nullable<decimal> wAmount { get; set; }

        public System.Nullable<decimal> wPenaltyRtnAmount { get; set; }
    }
}