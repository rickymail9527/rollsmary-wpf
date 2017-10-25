using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentSummary_PaymentSolutionRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
