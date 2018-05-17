using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetAgentCategoryLst_ByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }

}