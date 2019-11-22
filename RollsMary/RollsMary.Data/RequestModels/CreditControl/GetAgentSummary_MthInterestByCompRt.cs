using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetAgentSummary_MthInterestByCompRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}