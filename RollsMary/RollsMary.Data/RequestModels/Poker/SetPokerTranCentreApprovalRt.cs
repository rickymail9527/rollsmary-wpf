using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetPokerTranCentreApprovalRt : BaseListRt {

        [DataMember]
        public long pRowid { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public decimal pFundAmt { get; set; }

        [DataMember]
        public decimal pCapitalCashAmt { get; set; }

        [DataMember]
        public decimal pNoCommAmt { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
