using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactHistoryRt : BaseListRt {

        [DataMember]
        public char pIncludeSubsidiary { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIsEnded { get; set; }
    }
}