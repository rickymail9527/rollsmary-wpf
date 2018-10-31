using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetProfileAgent_PointSetDtlListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
