using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetAgent_ByKeyRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
