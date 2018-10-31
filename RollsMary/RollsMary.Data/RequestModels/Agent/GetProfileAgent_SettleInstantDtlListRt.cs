using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_SettleInstantDtlListRt : BaseListRt {

        [DataMember]
        public string pProfileSetType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
