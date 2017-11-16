using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetAgentRelation_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentRelation_ByAgentCodeInResult> wLst { get; set; }
    }
}