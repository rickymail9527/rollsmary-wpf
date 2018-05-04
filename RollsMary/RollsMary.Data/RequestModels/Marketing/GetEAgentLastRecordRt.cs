
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetEAgentLastRecordRt : BaseListRt {
        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string pIDNo { get; set; }


    }
}
