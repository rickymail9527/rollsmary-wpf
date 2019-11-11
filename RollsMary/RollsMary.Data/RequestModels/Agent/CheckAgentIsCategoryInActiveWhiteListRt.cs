using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class CheckAgentIsCategoryInActiveWhiteListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
