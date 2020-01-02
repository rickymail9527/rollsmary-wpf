using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetProcessAgentAccountTypeRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pAccountType { get; set; }
        [DataMember]
        public string pRemark { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
    }

}
