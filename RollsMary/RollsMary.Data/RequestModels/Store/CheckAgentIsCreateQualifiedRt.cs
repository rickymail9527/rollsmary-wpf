using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class CheckAgentIsCreateQualifiedRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
