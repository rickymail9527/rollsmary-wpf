using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentIOUOutstandingRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIncludeSubsidiary { get; set; }

        [DataMember]
        public char pOverdueOnly { get; set; }

        [DataMember]
        public char pPenaltyOnly { get; set; }

        [DataMember]
        public char pBadDebtOnly { get; set; }
    }
}