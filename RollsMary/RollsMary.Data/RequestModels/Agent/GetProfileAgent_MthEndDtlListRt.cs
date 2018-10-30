using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndDtlListRt : BaseListRt {

        [DataMember]
        public string pSetType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
