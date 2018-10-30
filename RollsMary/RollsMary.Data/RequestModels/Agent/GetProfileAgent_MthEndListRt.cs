using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndListRt : BaseListRt {

        [DataMember]
        public string pIncludeSubAgent { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
