using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentAuthTelByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
