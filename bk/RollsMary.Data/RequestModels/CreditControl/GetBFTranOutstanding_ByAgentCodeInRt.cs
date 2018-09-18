using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {
    [DataContract]
    public class GetBFTranOutstanding_ByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
