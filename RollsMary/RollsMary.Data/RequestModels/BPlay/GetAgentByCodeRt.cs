using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class GetAgentByCodeRt : BaseListRt {


        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
