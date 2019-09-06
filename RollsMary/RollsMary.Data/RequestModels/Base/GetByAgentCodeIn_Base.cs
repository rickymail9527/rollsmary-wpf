using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetByAgentCodeIn_Base : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLang { get; set; }
    }
}
