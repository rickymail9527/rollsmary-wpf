using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetAgentIsCreateQualifiedRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCheckType { get; set; }

        [DataMember]
        public List<GetAgentIsCreateQualifiedCashChipModel> pCashChipXML { get; set; }
    }
}
