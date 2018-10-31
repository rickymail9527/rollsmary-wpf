using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndDtlRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
