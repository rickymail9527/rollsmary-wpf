using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetSMSLang_ByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}



