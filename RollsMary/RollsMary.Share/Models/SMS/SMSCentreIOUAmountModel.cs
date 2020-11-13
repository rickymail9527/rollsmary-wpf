namespace RollsMary.Share.Models.SMS {

    public class SMSCentreIOUAmountModel {
        public string wAgentCodeIn { get; set; }

        public string wTranType { get; set; }

        public string wType { get; set; }

        public string wReturnType { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public System.Nullable<decimal> wAmount { get; set; }

        public System.Nullable<decimal> wPenaltyRtnAmount { get; set; }
    }
}