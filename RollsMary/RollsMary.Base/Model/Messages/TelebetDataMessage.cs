using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class TelebetDataMessage : MessageBase {
        //TeleBet
        public string FlowCd { get; set; }

        //RowID
        public long TelebetRowID { get; set; }

        //SessionID + RowID
        public string TelbSessionID { get; set; }

        //SessionID
        public long SessionID { get; set; }

        public string TelbCreditType { get; set; }

        public string TelbNotifyAgent { get; set; }
    }
}