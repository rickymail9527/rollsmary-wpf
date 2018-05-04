using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetNewAgentCodeListRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public int pFromNum { get; set; }

        [DataMember]
        public int pToNum { get; set; }
    }
}