using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetAgentFollowMD_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowMD_ByAgentCodeInResult> wLst { get; set; }
    }
}